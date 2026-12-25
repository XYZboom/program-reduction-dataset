#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry clang-27137.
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
# The oracle is derived from benchmark/clang-27137/r.sh with its independent
# compile stages scheduled concurrently (embedded oracle sha256 b2f9998ea30d510a8fea262a5c9907c183ba2d8e3a8084ec3d3ed1124ca29036),
# and written to r.sh inside the container.  Its exit-code meaning is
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
# The body below is the oracle script of clang-27137; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/bin/bash

# --- configuration: copied VERBATIM from the upstream r.sh of this bug ---

# Longest per-process wall cap in this script is 20s (enforced by `timeout`);
# set the CPU limit to 2x=40s so real runs finish, but a process that outlives
# `timeout` (e.g. a compiler grandchild orphaned when its driver was SIGKILLed) is
# reaped by the kernel via RLIMIT_CPU, which `timeout` cannot reach across reparenting.
# The value below is in CPU seconds (ulimit -t sets RLIMIT_CPU).
ulimit -t 40
BADCC1=()
BADCC2=()
BADCC3=("clang-3.7.0 -O3")
MODE=("-m32")

# need to configure this part
#BADCC1=("clang-7.1.0 -O3")  # compilation failures
#BADCC2=() # exec failures
#BADCC3=() # wrong results
#MODE=-m64

readonly GOODCC=("gcc-4.8.0 -m32 -O0")

readonly TIMEOUTCC=20
readonly TIMEOUTEXE=5
readonly TIMEOUTCCOMP=20
# flag to control whether to use CompCert to validate the test program.
readonly USE_COMPCERT=true
readonly CFILE=small.c
readonly CFLAG="-o t"
readonly CLANGFC="clang-7.1.0 -w -m64 -O0 -Wall -fwrapv -ftrapv -fsanitize=undefined,address"

# --- scheduler ---------------------------------------------------------
WORK_DIR=$(pwd)
CFILE_ABS="$WORK_DIR/$CFILE"

CLEANUP_DIRS=()
cleanup() { for dir in "${CLEANUP_DIRS[@]}"; do rm -rf "$dir"; done; }
trap cleanup EXIT

SHARED_DIR=$(mktemp -d "/tmp/parallel_r_shared.XXXXXX")
CLEANUP_DIRS+=("$SHARED_DIR")
REF_FILE="$SHARED_DIR/out0.txt"        # reference output of the CLANGFC stage
GOOD0_FILE="$SHARED_DIR/good0.txt"     # reference output of GOODCC[0] (index-style upstream scripts)

# launch <label> <function> [args...] -- runs the function in its own
# temporary directory, concurrently with the other launched jobs
launch() {
    local label=$1
    shift
    local tmp_dir
    tmp_dir=$(mktemp -d "/tmp/parallel_r_$label.XXXXXX")
    CLEANUP_DIRS+=("$tmp_dir")

    (
        cp "$CFILE_ABS" "$tmp_dir/" || exit 1
        cd "$tmp_dir" || exit 1
        "$@"
    ) &
    LAST_PID=$!
}

# wait_all <pid>... -- waits for all jobs; if any of them failed, kill the
# rest and exit 1 (same verdict as the serial upstream script)
wait_all() {
    local pids=("$@")
    local count=${#pids[@]}
    local status
    while [ "$count" -gt 0 ]; do
        wait -n
        status=$?
        if [ "$status" -ne 0 ]; then
            kill "${pids[@]}" 2>/dev/null
            wait 2>/dev/null
            exit 1
        fi
        count=$((count - 1))
    done
}

# --- phase-1 jobs: the checks that do not depend on each other ----------

# sanity compile of clang with the upstream warning filters
check_sanity_clang() {
    timeout -s 9 $TIMEOUTCC clang-7.1.0 -Wfatal-errors -pedantic -Wall -Wsystem-headers -O0 -c $CFILE > out.txt 2>&1 \
    && ! grep -q 'conversions than data arguments' out.txt \
    && ! grep -q 'incompatible redeclaration' out.txt \
    && ! grep -q 'ordered comparison between pointer' out.txt \
    && ! grep -q 'eliding middle term' out.txt \
    && ! grep -q 'invalid in C99' out.txt \
    && ! grep -q 'specifies type' out.txt \
    && ! grep -q 'should return a value' out.txt \
    && ! grep -q 'incompatible pointer to' out.txt \
    && ! grep -q 'incompatible integer to' out.txt \
    && ! grep -q 'type specifier missing' out.txt
}

# sanity compile of gcc with the upstream warning filters
check_sanity_gcc() {
    timeout -s 9 $TIMEOUTCC gcc-7.1.0 -Wfatal-errors -Wall -Wextra -Wsystem-headers -O0 $CFILE > outa.txt 2>&1 \
    && ! grep -q 'division by zero' outa.txt \
    && ! grep -q 'without a cast' outa.txt \
    && ! grep -q 'return type defaults' outa.txt \
    && ! grep -q 'cast from pointer to integer' outa.txt \
    && ! grep -q 'useless type name in empty declaration' outa.txt \
    && ! grep -q 'no semicolon at end' outa.txt \
    && ! grep -q 'type defaults to' outa.txt \
    && ! grep -q 'too few arguments for format' outa.txt \
    && ! grep -q 'incompatible pointer' outa.txt \
    && ! grep -q 'ordered comparison of pointer with integer' outa.txt \
    && ! grep -q 'declaration does not declare anything' outa.txt \
    && ! grep -q 'expects type' outa.txt \
    && ! grep -q 'pointer from integer' outa.txt \
    && ! grep -q 'excess elements in struct initializer' outa.txt \
    && ! grep -q 'return type of \‘main\’ is not \‘int\’' outa.txt \
    && ! grep -q 'comparison between pointer and integer' outa.txt
}

# CompCert validation stage (upstream: mandatory, independent of the
# other stages)
check_compcert() {
    timeout -s 9 $TIMEOUTCCOMP ccomp -interp -fall $CFILE >&/dev/null
}

# reference build + run, producing out0.txt
check_reference() {
    timeout -s 9 $TIMEOUTCC $CLANGFC $CFLAG $CFILE > /dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out0.txt 2>&1) >&/dev/null || return 1
    if grep -q "runtime error" out0.txt; then
        return 1
    fi

    cp out0.txt "$REF_FILE" || return 1
}

