#!/usr/bin/env bash
#
# build-toolchain.sh -- build the self-owned oracle toolchain images.
#
# The images are built bottom-up so that the expensive layers are shared:
#
#   program-reduction/base:14.04            OS + build tools (once)
#   program-reduction/runtime:14.04         oracle runtime base
#   program-reduction/llvm-<version>        one LLVM/Clang per source build
#   program-reduction/gcc-<version>         one GCC per source build
#   program-reduction/compcert-3.5          the CompCert reference compiler
#   program-reduction/compilerrt-<version>  sanitizer runtimes
#   program-reduction/toolchain-clang/gcc   the clang/gcc toolchain sets
#   program-reduction/toolchain-clf         the CLF toolchain image
#   program-reduction/<entry-id>:latest     only entries that need extra ENV
#
# Usage:
#     ./build-toolchain.sh base            # the shared build base
#     ./build-toolchain.sh runtime         # the oracle runtime base
#     ./build-toolchain.sh llvm            # every LLVM part
#     ./build-toolchain.sh gcc             # every GCC part
#     ./build-toolchain.sh compcert        # the CompCert reference compiler
#     ./build-toolchain.sh compilerrt      # both sanitizer runtime parts
#     ./build-toolchain.sh toolchain       # the clang toolchain set
#     ./build-toolchain.sh toolchain-gcc   # the gcc toolchain set
#     ./build-toolchain.sh clf             # the CLF toolchain image
#     ./build-toolchain.sh entries         # delegate per-entry images to build-all.sh
#     ./build-toolchain.sh all             # everything, in order
#
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATASET_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

REGISTRY="program-reduction"

# The build containers need the network to fetch the sources.  This machine
# injects a proxy into every container that the build cannot reach, so the
# builds run with the host network and without the proxy variables.  On a
# machine without such a proxy the plain "docker build" of the same
# Dockerfiles works as well.
BUILD_NETWORK_ARGS=(--network host
                    --build-arg http_proxy= --build-arg https_proxy=
                    --build-arg HTTP_PROXY= --build-arg HTTPS_PROXY=
                    --build-arg no_proxy= --build-arg NO_PROXY=)

# ---------------------------------------------------------------- source pins
# Digests of the source archives the parts are built from.
LLVM_3_4_2_SHA256="6ac99ef442461f96d0d96afd16777e4f95f482602d612251d256ed16ef85b21c"
LLVM_3_5_0_SHA256="3b58109ceebbb2bc623dbc14affa9080c7e2d057323e3250516944fc149ccd21"
LLVM_3_6_0_SHA256="edd89900f3af5365bd9e123ea7b78850894283e6808476b6ba0760816ed0f54c"
LLVM_3_7_0_SHA256="dc00bc230be2006fb87b84f6fe4800ca28bc98e6692811a98195da53c9cb28c6"
LLVM_3_8_0_SHA256="b5cc5974cc2fd4e9e49e1bbd0700f872501a8678bd9694fa2b36c65c026df1d1"
LLVM_7_1_0_SHA256="71c93979f20e01f1a1cc839a247945f556fa5e63abf2084e8468b238080fd839"
GCC_4_8_0_SHA256="6c5c7dcafbe74362c84fbcf13029d717e5719a1e9067257e3d1dffc9bee91482"
GCC_4_8_2_SHA256="2ea77114344a06c45dd5791275311e91d306545aa5ec9db31d24174f6965e880"
GCC_4_9_0_SHA256="f945544c12435a54f60a463c5aa16e458b82cbb374e26eafe56bb95dbc308ca1"
GCC_5_1_0_SHA256="335275817b5ed845fee787e75efd76a6e240bfabbe0a0c20a81a04777e204617"
GCC_7_1_0_SHA256="3c187ef42e4cf657eec0ed641aac7f7e46261bcb1cea31b72dcf2dedddbbdea5"
OCAML_4_02_3_SHA256="cb80224edba7a7598f7f62fde7fd9c4cbd37f0376af13a82e240a261ce26be7a"
MENHIR_20171222_SHA256="3958ef6d317548c7776a25a13a48855fc1972d660c211ebec7e797b5bec0f47e"
FINDLIB_1_8_1_SHA256="8e85cfa57e8745715432df3116697c8f41cb24b5ec16d1d5acd25e0196d34303"
CAMLP5_REL714_SHA256="6e84b9bc04e03b05bd1ec15500f0b8f4ef4ea81576a1aa7037ef01c84cf76da5"
COQ_8_9_0_SHA256="a78c84dd55003d27c25fcff33a8be9d4e62637852e7b15df53cdbbd6b55a2cb9"
COMPCERT_3_5_SHA256="1ea01f9fe9dcfb664dec3b0076bd9ae0d54bb9d79279b5351ab12cc32369b509"

