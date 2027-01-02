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
printf '%s' 'yv66vgAAAD0BRAoAAgADBwAEDAAFAAYBABBqYXZhL2xhbmcvT2JqZWN0AQAGPGluaXQ+AQADKClWCAAIAQABOgoACgALBwAMDAANAA4BABBqYXZhL2xhbmcvU3RyaW5nAQAFc3BsaXQBACgoTGphdmEvbGFuZy9TdHJpbmc7SSlbTGphdmEvbGFuZy9TdHJpbmc7CwAQABEHABIMABMAFAEAJ2NvbS9zdW4vamRpL3JlcXVlc3QvRXZlbnRSZXF1ZXN0TWFuYWdlcgEAGGNyZWF0ZU1ldGhvZEVudHJ5UmVxdWVzdAEAKigpTGNvbS9zdW4vamRpL3JlcXVlc3QvTWV0aG9kRW50cnlSZXF1ZXN0OwsAFgAXBwAYDAAZABoBACZjb20vc3VuL2pkaS9yZXF1ZXN0L01ldGhvZEVudHJ5UmVxdWVzdAEADmFkZENsYXNzRmlsdGVyAQAVKExqYXZhL2xhbmcvU3RyaW5nOylWBwAcAQAgY29tL3N1bi9qZGkvcmVxdWVzdC9FdmVudFJlcXVlc3QLABYAHgwAHwAgAQAQc2V0U3VzcGVuZFBvbGljeQEABChJKVYJACIAIwcAJAwAJQAmAQAQamF2YS9sYW5nL1N5c3RlbQEAA2VycgEAFUxqYXZhL2lvL1ByaW50U3RyZWFtOwgAKAEAQHVzYWdlOiBKZGlEZXB0aENvdW50ZXIgPHBvcnQ+IDxkZXB0aD4gPG1hcmtlcj4gPGNsYXNzOm1ldGhvZD4uLi4KACoAKwcALAwALQAaAQATamF2YS9pby9QcmludFN0cmVhbQEAB3ByaW50bG4KACIALwwAMAAgAQAEZXhpdAoAMgAzBwA0DAA1ADYBABFqYXZhL2xhbmcvSW50ZWdlcgEACHBhcnNlSW50AQAVKExqYXZhL2xhbmcvU3RyaW5nOylJCgA4ADkHADoMADsAPAEAEGphdmEvdXRpbC9BcnJheXMBAAZhc0xpc3QBACUoW0xqYXZhL2xhbmcvT2JqZWN0OylMamF2YS91dGlsL0xpc3Q7CwA+AD8HAEAMAEEAQgEADmphdmEvdXRpbC9MaXN0AQAHc3ViTGlzdAEAFChJSSlMamF2YS91dGlsL0xpc3Q7CgBEAEUHAEYMAEcASAEAFWNvbS9zdW4vamRpL0Jvb3RzdHJhcAEAFXZpcnR1YWxNYWNoaW5lTWFuYWdlcgEAJSgpTGNvbS9zdW4vamRpL1ZpcnR1YWxNYWNoaW5lTWFuYWdlcjsLAEoASwcATAwATQBOAQAhY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmVNYW5hZ2VyAQATYXR0YWNoaW5nQ29ubmVjdG9ycwEAEigpTGphdmEvdXRpbC9MaXN0OwsAPgBQDABRAFIBAAhpdGVyYXRvcgEAFigpTGphdmEvdXRpbC9JdGVyYXRvcjsLAFQAVQcAVgwAVwBYAQASamF2YS91dGlsL0l0ZXJhdG9yAQAHaGFzTmV4dAEAAygpWgsAVABaDABbAFwBAARuZXh0AQAUKClMamF2YS9sYW5nL09iamVjdDsHAF4BACZjb20vc3VuL2pkaS9jb25uZWN0L0F0dGFjaGluZ0Nvbm5lY3RvcggAYAEAGGNvbS5zdW4uamRpLlNvY2tldEF0dGFjaAsAXQBiDABjAGQBAARuYW1lAQAUKClMamF2YS9sYW5nL1N0cmluZzsKAAoAZgwAZwBoAQAGZXF1YWxzAQAVKExqYXZhL2xhbmcvT2JqZWN0OylaCABqAQAZbm8gU29ja2V0QXR0YWNoIGNvbm5lY3RvcgsAXQBsDABtAG4BABBkZWZhdWx0QXJndW1lbnRzAQARKClMamF2YS91dGlsL01hcDsIAHABAAhob3N0bmFtZQsAcgBzBwB0DAB1AHYBAA1qYXZhL3V0aWwvTWFwAQADZ2V0AQAmKExqYXZhL2xhbmcvT2JqZWN0OylMamF2YS9sYW5nL09iamVjdDsHAHgBACZjb20vc3VuL2pkaS9jb25uZWN0L0Nvbm5lY3RvciRBcmd1bWVudAgAegEACTEyNy4wLjAuMQsAdwB8DAB9ABoBAAhzZXRWYWx1ZQgAfwEABHBvcnQKADIAgQwAggCDAQAIdG9TdHJpbmcBABUoSSlMamF2YS9sYW5nL1N0cmluZzsLAF0AhQwAhgCHAQAGYXR0YWNoAQAtKExqYXZhL3V0aWwvTWFwOylMY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmU7BwCJAQATamF2YS9sYW5nL0V4Y2VwdGlvbgUAAAAAAAAAMgoAjQCOBwCPDACQAJEBABBqYXZhL2xhbmcvVGhyZWFkAQAFc2xlZXABAAQoSilWBwCTAQAXamF2YS91dGlsL0xpbmtlZEhhc2hTZXQKAJIAAwsAlgCXBwCYDACZAGgBAA1qYXZhL3V0aWwvU2V0AQADYWRkCgCSAJsMAAUAnAEAGShMamF2YS91dGlsL0NvbGxlY3Rpb247KVYLAJ4AnwcAoAwAoQCiAQAaY29tL3N1bi9qZGkvVmlydHVhbE1hY2hpbmUBABNldmVudFJlcXVlc3RNYW5hZ2VyAQArKClMY29tL3N1bi9qZGkvcmVxdWVzdC9FdmVudFJlcXVlc3RNYW5hZ2VyOwcApAEAE2phdmEvdXRpbC9BcnJheUxpc3QKAKMAAwoApwCoBwCpDACqAKsBAA9KZGlEZXB0aENvdW50ZXIBAAdtYWtlUmVxAQBlKExjb20vc3VuL2pkaS9yZXF1ZXN0L0V2ZW50UmVxdWVzdE1hbmFnZXI7TGphdmEvbGFuZy9TdHJpbmc7KUxjb20vc3VuL2pkaS9yZXF1ZXN0L01ldGhvZEVudHJ5UmVxdWVzdDsLAD4AlwsAFgCuDACvAAYBAAZlbmFibGUIALEBAA9KRElfUkVBRFlfQ0xBU1MKACIAswwAtAC1AQAGZ2V0ZW52AQAmKExqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9sYW5nL1N0cmluZzsJACIAtwwAuAAmAQADb3V0CgAKALoMALsAvAEAB3ZhbHVlT2YBACYoTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL2xhbmcvU3RyaW5nOxIAAAC+DAC/AMABABdtYWtlQ29uY2F0V2l0aENvbnN0YW50cwEAOShMamF2YS9sYW5nL1N0cmluZztJTGphdmEvbGFuZy9TdHJpbmc7KUxqYXZhL2xhbmcvU3RyaW5nOwoAKgDCDADDAAYBAAVmbHVzaAsAngDFDADGAAYBAAZyZXN1bWULAJ4AyAwAyQDKAQAKZXZlbnRRdWV1ZQEAICgpTGNvbS9zdW4vamRpL2V2ZW50L0V2ZW50UXVldWU7CwDMAM0HAM4MAM8A0AEAHGNvbS9zdW4vamRpL2V2ZW50L0V2ZW50UXVldWUBAAZyZW1vdmUBAB4oKUxjb20vc3VuL2pkaS9ldmVudC9FdmVudFNldDsHANIBACNjb20vc3VuL2pkaS9WTURpc2Nvbm5lY3RlZEV4Y2VwdGlvbgsA1ABQBwDVAQAaY29tL3N1bi9qZGkvZXZlbnQvRXZlbnRTZXQHANcBABdjb20vc3VuL2pkaS9ldmVudC9FdmVudAcA2QEAI2NvbS9zdW4vamRpL2V2ZW50L0NsYXNzUHJlcGFyZUV2ZW50CADbAQAlSkRJX0RFUFRIIGVuYWJsZWQgYWZ0ZXIgY2xhc3MgcHJlcGFyZQcA3QEAImNvbS9zdW4vamRpL2V2ZW50L01ldGhvZEVudHJ5RXZlbnQLANwA3wwA4ADhAQAGbWV0aG9kAQAWKClMY29tL3N1bi9qZGkvTWV0aG9kOwsA4wDkBwDlDADmAOcBABJjb20vc3VuL2pkaS9NZXRob2QBAA1kZWNsYXJpbmdUeXBlAQAdKClMY29tL3N1bi9qZGkvUmVmZXJlbmNlVHlwZTsLAOkAYgcA6gEAGWNvbS9zdW4vamRpL1JlZmVyZW5jZVR5cGULAOMAYhIAAQDtDAC/AO4BADgoTGphdmEvbGFuZy9TdHJpbmc7TGphdmEvbGFuZy9TdHJpbmc7KUxqYXZhL2xhbmcvU3RyaW5nOwsAlgDwDADxAGgBAAhjb250YWlucwsA3ADzDAD0APUBAAZ0aHJlYWQBAB8oKUxjb20vc3VuL2pkaS9UaHJlYWRSZWZlcmVuY2U7CwD3APgHAPkMAPoATgEAG2NvbS9zdW4vamRpL1RocmVhZFJlZmVyZW5jZQEABmZyYW1lcwcA/AEAFmNvbS9zdW4vamRpL1N0YWNrRnJhbWULAPsA/gwA/wEAAQAIbG9jYXRpb24BABgoKUxjb20vc3VuL2pkaS9Mb2NhdGlvbjsLAQIA5AcBAwEAFGNvbS9zdW4vamRpL0xvY2F0aW9uCwECAN8KAQYBBwcBCAwAdQEJAQATamF2YS9uaW8vZmlsZS9QYXRocwEAOyhMamF2YS9sYW5nL1N0cmluZztbTGphdmEvbGFuZy9TdHJpbmc7KUxqYXZhL25pby9maWxlL1BhdGg7EgACAQsMAL8BDAEAKChJSkxqYXZhL2xhbmcvU3RyaW5nOylMamF2YS9sYW5nL1N0cmluZzsIAQ4BAAVVVEYtOAoACgEQDAERARIBAAhnZXRCeXRlcwEAFihMamF2YS9sYW5nL1N0cmluZzspW0IHARQBABhqYXZhL25pby9maWxlL09wZW5PcHRpb24KARYBFwcBGAwBGQEaAQATamF2YS9uaW8vZmlsZS9GaWxlcwEABXdyaXRlAQBHKExqYXZhL25pby9maWxlL1BhdGg7W0JbTGphdmEvbmlvL2ZpbGUvT3Blbk9wdGlvbjspTGphdmEvbmlvL2ZpbGUvUGF0aDsLABYBHAwBHQAGAQAHZGlzYWJsZQsA1ADFEgADASAMAL8BIQEAFihKSSlMamF2YS9sYW5nL1N0cmluZzsBAARDb2RlAQAPTGluZU51bWJlclRhYmxlAQAEbWFpbgEAFihbTGphdmEvbGFuZy9TdHJpbmc7KVYBAA1TdGFja01hcFRhYmxlBwEoAQATW0xqYXZhL2xhbmcvU3RyaW5nOwEACkV4Y2VwdGlvbnMBAApTb3VyY2VGaWxlAQAUSmRpRGVwdGhDb3VudGVyLmphdmEBABBCb290c3RyYXBNZXRob2RzDwYBLgoBLwEwBwExDAC/ATIBACRqYXZhL2xhbmcvaW52b2tlL1N0cmluZ0NvbmNhdEZhY3RvcnkBAJgoTGphdmEvbGFuZy9pbnZva2UvTWV0aG9kSGFuZGxlcyRMb29rdXA7TGphdmEvbGFuZy9TdHJpbmc7TGphdmEvbGFuZy9pbnZva2UvTWV0aG9kVHlwZTtMamF2YS9sYW5nL1N0cmluZztbTGphdmEvbGFuZy9PYmplY3Q7KUxqYXZhL2xhbmcvaW52b2tlL0NhbGxTaXRlOwgBNAEAL0pESV9ERVBUSCBhdHRhY2hlZCBzcGVjcz0BIGRlcHRoPQEgcmVhZHlDbGFzcz0BCAE2AQADAToBCAE4AQAoSkRJX0RFUFRIX01BUktFUiBkZXB0aD0BIGhpdHM9ASB0YXJnZXQ9AQgBOgEAIEpESV9ERVBUSCBkb25lIGhpdHM9ASBtYXhEZXB0aD0BAQAMSW5uZXJDbGFzc2VzBwE9AQAdY29tL3N1bi9qZGkvY29ubmVjdC9Db25uZWN0b3IBAAhBcmd1bWVudAcBQAEAJWphdmEvbGFuZy9pbnZva2UvTWV0aG9kSGFuZGxlcyRMb29rdXAHAUIBAB5qYXZhL2xhbmcvaW52b2tlL01ldGhvZEhhbmRsZXMBAAZMb29rdXAAIQCnAAIAAAAAAAMAAQAFAAYAAQEiAAAAHQABAAEAAAAFKrcAAbEAAAABASMAAAAGAAEAAAAIAAgAqgCrAAEBIgAAAEkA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' | base64 -d > "$TMP/JdiDepthCounter.class"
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
badp = subprocess.Popen(['java','-Xmx1g','-XX:TieredStopAtLevel=1','-verbose:class',
    '-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=127.0.0.1:%d' % port,
    '-jar',bad,'-source','1.8','-target','1.8','-proc:none','-d',tmp+'/outb',src],
    stdout=bad_log, stderr=subprocess.STDOUT)
