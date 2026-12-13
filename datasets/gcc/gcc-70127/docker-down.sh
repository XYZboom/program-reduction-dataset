#!/usr/bin/env bash
#
# docker-down.sh -- stop the containers started by docker-up.sh.
#
# Usage:
#     ./docker-down.sh
#
#     PREDICT_POOL_STATE   file listing the container names
#                         (default: .docker-pool.state next to this script)
#
# Containers that are already gone are ignored.
#
set -uo pipefail

ENTRY_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
STATE_FILE=${PREDICT_POOL_STATE:-$ENTRY_DIR/.docker-pool.state}

if [ ! -f "$STATE_FILE" ]; then
  echo "no pool state at $STATE_FILE; nothing to stop"
  exit 0
fi

stopped=0
while IFS= read -r name; do
  [ -n "$name" ] || continue
  if docker rm -f "$name" >/dev/null 2>&1; then
    stopped=$((stopped + 1))
  fi
done < "$STATE_FILE"

rm -f "$STATE_FILE"
echo "stopped $stopped container(s)"
