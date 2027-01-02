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
printf '%s' 'yv66vgAAAEEBPgoAAgADBwAEDAAFAAYBABBqYXZhL2xhbmcvT2JqZWN0AQAGPGluaXQ+AQADKClWCQAIAAkHAAoMAAsADAEAEGphdmEvbGFuZy9TeXN0ZW0BAANlcnIBABVMamF2YS9pby9QcmludFN0cmVhbTsIAA4BAEB1c2FnZTogSmRpRGVwdGhDb3VudGVyIDxwb3J0PiA8ZGVwdGg+IDxtYXJrZXI+IDxjbGFzczptZXRob2Q+Li4uCgAQABEHABIMABMAFAEAE2phdmEvaW8vUHJpbnRTdHJlYW0BAAdwcmludGxuAQAVKExqYXZhL2xhbmcvU3RyaW5nOylWCgAIABYMABcAGAEABGV4aXQBAAQoSSlWCgAaABsHABwMAB0AHgEAEWphdmEvbGFuZy9JbnRlZ2VyAQAIcGFyc2VJbnQBABUoTGphdmEvbGFuZy9TdHJpbmc7KUkKACAAIQcAIgwAIwAkAQAQamF2YS91dGlsL0FycmF5cwEABmFzTGlzdAEAJShbTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL3V0aWwvTGlzdDsLACYAJwcAKAwAKQAqAQAOamF2YS91dGlsL0xpc3QBAAdzdWJMaXN0AQAUKElJKUxqYXZhL3V0aWwvTGlzdDsKACwALQcALgwALwAwAQAVY29tL3N1bi9qZGkvQm9vdHN0cmFwAQAVdmlydHVhbE1hY2hpbmVNYW5hZ2VyAQAlKClMY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmVNYW5hZ2VyOwsAMgAzBwA0DAA1ADYBACFjb20vc3VuL2pkaS9WaXJ0dWFsTWFjaGluZU1hbmFnZXIBABNhdHRhY2hpbmdDb25uZWN0b3JzAQASKClMamF2YS91dGlsL0xpc3Q7CwAmADgMADkAOgEACGl0ZXJhdG9yAQAWKClMamF2YS91dGlsL0l0ZXJhdG9yOwsAPAA9BwA+DAA/AEABABJqYXZhL3V0aWwvSXRlcmF0b3IBAAdoYXNOZXh0AQADKClaCwA8AEIMAEMARAEABG5leHQBABQoKUxqYXZhL2xhbmcvT2JqZWN0OwcARgEAJmNvbS9zdW4vamRpL2Nvbm5lY3QvQXR0YWNoaW5nQ29ubmVjdG9yCABIAQAYY29tLnN1bi5qZGkuU29ja2V0QXR0YWNoCwBFAEoMAEsATAEABG5hbWUBABQoKUxqYXZhL2xhbmcvU3RyaW5nOwoATgBPBwBQDABRAFIBABBqYXZhL2xhbmcvU3RyaW5nAQAGZXF1YWxzAQAVKExqYXZhL2xhbmcvT2JqZWN0OylaCwBFAFQMAFUAVgEAEGRlZmF1bHRBcmd1bWVudHMBABEoKUxqYXZhL3V0aWwvTWFwOwgAWAEACGhvc3RuYW1lCwBaAFsHAFwMAF0AXgEADWphdmEvdXRpbC9NYXABAANnZXQBACYoTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL2xhbmcvT2JqZWN0OwcAYAEAJmNvbS9zdW4vamRpL2Nvbm5lY3QvQ29ubmVjdG9yJEFyZ3VtZW50CABiAQAJMTI3LjAuMC4xCwBfAGQMAGUAFAEACHNldFZhbHVlCABnAQAEcG9ydAoAGgBpDABqAGsBAAh0b1N0cmluZwEAFShJKUxqYXZhL2xhbmcvU3RyaW5nOwoACABtDABuAG8BABFjdXJyZW50VGltZU1pbGxpcwEAAygpSgUAAAAAAAA6mAsARQBzDAB0AHUBAAZhdHRhY2gBAC0oTGphdmEvdXRpbC9NYXA7KUxjb20vc3VuL2pkaS9WaXJ0dWFsTWFjaGluZTsHAHcBABNqYXZhL2xhbmcvRXhjZXB0aW9uBQAAAAAAAAAyCgB7AHwHAH0MAH4AfwEAEGphdmEvbGFuZy9UaHJlYWQBAAVzbGVlcAEABChKKVYKAE4AgQwAggCDAQAHdmFsdWVPZgEAJihMamF2YS9sYW5nL09iamVjdDspTGphdmEvbGFuZy9TdHJpbmc7EgAAAIUMAIYAhwEAF21ha2VDb25jYXRXaXRoQ29uc3RhbnRzAQAmKExqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9sYW5nL1N0cmluZzsLAIkAigcAiwwAjACNAQAaY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmUBABNldmVudFJlcXVlc3RNYW5hZ2VyAQArKClMY29tL3N1bi9qZGkvcmVxdWVzdC9FdmVudFJlcXVlc3RNYW5hZ2VyOwcAjwEAE2phdmEvdXRpbC9BcnJheUxpc3QKAI4AAwgAkgEAAToKAE4AlAwAlQCWAQAFc3BsaXQBACgoTGphdmEvbGFuZy9TdHJpbmc7SSlbTGphdmEvbGFuZy9TdHJpbmc7CwCYAJkHAJoMAJsAnAEAJ2NvbS9zdW4vamRpL3JlcXVlc3QvRXZlbnRSZXF1ZXN0TWFuYWdlcgEAGGNyZWF0ZU1ldGhvZEVudHJ5UmVxdWVzdAEAKigpTGNvbS9zdW4vamRpL3JlcXVlc3QvTWV0aG9kRW50cnlSZXF1ZXN0OwsAngCfBwCgDAChABQBACZjb20vc3VuL2pkaS9yZXF1ZXN0L01ldGhvZEVudHJ5UmVxdWVzdAEADmFkZENsYXNzRmlsdGVyBwCjAQAgY29tL3N1bi9qZGkvcmVxdWVzdC9FdmVudFJlcXVlc3QLAJ4ApQwApgAYAQAQc2V0U3VzcGVuZFBvbGljeQsAngCoDACpAAYBAAZlbmFibGULACYAqwwArABSAQADYWRkBwCuAQAXamF2YS91dGlsL0xpbmtlZEhhc2hTZXQKAK0AsAwABQCxAQAZKExqYXZhL3V0aWwvQ29sbGVjdGlvbjspVgkACACzDAC0AAwBAANvdXQSAAEAtgwAhgC3AQAnKExqYXZhL2xhbmcvU3RyaW5nO0kpTGphdmEvbGFuZy9TdHJpbmc7CgAQALkMALoABgEABWZsdXNoCwCJALwMAL0ABgEABnJlc3VtZQsAiQC/DADAAMEBAApldmVudFF1ZXVlAQAgKClMY29tL3N1bi9qZGkvZXZlbnQvRXZlbnRRdWV1ZTsLAMMAxAcAxQwAxgDHAQAcY29tL3N1bi9qZGkvZXZlbnQvRXZlbnRRdWV1ZQEABnJlbW92ZQEAHigpTGNvbS9zdW4vamRpL2V2ZW50L0V2ZW50U2V0OwcAyQEAI2NvbS9zdW4vamRpL1ZNRGlzY29ubmVjdGVkRXhjZXB0aW9uCwDLADgHAMwBABpjb20vc3VuL2pkaS9ldmVudC9FdmVudFNldAcAzgEAF2NvbS9zdW4vamRpL2V2ZW50L0V2ZW50BwDQAQAiY29tL3N1bi9qZGkvZXZlbnQvTWV0aG9kRW50cnlFdmVudAsAzwDSDADTANQBAAZtZXRob2QBABYoKUxjb20vc3VuL2pkaS9NZXRob2Q7CwDWANcHANgMANkA2gEAEmNvbS9zdW4vamRpL01ldGhvZAEADWRlY2xhcmluZ1R5cGUBAB0oKUxjb20vc3VuL2pkaS9SZWZlcmVuY2VUeXBlOwsA3ABKBwDdAQAZY29tL3N1bi9qZGkvUmVmZXJlbmNlVHlwZQsA1gBKEgACAOAMAIYA4QEAOChMamF2YS9sYW5nL1N0cmluZztMamF2YS9sYW5nL1N0cmluZzspTGphdmEvbGFuZy9TdHJpbmc7EgADAIULAOQA5QcA5gwA5wBSAQANamF2YS91dGlsL1NldAEACGNvbnRhaW5zCwDPAOkMAOoA6wEABnRocmVhZAEAHygpTGNvbS9zdW4vamRpL1RocmVhZFJlZmVyZW5jZTsLAO0A7gcA7wwA8AA2AQAbY29tL3N1bi9qZGkvVGhyZWFkUmVmZXJlbmNlAQAGZnJhbWVzBwDyAQAWY29tL3N1bi9qZGkvU3RhY2tGcmFtZQsA8QD0DAD1APYBAAhsb2NhdGlvbgEAGCgpTGNvbS9zdW4vamRpL0xvY2F0aW9uOwsA+ADXBwD5AQAUY29tL3N1bi9qZGkvTG9jYXRpb24LAPgA0gsA/AD9BwD+DAD/AQABABJqYXZhL25pby9maWxlL1BhdGgBAAJvZgEAOyhMamF2YS9sYW5nL1N0cmluZztbTGphdmEvbGFuZy9TdHJpbmc7KUxqYXZhL25pby9maWxlL1BhdGg7EgAEAQIMAIYBAwEAKChJSkxqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9sYW5nL1N0cmluZzsHAQUBABhqYXZhL25pby9maWxlL09wZW5PcHRpb24KAQcBCAcBCQwBCgELAQATamF2YS9uaW8vZmlsZS9GaWxlcwEAC3dyaXRlU3RyaW5nAQBdKExqYXZhL25pby9maWxlL1BhdGg7TGphdmEvbGFuZy9DaGFyU2VxdWVuY2U7W0xqYXZhL25pby9maWxlL09wZW5PcHRpb247KUxqYXZhL25pby9maWxlL1BhdGg7EgAFAQILAJ4BDgwBDwAGAQAHZGlzYWJsZQsAywC8EgAGARIMAIYBEwEAFihKSSlMamF2YS9sYW5nL1N0cmluZzsHARUBAA9KZGlEZXB0aENvdW50ZXIBAARDb2RlAQAPTGluZU51bWJlclRhYmxlAQAEbWFpbgEAFihbTGphdmEvbGFuZy9TdHJpbmc7KVYBAA1TdGFja01hcFRhYmxlBwEcAQATW0xqYXZhL2xhbmcvU3RyaW5nOwEACkV4Y2VwdGlvbnMBAApTb3VyY2VGaWxlAQAUSmRpRGVwdGhDb3VudGVyLmphdmEBABBCb290c3RyYXBNZXRob2RzCAEiAQAQYXR0YWNoIGZhaWxlZDogAQgBJAEAIkpESV9ERVBUSCBhdHRhY2hlZCBzcGVjcz0BIGRlcHRoPQEIASYBAAMBOgEIASgBAAMBOioIASoBADFIQU5HX0JSRUFLUE9JTlRfRVhDRUVERUQgZGVwdGg9ASBoaXRzPQEgdGFyZ2V0PQEKCAEsAQAoSkRJX0RFUFRIX01BUktFUiBkZXB0aD0BIGhpdHM9ASB0YXJnZXQ9AQgBLgEAIEpESV9ERVBUSCBkb25lIGhpdHM9ASBtYXhEZXB0aD0BDwYBMAoBMQEyBwEzDACGATQBACRqYXZhL2xhbmcvaW52b2tlL1N0cmluZ0NvbmNhdEZhY3RvcnkBAJgoTGphdmEvbGFuZy9pbnZva2UvTWV0aG9kSGFuZGxlcyRMb29rdXA7TGphdmEvbGFuZy9TdHJpbmc7TGphdmEvbGFuZy9pbnZva2UvTWV0aG9kVHlwZTtMamF2YS9sYW5nL1N0cmluZztbTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL2xhbmcvaW52b2tlL0NhbGxTaXRlOwEADElubmVyQ2xhc3NlcwcBNwEAHWNvbS9zdW4vamRpL2Nvbm5lY3QvQ29ubmVjdG9yAQAIQXJndW1lbnQHAToBACVqYXZhL2xhbmcvaW52b2tlL01ldGhvZEhhbmRsZXMkTG9va3VwBwE8AQAeamF2YS9sYW5nL2ludm9rZS9NZXRob2RIYW5kbGVzAQAGTG9va3VwACEBFAACAAAAAAACAAEABQAGAAEBFgAAAB0AAQABAAAABSq3AAGxAAAAAQEXAAAABgABAAAACAAJARgBGQACARYAAAW/AAUAHwAAAy8qvgeiAA+yAAcSDbYADwW4ABUqAzK4ABk8KgQyuAAZPSoFMk4quAAfBiq+uQAlAwA6BAE6BbgAK7kAMQEAuQA3AQA6BhkGuQA7AQCZACgZBrkAQQEAwABFOgcSRxkHuQBJAQC2AE2ZAAoZBzoFpwAGp//UGQW5AFMBADoGGQYSV7kAWQIAwABfEmG5AGMCABkGEma5AFkCAMAAXxu4AGi5AGMCAAE6BwE6CLgAbBQAcGE3CbgAbBYJlJwAIBkFGQa5AHICADoHpwASOgsZCzoIFAB4uAB6p//dGQfHABeyAAcZCLgAgLoAhAAAtgAPBbgAFRkHuQCIAQA6C7sAjlm3AJA6DBkEuQA3AQA6DRkNuQA7AQCZAEkZDbkAQQEAwABOOg4ZDhKRBbYAkzoPGQu5AJcBADoQGRAZDwMyuQCdAgAZEAW5AKQCABkQuQCnAQAZDBkQuQCqAgBXp/+zuwCtWRkEtwCvOg2yALIZBLgAgBy6ALUAALYAD7IAsrYAuAk3DgM2EBkHuQC7AQAZB7kAvgEAOhEZEbkAwgEAOhKnAAg6E6cBfAM2ExkSuQDKAQA6FBkUuQA7AQCZAVQZFLkAQQEAwADNOhUZFcEAz5kBPRkVwADPOhYZFrkA0QEAOhcZF7kA1QEAuQDbAQA6GBkYGRe5AN4BALoA3wAAOhkZDRkYugDiAAC5AOMCAJoAEhkNGRm5AOMCAJoABqf/lxYOCmE3DhkWuQDoAQA6GgM2GxkauQDsAQC5ADcBADocGRy5ADsBAJkAURkcuQBBAQDAAPE6HRkduQDzAQC5APcBALkA2wEAGRi2AE2ZACQZHbkA8wEAuQD6AQC5AN4BABkXuQDeAQC2AE2ZAAaEGwGnAAU6Hqf/qxUbFRCkAAcVGzYQFRscoQBhLQO9AE64APsVGxYOGRm6AQEAAAO9AQS4AQZXsgCyFRsWDhkZugEMAAC2AA+yALK2ALgZDLkANwEAOhwZHLkAOwEAmQAZGRy5AEEBAMAAnjodGR25AQ0BAKf/46cAC6cABToap/6oGRK5ARABAKcACDoUpwAGp/55sgCyFg4VELoBEQAAtgAPsQAFALwAxwDKAHYBlQGeAaEAyAJUAo4CkQB2AiQDAgMIAHYDDQMUAxcAyAACARcAAAESAEQAAAAKAAYACwAOAAwAEgAOABkADwAgABAAJAARADIAEgA1ABMAWgAUAHAAFQBzABYAfAAXAI8AGACkABkApwAaAKoAGwCzABwAvAAdAMoAHgDZACAA8gAiAPsAIwEEACQBIwAlAS0AJgE2ACcBQQAoAUkAKQFQACoBWgArAV0ALAFoAC0BeQAuAX8AMAGCADEBhQAyAYwAMwGVADYBpgA3AakAOAHIADkB0AA6AdcAOwHgADwB7gA9Af4APgIeAD8CJABBAi0AQgIwAEMCVABFAm8ARgKOAEcCkwBIApYASQKhAEoCpwBLAsIATQLTAE4C2QBPAwIAUAMFAFIDCgBUAw0AVQMcAFYDHwBXAy4AWAEaAAABPgAeEv8AMQAHBwEbAQEHAE4HACYHAEUHADwAACv6AAL/AD8ACgcBGwEBBwBOBwAmBwBFBwBaBwCJBwB2BAAAVgcAdg4Y/gAaBwCYBwAmBwA8+gBP/wA3ABAHARsBAQcATgcAJgcARQcAWgcAiQcAdgQHAJgHACYHAOQEAQcAwwAASwcAyPwABAcAy/0ACwEHADz/AGsAGAcBGwEBBwBOBwAmBwBFBwBaBwCJBwB2BAcAmAcAJgcA5AQBBwDDBwDLAQcAPAcAzQcAzwcA1gcATgcATgAA/gAfBwDtAQcAPPwATwcA8UIHAHb6AAH6AAIK/ABABwA8+gAf+QACQgcAdv8AAQATBwEbAQEHAE4HACYHAEUHAFoHAIkHAHYEBwCYBwAmBwDkBAEHAMMHAMsBBwA8AAD6AAJJBwDI+QAEAgEdAAAABAABAHYAAwEeAAAAAgEfASAAAAAsAAcBLwABASEBLwABASMBLwABASUBLwABAScBLwABASkBLwABASsBLwABAS0BNQAAABIAAgBfATYBOAYJATkBOwE9ABk=' | base64 -d > "$TMP/JdiDepthCounter.class"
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
goodp = None
start = time.monotonic()
GATE = max(2 * 0.887, 0.887 + 2.0)
deadline = start + 90.0
# Give the target JVM a fixed short startup window before JDI attach.
time.sleep(0.8)
ctrl_log = open(tmp + '/ctrl.log', 'wb')
ctrl = subprocess.Popen(['java','-cp',tmp,'JdiDepthCounter',str(port),'8',marker,
    'org.eclipse.jdt.internal.compiler.lookup.ParameterizedTypeBinding:isProperType',
    'org.eclipse.jdt.internal.compiler.lookup.TypeVariableBinding:isProperType'],
    stdout=ctrl_log, stderr=subprocess.STDOUT)
good_done_at = None
accepted = False
try:
    while time.monotonic() < deadline:
        now = time.monotonic()
        if os.path.exists(marker):
            if goodp is None:
                goodp = subprocess.Popen(['java','-Xmx1g','-XX:TieredStopAtLevel=1','-jar',good,
                    '-source','1.8','-target','1.8','-proc:none','-d',tmp+'/outg',src],
                    stdout=subprocess.DEVNULL, stderr=good_log)
            if goodp.poll() is not None and good_done_at is None:
                good_done_at = now
                good_log.flush()
                if b'Internal compiler error' in open(tmp + '/good.log','rb').read():
                    break
            if now - start >= GATE and goodp.poll() is not None:
                good_log.flush()
                err = open(tmp + '/good.log','rb').read()
                if b'Internal compiler error' not in err:
                    accepted = True
                    break
        if not os.path.exists(marker) and now - start > 15.0:
            break
        if badp.poll() is not None and not os.path.exists(marker):
            break
        if goodp is not None and goodp.poll() is not None and now > start + 60:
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
    if goodp is not None and goodp.poll() is None:
        goodp.kill()
    try:
        if goodp is not None: goodp.wait(timeout=5)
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
