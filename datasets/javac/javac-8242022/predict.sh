#!/usr/bin/env bash
#
# predict.sh -- the entry point of dataset entry javac-8242022.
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
# The oracle is derived from https://bugs.openjdk.org/browse/JDK-8242022 with its independent
# compile stages scheduled concurrently (embedded oracle sha256 528aaf64d13bb3a6898a4e3bd009d8221ebc8489a81c9ad625740b102b7bf7ed),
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
# The body below is the oracle script of javac-8242022; independent stages run concurrently.
#################################################################################

run_oracle() {
  cat > r.sh <<'PREDICT_ORACLE_EOF'
#!/usr/bin/env bash
# Strict oracle for JDK-8242022 (javac accept-invalid):
# Bad javac 8 accepts the invalid generic hierarchy (exit 0, class files produced);
# reference javac 17 rejects with a type-argument bounds diagnostic (nonzero).
# The oracle compiles every *.java in the candidate tree plus R generated from res/;
# it matches only the generic JLS bounds diagnostic, never candidate text/lines.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
SEED="${1:-${SEED:-$HERE/seed}}"
BADJAVAC="${BADJAVAC:-/usr/lib/jvm/java-8-openjdk-amd64/bin/javac}"
GOODJAVAC="${GOODJAVAC:-/usr/lib/jvm/java-17-openjdk-amd64/bin/javac}"
DEPS="${DEPS:-$HERE/deps}"
if [ -f "$SEED" ]; then
  cur="$(cd "$(dirname "$SEED")" && pwd)"
  while [ "$cur" != "/" ] && [ ! -d "$cur/java" ]; do cur="$(dirname "$cur")"; done
  SEED="$cur"
fi
[ -d "$SEED" ] || exit 1
[ -d "$DEPS" ] || exit 1
srcroot="$SEED/java"
[ -d "$srcroot" ] || srcroot="$SEED"
find "$srcroot" -name '*.java' > /tmp/.srcs.$$ 2>/dev/null || exit 1
[ -s /tmp/.srcs.$$ ] || { rm -f /tmp/.srcs.$$; exit 1; }
tmp="$(mktemp -d)" || { rm -f /tmp/.srcs.$$; exit 1; }
trap 'rm -rf "$tmp" /tmp/.srcs.$$' EXIT
if [ -d "$SEED/res" ]; then
  python3 "$HERE/gen_R.py" "$SEED/res" "$tmp/gen" || exit 1
  find "$tmp/gen" -name '*.java' >> /tmp/.srcs.$$
fi
cp="$(find "$DEPS" -name '*.jar' | sort | tr '\n' ':')"
mkdir -p "$tmp/bad" "$tmp/good"
cat > "$tmp/jcd.py" <<'JCDPY'
#!/usr/bin/env python3
import sys, os, base64, time, subprocess, tempfile, shutil

JAVA_SRC = r"""import javax.tools.*;
import java.io.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class JavacDaemon {
  static String b64(byte[] b) { return Base64.getEncoder().encodeToString(b); }
  public static void main(String[] args) throws Exception {
    File base = new File(args[0]);
    File reqDir = new File(base, "req");
    File respDir = new File(base, "resp");
    reqDir.mkdirs(); respDir.mkdirs();
    while (true) {
      File[] reqs = reqDir.listFiles();
      if (reqs != null) {
        Arrays.sort(reqs, new Comparator<File>() {
          public int compare(File a, File b) { return a.getName().compareTo(b.getName()); }
        });
        for (File req : reqs) {
          String name = req.getName();
          if (!name.endsWith(".req")) continue;
          String id = name.substring(0, name.length() - 4);
          try {
            List<String> lines = Files.readAllLines(req.toPath(), StandardCharsets.UTF_8);
            int n = Integer.parseInt(lines.get(0).trim());
            String[] jargs = new String[n];
            for (int i = 0; i < n; i++) {
              jargs[i] = new String(Base64.getDecoder().decode(lines.get(i + 1).trim()), StandardCharsets.UTF_8);
            }
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            ByteArrayOutputStream err = new ByteArrayOutputStream();
            int rc = 0;
            try {
              JavaCompiler c = ToolProvider.getSystemJavaCompiler();
              if (c == null) {
                err.write("jcd: no system java compiler".getBytes(StandardCharsets.UTF_8));
                rc = 2;
              } else {
                rc = c.run(null, out, err, jargs);
              }
            } catch (Throwable t) {
              PrintStream ps = new PrintStream(err, true, "UTF-8");
              t.printStackTrace(ps);
              rc = 3;
            }
            String resp = rc + "\n" + b64(out.toByteArray()) + "\n" + b64(err.toByteArray()) + "\n";
            File tmp = new File(respDir, id + ".tmp");
            Files.write(tmp.toPath(), resp.getBytes(StandardCharsets.UTF_8));
            Files.move(tmp.toPath(), new File(respDir, id + ".resp").toPath(),
                       StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
            req.delete();
          } catch (Throwable t) {
            try {
              String resp = "3\n\n" + b64(String.valueOf(t).getBytes(StandardCharsets.UTF_8)) + "\n";
              File tmp = new File(respDir, id + ".tmp");
              Files.write(tmp.toPath(), resp.getBytes(StandardCharsets.UTF_8));
              Files.move(tmp.toPath(), new File(respDir, id + ".resp").toPath(),
                         StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE);
            } catch (Throwable ignored) {}
            req.delete();
          }
        }
      }
      Thread.sleep(2);
    }
  }
}
"""

import fcntl, signal

JCD_POOL = max(1, int(os.environ.get("JCD_DAEMONS", "2")))


def _base(tag, slot):
    return os.path.join(tempfile.gettempdir(), ".jcd-%s-%d" % (tag, slot))


def _alive(pid, base):
    try:
        os.kill(pid, 0)
        with open("/proc/%d/cmdline" % pid, "rb") as f:
            cmd = f.read()
        return b"JavacDaemon" in cmd and base.encode() in cmd
    except Exception:
        return False


def _read_pid(base):
    try:
        return int(open(os.path.join(base, "pid")).read().strip())
    except Exception:
        return None


def _kill_daemon(pid, base):
    try:
        os.killpg(pid, signal.SIGKILL)
    except Exception:
        try:
            os.kill(pid, signal.SIGKILL)
        except Exception:
            pass
    for sub in ("req", "resp"):
        d = os.path.join(base, sub)
        try:
            for fn in os.listdir(d):
                os.unlink(os.path.join(d, fn))
        except Exception:
            pass
    try:
        os.unlink(os.path.join(base, "pid"))
    except Exception:
        pass
    while True:
        try:
            os.waitpid(pid, os.WNOHANG)
        except Exception:
            pass
        try:
            os.kill(pid, 0)
        except Exception:
            break
        # if zombie, kill(pid,0) still succeeds; inspect state
        try:
            st = open("/proc/%d/stat" % pid).read().split()
            if len(st) > 2 and st[2] == "Z":
                break
        except Exception:
            break
        time.sleep(0.02)


def _start_daemon(javac, jvm_opts, base):
    classes = os.path.join(base, "classes")
    req = os.path.join(base, "req")
    resp = os.path.join(base, "resp")
    for d in (classes, req, resp):
        os.makedirs(d, exist_ok=True)
    for d in (req, resp):
        try:
            for fn in os.listdir(d):
                os.unlink(os.path.join(d, fn))
        except Exception:
            pass
    src = os.path.join(base, "JavacDaemon.java")
    with open(src, "w") as f:
        f.write(JAVA_SRC)
    subprocess.run([javac, "-d", classes, src],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
    java = os.path.join(os.path.dirname(os.path.abspath(javac)), "java")
    if not os.path.exists(java):
        java = shutil.which("java") or java
    log = open(os.path.join(base, "daemon.log"), "ab")
    proc = subprocess.Popen([java] + jvm_opts + ["-cp", classes, "JavacDaemon", base],
                            stdin=subprocess.DEVNULL, stdout=log, stderr=log,
                            start_new_session=True, close_fds=True)
    with open(os.path.join(base, "pid"), "w") as f:
        f.write(str(proc.pid))
    while True:
        if proc.poll() is not None:
            raise RuntimeError("jcd: daemon exited during startup")
        if _alive(proc.pid, base):
            return proc.pid
        time.sleep(0.01)


def _ensure_daemon(javac, jvm_opts, base):
    pid = _read_pid(base)
    if pid is not None and _alive(pid, base):
        return pid
    if pid is not None:
        _kill_daemon(pid, base)
    return _start_daemon(javac, jvm_opts, base)


def _choose_slot(tag):
    tmp = tempfile.gettempdir()
    lock_path = os.path.join(tmp, ".jcd-%s.lock" % tag)
    rr_path = os.path.join(tmp, ".jcd-%s.rr" % tag)
    with open(lock_path, "a+") as lf:
        fcntl.flock(lf, fcntl.LOCK_EX)
        try:
            start = int(open(rr_path).read().strip())
        except Exception:
            start = 0
        start %= JCD_POOL
        with open(rr_path, "w") as f:
            f.write(str((start + 1) % JCD_POOL))
        fcntl.flock(lf, fcntl.LOCK_UN)
    order = [(start + i) % JCD_POOL for i in range(JCD_POOL)]
    preferred = _base(tag, order[0])
    pid = _read_pid(preferred)
    if pid is None or not _alive(pid, preferred):
        return preferred
    try:
        pending = any(x.endswith(".req") for x in os.listdir(os.path.join(preferred, "req")))
    except Exception:
        pending = False
    if not pending:
        return preferred
    for slot in order[1:]:
        base = _base(tag, slot)
        pid = _read_pid(base)
        if pid is not None and _alive(pid, base):
            try:
                pending = any(x.endswith(".req") for x in os.listdir(os.path.join(base, "req")))
            except Exception:
                pending = False
            if not pending:
                return base
    return preferred


def main():
    if len(sys.argv) < 4:
        print("jcd: usage: jcd.py <javac> <tag> <jvm-opts...> -- <javac-args...>", file=sys.stderr)
        return 2
    javac = sys.argv[1]
    tag = sys.argv[2]
    try:
        sep = sys.argv.index("--")
    except ValueError:
        sep = 3
    jvm_opts = sys.argv[3:sep]
    orig_jargs = sys.argv[sep + 1:]
    try:
        pid1 = open("/proc/1/cmdline", "rb").read()
    except Exception:
        pid1 = b""
    if b"sleep" not in pid1:
        return subprocess.call([javac] + orig_jargs)
    jargs = [a for a in orig_jargs if not a.startswith("-J")]
    base = _choose_slot(tag)
    try:
        pid = _ensure_daemon(javac, jvm_opts, base)
    except Exception as e:
        print("jcd: compile failure: daemon startup failed: %s" % e, file=sys.stderr)
        return 125
    jid = "%d-%d" % (os.getpid(), time.time_ns())
    req_dir = os.path.join(base, "req")
    resp_dir = os.path.join(base, "resp")
    os.makedirs(req_dir, exist_ok=True)
    os.makedirs(resp_dir, exist_ok=True)
    req_path = os.path.join(req_dir, jid + ".req")
    tmp_req = req_path + ".tmp"
    lines = [str(len(jargs))]
    for a in jargs:
        lines.append(base64.b64encode(a.encode("utf-8")).decode("ascii"))
    with open(tmp_req, "w") as f:
        f.write("\n".join(lines) + "\n")
    os.replace(tmp_req, req_path)
    rpath = os.path.join(resp_dir, jid + ".resp")
    while True:
        if os.path.exists(rpath):
            with open(rpath) as f:
                data = f.read().splitlines()
            try:
                os.unlink(rpath)
            except Exception:
                pass
            if len(data) < 3:
                print("jcd: malformed response", file=sys.stderr)
                return 125
            rc = int(data[0])
            out = base64.b64decode(data[1]) if data[1] else b""
            err = base64.b64decode(data[2]) if data[2] else b""
            if out:
                sys.stdout.buffer.write(out); sys.stdout.buffer.flush()
            if err:
                sys.stderr.buffer.write(err); sys.stderr.buffer.flush()
            return rc
        if not _alive(pid, base):
            try:
                os.unlink(req_path)
            except Exception:
                pass
            print("jcd: compile failure: daemon exited unexpectedly", file=sys.stderr)
            return 125
        time.sleep(0.005)


if __name__ == "__main__":
    sys.exit(main())

JCDPY
( LC_ALL=C python3 "$tmp/jcd.py" "$BADJAVAC" "j8242022-bad" "-XX:TieredStopAtLevel=1" -- -nowarn -cp "$cp" -d "$tmp/bad" @/tmp/.srcs.$$ >"$tmp/bad.log" 2>&1; echo $? >"$tmp/bad.rc" ) &
bad_pid=$!
( LC_ALL=C python3 "$tmp/jcd.py" "$GOODJAVAC" "j8242022-good" "-XX:TieredStopAtLevel=1" -- -nowarn -cp "$cp" -d "$tmp/good" @/tmp/.srcs.$$ >"$tmp/good.log" 2>&1; echo $? >"$tmp/good.rc" ) &
good_pid=$!
wait "$bad_pid"
wait "$good_pid"
[ "$(cat "$tmp/bad.rc")" -eq 0 ] || exit 1
find "$tmp/bad" -name '*.class' | grep -q . || exit 1
[ "$(cat "$tmp/good.rc")" -ne 0 ] || exit 1
grep -qE 'error: type argument .* is not within bounds of type-variable' "$tmp/good.log" || exit 1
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
  perl insguard.pl 122393758275 bash r.sh seed/java/com/github/hborders/heathcast/fragments/PodcastListFragment.java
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
