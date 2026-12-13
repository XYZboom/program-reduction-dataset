#!/usr/bin/env bash
# Compare the per-candidate latency of the canonical oracle and its parallel variant.
# Both are driven through predict.sh with the same candidate set and job count.
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENTRY=clang-22382
REPS=${1:-30}
JOBS=${2:-10}

mapfile -t CANDS < <(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1 | xargs -I{} find {} -maxdepth 1 -name '*.c' | sort | head -n "$REPS")

for oracle in oracle/r.sh oracle/r_parallel.sh; do
  start=$(date +%s%N)
  PREDICT_ORACLE="$oracle" PREDICT_JOBS="$JOBS" "$REPO_ROOT/predict.sh" "$ENTRY" "${CANDS[@]}" >/dev/null 2>&1
  end=$(date +%s%N)
  python3 -c "
n=${#CANDS[@]}
wall=($end-$start)/1e9
print(f'$oracle  n={n} jobs=$JOBS wall={wall:.2f}s  per-candidate={wall/n*1000:.0f}ms')"
done
