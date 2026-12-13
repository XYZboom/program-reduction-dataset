#!/usr/bin/env python3
"""Check that an oracle variant is semantically equivalent to the canonical one.

Both oracles are replayed over the same labelled candidate set and their
verdicts must agree on every candidate. A disagreement is a hard failure: the
variant would change which programs a reduction run accepts.

Usage:
    python3 tools/check_oracle_equivalence.py \
        --entry clang-22382 \
        --variant oracle/r_parallel.sh \
        --candidates datasets/clang/clang-22382/trajectory/candidates \
        --limit 200
"""
from __future__ import annotations

import argparse
import concurrent.futures
import json
import os
import shutil
import subprocess
import tempfile
import time
import uuid
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def load_entry(entry_id: str) -> tuple[Path, dict]:
    hits = list((REPO_ROOT / "datasets").glob(f"*/{entry_id}"))
    if not hits:
        raise SystemExit(f"entry not found: {entry_id}")
    entry_dir = hits[0]
    return entry_dir, json.loads((entry_dir / "metadata.json").read_text(encoding="utf-8"))


def run_oracle(image: str, oracle: Path, candidate: Path, work_root: Path,
               timeout: float, cpus: float, memory: str) -> str:
    work = Path(tempfile.mkdtemp(prefix="oracle-", dir=work_root))
    (work / "small.c").write_bytes(candidate.read_bytes())
    shutil.copy2(oracle, work / "r.sh")
    container = f"equiv-{uuid.uuid4().hex}"
    script = (
        "mkdir -p /tmp/semashrink-source-compiler\n"
        "ln -s /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0\n"
        "exec 9>oracle.xtrace\n"
        "PS4='+${LINENO}: '\n"
        "export BASH_XTRACEFD=9 PS4\n"
        "PATH=\"/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin\" bash -x ./r.sh >oracle.log 2>&1\n"
        "status=$?\n"
        "printf '%s\\n' \"$status\" >oracle.exit-code\n"
        "exit \"$status\"\n"
    )
    command = [
        "docker", "run", "--rm", "--name", container, "--network", "none",
        "--cpus", str(cpus), "--memory", memory, "--memory-swap", memory,
        "--pids-limit", "128", "--cap-drop", "ALL", "--security-opt", "no-new-privileges",
        "--user", f"{os.getuid()}:{os.getgid()}",
        "--volume", f"{work}:/results:rw",
        "--volume", f"{work / 'small.c'}:/results/small.c:ro",
        "--volume", f"{work / 'r.sh'}:/results/r.sh:ro",
        "--workdir", "/results", "--entrypoint", "/bin/bash",
        image, "--noprofile", "--norc", "-c", script,
    ]
    try:
        subprocess.run(command, capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        subprocess.run(["docker", "kill", container], capture_output=True, timeout=15)
        return "timeout"
    exit_file = work / "oracle.exit-code"
    if not exit_file.is_file():
        return "infrastructure_failure"
    code = int(exit_file.read_text().strip())
    return "preserved" if code == 0 else "invalid_or_early_exit"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True)
    parser.add_argument("--variant", required=True, help="oracle path relative to the entry dir")
    parser.add_argument("--candidates", type=Path, default=None)
    parser.add_argument("--limit", type=int, default=0)
    parser.add_argument("--jobs", type=int, default=16)
    parser.add_argument("--timeout", type=float, default=90.0)
    parser.add_argument("--cpus", type=float, default=2.0)
    parser.add_argument("--memory", default="2g")
    parser.add_argument("--report", type=Path, default=None)
    parser.add_argument("--labels", type=Path, default=None,
                        help="recorded labels.jsonl; when given, the canonical oracle is compared "
                             "against the recorded verdicts instead of against a second oracle run")
    args = parser.parse_args()

    entry_dir, metadata = load_entry(args.entry)
    image = metadata["image_id"]
    canonical = entry_dir / metadata["oracle"]["canonical"]
    variant = entry_dir / args.variant if args.variant else None
    if variant is not None and not variant.is_file():
        raise SystemExit(f"variant not found: {variant}")

    recorded: dict[str, str] = {}
    if args.labels:
        labels_path = args.labels
        if not labels_path.is_file():
            raise SystemExit(f"labels not found: {labels_path}")
        for line in labels_path.read_text(encoding="utf-8").splitlines():
            record = json.loads(line)
            recorded[record["sha256"]] = record["verdict"]

    candidates_dir = args.candidates or (entry_dir / "trajectory" / "candidates")
    if not candidates_dir.is_dir():
        raise SystemExit(f"no candidates at {candidates_dir}")
    candidates = sorted(candidates_dir.glob("*.c"))
    if args.limit:
        candidates = candidates[: args.limit]
    if not candidates:
        raise SystemExit("no candidates")

    work_root = Path(tempfile.mkdtemp(prefix="equiv-"))
    started = time.monotonic()
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
            canonical_jobs = {
                candidate: pool.submit(run_oracle, image, canonical, candidate,
                                       work_root, args.timeout, args.cpus, args.memory)
                for candidate in candidates
            }
            canonical_verdicts = {candidate: job.result() for candidate, job in canonical_jobs.items()}

        if variant is not None:
            with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
                variant_jobs = {
                    candidate: pool.submit(run_oracle, image, variant, candidate,
                                           work_root, args.timeout, args.cpus, args.memory)
                    for candidate in candidates
                }
            variant_verdicts = {candidate: job.result() for candidate, job in variant_jobs.items()}
        else:
            variant_verdicts = dict(canonical_verdicts)
    finally:
        shutil.rmtree(work_root, ignore_errors=True)

    disagreements = []
    for candidate in candidates:
        left = canonical_verdicts[candidate]
        right = variant_verdicts[candidate]
        if left != right:
            disagreements.append({
                "candidate": candidate.name,
                "canonical": left,
                "variant": right,
            })

    preserved = sum(1 for v in canonical_verdicts.values() if v == "preserved")

    # When recorded labels are supplied, also report how the canonical oracle
    # lines up with the verdicts the original run recorded. A mismatch here
    # means the recorded trajectory was produced by a different oracle script
    # than the one stored in this entry.
    label_report = None
    if recorded:
        matched = mismatched = unknown = 0
        label_mismatches = []
        for candidate in candidates:
            digest = candidate.stem
            if digest not in recorded:
                unknown += 1
                continue
            if recorded[digest] == canonical_verdicts[candidate]:
                matched += 1
            else:
                mismatched += 1
                if len(label_mismatches) < 20:
                    label_mismatches.append({
                        "candidate": candidate.name,
                        "recorded": recorded[digest],
                        "canonical": canonical_verdicts[candidate],
                    })
        label_report = {
            "num_matched": matched,
            "num_mismatched": mismatched,
            "num_unknown": unknown,
            "mismatches": label_mismatches,
        }

    report = {
        "entry": args.entry,
        "canonical": metadata["oracle"]["canonical"],
        "variant": args.variant,
        "num_candidates": len(candidates),
        "canonical_preserved": preserved,
        "canonical_rejected": len(candidates) - preserved,
        "num_disagreements": len(disagreements),
        "disagreements": disagreements,
        "recorded_label_consistency": label_report,
        "wall_seconds": round(time.monotonic() - started, 2),
    }
    print(json.dumps(report, indent=2))
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        print(f"report written to {args.report}")
    return 1 if disagreements else 0


if __name__ == "__main__":
    raise SystemExit(main())
