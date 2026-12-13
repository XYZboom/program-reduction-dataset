#!/usr/bin/env bash
# Measure per-candidate oracle cost under three execution models:
#   A) docker run --rm  : one fresh container per candidate (current default)
#   B) docker exec       : persistent container, one exec per candidate
#   C) native            : the toolchain copied out of the image, run directly
#
# Model B keeps the image and the exact binaries; it only removes the repeated
# container startup. Model C removes docker from the loop entirely.
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
IMAGE=semashrink/lpr-clang-22382:role-correct
N=${1:-20}
ENTRY=clang-22382
CAND=$(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1 | xargs -I{} find {} -maxdepth 1 -name '*.c' | sort | head -n "$N")
WORK=$(mktemp -d /tmp/ovh.XXXXXX)
trap 'docker rm -f ovhpool >/dev/null 2>&1; rm -rf "$WORK"' EXIT

# The container PATH must keep /tmp/semashrink-source-compiler first, otherwise
# clang-3.6.0 resolves to the release build (which does not ICE) and every
# candidate waits for the 10 s timeout.
CPATH='/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin'

echo "### A) docker run --rm per candidate"
start=$(date +%s%N)
for c in $CAND; do
  d="$WORK/a-$(basename "$c")"; mkdir -p "$d"; cp "$c" "$d/small.c"
  cp "$REPO_ROOT/datasets/clang/$ENTRY/oracle/r.sh" "$d/r.sh"
  docker run --rm --network none --cpus 2 --memory 2g --memory-swap 2g \
    --pids-limit 128 --cap-drop ALL --security-opt no-new-privileges \
    --user "$(id -u):$(id -g)" \
    --volume "$d:/results:rw" --volume "$d/small.c:/results/small.c:ro" \
    --volume "$d/r.sh:/results/r.sh:ro" --workdir /results \
    --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c \
    "PATH='$CPATH' bash ./r.sh >/dev/null 2>&1" >/dev/null 2>&1
done
end=$(date +%s%N)
python3 -c "print(f'   per-candidate = {($end-$start)/1e9/$N*1000:.0f} ms')"

echo "### B) persistent container + docker exec"
POOL="$WORK/pool"; mkdir -p "$POOL"
docker run -d --name ovhpool --network none --cpus 4 --memory 4g --memory-swap 4g \
  --pids-limit 256 --cap-drop ALL --security-opt no-new-privileges \
  --user "$(id -u):$(id -g)" \
  --volume "$POOL:/results:rw" --workdir /results \
  --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c \
  "mkdir -p /tmp/semashrink-source-compiler; ln -sf /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0; sleep 600" >/dev/null 2>&1
sleep 0.5
start=$(date +%s%N)
for c in $CAND; do
  d="$POOL/b-$(basename "$c")"; mkdir -p "$d"; cp "$c" "$d/small.c"
  cp "$REPO_ROOT/datasets/clang/$ENTRY/oracle/r.sh" "$d/r.sh"
  docker exec --workdir "/results/b-$(basename "$c")" -e "PATH=$CPATH" ovhpool \
    bash -c 'bash ./r.sh >/dev/null 2>&1' >/dev/null 2>&1
done
end=$(date +%s%N)
python3 -c "print(f'   per-candidate = {($end-$start)/1e9/$N*1000:.0f} ms')"

echo "### C) native (toolchain extracted from the image, no docker)"
TC=${TOOLCHAIN_DIR:-$HOME/toolchains/lpr-clang-22382}
if [ -x "$TC/bin/clang-7.1.0" ]; then
  start=$(date +%s%N)
  for c in $CAND; do
    d="$WORK/c-$(basename "$c")"; mkdir -p "$d"; cp "$c" "$d/small.c"
    cp "$REPO_ROOT/datasets/clang/$ENTRY/oracle/r.sh" "$d/r.sh"
    ( cd "$d" && PATH="$TC/bin:/usr/bin:/bin" bash ./r.sh >/dev/null 2>&1 )
  done
  end=$(date +%s%N)
  python3 -c "print(f'   per-candidate = {($end-$start)/1e9/$N*1000:.0f} ms')"
else
  echo "   skipped: no toolchain at $TC"
fi
