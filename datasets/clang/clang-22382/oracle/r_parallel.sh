#!/bin/bash
#
# Parallel variant of the clang-22382 oracle.
#
# Semantically equivalent to the canonical oracle/r.sh (byte-for-byte upstream
# perses benchmark script, sha256 63669ff55601ef774e1483ba0c31749c35220abc337a9e95fc0de92e808ffd0f):
# the same set of checks, the same exit-code contract (0 = the candidate still
# reproduces the defect, 1 = it does not, anything else = infrastructure
# failure). Only the *scheduling* differs: the independent compile stages run
# concurrently instead of one after another.
#
# Equivalence is verified by tools/check_oracle_equivalence.py, which replays a
# labelled candidate set through both scripts and requires identical verdicts.
# See docs/CONCURRENCY.md for the measurements behind the design.

set -u
ulimit -t 20
BADCC1=("clang-3.6.0 -O3")
BADCC2=()
BADCC3=()
MODE=-m64
GOODCC=("clang-7.1.0 -O0")
TIMEOUTCC=10
TIMEOUTEXE=2
TIMEOUTCCOMP=10
CFILE=small.c
CFLAG="-o t"
CLANGFC="clang-7.1.0 $MODE -O0 -Wall -fwrapv -ftrapv -fsanitize=undefined"

# bash 4.3 aborts on "${EMPTY_ARRAY[@]}" under `set -u`. BADCC2/BADCC3 are
# empty for this entry, so the expansions below use the "${arr[@]+"${arr[@]}"}"
# form, which stays safe when the array is empty.
BADCC1_L=(${BADCC1[@]+"${BADCC1[@]}"})
BADCC2_L=(${BADCC2[@]+"${BADCC2[@]}"})
BADCC3_L=(${BADCC3[@]+"${BADCC3[@]}"})
GOODCC_L=(${GOODCC[@]+"${GOODCC[@]}"})

WORK_DIR=$(pwd)
CFILE_ABS="$WORK_DIR/$CFILE"
TMP_ROOT=$(mktemp -d /tmp/parallel_r.XXXXXX)
PIDS=()
CLEANED=0

