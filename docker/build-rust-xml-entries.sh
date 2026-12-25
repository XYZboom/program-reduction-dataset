#!/usr/bin/env bash
#
# build-rust-xml-entries.sh -- build the per-entry oracle images of the Rust
# and XML families.
#
# The images are thin layers on the family toolchain image, so they take
# seconds each.
#
# Usage:
#     ./build-rust-xml-entries.sh              # every Rust and XML entry image
#     ./build-rust-xml-entries.sh rust         # only the Rust entries
#     ./build-rust-xml-entries.sh xml          # only the XML entries
#     ./build-rust-xml-entries.sh rust rust-44800
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

REGISTRY="program-reduction"

family=""
entries=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    rust|xml) family="$1" ;;
    *)        entries+=("$1") ;;
  esac
  shift
done

if [ -z "$family" ]; then
  families=(rust xml)
else
  families=("$family")
fi

built=0
for fam in "${families[@]}"; do
  for dockerfile in "${DATASET_ROOT}/docker/Dockerfile.${fam}-"*; do
    [ -e "$dockerfile" ] || continue
    entry=$(basename "$dockerfile")
    entry=${entry#Dockerfile.}
    # The recipes of the layer images are not entry images.
    case "$entry" in
      rust-base|rust-toolchain|xml-base|xml-jars) continue ;;
    esac
    if [ "${#entries[@]}" -gt 0 ]; then
      wanted=0
      for want in "${entries[@]}"; do
        [ "$want" = "$entry" ] && wanted=1
      done
      [ "$wanted" -eq 1 ] || continue
    fi
    # Entries that share the family toolchain image have no per-entry image.
    for meta in "${DATASET_ROOT}"/datasets/*/"${entry}"/metadata.json; do
      [ -f "$meta" ] || continue
      image=$(sed -n 's/.*"image"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$meta" | head -1)
      if [ -n "$image" ] && [ "$image" != "${REGISTRY}/${entry}:latest" ]; then
        continue 2
      fi
    done
    echo "=== ${entry}"
    docker build -t "${REGISTRY}/${entry}:latest" \
      -f "$dockerfile" "$DATASET_ROOT"
    built=$((built + 1))
  done
done

echo "built ${built} entry image(s)"
