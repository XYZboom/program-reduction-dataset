#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry clang-55798.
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
#                                       # (multi-file entries: one candidate project)
#     ./predict.sh                      # the entry's own seed input tree
#
# A single-file entry's input/ holds one file.  A multi-file entry's input/
# holds the project tree.  input.reduction_targets is the authoritative list of
# files subject to reduction: when it has one entry a single-file candidate may
# replace that file; when it has multiple joint targets a candidate must be a
# directory overlaying the input tree.
#
# This directory is self-contained: copy it anywhere and it still works.
#
# Environment
# -----------
#     PREDICT_JOBS        candidates judged concurrently (default 1)
#     PREDICT_IMAGE       docker image (default: the one in metadata.json)
#     PREDICT_CPUS        cpu limit per container (default 2)
#     PREDICT_MEMORY      memory limit per container (default 2g)
#     PREDICT_TIMEOUT     per-candidate timeout in seconds (default 240)
#     PREDICT_WORKDIR     scratch root (default: a fresh temporary directory)
#     PREDICT_OUTPUT      also write the JSONL results to this file
#
# The oracle is derived from https://github.com/llvm/llvm-project/issues/55798 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 1804d1e1c34d27a527a1361c3e362a227abdc6bb0097548635e5dcb5c0c57942),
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
PREDICT_TIMEOUT=${PREDICT_TIMEOUT:-240}
POOL_STATE=${PREDICT_POOL_STATE:-$ENTRY_DIR/.docker-pool.state}
POOL_HOST_DIR=${PREDICT_POOL_DIR:-$ENTRY_DIR/.docker-pool}

# Every candidate gets a directory whose name is unique across processes, not
# only within one call: two concurrent predict.sh calls must never write their
# candidates into the same directory of the pool container.
RUN_ID="$$-$(date +%s%N)"

#################################################################################
# The oracle half. Runs inside the container, on the candidate file.
#
# The body below is the oracle script of clang-55798; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/usr/bin/env bash
if [ "${PREDICT_NO_ASLR:-0}" != "1" ]; then
  exec env PREDICT_NO_ASLR=1 /usr/bin/setarch "$(uname -m)" -R /bin/bash "$0" "$@"
fi
# Strict oracle for clang#55798 (compile-hang): OpenTTD settings table on 32-bit ARM.
# bad:  clang++-18 --target=armv7a-linux-gnueabihf -O1 hangs (>60s timeout, rc 124)
# good: clang++-19 same flags completes in a few seconds; clang++-18 -O0 completes <1s
# Image: program-reduction/toolchain-c-cpp:2026-new
set -u
ulimit -c 0
here=$(cd "$(dirname "$0")" && pwd)
seed=${1:-${SEED:-$here/seed}}
[ -e "$seed" ] || exit 1
if [ -f "$seed" ]; then seed=$(dirname "$seed"); fi
[ -d "$seed" ] || exit 1
# Locate the original project root from any path inside it.
while [ "$seed" != "/" ] && [ ! -f "$seed/src/settings.cpp" ]; do seed=$(dirname "$seed"); done
[ -f "$seed/src/settings.cpp" ] || exit 1
# Require the original multi-file OpenTTD include layout (reject empty/partial/other candidates).
for f in src/table/settings.h src/table/strings.h src/saveload/saveload.h \
         src/settings_type.h src/settings_internal.h src/stdafx.h \
         src/strings_type.h src/town_type.h src/zoom_type.h; do
    [ -f "$seed/$f" ] || exit 1
done
# Reject preprocessed/rewrite-includes expansion.
if grep -qE '^# 1 "' "$seed/src/settings.cpp" "$seed/src/table/settings.h"; then exit 1; fi
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
cd "$seed/src" || exit 1
FLAGS=(--target=armv7a-linux-gnueabihf -O1 -I. -Wno-undefined-internal -c settings.cpp)
cat > "$tmp/gdbsample.py" <<'GDBPY'
import gdb, threading, time, os, re
OUT = os.environ["STACKLOG"]
INTERVAL = float(os.environ.get("SAMPLE_INTERVAL", "1"))
DEADLINE = float(os.environ.get("SAMPLE_TIMEOUT", "20"))
def match(text):
    return "llvm::SelectionDAGISel::CodeGenAndEmitDAG" in text and "llvm::SelectionDAG::Combine" in text
