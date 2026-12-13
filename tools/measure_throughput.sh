#!/usr/bin/env bash
# Measure oracle throughput as a function of PREDICT_JOBS.
#
# Usage: bash tools/measure_throughput.sh [num_candidates] [jobs list]
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
NUM=${1:-200}
JOBS_LIST=${2:-"1 4 8 16 24 32"}
ENTRY=clang-22382
CAND_DIR=$(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1)

mapfile -t CANDS < <(find "$CAND_DIR" -maxdepth 1 -name '*.c' | sort | head -n "$NUM")
echo "candidates: ${#CANDS[@]}"

for jobs in $JOBS_LIST; do
  start=$(date +%s.%N)
  out=$(PREDICT_JOBS="$jobs" PREDICT_KEEP_WORK=1 "$REPO_ROOT/predict.sh" "$ENTRY" "${CANDS[@]}")
  end=$(date +%s.%N)
  wall=$(python3 -c "print(f'{$end - $start:.2f}')")
  n=$(printf '%s\n' "$out" | grep -c '"verdict"')
  preserved=$(printf '%s\n' "$out" | grep -c '"verdict":"preserved"')
  rate=$(python3 -c "print(f'{${#CANDS[@]} / $wall:.2f}')")
  printf 'jobs=%-3s n=%-5s preserved=%-5s wall=%8ss  rate=%8s cand/s\n' \
    "$jobs" "$n" "$preserved" "$wall" "$rate"
done
