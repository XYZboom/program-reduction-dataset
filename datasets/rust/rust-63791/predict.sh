#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry rust-63791.
#
# It answers one question about a candidate program:
#
#     exit 0   yes  (the candidate is interesting: it still reproduces the defect)
#     exit 1   no   (the candidate is rejected)
#     exit 125 the check could not be carried out (container / harness problem)
#
# Usage
# -----
#     ./predict.sh <candidate> [<candidate> ...]
#     ./predict.sh <directory>          # every program in the directory
#     ./predict.sh                      # the entry's own input program
#
# This directory is self-contained: copy it anywhere and it still works.
#
# Environment
# -----------
#     PREDICT_JOBS        candidates judged concurrently (default 1)
#     PREDICT_IMAGE       docker image (default: the one in metadata.json)
#     PREDICT_CPUS        cpu limit per container (default 2)
#     PREDICT_MEMORY      memory limit per container (default 2g)
#     PREDICT_TIMEOUT     per-candidate timeout in seconds (default 90)
#     PREDICT_WORKDIR     scratch root (default: a fresh temporary directory)
#     PREDICT_OUTPUT      also write the JSONL results to this file
#
# The oracle is the parallel-scheduled oracle of this bug
# (same checks as benchmark/rust-63791/r.sh; embedded oracle sha256 e1e4fca23915322fa4101ad491a9eca457f5814fad54351da06deb511ebd7f0d), written to r.sh
# inside the container.  Its exit-code meaning is unchanged:
# 0 = interesting, 1 = rejected.
#
# Concurrency
# -----------
# Candidates are judged concurrently (PREDICT_JOBS).  When `docker/pool.sh up` has
# pre-started a pool of containers, the candidates are evaluated with one
# `docker exec` each; otherwise every candidate gets a fresh container.
#
set -uo pipefail

ENTRY_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
META="$ENTRY_DIR/metadata.json"

PREDICT_JOBS=${PREDICT_JOBS:-1}
PREDICT_CPUS=${PREDICT_CPUS:-2}
PREDICT_MEMORY=${PREDICT_MEMORY:-2g}
PREDICT_TIMEOUT=${PREDICT_TIMEOUT:-90}
POOL_STATE=${PREDICT_POOL_STATE:-$ENTRY_DIR/.docker-pool.state}
POOL_HOST_DIR=${PREDICT_POOL_DIR:-$ENTRY_DIR/.docker-pool}

# Every candidate gets a directory whose name is unique across processes, not
# only within one call: two concurrent predict.sh calls must never write their
# candidates into the same directory of the pool container.
RUN_ID="$$-$(date +%s%N)"

#################################################################################
# The oracle half. Runs inside the container, on the candidate file.
#
# The body below is the oracle script of rust-63791; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/bin/bash

# Parallel-scheduled oracle for rust-63791.
#
# The checks are the upstream Perses oracle of this bug
# (benchmark/rust-63791/r.sh); only the scheduling changes: the independent stages run concurrently.
# Each stage runs in its own temporary directory, because the upstream stages
# share the names of the files they produce.
#
# exit 0 -- the candidate still reproduces the defect
# exit 1 -- the candidate does not reproduce the defect

# --- configuration: copied VERBATIM from the upstream r.sh of this bug ---
#!/usr/bin/env bash

# Longest per-process wall cap in this script is 60s (enforced by `timeout`);
# set the CPU limit to 2x=120s so real runs finish, but a process that outlives
# `timeout` (e.g. a compiler grandchild orphaned when its driver was SIGKILLed) is
# reaped by the kernel via RLIMIT_CPU, which `timeout` cannot reach across reparenting.
# The value below is in CPU seconds (ulimit -t sets RLIMIT_CPU).
ulimit -t 120

set -o nounset
set -o pipefail

readonly FILE="mutant.rs"

