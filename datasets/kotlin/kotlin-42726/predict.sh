#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry kotlin-42726.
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
#     ./predict.sh                      # the entry's own primary input program
#
# A single-file entry's input/ holds one primary file.  A multi-file entry's
# input/ holds the primary file plus support files/directories (metadata
# input.primary / input.files).  Each candidate is materialised in a directory
# containing the whole input tree, with the candidate primary replacing
# input.primary (or a candidate directory overlaying the tree), so the oracle
# can compile the project.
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
# The oracle is derived from https://youtrack.jetbrains.com/issue/KT-42726 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 7e5605e62a2c72c74710c24e2dd3e1a9afb15ee92d810367b08edb52a3dac590),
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
PREDICT_MEMORY=${PREDICT_MEMORY:-4g}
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
# The body below is the oracle script of kotlin-42726; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/usr/bin/env bash
# Strict compile-hang oracle for Kotlin YouTrack KT-42726 (Gradle/Android/Compose/serialization).
# Seed: unmodified test.zip real Android Gradle project (AGP 4.2.0-alpha13, Kotlin 1.4.10,
# Compose compiler 1.0.0-alpha05, kotlinx-serialization plugin 1.4.10, Gradle 6.7, JDK 8).
# Bad: :app:compileDebugKotlin never completes; live jstack of the Kotlin compile daemon
# shows a RUNNABLE loop in ComposeIrGenerationExtensionKt.getAllUnbound ->
# generateSymbols -> ComposeIrGenerationExtension.generate -> JvmBackendFacade.
# Control (same tree without kotlin("plugin.serialization")) builds successfully offline.
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
arg="${1:-$DIR/seed}"
[ -e "$arg" ] || exit 1
if [ -f "$arg" ]; then SEED="$(dirname "$(readlink -f "$arg")")"; else SEED="$(cd "$arg" && pwd)"; fi
while [ "$SEED" != "/" ] && [ ! -f "$SEED/gradlew" ]; do SEED="$(dirname "$SEED")"; done
[ -f "$SEED/gradlew" ] || exit 1
SDK="${ANDROID_SDK_ROOT:-/opt/android-sdk}"
GH="${GRADLE_USER_HOME:-/opt/gradle-home}"
JH=/usr/lib/jvm/java-8-openjdk-amd64
[ -f "$SEED/gradlew" ] || exit 1
[ -d "$SDK/platforms/android-30" ] || exit 1
[ -x "$JH/bin/jstack" ] || exit 1
TMP="$(mktemp -d "${TMPDIR:-/tmp}/kt42726.XXXXXX")"
mkdir -p "$TMP/home/.android"
export HOME="$TMP/home"
export ANDROID_USER_HOME="$TMP/home/.android"
cleanup() {
  pkill -9 -f "kt42726\.XXXXXX" 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT
cp -a "$SEED/." "$TMP/bad"
sed -i "s|sdk.dir=.*|sdk.dir=$SDK|" "$TMP/bad/local.properties"
chmod +x "$TMP/bad/gradlew"
cd "$TMP/bad"
JAVA_HOME="$JH" GRADLE_USER_HOME="$GH" \
  ./gradlew --no-daemon --offline :app:compileDebugKotlin --console=plain >"$TMP/bad.log" 2>&1 &
WRAP=$!
KD=""
for i in $(seq 1 120); do
  if ! kill -0 "$WRAP" 2>/dev/null; then
    echo "build exited before hang check"; tail -20 "$TMP/bad.log"; exit 1
  fi
  if grep -q "BUILD SUCCESSFUL" "$TMP/bad.log"; then
    echo "unexpected build success"; exit 1
  fi
  KD=""
  for p in $(ps -eo pid,args | grep '[k]otlin-compiler-embeddable' | awk '{print $1}'); do KD="$p"; done
  [ -n "$KD" ] && break
  sleep 1
done
[ -n "$KD" ] || { echo "no Kotlin compile daemon found"; exit 1; }
sleep 5
if ! kill -0 "$WRAP" 2>/dev/null || grep -q "BUILD SUCCESSFUL" "$TMP/bad.log"; then
  echo "build exited before stack sample"; exit 1
fi
JSTACK="$(JAVA_HOME="$JH" "$JH/bin/jstack" "$KD" 2>&1)"
printf '%s\n' "$JSTACK" >"$TMP/jstack.txt"
printf '%s\n' "$JSTACK" | grep -Fq "androidx.compose.compiler.plugins.kotlin.ComposeIrGenerationExtensionKt.getAllUnbound" || exit 1
printf '%s\n' "$JSTACK" | grep -Fq "ComposeIrGenerationExtensionKt.generateSymbols" || exit 1
printf '%s\n' "$JSTACK" | grep -Fq "org.jetbrains.kotlin.backend.jvm.JvmBackendFacade" || exit 1
# ensure still in compile stage (not progressing to completion)
if grep -q "BUILD SUCCESSFUL" "$TMP/bad.log"; then exit 1; fi
# stop bad build
pkill -9 -f "$TMP/bad" 2>/dev/null || true
kill -9 "$WRAP" 2>/dev/null || true

# Good control: identical project with the serialization compiler plugin line removed.
cp -a "$SEED/." "$TMP/good"
sed -i "s|sdk.dir=.*|sdk.dir=$SDK|" "$TMP/good/local.properties"
sed -i '/kotlin("plugin.serialization")/d' "$TMP/good/app/build.gradle.kts"
chmod +x "$TMP/good/gradlew"
cd "$TMP/good"
if ! JAVA_HOME="$JH" GRADLE_USER_HOME="$GH" timeout 90 \
    ./gradlew --no-daemon --offline :app:compileDebugKotlin --console=plain >"$TMP/good.log" 2>&1; then
  echo "good control failed"; tail -20 "$TMP/good.log"; exit 1
fi
grep -q "BUILD SUCCESSFUL" "$TMP/good.log" || exit 1
echo "HANG_CONFIRMED ComposeIrGenerationExtensionKt.getAllUnbound + control BUILD SUCCESSFUL"
exit 0
PREDICT_ORACLE_EOF
  bash r.sh seed/app/src/main/java/ru/baibol/manager/MainActivity.kt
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

# The primary input file of the entry.  Its path is relative to input/; an
# entry with only one input file (the common case) keeps the old behaviour.
PRIMARY=$(read_meta primary)
case "$PRIMARY" in
  input/*) PRIMARY_REL=${PRIMARY#input/} ;;
  "")      PRIMARY_REL="seed/app/src/main/java/ru/baibol/manager/MainActivity.kt" ;;
  /*)      PRIMARY_REL="seed/app/src/main/java/ru/baibol/manager/MainActivity.kt" ;;
  *)       PRIMARY_REL="$PRIMARY" ;;
esac

# An entry is multi-file when input/ holds more than the primary file: extra
# top-level files, any directory, or a nested primary path.  For those entries
# a directory argument is a candidate project rather than a batch of files.
MULTI_FILE=0
if [ -d "$ENTRY_DIR/input" ]; then
  top_count=$(find "$ENTRY_DIR/input" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')
  [ "$top_count" -gt 1 ] && MULTI_FILE=1
  [ -n "$(find "$ENTRY_DIR/input" -mindepth 1 -maxdepth 1 -type d | head -1)" ] && MULTI_FILE=1
fi
case "$PRIMARY_REL" in */*) MULTI_FILE=1 ;; esac

