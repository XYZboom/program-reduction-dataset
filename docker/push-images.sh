#!/usr/bin/env bash
#
# push-images.sh -- publish the oracle images to a Docker Hub namespace.
#
# The layout follows the upstream benchmark images: ONE repository, one tag
# per image.  The upstream Perses images are published the same way (one
# repository, many tags), and it has two practical advantages:
#
#   * the layers of the family images are stored once and shared by every tag
#     built on them, so the entry images cost only their thin layer;
#   * one repository is one thing to look at, not one per entry.
#
# The name of an image on the registry is the name of the local image without
# the registry prefix:
#
#   program-reduction/toolchain-rust  ->  <namespace>/program-reduction:toolchain-rust
#   program-reduction/rust-44800      ->  <namespace>/program-reduction:rust-44800
#
# Usage:
#   ./push-images.sh <namespace>              # everything
#   ./push-images.sh <namespace> toolchain    # the family and part images
#   ./push-images.sh <namespace> entries      # the entry images
#   ./push-images.sh <namespace> rust-44800   # one image
#
# The registry credentials come from the docker configuration of the machine
# (docker login).
#
set -uo pipefail

NAMESPACE="${1:?usage: push-images.sh <namespace> [toolchain|entries|<image>]}"
WHAT="${2:-all}"

REGISTRY="program-reduction"
REPO="${NAMESPACE}/program-reduction"
IMAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET_ROOT="$(cd "${IMAGE_DIR}/.." && pwd)"

# The images that are not entries: the layers the entries are built on.
LAYER_IMAGES=(
  base:14.04
  runtime:14.04
  llvm-3.4.2 llvm-3.5.0 llvm-3.6.0 llvm-3.7.0 llvm-3.8.0 llvm-7.1.0
  gcc-4.8.0 gcc-4.8.2 gcc-4.9.0 gcc-5.1.0 gcc-7.1.0
  compcert-3.5
  compilerrt-3.6.0 compilerrt-7.1.0
  toolchain-clang toolchain-gcc
  rust-base:22.04
  rust-1.20.0 rust-1.33.0 rust-1.34.0 rust-1.42.0 rust-1.47.0
  rust-nightly-2019-10-30 rust-nightly-2020-02-10 rust-nightly-2020-09-22
  rust-nightly-2020-10-20 rust-nightly-2020-10-21 rust-nightly-2020-10-24
  rust-nightly-2020-11-05
  toolchain-rust
  toolchain-clf
  toolchain-unknown-c toolchain-unknown-java toolchain-unknown-go toolchain-unknown-rust
  xml-base:22.04
  xml-jars
  toolchain-xml
)

# The images that are entries: only the directories whose metadata still
# points at a per-entry image.  Entries sharing a family toolchain image are
# published through LAYER_IMAGES instead.
entry_images() {
  local meta entry image
  for meta in "${DATASET_ROOT}"/datasets/*/*/metadata.json; do
    [ -f "$meta" ] || continue
    entry=$(basename "$(dirname "$meta")")
    image=$(sed -n 's/.*"image"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$meta" | head -1)
    if [ "$image" = "${REGISTRY}/${entry}:latest" ]; then
      echo "$entry"
    fi
  done | sort
}

push_one() {
  local local_name="$1"
  # A tag cannot contain a colon, so the tag of a versioned image drops it.
  local tag="${local_name#${REGISTRY}/}"
  tag="${tag//:/_}"
  if ! docker image inspect "${local_name}" > /dev/null 2>&1; then
    echo "skip ${local_name}: not built"
    return 0
  fi
  echo "=== ${local_name}  ->  ${REPO}:${tag}"
  docker tag "${local_name}" "${REPO}:${tag}" || return 1
  if docker push "${REPO}:${tag}"; then
    docker rmi "${REPO}:${tag}" > /dev/null 2>&1 || true
    return 0
  fi
  return 1
}

status=0
case "${WHAT}" in
  toolchain)
    for image in "${LAYER_IMAGES[@]}"; do
      push_one "${REGISTRY}/${image}" || { echo "FAILED ${image}"; status=1; }
    done
    ;;
  entries)
    for entry in $(entry_images); do
      push_one "${REGISTRY}/${entry}" || { echo "FAILED ${entry}"; status=1; }
    done
    ;;
  all)
    for image in "${LAYER_IMAGES[@]}"; do
      push_one "${REGISTRY}/${image}" || { echo "FAILED ${image}"; status=1; }
    done
    for entry in $(entry_images); do
      push_one "${REGISTRY}/${entry}" || { echo "FAILED ${entry}"; status=1; }
    done
    ;;
  *)
    push_one "${REGISTRY}/${WHAT}" || { echo "FAILED ${WHAT}"; status=1; }
    ;;
esac
exit "${status}"