log = open(OUT, "a")
log.write("=== SAMPLE_BEGIN ===\n")
gdb.execute("set pagination off")
gdb.execute("set confirm off")
log.flush()
start = time.monotonic()
first = True
samples = 0
consecutive = 0
confirmed = False
inf = None
while True:
    if time.monotonic() - start >= DEADLINE:
        break
    cancel = threading.Event()
    def wake(cancel=cancel):
        if not cancel.wait(INTERVAL):
            gdb.post_event(lambda: gdb.execute("interrupt"))
    wake_thread = threading.Thread(target=wake, daemon=True)
    wake_thread.start()
    try:
        gdb.execute("run" if first else "continue")
    except gdb.error as e:
        cancel.set()
        log.write("=== GDB_ERROR %s ===\n" % e)
        break
    cancel.set()
    wake_thread.join(timeout=2.0)
    first = False
    inf = gdb.selected_inferior()
    if inf.pid == 0:
        log.write("=== EXITED ===\n")
        break
    try:
        text = gdb.execute("thread apply all bt 30", to_string=True)
    except gdb.error as e:
        text = "ERROR %s" % e
    samples += 1
    log.write("=== SAMPLE %d elapsed=%.2f ===\n" % (samples, time.monotonic() - start))
    log.write(text)
    log.flush()
    if match(text):
        consecutive += 1
        if consecutive >= 2:
            confirmed = True
            break
    else:
        consecutive = 0
if inf is not None and inf.pid != 0:
    try:
        gdb.execute("kill")
    except gdb.error:
        pass
log.write("=== GDB_SAMPLES %d CONSECUTIVE %d CONFIRMED %d ===\n" % (samples, consecutive, int(confirmed)))
log.close()
GDBPY

# Reference: same source/flags on clang-19 completes quickly; run it
# concurrently with the 8 s gdb stack inspection of the hung clang-18.
( LC_ALL=C timeout 30 clang++-19 "${FLAGS[@]}" -o "$tmp/good.o" >"$tmp/good.log" 2>&1; echo $? >"$tmp/good.rc" ) &
good_pid=$!
# Bug: clang-18 hangs at -O1 for armv7; sample the live stack continuously
# until two consecutive samples match the SelectionDAG frames (or timeout).
STACKLOG="$tmp/stack.log" SAMPLE_INTERVAL=0.5 SAMPLE_TIMEOUT=20 timeout 30 gdb -q -batch \
  -ex "python exec(open('$tmp/gdbsample.py').read())" \
  --args clang++-18 "${FLAGS[@]}" -o "$tmp/bad.o" >"$tmp/stack.log" 2>&1
grep -Fq 'CONFIRMED 1' "$tmp/stack.log" || { wait "$good_pid" 2>/dev/null; exit 1; }
grep -Fq 'llvm::SelectionDAGISel::CodeGenAndEmitDAG' "$tmp/stack.log" || { wait "$good_pid" 2>/dev/null; exit 1; }
grep -Fq 'llvm::SelectionDAG::Combine' "$tmp/stack.log" || { wait "$good_pid" 2>/dev/null; exit 1; }
[ ! -s "$tmp/bad.o" ] || { wait "$good_pid" 2>/dev/null; exit 1; }
wait "$good_pid"
rc=$(cat "$tmp/good.rc")
[ "$rc" -eq 0 ] || exit 1
[ -s "$tmp/good.o" ] || exit 1
# Reference: same compiler at -O0 completes quickly.
LC_ALL=C timeout 15 clang++-18 --target=armv7a-linux-gnueabihf -O0 -I. \
    -Wno-undefined-internal -c settings.cpp -o "$tmp/o0.o" >"$tmp/o0.log" 2>&1
rc=$?
[ "$rc" -eq 0 ] || exit 1
[ -s "$tmp/o0.o" ] || exit 1
exit 0
PREDICT_ORACLE_EOF
  bash r.sh seed/src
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