# good compiler: compile, run, and reproduce the reference output
check_good_cc() {
    local cc="$1"
    local ref_file="$2"

    timeout -s 9 $TIMEOUTCC $cc $CFLAG $CFILE >&/dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out1.txt 2>&1) >&/dev/null || return 1
    diff -q "$ref_file" out1.txt > /dev/null
}

# good compiler at index 0: its output becomes the reference out0.txt
check_good_cc_first() {
    local cc="$1"
    local out_file="$2"

    timeout -s 9 $TIMEOUTCC $cc $CFLAG $CFILE >&/dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out1.txt 2>&1) >&/dev/null || return 1
    cp out1.txt "$out_file" || return 1
}

# bad compiler: the upstream script expects the crash signature in the
# compiler output
check_bad_cc_ice() {
    local cc="$1"
    local mode="$2"

    (timeout -s 9 $TIMEOUTCC $cc $CFLAG $mode $CFILE > out2.txt 2>&1) >&/dev/null
    grep -q 'internal compiler error' out2.txt \
      || grep -q 'PLEASE ATTACH THE FOLLOWING FILES TO THE BUG REPORT' out2.txt \
      || grep -q 'clang: error: linker command failed with exit code 1 (use -v to see invocation)' out2.txt
}

# bad compiler: the upstream script expects a specific execution exit code
check_bad_cc_exec() {
    local cc="$1"
    local mode="$2"
    local expected="$3"

    timeout -s 9 $TIMEOUTCC $cc $CFLAG $mode $CFILE >&/dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out2.txt 2>&1) >&/dev/null
    local ret=$?
    [ "$ret" -eq "$expected" ]
}

# bad compiler: the upstream script expects a wrong (different) result
check_bad_cc_wrong() {
    local cc="$1"
    local mode="$2"
    local ref_file="$3"

    timeout -s 9 $TIMEOUTCC $cc $CFLAG $mode $CFILE >&/dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out2.txt 2>&1) >&/dev/null || return 1
    if diff -q "$ref_file" out2.txt > /dev/null; then
        return 1
    fi
    return 0
}

# control check (bug-specific): the defect is only present at -O2 and -O3
# (LLVM PR 27137); a candidate that is already miscompiled at clang-3.6.0 -O1
# is a different bug (e.g. LLVM PR 26350) and must be rejected.
check_control_clang36_o1() {
    local ref_file="$1"

    timeout -s 9 $TIMEOUTCC clang-3.6.0 -m32 -O1 $CFLAG $CFILE >&/dev/null || return 1
    (timeout -s 9 $TIMEOUTEXE ./t > out3.txt 2>&1) >&/dev/null || return 1
    diff -q "$ref_file" out3.txt > /dev/null
}

# --- phase 1: the checks that do not depend on each other ---------------
pids=()
launch sanity_clang check_sanity_clang
pids+=("$LAST_PID")
launch sanity_gcc check_sanity_gcc
pids+=("$LAST_PID")
launch compcert check_compcert
pids+=("$LAST_PID")
launch reference check_reference
pids+=("$LAST_PID")
wait_all "${pids[@]}"
pids=()

# --- phase 2: GOODCC[0] (produces the reference) and the failure-mode
#     checks that do not need the reference output
pids=()
if [ "${#GOODCC[@]}" -gt 0 ]; then
    launch good_0 check_good_cc_first "${GOODCC[0]}" "$GOOD0_FILE"
    pids+=("$LAST_PID")
fi
for cc in "${BADCC1[@]}"; do
    for mode in "${MODE[@]}"; do
        launch "bad1_${cc// /-}" check_bad_cc_ice "$cc" "$mode"
        pids+=("$LAST_PID")
    done
done
for cc in "${BADCC2[@]}"; do
    for mode in "${MODE[@]}"; do
        launch "bad2_${cc// /-}" check_bad_cc_exec "$cc" "$mode" "137"
        pids+=("$LAST_PID")
    done
done

wait_all "${pids[@]}"
pids=()

# --- phase 3: the checks that need the reference output -------
REF="$REF_FILE"
if [ "${#GOODCC[@]}" -gt 0 ]; then
    REF="$GOOD0_FILE"
fi
pids=()
for ((i = 1; i < ${#GOODCC[@]}; i++)); do
    launch "good_$i" check_good_cc "${GOODCC[$i]}" "$REF"
    pids+=("$LAST_PID")
done
for cc in "${BADCC3[@]}"; do
    for mode in "${MODE[@]}"; do
        launch "bad3_${cc// /-}" check_bad_cc_wrong "$cc" "$mode" "$REF"
        pids+=("$LAST_PID")
    done
done
launch "control_clang-3.6.0--O1--m32" check_control_clang36_o1 "$REF"
pids+=("$LAST_PID")
wait_all "${pids[@]}"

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
  cp "$candidate" "$pool_dir/small.c" || return 125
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
  cp "$candidate" "$dir/small.c" || return 125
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
