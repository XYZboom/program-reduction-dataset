#!/usr/bin/env python3
"""Unpack a trajectory archive into a directory of candidate programs.

The trajectory is stored as `candidates.tar.gz` inside the entry's
`trajectory/` directory: 3558 candidate programs are 81 MB loose but only
7.2 MB compressed. This tool materialises them on demand so the equivalence
checks and veto training can work on the real programs.

Usage:
    python3 tools/unpack_trajectory.py --entry clang-22382 --dest /tmp/cands
"""
from __future__ import annotations

import argparse
import json
import shutil
import tarfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True)
    parser.add_argument("--dest", type=Path, required=True)
    parser.add_argument("--archive", type=Path, default=None)
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()

    hits = list((REPO_ROOT / "datasets").glob(f"*/{args.entry}/trajectory"))
    if not hits:
        raise SystemExit(f"no trajectory for {args.entry}")
    trajectory_dir = hits[0]

    archive = args.archive or (trajectory_dir / "candidates.tar.gz")
    if not archive.is_file():
        raise SystemExit(f"archive not found: {archive}")

    dest = args.dest.resolve()
    if dest.exists():
        if not args.force:
            existing = len(list(dest.glob("*.c")))
            labels = trajectory_dir / "labels.jsonl"
            declared = 0
            if labels.is_file():
                declared = sum(1 for line in labels.read_text(encoding="utf-8").splitlines() if line.strip())
            if existing == declared and declared:
                print(f"{dest} already holds {existing} candidates")
                return 0
            shutil.rmtree(dest)
    dest.mkdir(parents=True, exist_ok=True)

    with tarfile.open(archive, "r:gz") as tar:
        for member in tar.getmembers():
            if not member.isfile():
                continue
            # Flatten: candidates/<sha>.c -> <sha>.c
            name = Path(member.name).name
            extracted = tar.extractfile(member)
            if extracted is None:
                continue
            target = dest / name
            with target.open("wb") as handle:
                shutil.copyfileobj(extracted, handle)

    count = len(list(dest.glob("*.c")))
    print(f"unpacked {count} candidates -> {dest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
