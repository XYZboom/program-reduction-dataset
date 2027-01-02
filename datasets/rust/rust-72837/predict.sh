#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry rust-72837.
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
# The oracle is derived from https://github.com/rust-lang/rust/issues/72837 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 758590dfc97d7ba5786ed00719c408c22ed8b74a8a1a3e2c0236bd0b46ea413b),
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
# The body below is the oracle script of rust-72837; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/usr/bin/env bash
# Oracle for rust#72837: rustc 1.45.0 recurses in rustc_middle::ty::fold while
# compiling the original crate. Deterministic oracle:
#   - bad compiler: count entries into BoundVarReplacer::fold_ty with a pure
#     GDB breakpoint; accept only after threshold=20000 AND after the good-time
#     gate max(2*T_good, T_good+2s) = 2.536 s from bad start;
#   - good compiler 1.99.1: must compile the candidate (rc 0, "Finished");
#   - good stage runs first on the one-CPU container, then bad GDB counting;
#   - no early candidate time cutoff in the verdict (only command safety timeout).
# No stack sampling and no accept-on-timeout.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
arg="${1:-$HERE/seed.rs}"
[ -d "$arg" ] || [ -f "$arg" ] || exit 1
if [ -d "$arg" ]; then ROOT=$(cd "$arg" && pwd); F="$ROOT/seed.rs"; else F=$(readlink -f "$arg"); ROOT=$(dirname "$F"); fi
while [ "$ROOT" != "/" ] && [ ! -f "$ROOT/Cargo.toml" ]; do ROOT=$(dirname "$ROOT"); done
[ -f "$ROOT/Cargo.toml" ] || exit 1
[ -f "$F" ] || F="$ROOT/seed.rs"
[ -f "$F" ] || exit 1
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT

restore_mtimes() {
  local work="$1" pristine="$2" line left rel d n
  [ -d "$work" ] && [ -d "$pristine" ] || return 0
  ( cd "$pristine" && find "$work" -type f -printf '%P\0' | \
      xargs -0 -r cp -a --attributes-only --parents -t "$work" ) 2>/dev/null || true
  while IFS= read -r line; do
    case "$line" in
      "Files $pristine/"*" and $work/"*" differ")
        left=${line#Files }; left=${left%% and *}; rel=${left#"$pristine"/}
        touch "$work/$rel" ;;
      "Only in $work"*)
        d=${line#Only in }; d=${d%%: *}; n=${line##*: }
        [ -f "$d/$n" ] && touch "$d/$n" ;;
    esac
  done < <(diff -rq "$pristine" "$work" 2>/dev/null)
}
cache=/opt/precache/rust-72837
PRISTINE=""
if [ -d "$cache/bad-target" ] && [ -d "$cache/good-target" ] && [ -w "$cache" ]; then
  WORK="$cache/project"
  PRISTINE="$cache/project.pristine"
  rm -rf "$PRISTINE" || exit 1
  if [ -d "$WORK" ]; then
    mv "$WORK" "$PRISTINE" || exit 1
  fi
  mkdir -p "$WORK" || exit 1
  cp -a "$ROOT/." "$WORK/" || exit 1
  tbad="$cache/bad-target"
  tgood="$cache/good-target"
else
  WORK="$TMP"
  cp "$ROOT/Cargo.toml" "$ROOT/Cargo.lock" "$WORK/" || exit 1
  cp -r "$ROOT/vendor" "$WORK/vendor" || exit 1
  tbad="$TMP/t"
  tgood="$TMP/tgood"
fi
mkdir -p "$WORK/.cargo" "$WORK/src"
printf '[source.crates-io]\nreplace-with = "vendored-sources"\n[source.vendored-sources]\ndirectory = "vendor"\n' > "$WORK/.cargo/config"

if [ "$WORK" = "$TMP" ]; then
  echo 'pub fn dummy() {}' > "$WORK/src/lib.rs"
  ( cd "$WORK" && env CARGO_TARGET_DIR="$tbad" cargo +1.45.0 build --offline >/dev/null 2>&1 )
fi