cleanup() {
  if [ "$CLEANED" -eq 1 ]; then
    return
  fi
  CLEANED=1
  for pid in "${PIDS[@]:-}"; do
    kill "$pid" 2>/dev/null || true
  done
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

# Run one stage in its own scratch directory, in the background.
#   launch <label> <function> [args...]
launch() {
  local label="$1"
  shift
  local dir="$TMP_ROOT/$label"
  mkdir -p "$dir"
  (
    cp "$CFILE_ABS" "$dir/" || exit 1
    cd "$dir" || exit 1
    "$@"
  ) &
  PIDS+=("$!")
}

# Wait for all launched stages. The first failure decides the verdict.
wait_all() {
  local pid
  local failed=0
  for pid in "${PIDS[@]:-}"; do
    if ! wait "$pid"; then
      failed=1
    fi
  done
  PIDS=()
  return $failed
}

#################################################################################
# Stage functions. Each one runs in its own directory; the canonical script's
# "rm -f out*.txt" bookkeeping is replaced by directory isolation.
#################################################################################

stage_sanity_clang() {
  timeout -s 9 $TIMEOUTCC clang-7.1.0 -pedantic -Wall -Wsystem-headers -O0 -c $CFILE > out.txt 2>&1 \
    && ! grep 'conversions than data arguments' out.txt \
    && ! grep 'incompatible redeclaration' out.txt \
    && ! grep 'ordered comparison between pointer' out.txt \
    && ! grep 'eliding middle term' out.txt \
    && ! grep 'end of non-void function' out.txt \
    && ! grep 'invalid in C99' out.txt \
    && ! grep 'specifies type' out.txt \
    && ! grep 'should return a value' out.txt \
    && ! grep 'incompatible pointer to' out.txt \
    && ! grep 'incompatible integer to' out.txt \
    && ! grep 'type specifier missing' out.txt
}

stage_sanity_gcc() {
  timeout -s 9 $TIMEOUTCC gcc-7.1.0 -Wall -Wextra -Wsystem-headers -O0 $CFILE > outa.txt 2>&1 \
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
    && ! grep 'excess elements in struct initializer' outa.txt \
    && ! grep 'return type of \‘main\’ is not \‘int\’' outa.txt \
    && ! grep 'comparison between pointer and integer' outa.txt
}

# Produces the reference output (out0.txt) and the executable used by the
# good-cc comparison.
stage_reference() {
  timeout -s 9 $TIMEOUTCC $CLANGFC $CFLAG $MODE $CFILE >&/dev/null || return 1
  (timeout -s 9 $TIMEOUTEXE ./t > out0.txt 2>&1) >&/dev/null
  local ret=$?
  if [ $ret != 0 ]; then
    return 1
  fi
  if grep -q "runtime error" out0.txt; then
    return 1
  fi
  return 0
}

stage_good_cc() {
  local cc="$1"
  local ref_file="$2"
  timeout -s 9 $TIMEOUTCC $cc $CFLAG $MODE $CFILE >&/dev/null || return 1
  timeout -s 9 $TIMEOUTEXE ./t > out1.txt 2>&1
  local ret=$?
  if [ $ret != 0 ]; then
    return 1
  fi
  diff -q "$ref_file" out1.txt > /dev/null
}

stage_bad_cc_ice() {
  local cc="$1"
  timeout -s 9 $TIMEOUTCC $cc $CFLAG $MODE $CFILE > out2.txt 2>&1
  if ! grep 'internal compiler error' out2.txt \
    && ! grep 'PLEASE ATTACH THE FOLLOWING FILES TO THE BUG REPORT' out2.txt; then
    return 1
  fi
  return 0
}

stage_bad_cc_exec() {
  local cc="$1"
  timeout -s 9 $TIMEOUTCC $cc $CFLAG $MODE $CFILE >&/dev/null || return 1
  (timeout -s 9 $TIMEOUTEXE ./t > out2.txt 2>&1) >&/dev/null
  local ret=$?
  if [ $ret -ne 137 ]; then
    return 1
  fi
  return 0
}

stage_bad_cc_output() {
  local cc="$1"
  local ref_file="$2"
  timeout -s 9 $TIMEOUTCC $cc $CFLAG $MODE $CFILE >&/dev/null || return 1
  (timeout -s 9 $TIMEOUTEXE ./t > out2.txt 2>&1) >&/dev/null
  local ret=$?
  if [ $ret != 0 ]; then
    return 1
  fi
  if diff -q "$ref_file" out2.txt > /dev/null; then
    return 1
  fi
  return 0
}

#################################################################################
# Phase 1: stages that do not need the reference output.
#################################################################################

launch sanity_clang stage_sanity_clang
launch sanity_gcc   stage_sanity_gcc
launch reference    stage_reference
for cc in ${BADCC1_L[@]+"${BADCC1_L[@]}"}; do
  launch "bad1_${cc// /-}" stage_bad_cc_ice "$cc"
done

sanity_clang_pid=${PIDS[0]}
sanity_gcc_pid=${PIDS[1]}
reference_pid=${PIDS[2]}
bad_pids=("${PIDS[@]:3}")

# The reference output must exist before the comparison stages can run.
if ! wait "$reference_pid"; then
  exit 1
fi
if [ ! -f "$TMP_ROOT/reference/out0.txt" ]; then
  exit 1
fi

if ! wait "$sanity_clang_pid" || ! wait "$sanity_gcc_pid"; then
  exit 1
fi
for pid in "${bad_pids[@]:-}"; do
  if ! wait "$pid"; then
    exit 1
  fi
done

#################################################################################
# Phase 2: stages that compare against the reference output.
#################################################################################

REF_FILE="$TMP_ROOT/reference/out0.txt"
PIDS=()
for cc in ${GOODCC_L[@]+"${GOODCC_L[@]}"}; do
  launch "good_${cc// /-}" stage_good_cc "$cc" "$REF_FILE"
done
for cc in ${BADCC2_L[@]+"${BADCC2_L[@]}"}; do
  launch "bad2_${cc// /-}" stage_bad_cc_exec "$cc"
done
for cc in ${BADCC3_L[@]+"${BADCC3_L[@]}"}; do
  launch "bad3_${cc// /-}" stage_bad_cc_output "$cc" "$REF_FILE"
done

if ! wait_all; then
  exit 1
fi

# Everything passed.
exit 0
