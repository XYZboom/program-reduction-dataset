#!/usr/bin/env bash
#
# pool.sh -- repository-level container-pool helper for the dataset entries.
#
# Usage:
#     ./docker/pool.sh up   datasets/<compiler>/<bug-id> [containers]
#     ./docker/pool.sh down datasets/<compiler>/<bug-id>
#
# The pool is optional: predict.sh runs without it (one fresh container per
# candidate).  Pre-starting containers once and reusing them with `docker exec`
# removes the per-candidate container-startup cost.
#
# Environment:
#     PREDICT_POOL_SIZE   number of containers (default: number of CPUs)
#     PREDICT_CPUS        cpu limit per container (default: 2)
#     PREDICT_MEMORY      memory limit per container (default: 2g)
#     PREDICT_IMAGE       docker image (default: the entry's metadata.json image)
#     PREDICT_POOL_STATE  state file (default: <entry>/.docker-pool.state)
#     PREDICT_POOL_DIR    host workdir mounted at /results (default: <entry>/.docker-pool)
#
set -uo pipefail

usage() {
  echo "usage: $0 {up|down} <entry-dir> [containers]" >&2
  exit 2
}

[ "$#" -ge 2 ] || usage
ACTION=$1
ENTRY_ARG=$2
POOL_SIZE=${3:-${PREDICT_POOL_SIZE:-$(nproc)}}
case "$POOL_SIZE" in
  ''|*[!0-9]*) echo "pool.sh: container count must be a positive integer: $POOL_SIZE" >&2; exit 2 ;;
esac
if [ "$POOL_SIZE" -lt 1 ]; then
  echo "pool.sh: container count must be at least 1: $POOL_SIZE" >&2
  exit 2
fi

if [ ! -d "$ENTRY_ARG" ]; then
  echo "pool.sh: entry directory not found: $ENTRY_ARG" >&2
  exit 125
fi
ENTRY_DIR=$(cd "$ENTRY_ARG" && pwd)
META="$ENTRY_DIR/metadata.json"
STATE_FILE=${PREDICT_POOL_STATE:-$ENTRY_DIR/.docker-pool.state}
POOL_DIR=${PREDICT_POOL_DIR:-$ENTRY_DIR/.docker-pool}

case "$ACTION" in
  up)
    PREDICT_CPUS=${PREDICT_CPUS:-2}
    PREDICT_MEMORY=${PREDICT_MEMORY:-2g}

    if [ ! -f "$META" ]; then
      echo "pool.sh: missing $META" >&2
      exit 125
    fi

    read_meta() {
      sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$META" | head -1
    }

    PREDICT_IMAGE=${PREDICT_IMAGE:-$(read_meta image)}
    if [ -z "$PREDICT_IMAGE" ]; then
      echo "pool.sh: no image in $META" >&2
      exit 125
    fi

    SECCOMP_ARGS=()
    case "$(read_meta language)" in
      c|c++) SECCOMP_ARGS+=(--security-opt seccomp=unconfined) ;;
    esac

    if [ -s "$STATE_FILE" ]; then
      echo "pool.sh: a pool is already recorded in $STATE_FILE; run 'docker/pool.sh down $ENTRY_ARG' first" >&2
      exit 1
    fi

    # The shared work directory.  Containers run with the invoking uid/gid,
    # so no world-writable mode is needed.
    mkdir -p "$POOL_DIR"
    chmod 700 "$POOL_DIR"
    : > "$STATE_FILE"

    PREFIX="predict-pool-$(basename "$ENTRY_DIR")-$$"
    started=0
    index=0
    while [ "$index" -lt "$POOL_SIZE" ]; do
      name="$PREFIX-$index"
      if docker run -d --name "$name" --network none \
          "${SECCOMP_ARGS[@]}" \
          --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
          --pids-limit 512 --cap-drop ALL --security-opt no-new-privileges \
          --user "$(id -u):$(id -g)" \
          --volume "$POOL_DIR:/results:rw" \
          --workdir /results --entrypoint /bin/bash \
          "$PREDICT_IMAGE" --noprofile --norc -c "exec sleep 86400" >/dev/null 2>&1; then
        echo "$name" >> "$STATE_FILE"
        started=$((started + 1))
      else
        echo "pool.sh: failed to start container $name" >&2
      fi
      index=$((index + 1))
    done

    if [ "$started" -eq 0 ]; then
      rm -f "$STATE_FILE"
      echo "pool.sh: no container was started" >&2
      exit 1
    fi

    echo "started $started container(s) for $(basename "$ENTRY_DIR")"
    echo "state: $STATE_FILE"
    echo "stop them again with: docker/pool.sh down $ENTRY_ARG"
    ;;

  down)
    if [ ! -f "$STATE_FILE" ]; then
      echo "no pool state at $STATE_FILE; nothing to stop"
      exit 0
    fi

    stopped=0
    failed=0
    while IFS= read -r name; do
      [ -n "$name" ] || continue
      if docker rm -f "$name" >/dev/null 2>&1; then
        stopped=$((stopped + 1))
      elif docker container inspect "$name" >/dev/null 2>&1; then
        echo "pool.sh: failed to remove container $name" >&2
        failed=1
      fi
    done < "$STATE_FILE"

    if [ "$failed" -ne 0 ]; then
      echo "pool.sh: $stopped container(s) stopped; $STATE_FILE kept for retry" >&2
      exit 1
    fi
    rm -f "$STATE_FILE"
    echo "stopped $stopped container(s)"
    ;;

  *)
    usage
    ;;
esac
