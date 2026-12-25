#!/bin/bash
#
# Build the toolchain images of the Rust and XML families.
#
# The layers are:
#
#   rust-base:22.04          the C toolchain and valgrind the Rust oracles need
#   rust-<version>           one rustc version, from the component tarballs
#   toolchain-rust           the runtime base plus every rustc version
#   xml-base:22.04           the Java runtime the XML oracles need
#   xml-jars                 the BaseX, Saxon and resolver jars
#   toolchain-xml            the runtime base plus the jars
#
# The per-entry images are built by build-rust-xml-entries.sh on top of the family images.
#
# Usage:
#   ./build-rust-xml.sh rust-base
#   ./build-rust-xml.sh rust-toolchain 1.47.0
#   ./build-rust-xml.sh toolchain-rust
#   ./build-rust-xml.sh xml-base
#   ./build-rust-xml.sh xml-jars
#   ./build-rust-xml.sh toolchain-xml
#   ./build-rust-xml.sh all
#
set -euo pipefail

readonly HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly CONTEXT="$(cd "${HERE}/.." && pwd)"

# The container has no proxy, so the build runs on the host network.
export http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= http_proxy= https_proxy=

# The rustc versions, with the sha256 of the two component tarballs each one
# needs.  The digest of every tarball is pinned; the download is refused when
# it does not match.
readonly RUST_VERSIONS=(
  "1.20.0"
  "1.33.0"
  "1.34.0"
  "1.42.0"
  "1.47.0"
  "nightly-2019-10-30"
  "nightly-2020-02-10"
  "nightly-2020-09-22"
  "nightly-2020-10-20"
  "nightly-2020-10-21"
  "nightly-2020-10-24"
  "nightly-2020-11-05"
)

rust_component_sha256() {
  local version="$1"
  local component="$2"
  case "${version}:${component}" in
    "1.20.0:rustc")   echo "000e776431718a32b5d40c4aa6e09b3425f0b71dea8c95e718d29b8c0f5b35d3" ;;
    "1.20.0:rust-std") echo "a1b3e13b9d6f9aa713783145cb83070b1dabbe17349043b3528031d7712ca929" ;;
    "1.33.0:rustc")   echo "54a342f718b712d8a17fd7878ebd37d22a82ebc70b59c421168cd4153fd04c2b" ;;
    "1.33.0:rust-std") echo "661c2ba717ae1502f002b4c6e7aeb8941685c7ea8fe7ac26ed9ede26f615b7af" ;;
    "1.34.0:rustc")   echo "5852e84dd30e4a552a7cd4d7c0172648d7ffb4d9ac7078871adbb902c183ffc2" ;;
    "1.34.0:rust-std") echo "6565dbe18ee9fa972058b17744ec1129c4fcbf797443f2e16b999df3870d6281" ;;
    "1.42.0:rustc")   echo "4242a728b850bf6e74db9a95c68e8ed316fa4813b38e6b8bc296396b5f47ea5a" ;;
    "1.42.0:rust-std") echo "e6bf5495a8b1cfb849fce2753404b3b7ce7fba0c5d743d940fac3ee4558fda26" ;;
    "1.47.0:rustc")   echo "d96be0ae1deada01f41372ab2c2f485a9f8625069aeaff33c5b513061e9706d4" ;;
    "1.47.0:rust-std") echo "17ecad27d96b331608e4a96dfa3cad05ccb2ccecb888894ed35054e0d1f5207f" ;;
    "nightly-2019-10-30:rustc")   echo "3936ae63bc5dd063af164daaa8afc54197847173cc8c0aa23ff6270f9d8769ec" ;;
    "nightly-2019-10-30:rust-std") echo "0897faffdd9a00f61e3648c68178f360a75f76aedca7a53d823cae17dfcb1530" ;;
    "nightly-2020-02-10:rustc")   echo "86ad76c2b3c797bb57e56027e839a43ffceeb632afc65738e5921bf1e519d4fc" ;;
    "nightly-2020-02-10:rust-std") echo "b4f0829936a887fc70fb359706a33436ec3d84f03b1bfff96b94bde84e932801" ;;
    "nightly-2020-09-22:rustc")   echo "4c78443353b9d4c7913434dd1ac282a8642535d1c5595b69023fb1394238bef2" ;;
    "nightly-2020-09-22:rust-std") echo "bf61d9b908aac2f75263a452b7aff4664f34c4a1ff9ac406734f3944c21a94fd" ;;
    "nightly-2020-10-20:rustc")   echo "7cf29f3bf61e200eaf2c1b48b5cf863da3eedba87f0ddb2dd120c529fe91f519" ;;
    "nightly-2020-10-20:rust-std") echo "646b42711483a8af049e77fe20bc30c724d861753b1805e2d848ee64e2c0f37a" ;;
    "nightly-2020-10-21:rustc")   echo "aac38c41b7553efcdbc53387943a596dc9991f09f9e00e055f093fd8a032ccf1" ;;
    "nightly-2020-10-21:rust-std") echo "01f12aaee632313f567c34a3087ee1239c49d9a7d9c6962092b8f43fcba905ac" ;;
    "nightly-2020-10-24:rustc")   echo "095fe65bff3c5ae7e40af16bd6d50a0fdbed595e685c975b49009692a8382470" ;;
    "nightly-2020-10-24:rust-std") echo "2838b43a1311c8a828b145be12bd347cd0d09fd2bc7ce1b6af187cb6dfd1d08a" ;;
    "nightly-2020-11-05:rustc")   echo "8f349bcbdabb6e458c40c5e40c252522fe49a19d80ffef7d0de027f2e0cbdf5d" ;;
    "nightly-2020-11-05:rust-std") echo "341c4e45673c3c665925fd0c3089c2f7b66de0ed65aed43f64a24fdaf591cf25" ;;
    *)
      echo "no digest for ${version}:${component}" >&2
      return 1
      ;;
  esac
}