readonly RUSTC_VERSION="1.34.0"
readonly CORRECT_RUSTC_VERSION="1.33.0"
rustup toolchain install "${RUSTC_VERSION}"
rustup toolchain install "${CORRECT_RUSTC_VERSION}"

readonly EXTRA_FLAGS="-C opt-level=3"

readonly EXE_WRONG="./wrong.out"
if ! timeout -s 9 60 rustup run "${RUSTC_VERSION}" rustc -C target-cpu=haswell ${EXTRA_FLAGS} -o "${EXE_WRONG}" "${FILE}"; then
  exit 1
fi

readonly EXE_CORRECT="./correct.out"
if ! timeout -s 9 60 rustup run "${RUSTC_VERSION}" rustc -C target-cpu=ivybridge ${EXTRA_FLAGS} -o "${EXE_CORRECT}" "${FILE}"; then
  exit 1
fi

readonly EXE_CORRECT_2="./correct_2.out"
if ! timeout -s 9 60 rustup run "${CORRECT_RUSTC_VERSION}" rustc -C target-cpu=haswell ${EXTRA_FLAGS} -o "${EXE_CORRECT_2}" "${FILE}"; then
  exit 1
fi

readonly EXE_WRONG="./wrong.out"
readonly EXE_CORRECT="./correct.out"
readonly EXE_CORRECT_2="./correct_2.out"

readonly OUTPUT_WRONG="wrong_output.txt"
readonly OUTPUT_CORRECT_1="correct_output.txt"
readonly OUTPUT_CORRECT_2="correct_output_2.txt"

# ------------------------------------------------------------------------------
# Scheduler
# ------------------------------------------------------------------------------
# Every concurrent stage runs in its own directory, because the upstream stages
# share the names of the files they produce.
WORK_DIR=$(pwd)
FILE_ABS="$WORK_DIR/$FILE"

CLEANUP_DIRS=()
cleanup() {
    for dir in "${CLEANUP_DIRS[@]}"; do
        rm -rf "$dir"
    done
}
trap cleanup EXIT

# launch <label> <function> [args...] -- run the function in its own temporary
# directory, concurrently with the other launched jobs
launch() {
    local label=$1
    shift
    local tmp_dir
    tmp_dir=$(mktemp -d "/tmp/parallel_r_${label}.XXXXXX")
    CLEANUP_DIRS+=("$tmp_dir")
    LAST_DIR="$tmp_dir"
    (
        cp "$FILE_ABS" "$tmp_dir/" || exit 1
        cd "$tmp_dir" || exit 1
        "$@"
    ) &
    LAST_PID=$!
}

