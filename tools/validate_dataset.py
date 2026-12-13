#!/usr/bin/env python3
"""Validate the dataset: metadata completeness and sha256 integrity.

Exit code 0 means every tracked file still hashes to the value recorded in its
entry's metadata.json, and every entry carries the files the dataset contract
requires.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
REQUIRED_FILES = ["input/small.c", "oracle/r.sh", "metadata.json"]


def sha256_file(path: Path) -> str:
    import hashlib
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def validate_entry(entry_dir: Path) -> list[str]:
    problems: list[str] = []
    meta_path = entry_dir / "metadata.json"
    if not meta_path.is_file():
        return [f"{entry_dir}: missing metadata.json"]
    metadata = json.loads(meta_path.read_text(encoding="utf-8"))

    for key in ("entry_id", "compiler", "bug_id", "language", "image", "image_id", "source", "files"):
        if key not in metadata:
            problems.append(f"{entry_dir.name}: metadata missing key '{key}'")

    for rel in REQUIRED_FILES:
        if not (entry_dir / rel).is_file():
            problems.append(f"{entry_dir.name}: missing required file '{rel}'")

    if metadata.get("compiler") and entry_dir.parent.name != metadata["compiler"]:
        problems.append(
            f"{entry_dir.name}: directory '{entry_dir.parent.name}' != compiler '{metadata['compiler']}'"
        )
    if metadata.get("entry_id") and metadata["entry_id"] != entry_dir.name:
        problems.append(f"{entry_dir.name}: entry_id '{metadata['entry_id']}' != directory name")

    for rel, expected in metadata.get("files", {}).items():
        path = entry_dir / rel
        if not path.is_file():
            problems.append(f"{entry_dir.name}: tracked file '{rel}' is missing")
            continue
        actual = sha256_file(path)
        if actual != expected:
            problems.append(f"{entry_dir.name}: '{rel}' sha256 mismatch "
                            f"(recorded {expected[:12]}, actual {actual[:12]})")

    on_disk = {
        p.relative_to(entry_dir).as_posix()
        for p in entry_dir.rglob("*")
        if p.is_file() and p.name != "metadata.json"
    }
    tracked = set(metadata.get("files", {}))
    # The trajectory's candidate programs are summarised by the labels file
    # rather than tracked one by one.
    trajectory_prefix = "trajectory/candidates/"
    untracked = {
        rel for rel in on_disk - tracked
        if not rel.startswith(trajectory_prefix)
    }
    for rel in sorted(untracked):
        problems.append(f"{entry_dir.name}: file '{rel}' is not tracked in metadata.json")

    labels_rel = metadata.get("trajectory", {}).get("labels_path")
    if labels_rel:
        labels_path = entry_dir / labels_rel
        if not labels_path.is_file():
            problems.append(f"{entry_dir.name}: trajectory labels '{labels_rel}' are missing")
        else:
            expected = metadata["trajectory"].get("labels_sha256")
            if expected and sha256_file(labels_path) != expected:
                problems.append(f"{entry_dir.name}: trajectory labels sha256 mismatch")
            archive_rel = metadata["trajectory"].get("archive")
            if archive_rel:
                archive_path = entry_dir / archive_rel
                if not archive_path.is_file():
                    problems.append(f"{entry_dir.name}: trajectory archive '{archive_rel}' is missing")
                else:
                    expected = metadata["trajectory"].get("archive_sha256")
                    if expected and sha256_file(archive_path) != expected:
                        problems.append(f"{entry_dir.name}: trajectory archive sha256 mismatch")
            declared = metadata["trajectory"].get("num_candidates")
            if declared is not None:
                actual = sum(1 for line in labels_path.read_text(encoding="utf-8").splitlines() if line.strip())
                if actual != declared:
                    problems.append(f"{entry_dir.name}: trajectory labels hold {actual} candidates "
                                    f"but metadata declares {declared}")

    canonical = metadata.get("oracle", {}).get("canonical")
    if canonical and canonical in metadata.get("files", {}):
        recorded = metadata["files"][canonical]
        if recorded != metadata["oracle"].get("canonical_sha256"):
            problems.append(f"{entry_dir.name}: oracle.canonical_sha256 disagrees with files map")

    return problems


def main() -> int:
    datasets = REPO_ROOT / "datasets"
    if not datasets.is_dir():
        print("no datasets directory", file=sys.stderr)
        return 1
    entries = sorted(p for p in datasets.glob("*/*") if (p / "metadata.json").is_file())
    if not entries:
        print("no dataset entries found", file=sys.stderr)
        return 1

    all_problems: list[str] = []
    for entry_dir in entries:
        problems = validate_entry(entry_dir)
        status = "OK  " if not problems else "FAIL"
        print(f"[{status}] {entry_dir.relative_to(REPO_ROOT)}")
        all_problems.extend(problems)

    if all_problems:
        print(f"\n{len(all_problems)} problem(s):", file=sys.stderr)
        for problem in all_problems:
            print(f"  - {problem}", file=sys.stderr)
        return 1
    print(f"\nall {len(entries)} entries valid")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
