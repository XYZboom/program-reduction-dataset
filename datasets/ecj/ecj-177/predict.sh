#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry ecj-177.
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
# The oracle is derived from https://github.com/eclipse-jdt/eclipse.jdt.core/issues/177 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 9e78a192726b8e04645098d5349411285086bb5298ff30e5432767262f66470e),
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
# The body below is the oracle script of ecj-177; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/bin/bash
set -u
CAND="${1:-$(dirname "$0")/seed.java}"
[ -f "$CAND" ] || exit 1
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
PKG=$(sed -n -E 's/^[[:space:]]*package[[:space:]]+([A-Za-z0-9_.]+)[[:space:]]*;.*/\1/p' "$CAND" | head -1)
TYPE=$(sed -n -E 's/^[[:space:]]*public[[:space:]]+((sealed|non-sealed|final|abstract)[[:space:]]+)*(class|interface|enum|record)[[:space:]]+([A-Za-z0-9_]+).*/\4/p' "$CAND" | head -1)
[ -n "$TYPE" ] || TYPE=$(sed -n -E 's/^[[:space:]]*((sealed|non-sealed|final|abstract)[[:space:]]+)*(class|interface|enum|record)[[:space:]]+([A-Za-z0-9_]+).*/\4/p' "$CAND" | head -1)
[ -n "$TYPE" ] || TYPE=Main
DIR="$TMP"
if [ -n "$PKG" ]; then DIR="$TMP/$(echo "$PKG" | tr . /)"; fi
mkdir -p "$DIR"
SRC="$DIR/$TYPE.java"
cp "$CAND" "$SRC"
mkdir -p "$TMP/outb" "$TMP/outg"
printf '%s' 'yv66vgAAAEEBPAoAAgADBwAEDAAFAAYBABBqYXZhL2xhbmcvT2JqZWN0AQAGPGluaXQ+AQADKClWCQAIAAkHAAoMAAsADAEAEGphdmEvbGFuZy9TeXN0ZW0BAANlcnIBABVMamF2YS9pby9QcmludFN0cmVhbTsIAA4BAD91c2FnZTogSmRpQ291bnRlciA8cG9ydD4gPHRocmVzaG9sZD4gPG1hcmtlcj4gPGNsYXNzOm1ldGhvZD4uLi4KABAAEQcAEgwAEwAUAQATamF2YS9pby9QcmludFN0cmVhbQEAB3ByaW50bG4BABUoTGphdmEvbGFuZy9TdHJpbmc7KVYKAAgAFgwAFwAYAQAEZXhpdAEABChJKVYKABoAGwcAHAwAHQAeAQARamF2YS9sYW5nL0ludGVnZXIBAAhwYXJzZUludAEAFShMamF2YS9sYW5nL1N0cmluZzspSQoAIAAhBwAiDAAjACQBAA5qYXZhL2xhbmcvTG9uZwEACXBhcnNlTG9uZwEAFShMamF2YS9sYW5nL1N0cmluZzspSgoAJgAnBwAoDAApACoBABBqYXZhL3V0aWwvQXJyYXlzAQAGYXNMaXN0AQAlKFtMamF2YS9sYW5nL09iamVjdDspTGphdmEvdXRpbC9MaXN0OwsALAAtBwAuDAAvADABAA5qYXZhL3V0aWwvTGlzdAEAB3N1Ykxpc3QBABQoSUkpTGphdmEvdXRpbC9MaXN0OwoAMgAzBwA0DAA1ADYBABVjb20vc3VuL2pkaS9Cb290c3RyYXABABV2aXJ0dWFsTWFjaGluZU1hbmFnZXIBACUoKUxjb20vc3VuL2pkaS9WaXJ0dWFsTWFjaGluZU1hbmFnZXI7CwA4ADkHADoMADsAPAEAIWNvbS9zdW4vamRpL1ZpcnR1YWxNYWNoaW5lTWFuYWdlcgEAE2F0dGFjaGluZ0Nvbm5lY3RvcnMBABIoKUxqYXZhL3V0aWwvTGlzdDsLACwAPgwAPwBAAQAIaXRlcmF0b3IBABYoKUxqYXZhL3V0aWwvSXRlcmF0b3I7CwBCAEMHAEQMAEUARgEAEmphdmEvdXRpbC9JdGVyYXRvcgEAB2hhc05leHQBAAMoKVoLAEIASAwASQBKAQAEbmV4dAEAFCgpTGphdmEvbGFuZy9PYmplY3Q7BwBMAQAmY29tL3N1bi9qZGkvY29ubmVjdC9BdHRhY2hpbmdDb25uZWN0b3IIAE4BABhjb20uc3VuLmpkaS5Tb2NrZXRBdHRhY2gLAEsAUAwAUQBSAQAEbmFtZQEAFCgpTGphdmEvbGFuZy9TdHJpbmc7CgBUAFUHAFYMAFcAWAEAEGphdmEvbGFuZy9TdHJpbmcBAAZlcXVhbHMBABUoTGphdmEvbGFuZy9PYmplY3Q7KVoIAFoBABpubyBzb2NrZXQgYXR0YWNoIGNvbm5lY3RvcgsASwBcDABdAF4BABBkZWZhdWx0QXJndW1lbnRzAQARKClMamF2YS91dGlsL01hcDsIAGABAAhob3N0bmFtZQsAYgBjBwBkDABlAGYBAA1qYXZhL3V0aWwvTWFwAQADZ2V0AQAmKExqYXZhL2xhbmcvT2JqZWN0OylMamF2YS9sYW5nL09iamVjdDsHAGgBACZjb20vc3VuL2pkaS9jb25uZWN0L0Nvbm5lY3RvciRBcmd1bWVudAgAagEACTEyNy4wLjAuMQsAZwBsDABtABQBAAhzZXRWYWx1ZQgAbwEABHBvcnQKABoAcQwAcgBzAQAIdG9TdHJpbmcBABUoSSlMamF2YS9sYW5nL1N0cmluZzsKAAgAdQwAdgB3AQARY3VycmVudFRpbWVNaWxsaXMBAAMoKUoFAAAAAAAAOpgLAEsAewwAfAB9AQAGYXR0YWNoAQAtKExqYXZhL3V0aWwvTWFwOylMY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmU7BwB/AQATamF2YS9sYW5nL0V4Y2VwdGlvbgUAAAAAAAAAMgoAgwCEBwCFDACGAIcBABBqYXZhL2xhbmcvVGhyZWFkAQAFc2xlZXABAAQoSilWBwCJAQAeamF2YS9sYW5nL0ludGVycnVwdGVkRXhjZXB0aW9uCgBUAIsMAIwAjQEAB3ZhbHVlT2YBACYoTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL2xhbmcvU3RyaW5nOxIAAACPDACQAJEBABdtYWtlQ29uY2F0V2l0aENvbnN0YW50cwEAJihMamF2YS9sYW5nL1N0cmluZzspTGphdmEvbGFuZy9TdHJpbmc7CwCTAJQHAJUMAJYAlwEAGmNvbS9zdW4vamRpL1ZpcnR1YWxNYWNoaW5lAQATZXZlbnRSZXF1ZXN0TWFuYWdlcgEAKygpTGNvbS9zdW4vamRpL3JlcXVlc3QvRXZlbnRSZXF1ZXN0TWFuYWdlcjsHAJkBABNqYXZhL3V0aWwvQXJyYXlMaXN0CgCYAAMIAJwBAAE6CgBUAJ4MAJ8AoAEABXNwbGl0AQAoKExqYXZhL2xhbmcvU3RyaW5nO0kpW0xqYXZhL2xhbmcvU3RyaW5nOwsAogCjBwCkDAClAKYBACdjb20vc3VuL2pkaS9yZXF1ZXN0L0V2ZW50UmVxdWVzdE1hbmFnZXIBABhjcmVhdGVNZXRob2RFbnRyeVJlcXVlc3QBACooKUxjb20vc3VuL2pkaS9yZXF1ZXN0L01ldGhvZEVudHJ5UmVxdWVzdDsIAKgBAAEqCwCqAKsHAKwMAK0AFAEAJmNvbS9zdW4vamRpL3JlcXVlc3QvTWV0aG9kRW50cnlSZXF1ZXN0AQAOYWRkQ2xhc3NGaWx0ZXIHAK8BACBjb20vc3VuL2pkaS9yZXF1ZXN0L0V2ZW50UmVxdWVzdAsAqgCxDACyABgBABBzZXRTdXNwZW5kUG9saWN5CwCqALQMALUABgEABmVuYWJsZQsALAC3DAC4AFgBAANhZGQHALoBABFqYXZhL3V0aWwvSGFzaFNldAoAuQC8DAAFAL0BABkoTGphdmEvdXRpbC9Db2xsZWN0aW9uOylWCQAIAL8MAMAADAEAA291dBIAAQDCDACQAMMBACgoSUxqYXZhL2xhbmcvU3RyaW5nO0opTGphdmEvbGFuZy9TdHJpbmc7CgAQAMUMAMYABgEABWZsdXNoCwCTAMgMAMkABgEABnJlc3VtZQsAkwDLDADMAM0BAApldmVudFF1ZXVlAQAgKClMY29tL3N1bi9qZGkvZXZlbnQvRXZlbnRRdWV1ZTsLAM8A0AcA0QwA0gDTAQAcY29tL3N1bi9qZGkvZXZlbnQvRXZlbnRRdWV1ZQEABnJlbW92ZQEAHigpTGNvbS9zdW4vamRpL2V2ZW50L0V2ZW50U2V0OwcA1QEAI2NvbS9zdW4vamRpL1ZNRGlzY29ubmVjdGVkRXhjZXB0aW9uCwDXAD4HANgBABpjb20vc3VuL2pkaS9ldmVudC9FdmVudFNldAcA2gEAF2NvbS9zdW4vamRpL2V2ZW50L0V2ZW50BwDcAQAiY29tL3N1bi9qZGkvZXZlbnQvTWV0aG9kRW50cnlFdmVudAsA2wDeDADfAOABAAZtZXRob2QBABYoKUxjb20vc3VuL2pkaS9NZXRob2Q7CwDiAOMHAOQMAOUA5gEAEmNvbS9zdW4vamRpL01ldGhvZAEADWRlY2xhcmluZ1R5cGUBAB0oKUxjb20vc3VuL2pkaS9SZWZlcmVuY2VUeXBlOwsA6ABQBwDpAQAZY29tL3N1bi9qZGkvUmVmZXJlbmNlVHlwZQsA4gBQEgACAOwMAJAA7QEAOChMamF2YS9sYW5nL1N0cmluZztMamF2YS9sYW5nL1N0cmluZzspTGphdmEvbGFuZy9TdHJpbmc7EgADAI8LAPAA8QcA8gwA8wBYAQANamF2YS91dGlsL1NldAEACGNvbnRhaW5zEgAEAI8LAPYA9wcA+AwA+QD6AQASamF2YS9uaW8vZmlsZS9QYXRoAQACb2YBADsoTGphdmEvbGFuZy9TdHJpbmc7W0xqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9uaW8vZmlsZS9QYXRoOxIABQD8DACQAP0BACcoSkxqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9sYW5nL1N0cmluZzsHAP8BABhqYXZhL25pby9maWxlL09wZW5PcHRpb24KAQEBAgcBAwwBBAEFAQATamF2YS9uaW8vZmlsZS9GaWxlcwEAC3dyaXRlU3RyaW5nAQBdKExqYXZhL25pby9maWxlL1BhdGg7TGphdmEvbGFuZy9DaGFyU2VxdWVuY2U7W0xqYXZhL25pby9maWxlL09wZW5PcHRpb247KUxqYXZhL25pby9maWxlL1BhdGg7EgAGAQcMAJABCAEAJyhMamF2YS9sYW5nL1N0cmluZztKKUxqYXZhL2xhbmcvU3RyaW5nOwsAqgEKDAELAAYBAAdkaXNhYmxlCwDXAMgSAAcBDgwAkAEPAQAVKEopTGphdmEvbGFuZy9TdHJpbmc7BwERAQAKSmRpQ291bnRlcgEABENvZGUBAA9MaW5lTnVtYmVyVGFibGUBAARtYWluAQAWKFtMamF2YS9sYW5nL1N0cmluZzspVgEADVN0YWNrTWFwVGFibGUHARgBABNbTGphdmEvbGFuZy9TdHJpbmc7AQAKRXhjZXB0aW9ucwEAClNvdXJjZUZpbGUBAA9KZGlDb3VudGVyLmphdmEBABBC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' | base64 -d > "$TMP/JdiCounter.class"
python3 - "$SRC" "$TMP" <<'PY'
import sys, subprocess, time, os, signal
src, tmp = sys.argv[1], sys.argv[2]
bad = '/opt/ecj/ecj-3.26.0.jar'
good = '/opt/ecj/ecj-3.36.0.jar'
marker = tmp + '/marker'
s = socket = __import__('socket').socket()
s.bind(('127.0.0.1', 0)); port = s.getsockname()[1]; s.close()
bad_log = open(tmp + '/bad.log', 'wb')
good_log = open(tmp + '/good.log', 'wb')
badp = subprocess.Popen(['java','-Xmx1g','-XX:TieredStopAtLevel=1',
    '-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=127.0.0.1:%d' % port,
    '-jar',bad,'-source','1.8','-target','1.8','-proc:none','-d',tmp+'/outb',src],
    stdout=bad_log, stderr=subprocess.STDOUT)
