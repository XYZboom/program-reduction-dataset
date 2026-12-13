#!/usr/bin/env bash
# Export the oracle toolchain out of the pinned docker image onto the host,
# so that oracle invocations can run natively without a container.
#
# The export is a one-off setup step; the export root is recorded in the
# dataset metadata so later runs are reproducible.
#
# Usage:
#   bash tools/export_toolchain.sh <image> <export-root>
set -euo pipefail

IMAGE=${1:?usage: export_toolchain.sh <image> <export-root>}
ROOT=${2:?usage: export_toolchain.sh <image> <export-root>}

mkdir -p "$ROOT"
CONTAINER="toolchain-export-$$"

cleanup() { docker rm -f "$CONTAINER" >/dev/null 2>&1 || true; }
trap cleanup EXIT

# container path -> host subdirectory
copy_path() {
  local src="$1" dst="$2"
  if [ -e "$ROOT/$dst" ]; then
    echo "  = $dst (already present)"
    return
  fi
  echo "  + $src -> $dst"
  docker cp "$CONTAINER:$src" "$ROOT/$dst" >/dev/null
}

docker create --name "$CONTAINER" "$IMAGE" >/dev/null
echo "exporting toolchain from $IMAGE -> $ROOT"
copy_path /opt/llvm-3.6.0-debug/bin llvm-3.6.0-debug-bin
copy_path /opt/clang-7.1.0 clang-7.1.0
copy_path /compilers/gcc/7.1.0 gcc-7.1.0
docker rm -f "$CONTAINER" >/dev/null

# The defect compiler must be the debug build: the release build does not ICE.
mkdir -p "$ROOT/bin"
ln -sfn "$ROOT/llvm-3.6.0-debug-bin/clang-3.6" "$ROOT/bin/clang-3.6.0"
ln -sfn "$ROOT/clang-7.1.0/bin/clang" "$ROOT/bin/clang-7.1.0"
ln -sfn "$ROOT/gcc-7.1.0/bin/gcc" "$ROOT/bin/gcc-7.1.0"

cat > "$ROOT/env.sh" <<EOF
# Source this to use the extracted toolchain natively.
export PREDICT_TOOLCHAIN_DIR="$ROOT"
export PATH="$ROOT/bin:\$PATH"
EOF

echo "done. usage:  source $ROOT/env.sh"
