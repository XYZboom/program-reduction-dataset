#!/usr/bin/env bash
# Measure the wall-clock cost of each stage of the canonical oracle.
#
# The probe reproduces the stage sequence of oracle/r.sh but never writes into
# the dataset. It runs inside the pinned docker image.
set -u
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENTRY=${1:-clang-22382}
IMAGE=$(sed -n 's/.*"image"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
    "$REPO_ROOT/datasets/clang/$ENTRY/metadata.json" | head -1)

WORK=$(mktemp -d /tmp/stagetimes.XXXXXX)
trap 'rm -rf "$WORK"' EXIT
cp "$REPO_ROOT/datasets/clang/$ENTRY/input/small.c" "$WORK/small.c"
cp "$REPO_ROOT/datasets/clang/$ENTRY/oracle/r.sh" "$WORK/r.sh"

cat > "$WORK/probe.sh" <<'PROBE'
#!/bin/bash
set -u
CFILE=small.c
MODE=-m64
TIMEOUTCC=10
TIMEOUTEXE=2
CLANGFC="clang-7.1.0 $MODE -O0 -Wall -fwrapv -ftrapv -fsanitize=undefined"
GOODCC="clang-7.1.0 -O0"
BADCC="clang-3.6.0 -O3"

now_ns() { date +%s%N; }
stage() {
  local label="$1"; shift
  local start end rc
  start=$(now_ns)
  "$@" >/dev/null 2>&1
  rc=$?
  end=$(now_ns)
  printf '%-22s rc=%s wall=%d.%03ds\n' "$label" "$rc" \
    $(( (end - start) / 1000000000 )) $(( ((end - start) / 1000000) % 1000 ))
}

rm -f out*.txt t
stage sanity-clang  timeout -s 9 $TIMEOUTCC clang-7.1.0 -pedantic -Wall -Wsystem-headers -O0 -c $CFILE
stage sanity-gcc    timeout -s 9 $TIMEOUTCC gcc-7.1.0 -Wall -Wextra -Wsystem-headers -O0 $CFILE
stage ref-build     timeout -s 9 $TIMEOUTCC $CLANGFC -o t $MODE $CFILE
stage ref-run       timeout -s 9 $TIMEOUTEXE ./t
stage good-build    timeout -s 9 $TIMEOUTCC $GOODCC -o t $MODE $CFILE
stage good-run      timeout -s 9 $TIMEOUTEXE ./t
stage bad-build-ice timeout -s 9 $TIMEOUTCC $BADCC -o t $MODE $CFILE
PROBE

docker run --rm --network none --cpus 2 --memory 2g --user "$(id -u):$(id -g)" \
  --volume "$WORK:/results:rw" --workdir /results --entrypoint /bin/bash \
  "$IMAGE" --noprofile --norc -c '
    mkdir -p /tmp/semashrink-source-compiler
    ln -sf /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0
    export PATH=/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin
    bash probe.sh'
