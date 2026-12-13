#!/usr/bin/env bash
# Diagnose why PREDICT_MODE=pool stops scaling: compare total CPU time
# (user+sys) against wall clock for both execution models.
#
# Same CPU time + longer wall  => the run is waiting on something.
# More CPU time                => the mode burns extra CPU somewhere.
set -uo pipefail
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENTRY=clang-22382
NUM=${1:-400}
JOBS=${2:-32}

mapfile -t CANDS < <(find "$REPO_ROOT/datasets" -type d -path "*/$ENTRY/trajectory/candidates" | head -1 | xargs -I{} find {} -maxdepth 1 -name '*.c' | sort | head -n "$NUM")

for mode in docker-run pool; do
  out=/tmp/tv-$mode.txt
  /usr/bin/time -v -o "$out" env PREDICT_MODE="$mode" PREDICT_JOBS="$JOBS" \
    "$REPO_ROOT/predict.sh" "$ENTRY" "${CANDS[@]}" >/dev/null 2>&1
  python3 - "$out" "$mode" "$JOBS" <<'PY'
import re, sys
path, mode, jobs = sys.argv[1], sys.argv[2], sys.argv[3]
text = open(path).read()
def get(label):
    m = re.search(rf"{label}[^:]*:\s*([0-9.]+)", text)
    return float(m.group(1)) if m else float('nan')
wall = get('Elapsed \(wall clock\) time')
user = get('User time')
sysd = get('System time')
cpu = get('Percent of CPU this job got')
print(f"mode={mode:<10} jobs={jobs:<3} wall={wall:.2f}s user={user:.2f}s sys={sysd:.2f}s "
      f"cpu_total={user+sysd:.2f}s cpu%={cpu:.0f} parallelism={(user+sysd)/wall:.1f}x")
PY
done
