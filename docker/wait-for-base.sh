#!/usr/bin/env bash
# Wait until the shared build base image exists (it is built once and reused
# by every toolchain part).
set -uo pipefail
IMAGE="${1:-program-reduction/base:14.04}"
for _ in $(seq 1 180); do
  if docker image inspect "$IMAGE" >/dev/null 2>&1; then
    exit 0
  fi
  sleep 10
done
echo "timed out waiting for $IMAGE" >&2
exit 1