goodp = subprocess.Popen(['java','-Xmx1g','-XX:TieredStopAtLevel=1','-jar',good,
    '-source','1.8','-target','1.8','-proc:none','-d',tmp+'/outg',src],
    stdout=subprocess.DEVNULL, stderr=good_log)
start = time.monotonic()
GATE = max(2 * 0.887, 0.887 + 2.0)
deadline = start + 90.0
# Give the target JVM a fixed short startup window before JDI attach.
time.sleep(0.8)
ctrl_log = open(tmp + '/ctrl.log', 'wb')
ctrl = subprocess.Popen(['java','-cp',tmp,'JdiCounter',str(port),'2000',marker,
    'org.eclipse.jdt.internal.compiler.lookup.ParameterizedTypeBinding:isProperType',
    'org.eclipse.jdt.internal.compiler.lookup.TypeVariableBinding:isProperType'],
    stdout=ctrl_log, stderr=subprocess.STDOUT)
good_done_at = None
accepted = False
try:
    while time.monotonic() < deadline:
        now = time.monotonic()
        if os.path.exists(marker):
            if goodp.poll() is not None and good_done_at is None:
                good_done_at = now
            if now - start >= GATE and goodp.poll() is not None:
                good_log.flush()
                err = open(tmp + '/good.log','rb').read()
                if b'Internal compiler error' not in err:
                    accepted = True
                    break
        if badp.poll() is not None and not os.path.exists(marker):
            break
        if goodp.poll() is not None and good_done_at is None:
            good_done_at = now
            good_log.flush()
            if b'Internal compiler error' in open(tmp + '/good.log','rb').read():
                break
        if goodp.poll() is not None and now > start + 60:
            break
        time.sleep(0.05)
finally:
    if badp.poll() is None:
        badp.kill()
    try: badp.wait(timeout=5)
    except Exception: pass
    if ctrl.poll() is None:
        ctrl.kill()
    try: ctrl.wait(timeout=5)
    except Exception: pass
    if goodp.poll() is None:
        goodp.kill()
    try: goodp.wait(timeout=5)
    except Exception: pass
    bad_log.close(); good_log.close(); ctrl_log.close()
sys.exit(0 if accepted else 1)
PY
PREDICT_ORACLE_EOF
  bash r.sh seed.java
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
  if timeout "$PREDICT_TIMEOUT" docker run --rm --name "$container" --network none \
      --cpus "$PREDICT_CPUS" --memory "$PREDICT_MEMORY" --memory-swap "$PREDICT_MEMORY" \
      --pids-limit 512 --cap-drop ALL --security-opt no-new-privileges \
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
