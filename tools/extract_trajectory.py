#!/usr/bin/env python3
"""Extract a labelled candidate set from a recorded Perses reduction run.

Every oracle attempt of the run leaves behind
    <run>/oracle-attempts/attempt-*/provider-work/small.c      (the candidate)
    <run>/oracle-attempts/attempt-*/provider-response.json      (the verdict)
The extracted set is the training/evaluation data for a veto predictor: each
candidate program paired with the oracle's own verdict.

Output layout:
    <out>/candidates/<sha256>.c     one file per distinct candidate
    <out>/labels.jsonl              one JSON record per candidate

Usage:
    python3 tools/extract_trajectory.py \
        --run /home/xyzboom/Code/SemaShrink/reproductions/<run>/arm-t4-baseline \
        --out datasets/clang/clang-22382/trajectory
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run", required=True, type=Path, help="recorded run directory")
    parser.add_argument("--out", required=True, type=Path, help="output directory")
    parser.add_argument("--max-candidates", type=int, default=0,
                        help="0 = keep all")
    args = parser.parse_args()

    attempts = sorted((args.run / "oracle-attempts").glob("attempt-*"))
    if not attempts:
        raise SystemExit(f"no oracle-attempts under {args.run}")

    candidates_dir = args.out / "candidates"
    candidates_dir.mkdir(parents=True, exist_ok=True)
    labels_path = args.out / "labels.jsonl"

    seen: set[str] = set()
    records: list[dict] = []
    kept = 0
    for attempt in attempts:
        response_path = attempt / "provider-response.json"
        if not response_path.is_file():
            continue
        try:
            response = json.loads(response_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            continue
        source = attempt / "provider-work" / "small.c"
        if not source.is_file():
            continue
        digest = sha256_file(source)
        if digest in seen:
            continue
        seen.add(digest)
        target = candidates_dir / f"{digest}.c"
        if not target.exists():
            target.write_bytes(source.read_bytes())
        records.append({
            "sha256": digest,
            "verdict": response.get("status"),
            "failure_phase": response.get("failure_phase"),
            "harness_exit_code": response.get("execution", {}).get("harness_exit_code"),
            "elapsed_seconds": response.get("execution", {}).get("elapsed_seconds"),
            "bytes": target.stat().st_size,
            "attempt": attempt.name,
        })
        kept += 1
        if args.max_candidates and kept >= args.max_candidates:
            break

    with labels_path.open("w", encoding="utf-8") as handle:
        for record in records:
            handle.write(json.dumps(record, sort_keys=True) + "\n")

    counts: dict[str, int] = {}
    for record in records:
        key = str(record["verdict"])
        counts[key] = counts.get(key, 0) + 1
    print(f"extracted {kept} distinct candidates from {len(attempts)} attempts")
    print(f"  verdicts: {counts}")
    print(f"  candidates -> {candidates_dir}")
    print(f"  labels     -> {labels_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
