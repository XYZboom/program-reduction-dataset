#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry clang-19595.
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
# (same checks as benchmark/clang-19595/r.sh; embedded oracle sha256 6bfbabe177bb08d9357f6736905c23ab721425b1c1d83e3284a2208c4bbe973e), written to r.sh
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
# The body below is the oracle script of clang-19595; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/bin/bash

# ---------------------------------------------------------------------------
# Parallel-scheduled oracle for clang-19595.
#
# This is the upstream Perses oracle benchmark/clang-19595/r.sh with the same
# checks and the same verdicts, but with the independent compile stages
# scheduled concurrently.  Each concurrent job runs in its own temporary
# directory (the upstream stages share the names t, out0.txt, out1.txt,
# out2.txt).
# ---------------------------------------------------------------------------



# Longest per-process wall cap in this script is 10s (enforced by `timeout`);
# set the CPU limit to 2x=20s so real runs finish, but a process that outlives
# `timeout` (e.g. a compiler grandchild orphaned when its driver was SIGKILLed) is
# reaped by the kernel via RLIMIT_CPU, which `timeout` cannot reach across reparenting.
# The value below is in CPU seconds (ulimit -t sets RLIMIT_CPU).
ulimit -t 20

# need to configure this part
BADCC1=("clang-3.4.2 -m32 -O2") # compilation failures
BADCC2=()                       # exec failures
BADCC3=()                       # wrong results
GOODCC=("clang-3.6.0 -m32 -O2")
TIMEOUTBAD=10
TIMEOUTCC=3
TIMEOUTEXE=2
TIMEOUTCCOMP=8
CFLAG="-o t"
CLANGFC="clang-7.1.0 -m32 -O0 -Wall -fwrapv -ftrapv -fsanitize=undefined"

#################################################################################
CFILE=small.c


# ------------------------------------------------------------------------------
# Scheduler
# ------------------------------------------------------------------------------
WORK_DIR=$(pwd)
CFILE_ABS="$WORK_DIR/$CFILE"

rm -f out*.txt

CLEANUP_DIRS=()
cleanup() {
    for dir in "${CLEANUP_DIRS[@]}"; do
        rm -rf "$dir"
    done
}
trap cleanup EXIT

# launch <label> <function> [args...] -- run the function in its own temporary
# directory, concurrently with the other launched jobs.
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