# input.reduction_targets is the authoritative list of reduced files.  The
# list has one entry for a single-file candidate; multiple entries are joint
# reduction targets and require a candidate directory overlay.
mapfile -t REDUCTION_TARGETS < <(
  awk '
    /"reduction_targets"[[:space:]]*:/ { in_targets=1; next }
    in_targets && /\]/ { exit }
    in_targets {
      line=$0
      sub(/^[[:space:]]*"/, "", line)
      sub(/"[[:space:]]*,?[[:space:]]*$/, "", line)
      if (length(line)) print line
    }
  ' "$META"
)
TARGET_COUNT=${#REDUCTION_TARGETS[@]}
TARGET=""
[ "$TARGET_COUNT" -eq 1 ] && TARGET=${REDUCTION_TARGETS[0]}
TARGET_REL=""
case "$TARGET" in
  input/*) TARGET_REL=${TARGET#input/} ;;
  "") ;;
  /*) ;;
  *) TARGET_REL="$TARGET" ;;
esac

# An entry is multi-file when input/ is a project tree rather than a single
# file.  For those entries a directory argument is a candidate project rather
# than a batch of files.
MULTI_FILE=0
if [ -d "$ENTRY_DIR/input" ]; then
  top_count=$(find "$ENTRY_DIR/input" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')
  [ "$top_count" -gt 1 ] && MULTI_FILE=1
  [ -n "$(find "$ENTRY_DIR/input" -mindepth 1 -maxdepth 1 -type d | head -1)" ] && MULTI_FILE=1
fi

# ---------------------------------------------------------------- candidates
CANDIDATES=()
if [ "$#" -eq 0 ]; then
  if [ -d "$ENTRY_DIR/input" ]; then
    if [ "$MULTI_FILE" -eq 0 ]; then
      while IFS= read -r file; do
        CANDIDATES+=("$file")
      done < <(find "$ENTRY_DIR/input" -maxdepth 1 -type f | sort)
    else
      CANDIDATES+=("$ENTRY_DIR/input")
    fi
  fi
  if [ "${#CANDIDATES[@]}" -eq 0 ]; then
    echo "predict.sh: no candidates given and no input/ directory" >&2
    exit 125
  fi
else
  for arg in "$@"; do
    if [ -d "$arg" ] && [ "$MULTI_FILE" -eq 0 ]; then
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

# Materialise one candidate in <dest>: every seed file/directory of input/ is
# copied first, then the candidate overlays the project tree (or, for a
# single-target entry only, replaces that one file).  The oracle therefore
# always runs in a directory containing all seed/support files and the
# candidate sources.
prepare_candidate() {
  local candidate="$1"
  local dest="$2"
  if [ -d "$ENTRY_DIR/input" ]; then
    cp -a "$ENTRY_DIR/input/." "$dest/" || return 125
  fi
  if [ -d "$candidate" ]; then
    local overlay="$dest"
    if [ "$TARGET_COUNT" -eq 1 ] && [ -n "$TARGET_REL" ]; then
      local target_dir target_base
      target_dir=$(dirname "$TARGET_REL")
      target_base=$(basename "$TARGET_REL")
      if [ "$target_dir" != "." ] && [ ! -e "$candidate/$TARGET_REL" ] \
          && [ -e "$candidate/$target_base" ]; then
        overlay="$dest/$target_dir"
      fi
    fi
    mkdir -p "$overlay" || return 125
    cp -a "$candidate/." "$overlay/" || return 125
  else
    if [ "$TARGET_COUNT" -ne 1 ] || [ -z "$TARGET_REL" ]; then
      echo "predict.sh: entry has $TARGET_COUNT joint reduction targets; pass a candidate directory" >&2
      return 125
    fi
    local target="$dest/$TARGET_REL"
    mkdir -p "$(dirname "$target")" || return 125
    cp -f "$candidate" "$target" || return 125
  fi
}

candidate_digest() {
  local candidate="$1"
  if [ -d "$candidate" ]; then
    ( cd "$candidate" && find . -type f -print0 | sort -z | xargs -0 sha256sum 2>/dev/null | sha256sum | cut -d' ' -f1 )
  else
    sha256sum "$candidate" | cut -d' ' -f1
  fi
}

judge_in_pool() {
  local candidate="$1"
  local label="$2"
  local container="$3"
  local dir="$WORKDIR/$label"
  local pool_dir="$POOL_HOST_DIR/$label"
  mkdir -p "$dir" "$pool_dir"
  prepare_candidate "$candidate" "$pool_dir" || return 125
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
  prepare_candidate "$candidate" "$dir" || return 125
  cp "$ENTRY_DIR/predict.sh" "$dir/predict.sh" || return 125

  local container="predict-${label}-$$"
  local start end code
  start=$(date +%s%N)
  code=125
  if timeout "$PREDICT_TIMEOUT" docker run --rm --name "$container" --network none --security-opt seccomp=unconfined \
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
    "$(candidate_digest "$candidate")" \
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
