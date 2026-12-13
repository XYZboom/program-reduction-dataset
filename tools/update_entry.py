#!/usr/bin/env python3
"""Refresh an entry's metadata.json: file hashes, oracle variants, trajectory.

Usage:
    python3 tools/update_entry.py --entry clang-22382 [--trajectory-run <run dir>]
"""
from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent


def sha256_file(path: Path) -> str:
    import hashlib
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def load_entry(entry_id: str) -> tuple[Path, dict]:
    hits = list((REPO_ROOT / "datasets").glob(f"*/{entry_id}"))
    if not hits:
        raise SystemExit(f"entry not found: {entry_id}")
    entry_dir = hits[0]
    return entry_dir, json.loads((entry_dir / "metadata.json").read_text(encoding="utf-8"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--entry", required=True)
    parser.add_argument("--trajectory-run", type=Path, default=None,
                        help="recorded run directory to (re)extract the trajectory from")
    args = parser.parse_args()

    entry_dir, metadata = load_entry(args.entry)

    if args.trajectory_run:
        trajectory_dir = entry_dir / "trajectory"
        if trajectory_dir.exists():
            shutil.rmtree(trajectory_dir)
        subprocess_run = [
            "python3", str(REPO_ROOT / "tools" / "extract_trajectory.py"),
            "--run", str(args.trajectory_run), "--out", str(trajectory_dir),
        ]
        import subprocess
        subprocess.run(subprocess_run, check=True)

    # Oracle variants: every non-canonical oracle script in oracle/.
    canonical = metadata["oracle"]["canonical"]
    variants = []
    for path in sorted((entry_dir / "oracle").glob("*.sh")):
        rel = f"oracle/{path.name}"
        if rel == canonical:
            continue
        variant = {
            "path": rel,
            "sha256": sha256_file(path),
            "purpose": "parallel scheduling of the same checks",
        }
        evidence = entry_dir / "oracle" / f"{path.stem}-equivalence-report.json"
        if evidence.is_file():
            variant["equivalence_evidence"] = f"oracle/{evidence.name}"
        variants.append(variant)
    metadata["oracle"]["variants"] = variants
    metadata["oracle"]["canonical_sha256"] = sha256_file(entry_dir / canonical)

    # Trajectory. The candidate programs live in a compressed archive: 3558
    # candidates are 81 MB loose but 7.2 MB compressed. The archive is not
    # tracked in git by default; regenerate it with tools/extract_trajectory.py
    # when the labelled data is needed.
    labels_path = entry_dir / "trajectory" / "labels.jsonl"
    archive_path = entry_dir / "trajectory" / "candidates.tar.gz"
    metadata.pop("trajectory", None)
    if labels_path.is_file():
        count = sum(1 for line in labels_path.read_text(encoding="utf-8").splitlines() if line.strip())
        metadata["trajectory"] = {
            "archive": "trajectory/candidates.tar.gz",
            "labels_path": "trajectory/labels.jsonl",
            "num_candidates": count,
            "labels_sha256": sha256_file(labels_path),
            "origin_run": metadata.get("source", {}).get("path", ""),
        }
        if archive_path.is_file():
            metadata["trajectory"]["archive_sha256"] = sha256_file(archive_path)

    # File hashes.
    files = {}
    for path in sorted(entry_dir.rglob("*")):
        if not path.is_file() or path.name == "metadata.json":
            continue
        files[path.relative_to(entry_dir).as_posix()] = sha256_file(path)
    metadata["files"] = files

    meta_path = entry_dir / "metadata.json"
    meta_path.write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
    print(f"updated {meta_path}")
    print(f"  tracked files: {len(files)}")
    print(f"  oracle variants: {[v['path'] for v in variants]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
