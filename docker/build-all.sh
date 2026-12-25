#!/usr/bin/env bash
#
# build-all.sh -- build the oracle images of this dataset.
#
# The images are self-owned: every compiler is built from pinned sources by
# the recipes in this directory.  They are layered so that the expensive
# layers are shared; an entry uses its family toolchain image directly unless
# its metadata names a per-entry image.
#
#   program-reduction/base:14.04            the build base (OS + build tools)
#   program-reduction/runtime:14.04         the oracle runtime base
#   program-reduction/llvm-<version>        one LLVM/Clang per source build
#   program-reduction/gcc-<version>         one GCC per source build
#   program-reduction/compcert-3.5          the CompCert reference compiler
#   program-reduction/compilerrt-<version>  sanitizer runtimes
#   program-reduction/toolchain-clang/gcc   the clang/gcc toolchain sets
#   program-reduction/toolchain-clf         the CLF toolchain image
#   program-reduction/toolchain-rust/xml    built by build-rust-xml.sh
#   program-reduction/<entry-id>:latest     only entries that need extra ENV
#
# Usage:
#     ./build-all.sh                    # every toolchain + per-entry image
#     ./build-all.sh --toolchain        # only the toolchain images
#     ./build-all.sh --entries          # only the per-entry images
#     ./build-all.sh --entry rust-70746 # one per-entry image
#     ./build-all.sh --push             # and publish through push-images.sh
#
# The toolchain build is long (the compilers are built from source); the entry
# images are thin layers on top of it and take seconds.
#
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATASET_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

REGISTRY="program-reduction"

push=false
with_toolchain=true
only_toolchain=false
family=""
entries=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --push)      push=true ;;
    --toolchain) only_toolchain=true; with_toolchain=true; entries=() ;;
    --entries)   with_toolchain=false ;;
    --family)    shift; family="$1" ;;
    --entry)     shift; entries+=("$1") ;;
    *)           entries+=("$1") ;;
  esac
  shift
done

build_toolchains() {
  "${SCRIPT_DIR}/build-toolchain.sh" base
  "${SCRIPT_DIR}/build-toolchain.sh" runtime
  "${SCRIPT_DIR}/build-toolchain.sh" llvm
  "${SCRIPT_DIR}/build-toolchain.sh" gcc
  "${SCRIPT_DIR}/build-toolchain.sh" compcert
  "${SCRIPT_DIR}/build-toolchain.sh" compilerrt
  "${SCRIPT_DIR}/build-toolchain.sh" toolchain
  "${SCRIPT_DIR}/build-toolchain.sh" toolchain-gcc
  "${SCRIPT_DIR}/build-toolchain.sh" clf
  "${SCRIPT_DIR}/build-rust-xml.sh" all
}

build_entries() {
  local dockerfile entry want wanted
  for dockerfile in "${SCRIPT_DIR}"/Dockerfile.*; do
    [ -e "$dockerfile" ] || continue
    entry=$(basename "$dockerfile")
    case "$entry" in
      Dockerfile.base|Dockerfile.llvm|Dockerfile.gcc|Dockerfile.compcert|Dockerfile.compilerrt|Dockerfile.runtime|Dockerfile.toolchain-*|Dockerfile.rust-base|Dockerfile.rust-toolchain|Dockerfile.xml-base|Dockerfile.xml-jars) continue ;;
    esac
    entry=${entry#Dockerfile.}
    # Entries whose metadata points at a shared family toolchain image do not
    # have a per-entry image to build.
    for meta in "${DATASET_ROOT}"/datasets/*/"${entry}"/metadata.json; do
      [ -f "$meta" ] || continue
      image=$(sed -n 's/.*"image"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$meta" | head -1)
      if [ -n "$image" ] && [ "$image" != "${REGISTRY}/${entry}:latest" ]; then
        continue 2
      fi
    done
    if [ -n "$family" ]; then
      case "$entry" in
        "$family"-*) ;;
        *) continue ;;
      esac
    fi
    if [ "${#entries[@]}" -gt 0 ]; then
      wanted=0
      for want in "${entries[@]}"; do
        [ "$want" = "$entry" ] && wanted=1
      done
      [ "$wanted" -eq 1 ] || continue
    fi
    echo "=== Building ${REGISTRY}/${entry}:latest ==="
    docker build -t "${REGISTRY}/${entry}:latest" -f "$dockerfile" "${DATASET_ROOT}"
  done
}

if [ "$with_toolchain" = "true" ]; then
  build_toolchains
fi

if [ "$only_toolchain" = "false" ]; then
  build_entries
fi

if [ "$push" = "true" ]; then
  if [ "$only_toolchain" = "true" ]; then
    what=toolchain
  elif [ "$with_toolchain" = "false" ]; then
    what=entries
  else
    what=all
  fi
  "${SCRIPT_DIR}/push-images.sh" "${PUSH_NAMESPACE:-xyzboom123}" "$what"
fi