# wait_all <pid>... -- wait for all jobs; if any of them failed, kill the rest
# and exit 1 (the same verdict as the serial upstream script)
wait_all() {
    local pids=("$@")
    local count=${#pids[@]}
    local status=0
    while [ $count -gt 0 ]; do
        wait -n
        status=$?
        if [ $status -ne 0 ]; then
            kill "${pids[@]}" 2>/dev/null
            exit 1
        fi
        count=$((count - 1))
    done
}

# ------------------------------------------------------------------------------
# Checks (identical to the upstream r.sh, only the scheduling differs)
# ------------------------------------------------------------------------------

# The buggy compiler must build the program, and the program must crash.
check_wrong() {
    if ! timeout -s 9 60 rustup run "${RUSTC_VERSION}" rustc -C target-cpu=haswell ${EXTRA_FLAGS} -o "${EXE_WRONG}" "${FILE}"; then
        return 1
    fi
    if (timeout -s 9 30 "${EXE_WRONG}") &> "${OUTPUT_WRONG}"; then
        return 1
    fi
    return 0
}

# The same compiler with another target must build the program, and the
# program must run.
check_correct() {
    if ! timeout -s 9 60 rustup run "${RUSTC_VERSION}" rustc -C target-cpu=ivybridge ${EXTRA_FLAGS} -o "${EXE_CORRECT}" "${FILE}"; then
        return 1
    fi
    if ! timeout -s 9 30 "${EXE_CORRECT}" &> "${OUTPUT_CORRECT_1}"; then
        return 1
    fi
    return 0
}

# The other compiler must build the program, and the program must run.
check_correct_2() {
    if ! timeout -s 9 60 rustup run "${CORRECT_RUSTC_VERSION}" rustc -C target-cpu=haswell ${EXTRA_FLAGS} -o "${EXE_CORRECT_2}" "${FILE}"; then
        return 1
    fi
    if ! timeout -s 9 30 "${EXE_CORRECT_2}" &> "${OUTPUT_CORRECT_2}"; then
        return 1
    fi
    return 0
}

# ------------------------------------------------------------------------------
# Phase 1: the three builds, which do not depend on each other
# ------------------------------------------------------------------------------
launch wrong check_wrong; pid_wrong=$LAST_PID; dir_wrong=$LAST_DIR
launch correct check_correct; pid_correct=$LAST_PID; dir_correct=$LAST_DIR
launch correct_2 check_correct_2; pid_correct_2=$LAST_PID; dir_correct_2=$LAST_DIR

wait_all "$pid_wrong" "$pid_correct" "$pid_correct_2"

# ------------------------------------------------------------------------------
# Phase 2: the two correct builds must produce the same output, and the
# buggy build must produce a different one
# ------------------------------------------------------------------------------
if ! diff -q "${dir_correct}/${OUTPUT_CORRECT_1}" "${dir_correct_2}/${OUTPUT_CORRECT_2}" > /dev/null; then
    exit 1
fi

if diff -q "${dir_wrong}/${OUTPUT_WRONG}" "${dir_correct}/${OUTPUT_CORRECT_1}" > /dev/null; then
    exit 1
fi

exit 0
PREDICT_ORACLE_EOF
  bash r.sh
}

#################################################################################
# The driver half. Runs on the host.
#################################################################################

if [ "${PREDICT_IN_CONTAINER:-0}" = "1" ]; then
  run_oracle
  exit $?
fi

if [ ! -f "$META" ]; then
  echo "predict.sh: missing $META" >&2
  exit 125
fi

read_meta() {
  sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$META" | head -1
}

PREDICT_IMAGE=${PREDICT_IMAGE:-$(read_meta image)}
if [ -z "$PREDICT_IMAGE" ]; then
  echo "predict.sh: no image in $META" >&2
  exit 125
fi

# ---------------------------------------------------------------- candidates
CANDIDATES=()
if [ "$#" -eq 0 ]; then
  if [ -d "$ENTRY_DIR/input" ]; then
    while IFS= read -r file; do
      CANDIDATES+=("$file")
    done < <(find "$ENTRY_DIR/input" -maxdepth 1 -type f | sort)
  fi
  if [ "${#CANDIDATES[@]}" -eq 0 ]; then
    echo "predict.sh: no candidates given and no input/ directory" >&2
    exit 125
  fi
else
  for arg in "$@"; do
    if [ -d "$arg" ]; then
      while IFS= read -r file; do
        CANDIDATES+=("$file")
      done < <(find "$arg" -maxdepth 1 -type f | sort)
    else
      CANDIDATES+=("$arg")
    fi
  done
fi

if [ "${#CANDIDATES[@]}" -eq 0 ]; then
  echo "predict.sh: no candidates" >&2
  exit 125
fi

WORKDIR=${PREDICT_WORKDIR:-$(mktemp -d /tmp/predict.XXXXXX)}
mkdir -p "$WORKDIR"
OWNED_WORKDIR=0
if [ -z "${PREDICT_WORKDIR:-}" ]; then
  OWNED_WORKDIR=1
fi

cleanup() {
  if [ "$OWNED_WORKDIR" -eq 1 ] && [ -z "${PREDICT_KEEP_WORK:-}" ]; then
    rm -rf "$WORKDIR"
  fi
}
trap cleanup EXIT

