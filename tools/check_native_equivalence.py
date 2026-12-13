#!/usr/bin/env python3
"""Compare oracle verdicts between the docker execution model and the native one.

Both models run the *same* canonical oracle script; only the execution
environment differs (container on Ubuntu 14.04 / glibc 2.19 versus the exported
toolchain running directly on the host).

The binaries were linked against glibc 2.19 but run on the host's glibc 2.39.
That is normally fine, but the verdict must be verified, not assumed: a
different compiler behaviour would silently change which candidates a
reduction run accepts.

Usage:
    python3 tools/check_native_equivalence.py \
        --entry clang-22382 \
        --toolchain-dir ~/toolchains/lpr-clang-22382 \
        --limit 500 --jobs 16
"""
from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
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


def run_docker(image: str, oracle: Path, candidate: Path, work_root: Path,
               timeout: float, cpus: float, memory: str) -> str:
    work = Path(tempfile.mkdtemp(prefix="docker-", dir=work_root))
    (work / "small.c").write_bytes(candidate.read_bytes())
    shutil.copy2(oracle, work / "r.sh")
    container = f"nativecmp-{uuid.uuid4().hex}"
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
    return "preserved" if int(exit_file.read_text().strip()) == 0 else "invalid_or_early_exit"


def run_native(oracle: Path, candidate: Path, work_root: Path, toolchain_bin: Path,
               timeout: float) -> str:
    work = Path(tempfile.mkdtemp(prefix="native-", dir=work_root))
    (work / "small.c").write_bytes(candidate.read_bytes())
    shutil.copy2(oracle, work / "r.sh")
    env = dict(os.environ)
    env["PATH"] = f"{toolchain_bin}:/usr/local/bin:/usr/bin:/bin"
    try:
        completed = subprocess.run(
            ["bash", "./r.sh"], cwd=work, env=env, capture_output=True, timeout=timeout
        )
    except subprocess.TimeoutExpired:
        return "timeout"
    return "preserved" if completed.returncode == 0 else "invalid_or_early_exit"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True)
    parser.add_argument("--toolchain-dir", type=Path, required=True)
    parser.add_argument("--candidates", type=Path, default=None)
    parser.add_argument("--limit", type=int, default=0)
    parser.add_argument("--jobs", type=int, default=16)
    parser.add_argument("--timeout", type=float, default=90.0)
    parser.add_argument("--cpus", type=float, default=2.0)
    parser.add_argument("--memory", default="2g")
    parser.add_argument("--report", type=Path, default=None)
    args = parser.parse_args()

    entry_dir, metadata = load_entry(args.entry)
    image = metadata["image_id"]
    oracle = entry_dir / metadata["oracle"]["canonical"]
    toolchain_bin = args.toolchain_dir / "bin"
    for tool in ("clang-3.6.0", "clang-7.1.0", "gcc-7.1.0"):
        if not (toolchain_bin / tool).exists():
            raise SystemExit(f"toolchain incomplete: {toolchain_bin / tool} missing")

    candidates_dir = args.candidates or (entry_dir / "trajectory" / "candidates")
    candidates = sorted(candidates_dir.glob("*.c"))
    if args.limit:
        candidates = candidates[: args.limit]
    if not candidates:
        raise SystemExit("no candidates")

    work_root = Path(tempfile.mkdtemp(prefix="nativecmp-"))
    started = time.monotonic()
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
            docker_jobs = {
                candidate: pool.submit(run_docker, image, oracle, candidate,
                                       work_root, args.timeout, args.cpus, args.memory)
                for candidate in candidates
            }
            docker_verdicts = {c: j.result() for c, j in docker_jobs.items()}
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
            native_jobs = {
                candidate: pool.submit(run_native, oracle, candidate, work_root,
                                       toolchain_bin, args.timeout)
                for candidate in candidates
            }
            native_verdicts = {c: j.result() for c, j in native_jobs.items()}
    finally:
        shutil.rmtree(work_root, ignore_errors=True)

    disagreements = [
        {"candidate": c.name, "docker": docker_verdicts[c], "native": native_verdicts[c]}
        for c in candidates if docker_verdicts[c] != native_verdicts[c]
    ]
    preserved = sum(1 for v in docker_verdicts.values() if v == "preserved")
    report = {
        "entry": args.entry,
        "toolchain_dir": str(args.toolchain_dir),
        "num_candidates": len(candidates),
        "docker_preserved": preserved,
        "docker_rejected": len(candidates) - preserved,
        "native_preserved": sum(1 for v in native_verdicts.values() if v == "preserved"),
        "num_disagreements": len(disagreements),
        "disagreements": disagreements,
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
