#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry gcc-69459.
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
#     PREDICT_TIMEOUT     per-candidate timeout in seconds (default 240)
#     PREDICT_WORKDIR     scratch root (default: a fresh temporary directory)
#     PREDICT_OUTPUT      also write the JSONL results to this file
#
# The oracle is derived from https://gcc.gnu.org/bugzilla/show_bug.cgi?id=69459 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 8f8c25939cf76415010e6fa6a6bb5b1c1a706664fcf4edc7493263d38e310a18),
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
# The body below is the oracle script of gcc-69459; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/bin/bash
if [ "${PREDICT_NO_ASLR:-0}" != "1" ]; then
  exec env PREDICT_NO_ASLR=1 /usr/bin/setarch "$(uname -m)" -R /bin/bash "$0" "$@"
fi
# strict oracle for gcc-pr69459 (wrong-code): gcc-5.2.0 miscompiles, gcc-7.1.0 is correct.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
if [ $# -ge 1 ]; then CFILE=$1; else CFILE=${CFILE:-$HERE/seed.c}; fi
[ -s "$CFILE" ] || exit 1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
cp "$CFILE" "$tmp/seed.c" || exit 1
cd "$tmp"
( gcc-5.2.0 -O2 -w -fno-pie -Wl,-no-pie seed.c -o bad >/dev/null 2>&1; rc=$?; echo "$rc" >bad.rc ) &
bp=$!
( gcc-7.1.0 -O2 -w -fno-pie -Wl,-no-pie seed.c -o good >/dev/null 2>&1; rc=$?; echo "$rc" >good.rc ) &
gp=$!
wait "$bp" "$gp" 2>/dev/null || true
[ -f bad.rc ] && [ -f good.rc ] || exit 1
[ "$(cat bad.rc)" -eq 0 ] || exit 1
[ "$(cat good.rc)" -eq 0 ] || exit 1
bad=$(env -i PATH=/usr/bin:/bin LC_ALL=C TZ=UTC MALLOC_PERTURB_=165 ./bad 2>/dev/null) || exit 1
[ "$bad" = "8350a6010eb5c18f" ] || exit 1
good=$(env -i PATH=/usr/bin:/bin LC_ALL=C TZ=UTC MALLOC_PERTURB_=165 ./good 2>/dev/null) || exit 1
[ "$good" = "6350a601180c1a2e" ] || exit 1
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
  perl insguard.pl 12491939253 bash r.sh seed.c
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
  cp "$candidate" "$pool_dir/seed.c" || return 125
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
  cp "$candidate" "$dir/seed.c" || return 125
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
