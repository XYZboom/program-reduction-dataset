#!/usr/bin/env bash
# Compare the two execution models of predict.sh:
#   PREDICT_MODE=docker-run   fresh container per candidate
#   PREDICT_MODE=pool         long-lived containers, one exec per candidate
#
# Both must produce identical verdicts; only the wall clock may differ.
# Only the verdict fields are compared: elapsed time and work dir differ by
# construction.
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENTRY=clang-22382
NUM=${1:-300}
JOBS_LIST=${2:-"8 16 24"}

mapfile -t CANDS < <(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1 | xargs -I{} find {} -maxdepth 1 -name '*.c' | sort | head -n "$NUM")
echo "candidates: ${#CANDS[@]}"

run_mode() {
  local mode="$1" jobs="$2"
  local start end out
  start=$(date +%s%N)
  out=$(PREDICT_MODE="$mode" PREDICT_JOBS="$jobs" "$REPO_ROOT/predict.sh" "$ENTRY" "${CANDS[@]}")
  end=$(date +%s%N)
  printf '%s' "$out" | MODE="$mode" JOBS="$jobs" START="$start" END="$end" python3 -c "
import os, sys, json
rows = [json.loads(l) for l in sys.stdin if l.strip()]
pres = sum(1 for r in rows if r['verdict'] == 'preserved')
bad = sum(1 for r in rows if r['verdict'] not in ('preserved', 'invalid_or_early_exit'))
wall = (int(os.environ['END']) - int(os.environ['START'])) / 1e9
print(f\"   mode={os.environ['MODE']:<10} jobs={os.environ['JOBS']:<3} n={len(rows)} preserved={pres} infra={bad} wall={wall:.2f}s rate={len(rows)/wall:.2f} cand/s\")"
  printf '%s' "$out" | python3 -c "
import sys, json
rows = [json.loads(l) for l in sys.stdin if l.strip()]
for r in rows:
    print(r['candidate_sha256'], r['verdict'], r['harness_exit_code'])
" | sort > "/tmp/predict-cmp-$mode-$jobs.txt"
}

for jobs in $JOBS_LIST; do
  run_mode docker-run "$jobs"
  run_mode pool "$jobs"
done

echo "### verdict agreement between the two modes"
for jobs in $JOBS_LIST; do
  if diff -q "/tmp/predict-cmp-docker-run-$jobs.txt" "/tmp/predict-cmp-pool-$jobs.txt" >/dev/null; then
    echo "   jobs=$jobs: identical verdicts"
  else
    echo "   jobs=$jobs: DIFFER"
    diff "/tmp/predict-cmp-docker-run-$jobs.txt" "/tmp/predict-cmp-pool-$jobs.txt" | head -10
  fi
done
