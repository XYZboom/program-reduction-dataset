#!/usr/bin/env python3
"""Run a dataset entry's oracle on candidate programs.

Two modes:

* ``--mode serial``  : one candidate at a time (reference semantics).
* ``--mode parallel``: N candidates at a time, each in its own container.

The parallel mode exists because the oracle chain of one candidate is short
(~0.3 s of compiler work) while the machine has 32 cores: throughput comes from
running many independent candidates concurrently, not from giving one candidate
more cores (measured: giving the container 8 CPUs does not speed up a single
candidate -- see docs/CONCURRENCY.md).

Usage:
    python3 tools/run_oracle.py --entry clang-22382 --candidate-dir /path/to/cands --jobs 16
"""
from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import json
import os
import shutil
import subprocess
import sys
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
    metadata = json.loads((entry_dir / "metadata.json").read_text(encoding="utf-8"))
    return entry_dir, metadata


def run_one(entry_dir: Path, metadata: dict, oracle: Path, candidate: Path,
            work_root: Path, timeout: float, cpus: float, memory: str) -> dict:
    candidate_bytes = candidate.read_bytes()
    digest = hashlib.sha256(candidate_bytes).hexdigest()
    attempt = Path(tempfile.mkdtemp(prefix="attempt-", dir=work_root))
    run_dir = attempt / "oracle"
    run_dir.mkdir()
    (run_dir / "small.c").write_bytes(candidate_bytes)
    shutil.copy2(oracle, run_dir / "r.sh")
    container = f"prd-{uuid.uuid4().hex}"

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
        "--volume", f"{run_dir}:/results:rw",
        "--volume", f"{run_dir / 'small.c'}:/results/small.c:ro",
        "--volume", f"{run_dir / 'r.sh'}:/results/r.sh:ro",
        "--workdir", "/results", "--entrypoint", "/bin/bash",
        metadata["image_id"], "--noprofile", "--norc", "-c", script,
    ]

    started = time.monotonic()
    timed_out = False
    try:
        completed = subprocess.run(command, capture_output=True, timeout=timeout)
        code = completed.returncode
    except subprocess.TimeoutExpired:
        timed_out = True
        code = None
        subprocess.run(["docker", "kill", container], capture_output=True, timeout=15)
    elapsed = time.monotonic() - started

    exit_file = run_dir / "oracle.exit-code"
    harness_code = int(exit_file.read_text().strip()) if exit_file.exists() else None
    if timed_out or harness_code is None:
        verdict = "infrastructure_failure"
    elif harness_code == 0:
        verdict = "preserved"
    else:
        verdict = "invalid_or_early_exit"

    result = {
        "candidate": str(candidate),
        "candidate_sha256": digest,
        "verdict": verdict,
        "harness_exit_code": harness_code,
        "container_exit_code": code,
        "elapsed_seconds": round(elapsed, 3),
        "attempt_dir": str(attempt),
    }
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True, help="entry id, e.g. clang-22382")
    parser.add_argument("--candidate-dir", type=Path, default=None,
                        help="directory of candidate programs; defaults to the entry input")
    parser.add_argument("--candidate", type=Path, action="append", default=[],
                        help="individual candidate file (repeatable)")
    parser.add_argument("--oracle", type=Path, default=None,
                        help="oracle script; defaults to the entry canonical oracle")
    parser.add_argument("--mode", choices=["serial", "parallel"], default="serial")
    parser.add_argument("--jobs", type=int, default=16, help="parallel worker count")
    parser.add_argument("--timeout", type=float, default=90.0)
    parser.add_argument("--cpus", type=float, default=2.0)
    parser.add_argument("--memory", default="2g")
    parser.add_argument("--out", type=Path, default=None, help="write JSONL results here")
    parser.add_argument("--keep-attempts", action="store_true")
    args = parser.parse_args()

    entry_dir, metadata = load_entry(args.entry)
    oracle = args.oracle or (entry_dir / metadata["oracle"]["canonical"])
    if not oracle.is_file():
        raise SystemExit(f"oracle not found: {oracle}")

    if args.candidate:
        candidates = [p.resolve() for p in args.candidate]
    else:
        base = args.candidate_dir or (entry_dir / "input")
        candidates = sorted(p for p in base.iterdir() if p.is_file())
    if not candidates:
        raise SystemExit("no candidates")

    work_root = Path(tempfile.mkdtemp(prefix="prd-oracle-"))
    results: list[dict] = []
    started = time.monotonic()
    try:
        if args.mode == "parallel":
            with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
                futures = [
                    pool.submit(run_one, entry_dir, metadata, oracle, cand,
                                work_root, args.timeout, args.cpus, args.memory)
                    for cand in candidates
                ]
                for future in concurrent.futures.as_completed(futures):
                    results.append(future.result())
        else:
            for cand in candidates:
                results.append(run_one(entry_dir, metadata, oracle, cand,
                                       work_root, args.timeout, args.cpus, args.memory))
    finally:
        wall = time.monotonic() - started

    results.sort(key=lambda item: item["candidate"])
    for item in results:
        print(f"{item['verdict']:24s} {item['elapsed_seconds']:7.3f}s  {item['candidate']}")

    preserved = sum(1 for item in results if item["verdict"] == "preserved")
    print(f"\ncandidates={len(results)} preserved={preserved} "
          f"rejected={len(results) - preserved} wall={wall:.1f}s "
          f"throughput={len(results) / wall:.2f} cand/s (jobs={args.jobs}, mode={args.mode})")

    if args.out:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        with args.out.open("w", encoding="utf-8") as handle:
            for item in results:
                handle.write(json.dumps(item, sort_keys=True) + "\n")
        print(f"results written to {args.out}")

    if not args.keep_attempts:
        shutil.rmtree(work_root, ignore_errors=True)
    else:
        print(f"attempts kept in {work_root}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
