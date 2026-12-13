#!/usr/bin/env bash
#
# predict.sh -- the single entry point of this dataset.
#
# Contract
# --------
#   ./predict.sh <entry-id> <candidate> [<candidate> ...]
#   PREDICT_ENTRY=clang-22382 ./predict.sh <candidate> ...
#
#   exit 0  : the candidate still reproduces the defect  (interesting)
#   exit 1  : the candidate does not reproduce the defect (rejected)
#   exit 125: infrastructure failure (container / harness problem)
#
# The dataset is deliberately decoupled from any reduction tool: this script is
# the whole interface. Perses, WDD, CDD, DRReduce, a veto predictor or a plain
# shell loop can all drive it.
#
# The oracle script is never modified: it is copied into the container
# byte-for-byte and executed as-is.
#
# Execution models
# ----------------
#   PREDICT_MODE=docker-run   one fresh container per candidate (default).
#                             Simple, fully isolated, but pays the container
#                             startup cost on every candidate.
#   PREDICT_MODE=pool         a pool of long-lived containers, one `docker exec`
#                             per candidate. Saves the repeated container
#                             startup: measured 105 ms -> 61 ms per candidate
#                             (see docs/CONCURRENCY.md).
#
# Environment
# -----------
#   PREDICT_JOBS        number of candidates evaluated concurrently (default 8)
#   PREDICT_MODE        docker-run | pool (default docker-run)
#   PREDICT_ORACLE      oracle script relative to the entry directory
#                       (default: oracle/r.sh)
#   PREDICT_IMAGE       docker image (default: taken from the entry metadata)
#   PREDICT_CPUS        cpu limit per container (default 2)
#   PREDICT_MEMORY      memory limit per container (default 2g)
#   PREDICT_TIMEOUT     per-candidate timeout in seconds (default 90)
#   PREDICT_WORKDIR     scratch root (default: a fresh mkdtemp)
#   PREDICT_OUTPUT      also write the JSONL result records to this file
#
# Results are printed to stdout as JSONL, one record per candidate.
#
# Example
# -------
#   PREDICT_JOBS=16 PREDICT_MODE=pool ./predict.sh clang-22382 candidates/*.c
#
set -uo pipefail

REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

PREDICT_JOBS=${PREDICT_JOBS:-8}
PREDICT_MODE=${PREDICT_MODE:-docker-run}
PREDICT_ORACLE=${PREDICT_ORACLE:-oracle/r.sh}
PREDICT_CPUS=${PREDICT_CPUS:-2}
PREDICT_MEMORY=${PREDICT_MEMORY:-2g}
PREDICT_TIMEOUT=${PREDICT_TIMEOUT:-90}

usage() {
  echo "usage: $(basename "$0") <entry-id> <candidate> [...]" >&2
  echo "       PREDICT_ENTRY=<entry-id> $(basename "$0") <candidate> [...]" >&2
  exit 125
}

ENTRY_ID=${PREDICT_ENTRY:-}
if [ -z "$ENTRY_ID" ] && [ "$#" -gt 0 ]; then
  case "$1" in
    -*) usage ;;
    clang-*|gcc-*|ecj-*|javac-*|rust-*|go-*|msvc-*) ENTRY_ID="$1"; shift ;;
  esac
fi
[ -n "$ENTRY_ID" ] || usage

ENTRY_DIR=$(find "$REPO_ROOT/datasets" -mindepth 2 -maxdepth 2 -type d -name "$ENTRY_ID" | head -1)
if [ -z "$ENTRY_DIR" ]; then
  echo "predict.sh: unknown entry: $ENTRY_ID" >&2
  exit 125
fi
META="$ENTRY_DIR/metadata.json"
if [ ! -f "$META" ]; then
  echo "predict.sh: missing $META" >&2
  exit 125
fi

read_meta() {
  sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$META" | head -1
}

PREDICT_IMAGE=${PREDICT_IMAGE:-$(read_meta image)}
ORACLE_PATH="$ENTRY_DIR/$PREDICT_ORACLE"
if [ ! -f "$ORACLE_PATH" ]; then
  echo "predict.sh: oracle not found: $ORACLE_PATH" >&2
  exit 125
fi

if [ "$#" -eq 0 ]; then
  echo "predict.sh: no candidates" >&2
  exit 125
fi

WORKDIR=${PREDICT_WORKDIR:-$(mktemp -d /tmp/predict.XXXXXX)}
mkdir -p "$WORKDIR"
OWNED_WORKDIR=0
if [ -z "${PREDICT_WORKDIR:-}" ]; then
  OWNED_WORKDIR=1
fi

POOL_CONTAINERS=()

cleanup() {
  local container
  for container in ${POOL_CONTAINERS[@]+"${POOL_CONTAINERS[@]}"}; do
    docker rm -f "$container" >/dev/null 2>&1 || true
  done
  if [ "$OWNED_WORKDIR" -eq 1 ] && [ -z "${PREDICT_KEEP_WORK:-}" ]; then
    rm -rf "$WORKDIR"
  fi
}
trap cleanup EXIT

now_ns() { date +%s%N; }

