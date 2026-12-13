#!/usr/bin/env bash
# Measure where the per-candidate time goes:
#   A) docker run --rm  (new container per candidate, current design)
#   B) docker exec     (long-lived container, one exec per candidate)
#   C) bare process   (no docker at all; only possible if the toolchain is local)
set -uo pipefail
IMAGE=semashrink/lpr-clang-22382:role-correct
N=${1:-20}
WORK=$(mktemp -d /tmp/dockerover.XXXXXX)
trap 'rm -rf "$WORK"' EXIT
cp /home/xyzboom/Code/program-reduction-dataset/datasets/clang/clang-22382/input/small.c "$WORK/small.c"
cp /home/xyzboom/Code/program-reduction-dataset/datasets/clang/clang-22382/oracle/r.sh "$WORK/r.sh"

SETUP='mkdir -p /tmp/semashrink-source-compiler
ln -sf /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0
export PATH=/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin'

# --- A) docker run --rm per candidate -------------------------------------
start=$(date +%s%N)
for i in $(seq 1 "$N"); do
  d="$WORK/run-$i"; mkdir -p "$d"
  cp "$WORK/small.c" "$d/"; cp "$WORK/r.sh" "$d/"
  docker run --rm --network none --cpus 2 --memory 2g --memory-swap 2g \
    --pids-limit 128 --cap-drop ALL --security-opt no-new-privileges \
    --user "$(id -u):$(id -g)" \
    --volume "$d:/results:rw" --volume "$d/small.c:/results/small.c:ro" \
    --volume "$d/r.sh:/results/r.sh:ro" --workdir /results \
    --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c \
    "$SETUP; bash ./r.sh >/dev/null 2>&1" >/dev/null 2>&1
done
end=$(date +%s%N)
python3 -c "print(f'A docker-run-per-candidate : n=$N wall={($end-$start)/1e9:.2f}s  per={($end-$start)/1e9/$N*1000:.0f}ms')"

# --- B) one long-lived container, exec per candidate ----------------------
POOL="$WORK/pool"; mkdir -p "$POOL"
docker run -d --name ovpool --network none --cpus 4 --memory 4g --memory-swap 4g \
  --pids-limit 256 --cap-drop ALL --security-opt no-new-privileges \
  --user "$(id -u):$(id -g)" \
  --volume "$POOL:/results:rw" --workdir /results \
  --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c "$SETUP; sleep 600" >/dev/null 2>&1
sleep 0.3
start=$(date +%s%N)
for i in $(seq 1 "$N"); do
  d="$POOL/exec-$i"; mkdir -p "$d"
  cp "$WORK/small.c" "$d/"; cp "$WORK/r.sh" "$d/"
  docker exec --workdir "/results/exec-$i" ovpool bash -c 'bash ./r.sh >/dev/null 2>&1' >/dev/null 2>&1
done
end=$(date +%s%N)
python3 -c "print(f'B exec-in-persistent-container: n=$N wall={($end-$start)/1e9:.2f}s  per={($end-$start)/1e9/$N*1000:.0f}ms')"
docker rm -f ovpool >/dev/null 2>&1

# --- C) container startup cost alone --------------------------------------
start=$(date +%s%N)
for i in $(seq 1 "$N"); do
  docker run --rm --network none --cpus 2 --memory 2g --user "$(id -u):$(id -g)" \
    --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c 'exit 0' >/dev/null 2>&1
done
end=$(date +%s%N)
python3 -c "print(f'C container-startup-only    : n=$N wall={($end-$start)/1e9:.2f}s  per={($end-$start)/1e9/$N*1000:.0f}ms')"
