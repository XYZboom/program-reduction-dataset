#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry kotlin-78819.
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
# The oracle is the defect-signature check of this entry, embedded below and
# written to r.sh inside the container.  Its exit-code meaning is unchanged:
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
# The body below is the oracle script of kotlin-78819.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/usr/bin/env bash
# Oracle for dataset entry kotlin-78819.
#
# The candidate is an IR program (JSON) of the cross-language fuzzer CLF.  The
# oracle prints it to source files with the pinned CLF IR printer, compiles the
# sources with the pinned compiler(s) and checks the normalized defect
# signature (regular expressions, no program identifiers).  Exit codes:
# 0 = the candidate still triggers this defect; 1 = it does not;
# 125 = the check could not be carried out.
set -u

CANDIDATE="candidate.json"
FAMILY="kotlin"
PRINT_LANG="kotlin"
KIND="kotlin-differential"
PRIMARY_LANG_VERSION="2.0"
OTHER_LANG_VERSION="1.9"
EXPECT_OTHER_CLEAN="1"

JAVA=/usr/lib/jvm/java-17-openjdk-amd64/bin/java
[ -x "$JAVA" ] || JAVA=$(command -v java || true)
JAVAC=/usr/lib/jvm/java-17-openjdk-amd64/bin/javac
[ -x "$JAVAC" ] || JAVAC=$(command -v javac || true)
CLF_HOME=${CLF_HOME:-/opt/clf}

if [ -z "$JAVA" ] || [ ! -d "$CLF_HOME/lib" ] || [ ! -f "$CLF_HOME/clf-print.jar" ]; then
  echo "clf oracle: toolchain is missing" >&2
  exit 125
fi
if [ ! -f "$CANDIDATE" ]; then
  echo "clf oracle: missing $CANDIDATE" >&2
  exit 125
fi

TMP=$(mktemp -d) || exit 125
cleanup() { rm -rf "$TMP"; }
trap cleanup EXIT

"$JAVA" -cp "$CLF_HOME/clf-print.jar:$CLF_HOME/lib/*" ClfPrintKt \
  "$PRINT_LANG" "$CANDIDATE" "$TMP/src" >"$TMP/print.out" 2>"$TMP/print.err"
if [ $? -ne 0 ]; then
  # A candidate that is not a valid IR program is not interesting.
  cat "$TMP/print.err" >&2
  exit 1
fi

match_signature() {
  local out="$1"
  if printf '%s' "$out" | grep -Eq -- 'is not abstract and does not implement abstract member:'; then return 0; fi
  if printf '%s' "$out" | grep -Eq -- 'is not abstract and does not implement abstract members:'; then return 0; fi
  if printf '%s' "$out" | grep -Eq -- 'is not abstract and does not implement abstract base class member:'; then return 0; fi
  return 1
}

has_error() {
  printf '%s' "$1" | grep -Eq 'error:'
}

compile_kotlin() {
  local ver="$1" outdir="$2"
  mkdir -p "$outdir"
  local -a FILES
  mapfile -t FILES < <(find "$TMP/src" -type f \( -name '*.kt' -o -name '*.java' \) ! -path '*/org/*' | sort)
  [ "${#FILES[@]}" -gt 0 ] || return 0
  "$JAVA" -cp "$CLF_HOME/lib/*" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler \
    -language-version "$ver" -api-version "$ver" -jvm-target 1.8 -no-stdlib -no-reflect \
    -classpath "$CLF_HOME/lib/kotlin-stdlib-2.2.21.jar:$CLF_HOME/lib/annotations-23.0.0.jar" \
    -d "$outdir" "${FILES[@]}" 2>&1
}

case "$KIND" in
  kotlin-differential)
    OUT_PRIMARY=$(compile_kotlin "$PRIMARY_LANG_VERSION" "$TMP/classes-primary")
    OUT_OTHER=$(compile_kotlin "$OTHER_LANG_VERSION" "$TMP/classes-other")
    if match_signature "$OUT_PRIMARY"; then
      if [ "$EXPECT_OTHER_CLEAN" = "1" ] && has_error "$OUT_OTHER"; then
        exit 1
      fi
      exit 0
    fi
    exit 1
    ;;
  single-target)
    mkdir -p "$TMP/classes"
    case "$FAMILY" in
      groovy)
        mapfile -t FILES < <(find "$TMP/src" -type f \( -name '*.groovy' -o -name '*.java' \) ! -path '*/org/*' | sort)
        [ "${#FILES[@]}" -gt 0 ] || exit 1
        OUT=$("$JAVA" -cp "$CLF_HOME/groovy/groovy-4.0.24.jar:$CLF_HOME/lib/annotations-23.0.0.jar" \
          org.codehaus.groovy.tools.FileSystemCompiler -d "$TMP/classes" "${FILES[@]}" 2>&1)
        ;;
      scala)
        mapfile -t FILES < <(find "$TMP/src" -type f \( -name '*.scala' -o -name '*.java' \) ! -path '*/org/*' | sort)
        [ "${#FILES[@]}" -gt 0 ] || exit 1
        SCALA_CP="$CLF_HOME/scala/scala-compiler-2.13.15.jar:$CLF_HOME/scala/scala-library-2.13.15.jar:$CLF_HOME/scala/scala-reflect-2.13.15.jar"
        OUT=$("$JAVA" -cp "$SCALA_CP" scala.tools.nsc.Main -d "$TMP/classes" \
          -classpath "$CLF_HOME/lib/annotations-23.0.0.jar:$CLF_HOME/scala/scala-library-2.13.15.jar" \
          "${FILES[@]}" 2>&1)
        ;;
      *)
        echo "clf oracle: unknown single-target family $FAMILY" >&2
        exit 125
        ;;
    esac
    if match_signature "$OUT"; then exit 0; fi
    exit 1
    ;;
  javac-two-step)
    mkdir -p "$TMP/ann" "$TMP/classes"
    ANN_CP="$CLF_HOME/lib/annotations-23.0.0.jar"
    if [ -d "$TMP/src/org/jetbrains/annotations" ]; then
      "$JAVAC" -d "$TMP/ann" "$TMP"/src/org/jetbrains/annotations/*.java >/dev/null 2>&1 || true
      ANN_CP="$TMP/ann"
    fi
    mapfile -t KTS < <(find "$TMP/src" -type f -name '*.kt' ! -path '*/org/*' | sort)
    mapfile -t JAVAS < <(find "$TMP/src" -type f -name '*.java' ! -path '*/org/*' | sort)
    [ "${#JAVAS[@]}" -gt 0 ] || exit 1
    "$JAVA" -cp "$CLF_HOME/lib/*" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler \
      -language-version 2.0 -api-version 2.0 -jvm-target 1.8 -no-stdlib -no-reflect \
      -classpath "$CLF_HOME/lib/kotlin-stdlib-2.2.21.jar:$ANN_CP" \
      -d "$TMP/classes" "${KTS[@]}" "${JAVAS[@]}" >"$TMP/k2.out" 2>&1 || true
    OUT=$(LC_ALL=C LANG=C "$JAVAC" -source 8 -target 8 -d "$TMP/classes" \
      -cp "$TMP/classes:$ANN_CP" "${JAVAS[@]}" 2>&1)
    if match_signature "$OUT"; then exit 0; fi
    exit 1
    ;;
  *)
    echo "clf oracle: unknown checker kind $KIND" >&2
    exit 125
    ;;
esac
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
  cp "$candidate" "$pool_dir/candidate.json" || return 125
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
  cp "$candidate" "$dir/candidate.json" || return 125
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