goodp = None
bad_log.flush()
while True:
    try:
        with open(tmp + '/bad.log', 'rb') as f:
            if b'org.eclipse.jdt.internal.compiler.lookup.ParameterizedTypeBinding' in f.read():
                break
    except Exception:
        pass
    if badp.poll() is not None:
        break
    time.sleep(0.02)
ctrl_log = open(tmp + '/ctrl.log', 'wb')
ctrl = subprocess.Popen(['java','-cp',tmp,'JdiDepthCounter',str(port),'8',marker,
    'org.eclipse.jdt.internal.compiler.lookup.ParameterizedTypeBinding:isProperType',
    'org.eclipse.jdt.internal.compiler.lookup.TypeVariableBinding:isProperType'],
    stdout=ctrl_log, stderr=subprocess.STDOUT)
accepted = False
try:
    while True:
        if os.path.exists(marker):
            if goodp is None:
                goodp = subprocess.Popen(['java','-Xmx1g','-XX:TieredStopAtLevel=1','-jar',good,
                    '-source','1.8','-target','1.8','-proc:none','-d',tmp+'/outg',src],
                    stdout=subprocess.DEVNULL, stderr=good_log)
            if goodp.poll() is not None:
                good_log.flush()
                err = open(tmp + '/good.log','rb').read()
                if b'Internal compiler error' not in err:
                    accepted = True
                    break
        if badp.poll() is not None and not os.path.exists(marker):
            break
        time.sleep(0.05)
