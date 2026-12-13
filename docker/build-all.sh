#!/usr/bin/env bash
#
# build-all.sh -- build the oracle images of this dataset.
#
# The images are layered:
#
#   program-reduction/oracle-base:perses   the shared base (toolchains + ccomp)
#   program-reduction/<entry-id>:latest    one thin image per entry
#
# Usage:
#     ./build-all.sh                    # base + every entry
#     ./build-all.sh --base             # only the shared base image
#     ./build-all.sh --no-base          # only the entry images
#     ./build-all.sh clang-22382        # only the listed entries
#     ./build-all.sh --push             # push to the registry as well
#
# The base image is the upstream Perses toolchain image: it already ships every
# compiler the benchmark oracles call (clang 3.4.2 .. 7.1.0, gcc 4.8.0 .. 9.2.0)
# and the CompCert reference compiler `ccomp`.
#
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATASET_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

REGISTRY="program-reduction"
BASE_IMAGE="${REGISTRY}/oracle-base:perses"
BASE_DOCKERFILE="${SCRIPT_DIR}/Dockerfile.base"

push=false
with_base=true
only_base=false
targets=()

for arg in "$@"; do
  case "$arg" in
    --push)    push=true ;;
    --base)    only_base=true; with_base=true; targets=() ;;
    --no-base) with_base=false ;;
    *)         targets+=("$arg") ;;
  esac
done

build_base() {
  echo "=== Building base image: ${BASE_IMAGE} ==="
  docker build -t "${BASE_IMAGE}" -f "${BASE_DOCKERFILE}" "${DATASET_ROOT}"
}

build_entry() {
  local entry="$1"
  local dockerfile="${SCRIPT_DIR}/Dockerfile.${entry}"
  local image="${REGISTRY}/${entry}:latest"

  if [ ! -f "$dockerfile" ]; then
    echo "No Dockerfile for ${entry} at $dockerfile"
    return 1
  fi

  echo "=== Building ${entry}: ${image} ==="
  docker build -t "${image}" -f "$dockerfile" "${DATASET_ROOT}"
}

all_entries() {
  local dockerfile
  for dockerfile in "${SCRIPT_DIR}"/Dockerfile.*; do
    [ -e "$dockerfile" ] || continue
    local name
    name=$(basename "$dockerfile")
    name=${name#Dockerfile.}
    [ "$name" = "base" ] && continue
    echo "$name"
  done
}

if [ "$with_base" = "true" ]; then
  build_base
  if [ "$push" = "true" ]; then docker push "${BASE_IMAGE}"; fi
fi

if [ "$only_base" = "false" ]; then
  if [ "${#targets[@]}" -eq 0 ]; then
    mapfile -t targets < <(all_entries)
  fi
  for entry in "${targets[@]+"${targets[@]}"}"; do
    build_entry "$entry"
    if [ "$push" = "true" ]; then docker push "${REGISTRY}/${entry}:latest"; fi
  done
fi