# A release is published under dist/, a nightly under dist/<date>/.
rust_component_url() {
  local version="$1"
  local component="$2"
  local base="https://static.rust-lang.org/dist"
  if [[ "${version}" == nightly-* ]]; then
    echo "${base}/${version#nightly-}/${component}-nightly-x86_64-unknown-linux-gnu.tar.gz"
  else
    echo "${base}/${component}-${version}-x86_64-unknown-linux-gnu.tar.gz"
  fi
}

build_rust_base() {
  echo "=== rust-base"
  docker build --network host -t program-reduction/rust-base:22.04 \
    -f "${HERE}/Dockerfile.rust-base" "${CONTEXT}"
}

build_rust_toolchain() {
  local version="$1"
  echo "=== rust-${version}"
  docker build --network host -t "program-reduction/rust-${version}:latest" \
    -f "${HERE}/Dockerfile.rust-toolchain" \
    --build-arg "TOOLCHAIN=${version}" \
    --build-arg "RUSTC_URL=$(rust_component_url "${version}" rustc)" \
    --build-arg "RUSTC_SHA256=$(rust_component_sha256 "${version}" rustc)" \
    --build-arg "RUST_STD_URL=$(rust_component_url "${version}" rust-std)" \
    --build-arg "RUST_STD_SHA256=$(rust_component_sha256 "${version}" rust-std)" \
    "${CONTEXT}"
}

build_toolchain_rust() {
  echo "=== toolchain-rust"
  docker build --network host -t program-reduction/toolchain-rust:latest \
    -f "${HERE}/Dockerfile.toolchain-rust" "${CONTEXT}"
}

build_xml_base() {
  echo "=== xml-base"
  docker build --network host -t program-reduction/xml-base:22.04 \
    -f "${HERE}/Dockerfile.xml-base" "${CONTEXT}"
}

build_xml_jars() {
  echo "=== xml-jars"
  docker build --network host -t program-reduction/xml-jars:latest \
    -f "${HERE}/Dockerfile.xml-jars" "${CONTEXT}"
}

build_toolchain_xml() {
  echo "=== toolchain-xml"
  docker build --network host -t program-reduction/toolchain-xml:latest \
    -f "${HERE}/Dockerfile.toolchain-xml" "${CONTEXT}"
}

case "${1:-all}" in
  rust-base) build_rust_base ;;
  rust-toolchain) build_rust_toolchain "$2" ;;
  toolchain-rust) build_toolchain_rust ;;
  xml-base) build_xml_base ;;
  xml-jars) build_xml_jars ;;
  toolchain-xml) build_toolchain_xml ;;
  rust-versions)
    for version in "${RUST_VERSIONS[@]}"; do
      build_rust_toolchain "${version}"
    done
    ;;
  all)
    build_rust_base
    for version in "${RUST_VERSIONS[@]}"; do
      build_rust_toolchain "${version}"
    done
    build_toolchain_rust
    build_xml_base
    build_xml_jars
    build_toolchain_xml
    ;;
  *)
    echo "usage: $0 {rust-base|rust-toolchain <version>|toolchain-rust|rust-versions|xml-base|xml-jars|toolchain-xml|all}" >&2
    exit 2
    ;;
esac