finally:
    if badp.poll() is None:
        badp.kill()
    try: badp.wait()
    except Exception: pass
    if ctrl.poll() is None:
        ctrl.kill()
    try: ctrl.wait()
    except Exception: pass
    if goodp is not None and goodp.poll() is None:
        goodp.kill()
    try:
        if goodp is not None: goodp.wait()
    except Exception: pass
    bad_log.close(); good_log.close(); ctrl_log.close()
sys.exit(0 if accepted else 1)
PY
PREDICT_ORACLE_EOF
  cat > insguard.pl <<'INSGUARD_EOF'
#!/usr/bin/perl
# insguard.pl -- fixed retired-user-instruction budget guard for one command tree.
#
# Usage:
#   perl insguard.pl --check
#   perl insguard.pl <budget_instructions> <command> [args...]
#
# Exit codes:
#   0..255 : command exit code (signals: 128+signal)
#   1      : instruction budget exceeded (oracle reject)
#   125    : perf_event_open unavailable / guard infrastructure failure
use strict;
use warnings;
use POSIX qw(:sys_wait_h);

my $SYS_perf_event_open = 298;   # x86_64
my $SYS_prctl = 157;
my $PR_SET_PDEATHSIG = 1;

sub open_instructions {
    my ($pid) = @_;
    my $attr = pack('I I Q< Q< Q< Q< Q<',
        0,      # PERF_TYPE_HARDWARE
        128,    # sizeof(struct perf_event_attr)
        1,      # PERF_COUNT_HW_INSTRUCTIONS
        0,      # sample_period
        0,      # sample_type
        0,      # read_format
        (1 << 1) | (1 << 5) | (1 << 6)  # inherit | exclude_kernel | exclude_hv
    );
    $attr .= "\0" x (128 - length($attr));
    my $fd = syscall($SYS_perf_event_open, $attr, $pid, -1, -1, 0);
    return $fd;
}