# wait_all <pid>... -- wait for all jobs; if any of them failed, kill the rest
# and exit 1 (the same verdict as the serial upstream script).
wait_all() {
    local pids=("$@")
    local count=${#pids[@]}
    while [ $count -gt 0 ]; do
        wait -n
        local status=$?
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

# Sanity check for the undefined-behaviour warnings of clang-7.1.0
check_sanity_clang() {
      timeout -s 9 $TIMEOUTCC clang-7.1.0 -pedantic -Wall -Wsystem-headers -O0 -c $CFILE > out.txt 2>&1 \
        && ! grep 'conversions than data arguments' out.txt \
        && ! grep 'incompatible redeclaration' out.txt \
        && ! grep 'ordered comparison between pointer' out.txt \
        && ! grep 'eliding middle term' out.txt \
        && ! grep 'end of non-void function' out.txt \
        && ! grep 'invalid in C99' out.txt \
        && ! grep 'specifies type' out.txt \
        && ! grep 'should return a value' out.txt \
        && ! grep 'uninitialized' out.txt \
        && ! grep 'incompatible pointer to' out.txt \
        && ! grep 'incompatible integer to' out.txt \
        && ! grep 'type specifier missing' out.txt
}

# Sanity check for the undefined-behaviour warnings of gcc-7.1.0
check_sanity_gcc() {
    timeout -s 9 $TIMEOUTCC gcc-7.1.0 -Wall -Wextra -Wsystem-headers -O0 $CFILE > outa.txt 2>&1 \
        && ! grep uninitialized outa.txt \
        && ! grep 'division by zero' outa.txt \
        && ! grep 'without a cast' outa.txt \
        && ! grep 'control reaches end' outa.txt \
        && ! grep 'return type defaults' outa.txt \
        && ! grep 'cast from pointer to integer' outa.txt \
        && ! grep 'useless type name in empty declaration' outa.txt \
        && ! grep 'no semicolon at end' outa.txt \
        && ! grep 'type defaults to' outa.txt \
        && ! grep 'too few arguments for format' outa.txt \
        && ! grep 'incompatible pointer' outa.txt \
        && ! grep 'ordered comparison of pointer with integer' outa.txt \
        && ! grep 'declaration does not declare anything' outa.txt \
        && ! grep 'expects type' outa.txt \
        && ! grep 'pointer from integer' outa.txt \
        && ! grep 'incompatible implicit' outa.txt \
        && ! grep 'excess elements in struct initializer' outa.txt \
        && ! grep 'return type of \‘main\’ is not \‘int\’' outa.txt \
        && ! grep 'comparison between pointer and integer' outa.txt #&&\
}


# Reference build+run: produces out0.txt
check_reference() {
    rm -f ./t ./out*.txt
    timeout -s 9 $TIMEOUTCC $CLANGFC $CFLAG $CFILE >&/dev/null
    local ret=$?
    if [ $ret != 0 ]; then

        # interesting, save a copy
        cp $CFILE $DIR/$(date +%j:%T)-compile-$CFILE
        return 1
    fi

    (timeout -s 9 $TIMEOUTEXE ./t > out0.txt 2>&1) >&/dev/null
    ret=$?
    if [ $ret != 0 ]; then

        # interesting, save a copy
        cp $CFILE $DIR/$(date +%j:%T)-exe-$CFILE
        return 1
    fi

    if grep -q "runtime error" out0.txt; then

        # interesting, save a copy
        cp $CFILE $DIR/$(date +%j:%T)-result-$CFILE
        return 1
    fi
    return 0
}


# Good compiler check: compile, run, and compare with the reference output
check_good_cc() {
    local cc="$1"
    local ref_file="$2"
    rm -f ./t ./out1.txt

    timeout -s 9 $TIMEOUTCC $cc $CFLAG $CFILE >&/dev/null
    local ret=$?
    if [ $ret != 0 ]; then
        return 1
    fi

    # execute
    (timeout -s 9 $TIMEOUTEXE ./t > out1.txt 2>&1) >&/dev/null
    ret=$?
    if [ $ret != 0 ]; then
        return 1
    fi

    # compare with reference: out0.txt
    if ! diff -q "$ref_file" out1.txt > /dev/null; then
        return 1
    fi
    return 0
}


# BADCC1 (compilation failures): the compilation has to be killed (137)
check_bad_cc1() {
    local cc="$1"
    rm -f ./t ./out2.txt
    timeout -s 9 $TIMEOUTBAD $cc $CFLAG $CFILE >&/dev/null
    local ret=$?
    if [ $ret -ne 137 ]; then
        return 1
    fi
    return 0
}


# CompCert interpreter stage (upstream: "compcert first")
check_ccomp() {
    timeout -s 9 $TIMEOUTCCOMP ccomp -interp -fall $CFILE >&/dev/null
    local ret=$?
    if [ $ret != 0 ]; then
        return 1
    fi
    return 0
}


# ------------------------------------------------------------------------------
# Phase 1: the checks that do not depend on each other
# ------------------------------------------------------------------------------
reference_dir=$(mktemp -d "/tmp/parallel_r_reference.XXXXXX")
CLEANUP_DIRS+=("$reference_dir")

(
    cp "$CFILE_ABS" "$reference_dir/" || exit 1
    cd "$reference_dir" || exit 1
    check_reference
) & pid_ref=$!

pids=($pid_ref)
    launch ccomp check_ccomp
    pids+=($LAST_PID)

launch sanity_clang check_sanity_clang
pids+=($LAST_PID)
launch sanity_gcc check_sanity_gcc
pids+=($LAST_PID)

wait_all "${pids[@]}"
pids=()

# If we are here, the reference output is ready.
REF_FILE="$reference_dir/out0.txt"


# ------------------------------------------------------------------------------
# Phase 2: the checks that need the reference output
# ------------------------------------------------------------------------------
pids=()
for cc in "${GOODCC[@]}"; do
    launch "good_cc_${cc// /-}" check_good_cc "$cc" "$REF_FILE"
    pids+=($LAST_PID)
done
for cc in "${BADCC1[@]}"; do
    launch "bad_cc_${cc// /-}" check_bad_cc1 "$cc"
    pids+=($LAST_PID)
done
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
