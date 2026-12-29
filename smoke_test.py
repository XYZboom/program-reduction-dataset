#!/usr/bin/env python3
"""Quick infrastructure smoke test for the program-reduction dataset.

Checks, in order:
  1. the Docker daemon is reachable;
  2. every entry's metadata.json is readable and its fields are present;
     with --hashes, the recorded file sha256s are verified too;
  3. every image referenced by an entry exists locally, with the recorded image id;
  4. the seed of one representative entry per toolchain environment exits 0
     with verdict "preserved" through predict.sh.

The default seed check is deliberately small (one entry per family, about
five seconds).  Use --all to judge every entry's seed, or name entries
explicitly (for example: python3 smoke_test.py rust/rust-164141).
"""

from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DEFAULT_ENTRIES = [
    "clang/clang-23086",      # toolchain-c-cpp
    "javac/javac-8242022",    # toolchain-jvm-compilers
    "go/go-59432",            # toolchain-go
    "rust/rust-164141",       # toolchain-rustc-compilers cache image
]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def discover_entries() -> list[str]:
    entries = []
    for meta in sorted(ROOT.glob("datasets/*/*/metadata.json")):
        entries.append(f"{meta.parent.parent.name}/{meta.parent.name}")
    return entries


def check_metadata(verify_hashes: bool = False) -> tuple[dict[str, dict], list[str]]:
    metas: dict[str, dict] = {}
    errors: list[str] = []
    for name in discover_entries():
        meta_path = ROOT / "datasets" / name / "metadata.json"
        try:
            m = json.loads(meta_path.read_text())
        except Exception as exc:  # noqa: BLE001
            errors.append(f"{name}: cannot read metadata.json: {exc}")
            continue
        for key in ("image", "input", "files"):
            if key not in m:
                errors.append(f"{name}: metadata.json has no '{key}'")
        if "image" not in m or "input" not in m or "files" not in m:
            continue
        if "primary" in m["input"]:
            errors.append(f"{name}: input.primary is forbidden; use reduction_targets")
        targets = m["input"].get("reduction_targets") or []
        if not targets:
            errors.append(f"{name}: input.reduction_targets is missing or empty")
        for rel in targets:
            if not (ROOT / "datasets" / name / rel).is_file():
                errors.append(f"{name}: reduction target is missing: {rel}")
        predict = ROOT / "datasets" / name / "predict.sh"
        if not predict.is_file() or not os.access(predict, os.X_OK):
            errors.append(f"{name}: predict.sh is missing or not executable")
        if verify_hashes:
            for rel, recorded in m["files"].items():
                path = ROOT / "datasets" / name / rel
                if not path.is_file():
                    errors.append(f"{name}: missing file: {rel}")
                    continue
                actual = sha256_file(path)
                if actual != recorded:
                    errors.append(f"{name}: sha256 mismatch: {rel}")
        metas[name] = m
    return metas, errors


def check_images(metas: dict[str, dict]) -> tuple[list[str], dict[str, str], list[str]]:
    images = sorted({m["image"] for m in metas.values()})
    present: dict[str, str] = {}
    errors: list[str] = []
    for image in images:
        proc = subprocess.run(
            ["docker", "image", "inspect", image, "--format", "{{.Id}}"],
            capture_output=True, text=True,
        )
        if proc.returncode != 0:
            errors.append(f"missing docker image: {image}")
            continue
        image_id = proc.stdout.strip()
        present[image] = image_id
        for name, m in metas.items():
            if m["image"] == image and m.get("image_id") and m["image_id"] != image_id:
                errors.append(
                    f"{name}: image id mismatch for {image}: "
                    f"expected {m['image_id']}, found {image_id}"
                )
                break
    return images, present, errors


def run_seed(name: str, timeout: int) -> dict:
    entry_dir = ROOT / "datasets" / name
    meta_path = entry_dir / "metadata.json"
    if not meta_path.is_file():
        return {"entry": name, "ok": False, "detail": "entry not found"}
    m = json.loads(meta_path.read_text())
    targets = m["input"].get("reduction_targets") or []
    predict = entry_dir / "predict.sh"
    argv = [str(predict)]
    if len(targets) == 1:
        argv.append(str(entry_dir / targets[0]))
    started = time.monotonic()
    try:
        proc = subprocess.run(
            argv,
            capture_output=True, text=True, timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return {"entry": name, "ok": False,
                "detail": f"timeout after {timeout}s"}
    elapsed = time.monotonic() - started
    verdict = ""
    for line in proc.stdout.splitlines():
        try:
            verdict = json.loads(line).get("verdict", verdict)
        except json.JSONDecodeError:
            pass
    ok = proc.returncode == 0 and verdict == "preserved"
    detail = f"rc={proc.returncode} verdict={verdict or '-'}"
    if not ok and proc.stderr.strip():
        detail += f" stderr={proc.stderr.strip().splitlines()[-1][:200]}"
    return {"entry": name, "ok": ok, "seconds": round(elapsed, 2),
            "detail": detail}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("entries", nargs="*",
                        help="entries to seed-check, e.g. clang/clang-23086")
    parser.add_argument("--all", action="store_true",
                        help="seed-check every entry instead of the representative four")
    parser.add_argument("--no-run", action="store_true",
                        help="only check metadata and images; do not run seeds")
    parser.add_argument("--hashes", action="store_true",
                        help="also verify sha256 of every file recorded in metadata.json")
    parser.add_argument("--jobs", type=int, default=4,
                        help="parallel seed checks (default: 4)")
    parser.add_argument("--timeout", type=int, default=120,
                        help="per-seed timeout in seconds (default: 120)")
    args = parser.parse_args()

    docker = subprocess.run(["docker", "info"], capture_output=True, text=True)
    if docker.returncode != 0:
        print("[FAIL] Docker daemon is not available", file=sys.stderr)
        if docker.stderr.strip():
            print(docker.stderr.strip().splitlines()[-1], file=sys.stderr)
        return 1

    metas, errors = check_metadata(verify_hashes=args.hashes)
    all_names = discover_entries()
    images, _, image_errors = check_images(metas)
    errors.extend(image_errors)

    if errors:
        print(f"[FAIL] integrity / image check failed ({len(errors)} problem(s))")
        for err in errors[:30]:
            print("  -", err)
        if len(errors) > 30:
            print(f"  ... and {len(errors) - 30} more")
        return 1
    print(f"[ OK ] metadata:        {len(all_names)} entries")
    print(f"[ OK ] docker images:   {len(images)} unique image(s) present, ids match")

    if args.no_run:
        print("SMOKE OK")
        return 0

    if args.entries:
        selected = [e.strip("/") for e in args.entries]
    elif args.all:
        selected = all_names
    else:
        selected = DEFAULT_ENTRIES

    missing = [e for e in selected if e not in metas]
    if missing:
        print("[FAIL] unknown entries: " + ", ".join(missing))
        return 1

    jobs = max(1, min(args.jobs, len(selected)))
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as pool:
        results = list(pool.map(lambda e: run_seed(e, args.timeout), selected))
    failed = [r for r in results if not r["ok"]]
    for r in results:
        mark = "OK  " if r["ok"] else "FAIL"
        secs = f" {r.get('seconds', '-')}s" if "seconds" in r else ""
        print(f"[{mark}] seed {r['entry']}{secs}  {r['detail']}")
    if failed:
        print(f"SMOKE FAILED: {len(failed)} of {len(results)} seed run(s) failed")
        return 1
    print(f"SMOKE OK: {len(results)} seed run(s) preserved")
    return 0


if __name__ == "__main__":
    sys.exit(main())