# The container PATH must keep /tmp/semashrink-source-compiler first. The image
# ships both a release and a debug clang-3.6.0, and only the debug build
# reproduces the ICE; the release one would make every candidate wait for the
# full compile timeout.
CONTAINER_PATH='/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin'

# The oracle script, run with xtrace so that the rejection phase stays
# recoverable from the logs.
ORACLE_RUNNER='exec 9>oracle.xtrace
PS4='"'"'+${LINENO}: '"'"'
export BASH_XTRACEFD=9 PS4
PATH="'"$CONTAINER_PATH"'" bash -x ./r.sh >oracle.log 2>&1
status=$?
printf '"'"'%s\n'"'"' "$status" >oracle.exit-code
exit "$status"'

emit_record() {
  # $1 candidate path, $2 label, $3 verdict, $4 harness code, $5 container code,
  # $6 elapsed seconds (integer part), $7 elapsed milliseconds part, $8 dir
  printf '{"candidate":"%s","candidate_sha256":"%s","verdict":"%s","harness_exit_code":"%s","container_exit_code":%s,"elapsed_seconds":%s.%03d,"workdir":"%s"}\n' \
    "$1" "$(sha256sum "$1" | cut -d' ' -f1)" "$3" "$4" "$5" "$6" "$7" "$8"
}

verdict_from() {
  # $1 harness exit code, $2 container exit code
  if [ "$2" -eq 124 ] || [ "$2" -eq 137 ]; then
    echo "timeout"
  elif [ -z "$1" ]; then
    echo "infrastructure_failure"
  elif [ "$1" = "0" ]; then
    echo "preserved"
  else
    echo "invalid_or_early_exit"
  fi
}

# ---------------------------------------------------------------- docker-run
# One fresh container per candidate: fully isolated, but pays the container
# startup cost every time.
predict_one_docker_run() {
  local candidate="$1"
  local label="$2"
  local dir="$WORKDIR/run/$label"
  mkdir -p "$dir"
  cp "$candidate" "$dir/small.c" || return 125
  cp "$ORACLE_PATH" "$dir/r.sh" || return 125

  local container="predict-${label}-$$"
  local script
  script="mkdir -p /tmp/semashrink-source-compiler
ln -s /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0
$ORACLE_RUNNER"

  local start end code harness_code status
  start=$(now_ns)
  code=125
  if timeout "$PREDICT_TIMEOUT" docker run --rm --name "$container" --network none \
      --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
      --pids-limit 128 --cap-drop ALL --security-opt no-new-privileges \
      --user "$(id -u):$(id -g)" \
      --volume "$dir:/results:rw" \
      --volume "$dir/small.c:/results/small.c:ro" \
      --volume "$dir/r.sh:/results/r.sh:ro" \
      --workdir /results --entrypoint /bin/bash \
      "$PREDICT_IMAGE" --noprofile --norc -c "$script" >"$dir/stdout.log" 2>"$dir/stderr.log"; then
    code=0
  else
    code=$?
  fi
  end=$(now_ns)

  harness_code=""
  [ -f "$dir/oracle.exit-code" ] && harness_code=$(tr -d '[:space:]' < "$dir/oracle.exit-code")
  status=$(verdict_from "$harness_code" "$code")

  emit_record "$candidate" "$label" "$status" "$harness_code" "$code" \
    $(( (end - start) / 1000000000 )) $(( ((end - start) / 1000000) % 1000 )) "$dir"
}

# --------------------------------------------------------------------- pool
# One long-lived container per worker. Each candidate is evaluated with a
# single `docker exec`, in its own directory inside the container, so the
# oracle script still sees the file layout it expects.
POOL_ROOT="$WORKDIR/pool"
POOL_MOUNT="/results"

pool_start() {
  mkdir -p "$POOL_ROOT"
  local index=0
  # Start the containers concurrently. Starting them one after another costs
  # PREDICT_JOBS x ~100 ms of pure setup before any candidate is evaluated
  # (measured: 32 containers => ~3.2 s of dead time).
  while [ "$index" -lt "$PREDICT_JOBS" ]; do
    local container="predict-pool-${index}-$$"
    POOL_CONTAINERS+=("$container")
    index=$((index + 1))
  done

  index=0
  while [ "$index" -lt "${#POOL_CONTAINERS[@]}" ]; do
    local container="${POOL_CONTAINERS[$index]}"
    local script
    script="mkdir -p /tmp/semashrink-source-compiler
ln -sf /opt/llvm-3.6.0-debug/bin/clang /tmp/semashrink-source-compiler/clang-3.6.0
exec sleep 86400"
    (
      docker run -d --name "$container" --network none \
        --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
        --pids-limit 256 --cap-drop ALL --security-opt no-new-privileges \
        --user "$(id -u):$(id -g)" \
        --volume "$POOL_ROOT:$POOL_MOUNT:rw" \
        --workdir "$POOL_MOUNT" --entrypoint /bin/bash \
        "$PREDICT_IMAGE" --noprofile --norc -c "$script" >/dev/null 2>&1
    ) &
    index=$((index + 1))
  done
  wait

  index=0
  while [ "$index" -lt "${#POOL_CONTAINERS[@]}" ]; do
    local container="${POOL_CONTAINERS[$index]}"
    if ! docker inspect "$container" >/dev/null 2>&1; then
      echo "predict.sh: failed to start pool container $container" >&2
      return 125
    fi
    index=$((index + 1))
  done
  return 0
}