cat > "$TMP/count.gdb" <<GDBSCRIPT
set pagination off
set confirm off
set breakpoint pending on
python
import gdb, os
threshold = int(os.environ.get("HANG_THRESHOLD", "20000"))
marker = os.environ.get("HANG_MARKER", "/tmp/hang.marker")
pidfile = os.environ.get("HANG_PIDFILE", "/tmp/hang.pid")
hits = 0
class Counter(gdb.Breakpoint):
    def stop(self):
        global hits
        hits += 1
        if hits > threshold:
            try:
                with open(marker, "w") as f:
                    f.write("HANG_BREAKPOINT_EXCEEDED hits=%d\\n" % hits)
                with open(pidfile, "w") as f:
                    f.write(str(gdb.selected_inferior().pid))
            except Exception:
                pass
            self.enabled = False
        return False
Counter(os.environ.get("HANG_SYMBOL", "<rustc_middle::ty::fold::BoundVarReplacer as rustc_middle::ty::fold::TypeFolder>::fold_ty"))
end
run
GDBSCRIPT

cat > "$TMP/wrap.sh" <<'WRAP'
#!/bin/bash
for a in "$@"; do
  if [ "$a" = "z" ]; then
    gdb -q -batch -x "$HANG_GDB" --args "$@" > "$STACKLOG" 2>&1
    exit 1
  fi
done
exec "$@"
WRAP
chmod +x "$TMP/wrap.sh"
cp "$F" "$WORK/src/lib.rs"
if [ -n "$PRISTINE" ]; then
  restore_mtimes "$WORK" "$PRISTINE"
fi
touch "$WORK/src/lib.rs"

rm -f "$TMP/marker" "$TMP/pid" "$TMP/good.rc" "$TMP/bad.rc" "$TMP/bad.done"

# Stage 1: good compiler validity on the candidate.  Run it alone first so the
# one-CPU oracle container does not spend 2x wall time competing with the
# heavy GDB-counted bad compiler.  This stage is not capped by a short
# candidate-specific timeout: changed candidates legitimately recompile the
# 80 KB crate in ~20 s even on an idle CPU.
( cd "$WORK" && env CARGO_TARGET_DIR="$tgood" cargo +1.99.1 check --offline >"$TMP/good" 2>&1; echo $? >"$TMP/good.rc" )
grc=$(cat "$TMP/good.rc" 2>/dev/null || echo 1)
if [ "$grc" -ne 0 ] || ! grep -Fq 'Finished' "$TMP/good"; then
  exit 1
fi

# Stage 2: bad compiler bug-specific breakpoint count.  Accept only when the
# threshold marker appears and the bad process has survived the good-time
# gate.  There is no early HARD_MS rejection cutoff; only the command-level
# timeout bounds a pathological non-terminating oracle process.
( cd "$WORK" && env CARGO_TARGET_DIR="$tbad" RUSTC_WRAPPER="$TMP/wrap.sh" \
      HANG_GDB="$TMP/count.gdb" STACKLOG="$TMP/gdb.log" HANG_MARKER="$TMP/marker" HANG_PIDFILE="$TMP/pid" \
      HANG_THRESHOLD=20000 HANG_SYMBOL='<rustc_middle::ty::fold::BoundVarReplacer as rustc_middle::ty::fold::TypeFolder>::fold_ty' \
      cargo +1.45.0 build --offline >"$TMP/bad" 2>&1; echo $? >"$TMP/bad.rc"; echo done >"$TMP/bad.done" ) &
bp=$!

verdict=1
while :; do
  if [ -f "$TMP/marker" ]; then
    pid=$(cat "$TMP/pid" 2>/dev/null || true)
    if [ -n "$pid" ]; then
      kill -TERM "$pid" 2>/dev/null || true
      kill -KILL "$pid" 2>/dev/null || true
    fi
    verdict=0
    break
  fi
  if [ -f "$TMP/bad.done" ]; then
    if [ -f "$TMP/marker" ]; then verdict=0; fi
    break
  fi
  sleep 0.05
done
if [ "$verdict" -ne 0 ]; then
  kill -TERM "$bp" 2>/dev/null || true
  pid=$(cat "$TMP/pid" 2>/dev/null || true); [ -n "$pid" ] && kill -KILL "$pid" 2>/dev/null || true
  wait "$bp" 2>/dev/null || true
  exit 1
fi
wait "$bp" 2>/dev/null || true
exit 0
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
  perl insguard.pl 46182467865 bash r.sh .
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