# ---------------------------------------------------------------- candidates
CANDIDATES=()
if [ "$#" -eq 0 ]; then
  if [ -n "$PRIMARY" ] && [ -f "$ENTRY_DIR/$PRIMARY" ]; then
    CANDIDATES+=("$ENTRY_DIR/$PRIMARY")
  elif [ -d "$ENTRY_DIR/input" ]; then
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
# copied first, then the candidate replaces the primary file (or overlays the
# project directory).  The oracle therefore always runs in a directory that
# contains all seed files and the candidate primary.
prepare_candidate() {
  local candidate="$1"
  local dest="$2"
  if [ -d "$ENTRY_DIR/input" ]; then
    cp -a "$ENTRY_DIR/input/." "$dest/" || return 125
  fi
  if [ -d "$candidate" ]; then
    # A candidate directory is a project root.  If it mirrors input/ (it has
    # the primary path itself) overlay at the root; otherwise treat it as the
    # directory holding the primary file (its basename) and overlay there.
    local overlay="$dest"
    local primary_dir
    primary_dir=$(dirname "$PRIMARY_REL")
    local primary_base
    primary_base=$(basename "$PRIMARY_REL")
    if [ "$primary_dir" != "." ] && [ ! -e "$candidate/$PRIMARY_REL" ] \
        && [ -e "$candidate/$primary_base" ]; then
      overlay="$dest/$primary_dir"
    fi
    mkdir -p "$overlay" || return 125
    cp -a "$candidate/." "$overlay/" || return 125
  else
    local target="$dest/$PRIMARY_REL"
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
  if timeout "$PREDICT_TIMEOUT" docker run --rm --name "$container" --network none \
      --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
      --pids-limit 1024 --cap-drop ALL --security-opt no-new-privileges \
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