pool_run_one() {
  local candidate="$1"
  local label="$2"
  local container="$3"
  local dir="$POOL_ROOT/$label"
  mkdir -p "$dir"
  cp "$candidate" "$dir/small.c" || return 125
  cp "$ORACLE_PATH" "$dir/r.sh" || return 125

  local start end code harness_code status
  start=$(now_ns)
  code=125
  if timeout "$PREDICT_TIMEOUT" docker exec --workdir "$POOL_MOUNT/$label" \
      -e "PATH=$CONTAINER_PATH" "$container" \
      bash -c "$ORACLE_RUNNER" >"$dir/stdout.log" 2>"$dir/stderr.log"; then
    code=0
  else
    code=$?
  fi
  end=$(now_ns)

  harness_code=""
  [ -f "$dir/oracle.exit-code" ] && harness_code=$(tr -d '[:space:]' < "$dir/oracle.exit-code")
  status=$(verdict_from "$harness_code" "$code")

  emit_record "$candidate" "$label" "$status" "$harness_code" "$code" \
    $(( (end - start) / 1000000000 )) $(( ((end - start) / 1000000) % 1000 )) "$dir"
}

# ------------------------------------------------------------------ driver
CANDIDATES=()
for arg in "$@"; do
  if [ -d "$arg" ]; then
    while IFS= read -r file; do
      CANDIDATES+=("$file")
    done < <(find "$arg" -maxdepth 1 -type f \( -name '*.c' -o -name '*.java' -o -name '*.rs' -o -name '*.go' \) | sort)
  else
    CANDIDATES+=("$arg")
  fi
done

if [ "${#CANDIDATES[@]}" -eq 0 ]; then
  echo "predict.sh: no candidates" >&2
  exit 125
fi

RESULTS_FILE="$WORKDIR/results.jsonl"
: > "$RESULTS_FILE"

case "$PREDICT_MODE" in
  pool)
    pool_start || exit 125
    pool_size=${#POOL_CONTAINERS[@]}
    shard=0
    while [ "$shard" -lt "$pool_size" ]; do
      container="${POOL_CONTAINERS[$shard]}"
      (
        index=$shard
        while [ "$index" -lt "${#CANDIDATES[@]}" ]; do
          label=$(printf '%04d' "$index")
          pool_run_one "${CANDIDATES[$index]}" "$label" "$container" \
            > "$WORKDIR/record-$label.json"
          index=$((index + pool_size))
        done
      ) &
      shard=$((shard + 1))
    done
    wait
    ;;
  docker-run)
    INDEX=0
    RUNNING=0
    while [ "$INDEX" -lt "${#CANDIDATES[@]}" ] || [ "$RUNNING" -gt 0 ]; do
      while [ "$INDEX" -lt "${#CANDIDATES[@]}" ] && [ "$RUNNING" -lt "$PREDICT_JOBS" ]; do
        candidate="${CANDIDATES[$INDEX]}"
        label=$(printf '%04d' "$INDEX")
        INDEX=$((INDEX + 1))
        (
          predict_one_docker_run "$candidate" "$label" > "$WORKDIR/record-$label.json"
        ) &
        RUNNING=$((RUNNING + 1))
      done
      if [ "$RUNNING" -gt 0 ]; then
        wait -n 2>/dev/null || true
        RUNNING=$((RUNNING - 1))
      fi
    done
    ;;
  *)
    echo "predict.sh: unknown PREDICT_MODE=$PREDICT_MODE" >&2
    exit 125
    ;;
esac

for label in $(seq -f '%04g' 0 $(( ${#CANDIDATES[@]} - 1 ))); do
  record="$WORKDIR/record-$label.json"
  if [ -s "$record" ]; then
    cat "$record" | tee -a "$RESULTS_FILE"
  else
    printf '{"candidate":"%s","verdict":"infrastructure_failure","harness_exit_code":"","container_exit_code":125,"elapsed_seconds":0.000,"workdir":"%s"}\n' \
      "${CANDIDATES[$((10#$label))]}" "$WORKDIR" | tee -a "$RESULTS_FILE"
  fi
done

if [ -n "${PREDICT_OUTPUT:-}" ]; then
  cp "$RESULTS_FILE" "$PREDICT_OUTPUT"
fi

# Single-candidate mode keeps the oracle's exit-code contract.
if [ "${#CANDIDATES[@]}" -eq 1 ]; then
  verdict=$(sed -n 's/.*"verdict":"\([^"]*\)".*/\1/p' "$RESULTS_FILE" | head -1)
  case "$verdict" in
    preserved)             exit 0 ;;
    invalid_or_early_exit) exit 1 ;;
    *)                     exit 125 ;;
  esac
fi
exit 0
