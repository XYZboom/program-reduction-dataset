#!/bin/bash
#
# The rustup shim.
#
# The Rust oracles call rustup, the way the upstream benchmark scripts do:
#
#     rustup toolchain install <version> --force
#     rustup run <version> rustc ...
#
# The oracle images carry the rustc versions already installed (one directory
# per version under $RUSTC_ROOT), because an oracle container has no network:
# the upstream script downloads the toolchain at run time, which cannot work
# inside a container that is cut off from the network.
#
# This shim therefore resolves a toolchain from the local installation:
#
#   * `toolchain install <version>` succeeds when the version is installed,
#     which is what the upstream script asks for: it wants the toolchain to be
#     there before it compiles with it.
#   * `run <version> <command>` runs the command from that version.
#   * `toolchain list` lists the installed versions.
#
# The rustc version the bare `rustc` is: RUST_DEFAULT_TOOLCHAIN, which the
# entry images set (the bug reports name the exact nightly each bug was
# reported against).
set -o nounset

readonly RUSTC_ROOT="${RUSTC_ROOT:-/opt/rust}"

usage() {
  echo "usage: rustup {toolchain install <version> | toolchain list | run <version> <command>}" >&2
  exit 2
}

toolchain_install() {
  local version="$1"
  if [ ! -x "${RUSTC_ROOT}/${version}/bin/rustc" ]; then
    echo "error: toolchain '${version}' is not installed in this image" >&2
    return 1
  fi
  echo "info: ${version} is installed"
  return 0
}

toolchain_list() {
  local dir
  for dir in "${RUSTC_ROOT}"/*/; do
    [ -d "$dir" ] || continue
    dir="${dir%/}"
    echo "${dir##*/} (installed)"
  done
}

case "${1:-}" in
  toolchain)
    case "${2:-}" in
      install)
        [ "$#" -ge 3 ] || usage
        toolchain_install "$3"
        ;;
      list)
        toolchain_list
        ;;
      *)
        usage
        ;;
    esac
    ;;
  run)
    [ "$#" -ge 3 ] || usage
    version="$2"
    shift 2
    if [ ! -x "${RUSTC_ROOT}/${version}/bin/$1" ]; then
      echo "error: toolchain '${version}' is not installed in this image" >&2
      exit 1
    fi
    export PATH="${RUSTC_ROOT}/${version}/bin:${PATH}"
    exec "${RUSTC_ROOT}/${version}/bin/$@"
    ;;
  default)
    echo "${RUST_DEFAULT_TOOLCHAIN:-unknown}"
    ;;
  *)
    usage
    ;;
esac
