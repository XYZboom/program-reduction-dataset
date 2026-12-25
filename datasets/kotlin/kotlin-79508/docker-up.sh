#!/usr/bin/env bash
#
# docker-up.sh -- pre-start the containers this entry's predict.sh will reuse.
#
# Creating a container costs about 80 ms; creating one per candidate makes that
# cost part of every judgement. Starting the containers once and reusing them
# with `docker exec` removes it.
#
# The containers share one host directory ($ENTRY_DIR/.docker-pool), mounted at
# /results inside the container. predict.sh copies the candidates into it and
# then judges them with `docker exec`.
#
# Usage:
#     ./docker-up.sh [number-of-containers]
#
#     PREDICT_POOL_SIZE   number of containers (default: the number of CPUs)
#     PREDICT_CPUS        cpu limit per container (default 2)
#     PREDICT_MEMORY      memory limit per container (default 2g)
#     PREDICT_IMAGE       docker image (default: the one in metadata.json)
#
# The container names are written to .docker-pool.state next to this script;
# predict.sh reads that file and uses the containers automatically. Stop them
# again with docker-down.sh.
#
set -uo pipefail

ENTRY_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
META="$ENTRY_DIR/metadata.json"
STATE_FILE=${PREDICT_POOL_STATE:-$ENTRY_DIR/.docker-pool.state}
POOL_DIR=${PREDICT_POOL_DIR:-$ENTRY_DIR/.docker-pool}

PREDICT_CPUS=${PREDICT_CPUS:-2}
PREDICT_MEMORY=${PREDICT_MEMORY:-2g}
POOL_SIZE=${1:-${PREDICT_POOL_SIZE:-$(nproc)}}

if [ ! -f "$META" ]; then
  echo "docker-up.sh: missing $META" >&2
  exit 125
fi

read_meta() {
  sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$META" | head -1
}

PREDICT_IMAGE=${PREDICT_IMAGE:-$(read_meta image)}
if [ -z "$PREDICT_IMAGE" ]; then
  echo "docker-up.sh: no image in $META" >&2
  exit 125
fi

# The shared work directory: the container runs as the image's own user, so it
# has to be writable by that user.
mkdir -p "$POOL_DIR"
chmod 777 "$POOL_DIR"

PREFIX="predict-pool-$(basename "$ENTRY_DIR")-$$"

started=0
index=0
while [ "$index" -lt "$POOL_SIZE" ]; do
  name="$PREFIX-$index"
  if docker run -d --name "$name" --network none \
      --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
      --pids-limit 256 --cap-drop ALL --security-opt no-new-privileges \
      --user "$(id -u):$(id -g)" \
      --volume "$POOL_DIR:/results:rw" \
      --workdir /results --entrypoint /bin/bash \
      "$PREDICT_IMAGE" --noprofile --norc -c "exec sleep 86400" >/dev/null 2>&1; then
    echo "$name" >> "$STATE_FILE"
    started=$((started + 1))
  else
    echo "docker-up.sh: failed to start container $name" >&2
  fi
  index=$((index + 1))
done

if [ "$started" -eq 0 ]; then
  rm -f "$STATE_FILE"
  echo "docker-up.sh: no container was started" >&2
  exit 1
fi

echo "started $started container(s) for $(basename "$ENTRY_DIR")"
echo "state: $STATE_FILE"
echo "stop them again with: $(dirname "$0")/docker-down.sh"
