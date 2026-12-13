#!/usr/bin/env bash
# Isolate the docker daemon cost: N concurrent trivial operations, measured
# for `docker run --rm` versus `docker exec` into an existing container.
#
# This separates "container startup" from "exec attach" without any oracle
# work in the way, and shows whether either path degrades under concurrency.
set -uo pipefail
IMAGE=semashrink/lpr-clang-22382:role-correct
WORK=$(mktemp -d /tmp/daemoncost.XXXXXX)
trap 'docker rm -f costpool >/dev/null 2>&1; rm -rf "$WORK"' EXIT

parallel_run() {
  local n="$1"
  local start end
  start=$(date +%s%N)
  for i in $(seq 1 "$n"); do
    docker run --rm --network none --cpus 2 --memory 2g --user "$(id -u):$(id -g)" \
      --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c 'exit 0' >/dev/null 2>&1 &
  done
  wait
  end=$(date +%s%N)
  python3 -c "print(f'   docker run  n={$n:<3} wall={($end-$start)/1e9:.3f}s  per={($end-$start)/1e9/$n*1000:.0f}ms')"
}

parallel_exec() {
  local n="$1"
  local start end
  start=$(date +%s%N)
  for i in $(seq 1 "$n"); do
    docker exec costpool true >/dev/null 2>&1 &
  done
  wait
  end=$(date +%s%N)
  python3 -c "print(f'   docker exec  n={$n:<3} wall={($end-$start)/1e9:.3f}s  per={($end-$start)/1e9/$n*1000:.0f}ms')"
}

docker run -d --name costpool --network none --cpus 2 --memory 2g --user "$(id -u):$(id -g)" \
  --workdir /results --entrypoint /bin/bash "$IMAGE" --noprofile --norc -c 'exec sleep 600' >/dev/null 2>&1
sleep 0.5

for n in 1 8 16 32; do
  parallel_run "$n"
  parallel_exec "$n"
done