RESULTS_FILE="$WORKDIR/results.jsonl"
: > "$RESULTS_FILE"

# ------------------------------------------------------------------ pool
# When `docker/pool.sh up` has pre-started containers, judge candidates inside them
# with `docker exec` instead of creating a container per candidate.
POOL_CONTAINERS=()
if [ -f "$POOL_STATE" ]; then
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    if docker inspect "$name" >/dev/null 2>&1; then
      POOL_CONTAINERS+=("$name")
    fi
  done < "$POOL_STATE"
fi

# The environment the image declares.  `docker exec` has to see the same
# environment as a fresh container, otherwise the compilers can be missing
# from the PATH and the oracle fails with exit code 254, and the variables the
# oracle reads (XML_JAR_DIR for the XML oracles) can be missing too.
#
# Each variable of the image is passed on explicitly; PREDICT_IN_CONTAINER is
# added on top of them.
IMAGE_ENV=()
while IFS= read -r line; do
  case "$line" in
    ''|PREDICT_IN_CONTAINER=*) continue ;;
    *=*) IMAGE_ENV+=(-e "$line") ;;
  esac
done < <(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' \
  "$PREDICT_IMAGE" 2>/dev/null)

judge_in_pool() {
  local candidate="$1"
  local label="$2"
  local container="$3"
  local dir="$WORKDIR/$label"
  local pool_dir="$POOL_HOST_DIR/$label"
  mkdir -p "$dir" "$pool_dir"
  cp "$candidate" "$pool_dir/mutant.rs" || return 125
  cp "$ENTRY_DIR/predict.sh" "$pool_dir/predict.sh" || return 125

  local start end code
  start=$(date +%s%N)
  code=125
  if timeout "$PREDICT_TIMEOUT" docker exec --workdir "/results/$label" \
      -e "PREDICT_IN_CONTAINER=1" \
      "${IMAGE_ENV[@]}" \
      "$container" \
      bash -c "cd /results/$label && bash ./predict.sh" \
      >"$dir/stdout.log" 2>"$dir/stderr.log"; then
    code=0
  else
    code=$?
  fi
  end=$(date +%s%N)
  report "$candidate" "$code" $(( (end - start) / 1000000000 )) \
    $(( ((end - start) / 1000000) % 1000 )) "$dir"
  # The candidate's directory in the pool's host directory is of no use any
  # more, and the per-process id in its name would otherwise leave one
  # directory behind per call.
  rm -rf "$pool_dir"
}

judge_in_fresh_container() {
  local candidate="$1"
  local label="$2"
  local dir="$WORKDIR/$label"
  mkdir -p "$dir"
  cp "$candidate" "$dir/mutant.rs" || return 125
  cp "$ENTRY_DIR/predict.sh" "$dir/predict.sh" || return 125

  local container="predict-${label}-$$"
  local start end code
  start=$(date +%s%N)
  code=125
  if timeout "$PREDICT_TIMEOUT" docker run --rm --name "$container" --network none \
      --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
      --pids-limit 128 --cap-drop ALL --security-opt no-new-privileges \
      --user "$(id -u):$(id -g)" \
      --volume "$dir:/results:rw" \
      --workdir /results --entrypoint /bin/bash \
      "$PREDICT_IMAGE" --noprofile --norc -c \
      "cd /results && PREDICT_IN_CONTAINER=1 bash ./predict.sh" \
      >"$dir/stdout.log" 2>"$dir/stderr.log"; then
    code=0
  else
    code=$?
  fi
  end=$(date +%s%N)
  report "$candidate" "$code" $(( (end - start) / 1000000000 )) \
    $(( ((end - start) / 1000000) % 1000 )) "$dir"
}

# report <candidate> <container exit code> <seconds> <milliseconds> <dir>
report() {
  local candidate="$1"
  local code="$2"
  local seconds="$3"
  local millis="$4"
  local dir="$5"
  local status
  if [ "$code" -eq 124 ] || [ "$code" -eq 137 ]; then
    status="timeout"
  elif [ "$code" -eq 0 ]; then
    status="preserved"
  elif [ "$code" -eq 1 ]; then
    status="invalid_or_early_exit"
  else
    status="infrastructure_failure"
  fi
  printf '{"candidate":"%s","candidate_sha256":"%s","verdict":"%s","harness_exit_code":"%s","container_exit_code":%s,"elapsed_seconds":%d.%03d,"workdir":"%s"}\n' \
    "$candidate" \
    "$(sha256sum "$candidate" | cut -d' ' -f1)" \
    "$status" \
    "$code" \
    "$code" \
    "$seconds" \
    "$millis" \
    "$dir"
}

# At most PREDICT_JOBS candidates are judged at the same time. The candidates
# are handed to the workers round-robin, so no shared mutable state is needed.
worker() {
  local worker_index="$1"
  local worker_count="$2"
  local index="$worker_index"
  local candidate label container

  while [ "$index" -lt "${#CANDIDATES[@]}" ]; do
    candidate="${CANDIDATES[$index]}"
    label=$(printf '%s-%04d' "$RUN_ID" "$index")
    if [ "${#POOL_CONTAINERS[@]}" -gt 0 ]; then
      container="${POOL_CONTAINERS[$((index % ${#POOL_CONTAINERS[@]}))]}"
      judge_in_pool "$candidate" "$label" "$container" > "$WORKDIR/record-$label.json"
    else
      judge_in_fresh_container "$candidate" "$label" > "$WORKDIR/record-$label.json"
    fi
    index=$((index + worker_count))
  done
}

if [ "${#POOL_CONTAINERS[@]}" -gt 0 ]; then
  worker_count=$(( ${#POOL_CONTAINERS[@]} < PREDICT_JOBS ? ${#POOL_CONTAINERS[@]} : PREDICT_JOBS ))
else
  worker_count=$PREDICT_JOBS
fi
[ "$worker_count" -lt 1 ] && worker_count=1

worker_index=0
while [ "$worker_index" -lt "$worker_count" ]; do
  worker "$worker_index" "$worker_count" &
  worker_index=$((worker_index + 1))
done
wait

# Emit the records in candidate order.
index=0
while [ "$index" -lt "${#CANDIDATES[@]}" ]; do
  record="$WORKDIR/record-$(printf '%s-%04d' "$RUN_ID" "$index").json"
  if [ -s "$record" ]; then
    cat "$record" | tee -a "$RESULTS_FILE"
  else
    printf '{"candidate":"%s","verdict":"infrastructure_failure","harness_exit_code":"","container_exit_code":125,"elapsed_seconds":0.000,"workdir":"%s"}\n' \
      "${CANDIDATES[$index]}" "$WORKDIR" | tee -a "$RESULTS_FILE"
  fi
  index=$((index + 1))
done

if [ -n "${PREDICT_OUTPUT:-}" ]; then
  cp "$RESULTS_FILE" "$PREDICT_OUTPUT"
fi

# A single candidate keeps the oracle's exit-code contract.
if [ "${#CANDIDATES[@]}" -eq 1 ]; then
  verdict=$(sed -n 's/.*"verdict":"\([^"]*\)".*/\1/p' "$RESULTS_FILE" | head -1)
  case "$verdict" in
    preserved)             exit 0 ;;
    invalid_or_early_exit) exit 1 ;;
    *)                     exit 125 ;;
  esac
fi

# Several candidates: 0 if every one of them was judged, 125 if the check
# could not be carried out for at least one of them.
if grep -q '"verdict":"infrastructure_failure"' "$RESULTS_FILE" \
    || grep -q '"verdict":"timeout"' "$RESULTS_FILE"; then
  exit 125
fi
exit 0
