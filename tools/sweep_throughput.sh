#!/usr/bin/env bash
# Sweep the two knobs that decide the throughput ceiling:
#   PREDICT_CPUS  cpu limit per container (each oracle stage is single-threaded)
#   PREDICT_JOBS  concurrent candidates
#
# Both execution models are swept so the winner is measured, not assumed.
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENTRY=clang-22382
NUM=${1:-400}
MODES=${2:-"docker-run pool"}
CPUS_LIST=${3:-"1 2"}
JOBS_LIST=${4:-"8 16 24 32"}

mapfile -t CANDS < <(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1 | xargs -I{} find {} -maxdepth 1 -name '*.c' | sort | head -n "$NUM")
echo "candidates: ${#CANDS[@]}"

for mode in $MODES; do
  for cpus in $CPUS_LIST; do
    for jobs in $JOBS_LIST; do
      start=$(date +%s%N)
      out=$(PREDICT_MODE="$mode" PREDICT_CPUS="$cpus" PREDICT_JOBS="$jobs" \
            "$REPO_ROOT/predict.sh" "$ENTRY" "${CANDS[@]}")
      end=$(date +%s%N)
      printf '%s' "$out" | MODE="$mode" CPUS="$cpus" JOBS="$jobs" START="$start" END="$end" python3 -c "
import os, sys, json
rows = [json.loads(l) for l in sys.stdin if l.strip()]
pres = sum(1 for r in rows if r['verdict'] == 'preserved')
wall = (int(os.environ['END']) - int(os.environ['START'])) / 1e9
print(f\"mode={os.environ['MODE']:<10} cpus={os.environ['CPUS']:<2} jobs={os.environ['JOBS']:<3} n={len(rows)} preserved={pres} wall={wall:.2f}s rate={len(rows)/wall:.2f} cand/s\")"
    done
  done
done
