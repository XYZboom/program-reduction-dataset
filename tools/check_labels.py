#!/usr/bin/env python3
"""Check a predict.sh result file against the recorded trajectory labels.

Usage:
    python3 tools/check_labels.py --entry clang-22382 --results /tmp/pool_full.jsonl
"""
from __future__ import annotations

import argparse
import collections
import json
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True)
    parser.add_argument("--results", required=True, type=Path)
    parser.add_argument("--labels", type=Path, default=None)
    args = parser.parse_args()

    labels_path = args.labels
    if labels_path is None:
        hits = list((REPO_ROOT / "datasets").glob(f"*/{args.entry}/trajectory/labels.jsonl"))
        if not hits:
            raise SystemExit(f"no trajectory labels for {args.entry}")
        labels_path = hits[0]

    recorded = {}
    for line in labels_path.read_text(encoding="utf-8").splitlines():
        record = json.loads(line)
        recorded[record["sha256"]] = record["verdict"]

    counts = collections.Counter()
    matched = mismatched = unknown = 0
    mismatches = []
    for line in args.results.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        row = json.loads(line)
        counts[row["verdict"]] += 1
        digest = row["candidate_sha256"]
        if digest not in recorded:
            unknown += 1
            continue
        if recorded[digest] == row["verdict"]:
            matched += 1
        else:
            mismatched += 1
            if len(mismatches) < 20:
                mismatches.append({"sha256": digest, "recorded": recorded[digest],
                                   "observed": row["verdict"]})

    print(f"results: {sum(counts.values())}  {dict(counts)}")
    print(f"against recorded labels: matched={matched} mismatched={mismatched} unknown={unknown}")
    for item in mismatches:
        print(f"  MISMATCH {item['sha256'][:12]} recorded={item['recorded']} observed={item['observed']}")
    return 1 if mismatched else 0


if __name__ == "__main__":
    raise SystemExit(main())