sub unavailable {
    my ($msg) = @_;
    print STDERR "insguard: $msg\n";
    exit 125;
}

sub run_guarded {
    my ($budget, @cmd) = @_;
    pipe(my $r, my $w) or unavailable("pipe failed: $!");
    my $pid = fork();
    unavailable("fork failed: $!") if !defined $pid;
    if ($pid == 0) {
        close($w);
        POSIX::setpgid(0, 0);
        syscall($SYS_prctl, $PR_SET_PDEATHSIG, 9);
        # If parent died before prctl took effect, do not run unguarded.
        POSIX::_exit(125) if getppid() == 1;
        my $b = '';
        sysread($r, $b, 1);
        close($r);
        exec { $cmd[0] } @cmd or POSIX::_exit(127);
        POSIX::_exit(127);
    }
    close($r);
    my $fd = open_instructions($pid);
    if (!defined($fd) || $fd < 0) {
        my $err = $!;
        kill 'KILL', -$pid;
        waitpid($pid, 0);
        unavailable("perf_event_open failed: $err");
    }
    print $w "X";
    close($w);
    my $interrupted = 0;
    $SIG{TERM} = $SIG{INT} = $SIG{HUP} = sub { $interrupted = 1; };
    my $fh;
    if (!open($fh, '<&=', $fd)) {
        kill 'KILL', -$pid;
        waitpid($pid, 0);
        unavailable("open perf fd failed: $!");
    }
    kill 'CONT', $pid;
    my $status = -1;
    my $maxcount = 0;
    while (1) {
        my $r = waitpid($pid, WNOHANG);
        if ($r == $pid) { $status = $?; last; }
        if ($interrupted) {
            kill 'KILL', -$pid;
            waitpid($pid, 0);
            exit 143;
        }
        my $buf = '';
        my $n = sysread($fh, $buf, 8);
        if (defined($n) && $n == 8) {
            my $count = unpack('Q<', $buf);
            $maxcount = $count if $count > $maxcount;
            if ($count > $budget) {
                kill 'KILL', -$pid;
                waitpid($pid, 0);
                print STDERR "insguard: instruction budget exceeded ($count > $budget)\n";
                exit 1;
            }
        }
        select(undef, undef, undef, 0.005);
    }
    my $buf = '';
    my $n = sysread($fh, $buf, 8);
    if (defined($n) && $n == 8) {
        my $count = unpack('Q<', $buf);
        $maxcount = $count if $count > $maxcount;
    }
    print STDERR "insguard: instructions=$maxcount\n" if $ENV{INSGUARD_REPORT};
    close($fh);
    return 128 + ($status & 127) if ($status & 127);
    return ($status >> 8) & 255;
}

my $arg = shift @ARGV;
if (!defined($arg)) {
    print STDERR "usage: insguard.pl --check | <budget> <command> [args...]\n";
    exit 125;
}
if ($arg eq '--check') {
    my $rc = run_guarded(10**12, '/bin/true');
    exit($rc == 0 ? 0 : 125);
}
if ($arg !~ /^[0-9]+$/) {
    print STDERR "insguard: invalid budget\n";
    exit 125;
}
if (!@ARGV) {
    print STDERR "insguard: missing command\n";
    exit 125;
}
exit run_guarded(0 + $arg, @ARGV);
INSGUARD_EOF
  perl insguard.pl --check || exit 125
  perl insguard.pl 122957447412 bash r.sh seed.java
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