build_base() {
  echo "=== Building ${REGISTRY}/base:14.04 ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/base:14.04" -f "${SCRIPT_DIR}/Dockerfile.base" "${DATASET_ROOT}"
}

build_runtime() {
  echo "=== Building ${REGISTRY}/runtime:14.04 ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/runtime:14.04" -f "${SCRIPT_DIR}/Dockerfile.runtime" "${DATASET_ROOT}"
}

build_llvm() {
  local version="$1" digest="$2"
  local cmake_bin=/usr/bin/cmake
  # LLVM 7.x needs cmake >= 3.4.3; the older releases need the trusty cmake.
  case "$version" in
    7.1.0) cmake_bin=/opt/cmake-3.13.4/bin/cmake ;;
  esac
  echo "=== Building ${REGISTRY}/llvm-${version}:latest (cmake: ${cmake_bin}) ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/llvm-${version}:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.llvm" \
    --build-arg "LLVM_VERSION=${version}" \
    --build-arg "LLVM_TAG=llvmorg-${version}" \
    --build-arg "LLVM_SHA256=${digest}" \
    --build-arg "CMAKE_BIN=${cmake_bin}" \
    "${DATASET_ROOT}"
}

build_gcc() {
  local version="$1" digest="$2"
  echo "=== Building ${REGISTRY}/gcc-${version}:latest ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/gcc-${version}:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.gcc" \
    --build-arg "GCC_VERSION=${version}" \
    --build-arg "GCC_SHA256=${digest}" \
    "${DATASET_ROOT}"
}

build_all_llvm() {
  build_llvm 7.1.0 "${LLVM_7_1_0_SHA256}"
  build_llvm 3.6.0 "${LLVM_3_6_0_SHA256}"
  build_llvm 3.4.2 "${LLVM_3_4_2_SHA256}"
  build_llvm 3.5.0 "${LLVM_3_5_0_SHA256}"
  build_llvm 3.7.0 "${LLVM_3_7_0_SHA256}"
  build_llvm 3.8.0 "${LLVM_3_8_0_SHA256}"
}

build_all_gcc() {
  build_gcc 7.1.0 "${GCC_7_1_0_SHA256}"
  build_gcc 5.1.0 "${GCC_5_1_0_SHA256}"
  build_gcc 4.9.0 "${GCC_4_9_0_SHA256}"
  build_gcc 4.8.2 "${GCC_4_8_2_SHA256}"
  build_gcc 4.8.0 "${GCC_4_8_0_SHA256}"
}

build_all_compilerrt() {
  build_compilerrt 7.1.0 "${LLVM_7_1_0_SHA256}"
  build_compilerrt 3.6.0 "${LLVM_3_6_0_SHA256}"
}

build_compcert() {
  echo "=== Building ${REGISTRY}/compcert-3.5:latest ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/compcert-3.5:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.compcert" \
    --build-arg OCAML_SHA256="${OCAML_4_02_3_SHA256}" \
    --build-arg MENHIR_SHA256="${MENHIR_20171222_SHA256}" \
    --build-arg FINDLIB_SHA256="${FINDLIB_1_8_1_SHA256}" \
    --build-arg CAMLP5_SHA256="${CAMLP5_REL714_SHA256}" \
    --build-arg COQ_SHA256="${COQ_8_9_0_SHA256}" \
    --build-arg COMPCERT_SHA256="${COMPCERT_3_5_SHA256}" \
    --build-arg BUILD_JOBS=8 \
    "${DATASET_ROOT}"
}

