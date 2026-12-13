#!/usr/bin/env python3
"""Import one benchmark target into the program-reduction dataset.

The importer copies the upstream bytes verbatim and records their sha256 in the
entry's metadata.json, so a dataset entry is always traceable back to the exact
upstream files it was built from.

Example:
    python3 tools/import_target.py \
        --compiler clang --bug 22382 \
        --source-dir /home/xyzboom/Code/perses-semashrink/benchmark/clang-22382 \
        --image semashrink/lpr-clang-22382:role-correct
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SCHEMA = REPO_ROOT / "schemas" / "dataset-entry.schema.json"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def git_head(repo: Path) -> str | None:
    try:
        out = subprocess.run(
            ["git", "-C", str(repo), "rev-parse", "HEAD"],
            capture_output=True, text=True, timeout=15, check=True,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    return out.stdout.strip() or None


def docker_image_id(image: str) -> str:
    out = subprocess.run(
        ["docker", "image", "inspect", image, "--format", "{{.Id}}"],
        capture_output=True, text=True, timeout=60, check=True,
    )
    return out.stdout.strip()


def collect_files(entry_dir: Path) -> dict[str, str]:
    files: dict[str, str] = {}
    for path in sorted(entry_dir.rglob("*")):
        if not path.is_file() or path.name == "metadata.json":
            continue
        rel = path.relative_to(entry_dir).as_posix()
        files[rel] = sha256_file(path)
    return files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", required=True, help="Compiler family, e.g. clang")
    parser.add_argument("--bug", required=True, help="Upstream bug id, e.g. 22382")
    parser.add_argument("--source-dir", required=True, type=Path,
                        help="Upstream benchmark directory to import from")
    parser.add_argument("--image", required=True, help="Docker image providing the toolchain")
    parser.add_argument("--language", default="c")
    parser.add_argument("--defect-class", default="compiler-ice",
                        choices=["compiler-ice", "miscompilation", "wrong-result", "crash", "hang"])
    parser.add_argument("--source-repo", default=None,
                        help="Git repository the source dir belongs to (for provenance)")
    parser.add_argument("--notes", default="")
    args = parser.parse_args()

    source_dir = args.source_dir.resolve(strict=True)
    entry_id = f"{args.compiler}-{args.bug}"
    entry_dir = REPO_ROOT / "datasets" / args.compiler / entry_id
    entry_dir.mkdir(parents=True, exist_ok=True)

    # input/: the seed program the reduction starts from.
    seed = source_dir / "small.c"
    if not seed.is_file():
        print(f"error: {seed} not found", file=sys.stderr)
        return 1
    (entry_dir / "input").mkdir(exist_ok=True)
    shutil.copy2(seed, entry_dir / "input" / "small.c")

    # oracle/: the canonical oracle script, byte-identical to upstream.
    oracle = source_dir / "r.sh"
    if not oracle.is_file():
        print(f"error: {oracle} not found", file=sys.stderr)
        return 1
    (entry_dir / "oracle").mkdir(exist_ok=True)
    shutil.copy2(oracle, entry_dir / "oracle" / "r.sh")

    # golden/: known-valid reduced programs.
    golden_dir = entry_dir / "golden"
    golden_dir.mkdir(exist_ok=True)
    golden: list[dict] = []
    for candidate in sorted(source_dir.glob("golden*")):
        if not candidate.is_file():
            continue
        shutil.copy2(candidate, golden_dir / candidate.name)
        golden.append({
            "path": f"golden/{candidate.name}",
            "sha256": sha256_file(golden_dir / candidate.name),
            "origin": f"{source_dir}/{candidate.name}",
            "expected_verdict": "preserved",
        })

    image_id = docker_image_id(args.image)
    source_repo = Path(args.source_repo) if args.source_repo else source_dir

    metadata = {
        "entry_id": entry_id,
        "compiler": args.compiler,
        "bug_id": args.bug,
        "language": args.language,
        "defect_class": args.defect_class,
        "image": args.image,
        "image_id": image_id,
        "source": {
            "repo": str(source_repo),
            "path": str(source_dir),
            "git_head": git_head(source_repo),
            "imported_at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
            "notes": args.notes,
        },
        "oracle": {
            "canonical": "oracle/r.sh",
            "canonical_sha256": sha256_file(entry_dir / "oracle" / "r.sh"),
            "exit_codes": {
                "0": "interesting: candidate still reproduces the defect",
                "1": "rejected: candidate does not reproduce the defect",
                "125": "infrastructure failure: harness or container problem",
            },
            "variants": [],
        },
        "golden": golden,
    }
    metadata["files"] = collect_files(entry_dir)

    meta_path = entry_dir / "metadata.json"
    meta_path.write_text(json.dumps(metadata, indent=2, sort_keys=False) + "\n", encoding="utf-8")
    print(f"imported {entry_id} -> {entry_dir}")
    print(f"  files tracked: {len(metadata['files'])}")
    print(f"  image: {args.image} ({image_id})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