build_compilerrt() {
  local version="$1" digest="$2"
  echo "=== Building ${REGISTRY}/compilerrt-${version}:latest ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/compilerrt-${version}:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.compilerrt" \
    --build-arg "LLVM_VERSION=${version}" \
    --build-arg "LLVM_TAG=llvmorg-${version}" \
    --build-arg "LLVM_SHA256=${digest}" \
    --build-arg BUILD_JOBS=8 \
    "${DATASET_ROOT}"
}

build_toolchain() {
  echo "=== Building ${REGISTRY}/toolchain-clang:latest ==="
  docker build -t "${REGISTRY}/toolchain-clang:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.toolchain-clang" "${DATASET_ROOT}"
}

build_toolchain_gcc() {
  echo "=== Building ${REGISTRY}/toolchain-gcc:latest ==="
  docker build -t "${REGISTRY}/toolchain-gcc:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.toolchain-gcc" "${DATASET_ROOT}"
}

build_toolchain_clf() {
  echo "=== Building ${REGISTRY}/toolchain-clf:latest ==="
  docker build "${BUILD_NETWORK_ARGS[@]}" -t "${REGISTRY}/toolchain-clf:latest" \
    -f "${SCRIPT_DIR}/Dockerfile.toolchain-clf" "${DATASET_ROOT}"
}

build_entries() {
  # Per-entry images are built by build-all.sh (which filters to the entries
  # whose metadata still points at a per-entry image).
  "${SCRIPT_DIR}/build-all.sh" --entries
}

case "${1:-all}" in
  llvm-one)
    case "$2" in
      3.4.2) build_llvm 3.4.2 "${LLVM_3_4_2_SHA256}" ;;
      3.5.0) build_llvm 3.5.0 "${LLVM_3_5_0_SHA256}" ;;
      3.6.0) build_llvm 3.6.0 "${LLVM_3_6_0_SHA256}" ;;
      3.7.0) build_llvm 3.7.0 "${LLVM_3_7_0_SHA256}" ;;
      3.8.0) build_llvm 3.8.0 "${LLVM_3_8_0_SHA256}" ;;
      7.1.0) build_llvm 7.1.0 "${LLVM_7_1_0_SHA256}" ;;
      *) echo "unknown llvm version: $2" >&2; exit 2 ;;
    esac ;;
  gcc-one)
    case "$2" in
      4.8.0) build_gcc 4.8.0 "${GCC_4_8_0_SHA256}" ;;
      4.8.2) build_gcc 4.8.2 "${GCC_4_8_2_SHA256}" ;;
      4.9.0) build_gcc 4.9.0 "${GCC_4_9_0_SHA256}" ;;
      5.1.0) build_gcc 5.1.0 "${GCC_5_1_0_SHA256}" ;;
      7.1.0) build_gcc 7.1.0 "${GCC_7_1_0_SHA256}" ;;
      *) echo "unknown gcc version: $2" >&2; exit 2 ;;
    esac ;;
  base)      build_base ;;
  runtime)   build_runtime ;;
  llvm)      build_all_llvm ;;
  gcc)       build_all_gcc ;;
  compcert)  build_compcert ;;
  compilerrt)
    case "${2:-all}" in
      all)
        build_compilerrt 7.1.0 "${LLVM_7_1_0_SHA256}"
        build_compilerrt 3.6.0 "${LLVM_3_6_0_SHA256}"
        ;;
      3.6.0) build_compilerrt 3.6.0 "${LLVM_3_6_0_SHA256}" ;;
      7.1.0) build_compilerrt 7.1.0 "${LLVM_7_1_0_SHA256}" ;;
      *) echo "unknown llvm version: $2" >&2; exit 2 ;;
    esac ;;
  toolchain) build_toolchain ;;
  toolchain-gcc) build_toolchain_gcc ;;
  clf)       build_toolchain_clf ;;
  entries)   build_entries ;;
  all)
    build_base
    build_runtime
    build_all_llvm
    build_all_gcc
    build_compcert
    build_all_compilerrt
    build_toolchain
    build_toolchain_gcc
    build_toolchain_clf
    "${SCRIPT_DIR}/build-rust-xml.sh" all
    ;;
  *)
    echo "usage: $(basename "$0") {base|runtime|llvm|gcc|compcert|compilerrt|toolchain|toolchain-gcc|clf|entries|all}" >&2
    exit 2
    ;;
esac
