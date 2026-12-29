# program-reduction-dataset

A dataset for **program reduction** research: seed programs and oracles that
decide whether a candidate still reproduces a defect.

The dataset is **tool-agnostic**. `predict.sh` is the only interface, so any
reduction engine — Perses, WDD, CDD, DRReduce, or a plain shell loop — can
drive it.

[中文版](README.zh-CN.md)

## What this repository contains

Things a **user** of the dataset needs:

1. **Build (user side)** — the recipe for the oracle images: `docker/`.
2. **Use (user side)** — the entries and their judging script: `datasets/`.
3. **Check (user side)** — `smoke_test.py`: a quick check that the local Docker
   images and a representative entry of each toolchain run.

Nothing that only the *dataset producer* needs lives here. A checkout of this
repository is therefore exactly what a user needs, with no build-time
leftovers.

## Layout

```
smoke_test.py                  quick infrastructure smoke test (see below)
docker/                        build recipes for the oracle images
  Dockerfile.base              the shared build base of the toolchains
  Dockerfile.runtime           the run-time base of the oracle images
  Dockerfile.llvm              one LLVM/Clang version, from source
  Dockerfile.gcc               one GCC version, from source
  Dockerfile.compcert          the CompCert reference compiler, from source
  Dockerfile.compilerrt         the sanitizer runtimes of a clang
  Dockerfile.rust-base         the run-time base of the Rust oracles
  Dockerfile.rust-toolchain    one rustc version, from the component tarballs
  Dockerfile.xml-base          the run-time base of the XML oracles
  Dockerfile.xml-jars          the BaseX, Saxon and resolver jars
  Dockerfile.toolchain-<set>   the toolchain set of a compiler family
  Dockerfile.toolchain-clf     the CLF IR printer and compilers of the CLF-IR entries
  clf-print/ClfPrint.kt        the small IR-printing helper the CLF-IR oracle calls
  Dockerfile.<entry-id>        the image of an entry that needs extra image environment
  build-toolchain.sh           builds the toolchain images
  build-all.sh                 builds the toolchain and/or entry images
  build-rust-xml.sh            builds the Rust and XML toolchain images
  build-rust-xml-entries.sh    builds the Rust and XML entry images
  pool.sh                      optional: pre-start/stop a container pool for an entry
datasets/
  <compiler>/                  first level is the compiler family
                               (clang, gcc, rust, xml, kotlin, groovy, scala3, javac)
    <bug-id>/                  one bug = one entry
      predict.sh               the entry's own entry point (self-contained)
      input/<seed>             the seed program the reduction starts from
                               (small.c, mutant.rs, input.xml or program.json);
                               CLF-IR entries may hold additional reduced programs
                               input/program_NNN.json sharing this entry's oracle
                               and base image
      metadata.json            image name + id, provenance, sha256 of every file
```

An entry directory is self-contained: copy `datasets/<compiler>/<bug-id>/`
anywhere and its `predict.sh` still works.

A few bug ids whose upstream tracker entry is marked `RESOLVED DUPLICATE` of
another bug in this dataset carry only a `DUPLICATE.md` note pointing at the
canonical entry directory; they have no seed, oracle or metadata of their own.

## The oracle

Every entry carries the **oracle of that bug**. It is derived from the upstream
oracle of that bug (for Perses benchmark entries, `benchmark/<bug-id>/r.sh`);
independent compile stages are **scheduled concurrently**. Where the bug has an
observable compiler diagnostic, the oracle additionally requires a
**bug-specific diagnostic signature** (literal diagnostic substrings, recorded
in `metadata.json` under `oracle.defect_signature`). Where the defect has no
diagnostic text, a few entries instead enforce **bug-specific control checks**
(compiler configurations under which a candidate of *another* bug is already
wrong; recorded under `oracle.control_checks`). The exit-code meaning is:

| oracle exit | meaning |
|---|---|
| 0 | the candidate still reproduces the defect (interesting) |
| 1 | the candidate does not reproduce the defect (rejected) |

`metadata.json` records the sha256 of the upstream script
(`oracle.upstream_sha256`), the scheduling of the oracle
(`oracle.scheduling`) and, when present, the diagnostic signature
(`oracle.defect_signature`) or the control checks
(`oracle.control_checks`). The upstream script is kept as provenance; an
entry's oracle may add checks beyond the upstream script.

For the **CLF-IR entries** (`kotlin`, `groovy`, `scala3`, `javac`) the oracle is
not the upstream `r.sh`: the candidate is a CLF IR program (JSON), which the
oracle prints to source files with the pinned CLF v0.2.0 IR printer, compiles
with the pinned compiler of that bug, and compares the diagnostics with the
normalized **defect signature** (a regular expression over the compiler
diagnostic — its category and structural shape such as modifiers, genericity
and type form, with no program identifiers) recorded in `metadata.json` under
`clf.defect_signature`. The exit-code meaning is the same: 0 = the candidate
still triggers the recorded defect, 1 = rejected (including candidates that are
not valid IR programs).

## Step 1 — build (user side)

```bash
cd docker
./build-all.sh --toolchain         # the toolchain images (the compilers)
./build-all.sh --entries           # the per-entry images (only the entries that need one)
./build-all.sh --entries --family rust    # only the rust per-entry images
./build-all.sh --entry rust-70746  # one per-entry image
./build-all.sh --push              # and publish through push-images.sh
```

The images are **self-owned**: every compiler is built from pinned sources by
the recipes in this directory, and they are layered so that the expensive
layers are shared:

```
program-reduction/base:14.04            the build base (OS + build tools)
program-reduction/llvm-<version>        one LLVM/Clang per source build
program-reduction/gcc-<version>         one GCC per source build
program-reduction/compcert-3.5          the CompCert reference compiler
program-reduction/compilerrt-<version>  the sanitizer runtimes of a clang
program-reduction/rust-base:22.04       the run-time base of the Rust oracles
program-reduction/rust-<version>        one rustc version
program-reduction/toolchain-rust        the toolchain set of the rust entries
program-reduction/xml-base:22.04        the run-time base of the XML oracles
program-reduction/xml-jars              the BaseX, Saxon and resolver jars
program-reduction/toolchain-xml         the toolchain set of the xml entries
program-reduction/toolchain-clang       the toolchain set of the clang entries
program-reduction/toolchain-gcc         the toolchain set of the gcc entries
program-reduction/toolchain-clf         the CLF IR printer and compilers (CLF v0.2.0)
program-reduction/toolchain-c-cpp   gcc-13, clang-15/18 and LLVM 21.1.0 (unknown-location C/C++ entries)
program-reduction/toolchain-jvm-compilers  JDKs 8/17/21, ECJ, Checker Framework and kotlinc (JVM entries)
program-reduction/toolchain-go  Go 1.22-1.28-devel, gccgo-14 and qemu-riscv64 (Go entries)
program-reduction/toolchain-rustc-compilers rustup toolchains for the Rust entries (2017-2026)
program-reduction/<entry-id>:latest     per-entry image when the entry needs extra image environment;
                                        entries sharing an environment use the family toolchain image directly
```

The Rust and XML families are built by their own script:

```bash
cd docker
./build-rust-xml.sh rust-base       # the run-time base of the Rust oracles
./build-rust-xml.sh rust-versions   # every rustc version
./build-rust-xml.sh toolchain-rust  # the toolchain set of the rust entries
./build-rust-xml.sh xml-base        # the run-time base of the XML oracles
./build-rust-xml.sh xml-jars        # the jars
./build-rust-xml.sh toolchain-xml   # the toolchain set of the xml entries
./build-rust-xml-entries.sh         # the per-entry Rust images that need ENV PATH
```

The Rust oracles call `rustup`, the way the upstream scripts do. The oracle
containers have no network, so the toolchains are baked into the image and the
`rustup` of the image resolves them from there; the versions are the ones the
upstream scripts ask for, and the archives are pinned by their sha256. The
oracles that call the bare `rustc` get the exact nightly their bug report
names as the default toolchain of their entry image.

The XML oracles run a Java program and compare its answer with the answer of
a reference implementation. The image carries the Java runtime and the jars;
`$XML_JAR_DIR` points at the jars, as the upstream scripts expect.

The toolchain build is long — the compilers are built from source, so expect
a few hours for the whole set — while the few per-entry images that set an
extra environment are thin layers on top of it and take seconds. Every
source archive is pinned by its sha256; the digests live in
`docker/build-toolchain.sh` and `docker/build-rust-xml.sh`.

The compilers are the ones the oracle scripts call: clang 3.4.2 … 7.1.0, gcc
4.8.0 … 7.1.0, each with a wrapper in `/usr/bin`, and the CompCert reference
compiler `ccomp`, which the oracle scripts of the gcc bugs call as their
reference compiler. All of them are built with assertions enabled, because
the oracle expects the compiler to abort on the defect.

`ccomp` is CompCert 3.5's C compiler in interpreter mode
(<https://github.com/AbsInt/CompCert>); it is built from source together with
the OCaml compiler, menhir, findlib, camlp5 and Coq it needs. CompCert is
distributed in source form only and is licensed under the INRIA Non-Commercial
License Agreement (research/evaluation use) — the same terms apply to the
images built here.

Two details of the image are worth knowing, because the oracle scripts depend
on them:

* the oracle scripts compile with `-m32`, so the images carry the 32-bit
  runtime (the 32-bit libgcc and crt objects of the gcc we built), and the
  `clang` binaries link through `/usr/bin/gcc`, which points at that gcc;
* the oracle scripts compile with `-fsanitize=undefined` (and one with
  `-fsanitize=memory`), so the clang images carry the matching sanitizer
  runtimes, for 64-bit and for 32-bit.

The image of an entry is recorded in the entry's `metadata.json`: entries with
the same environment share their family's `program-reduction/toolchain-*` image
directly, while only entries that need extra image environment use a per-entry
`program-reduction/<entry-id>:latest` image.

### Published images

The images are also published on Docker Hub, one repository with one tag per
image (replace `<account>` with the publishing account) — the same layout the
upstream benchmark images use:

```bash
docker pull <account>/program-reduction:toolchain-clf
docker pull <account>/program-reduction:rust-70746
```

The tag of an image is the name of the local image without the `program-reduction/`
prefix. Most entries use their family's `program-reduction/toolchain-*` image
directly; only entries that need an extra image environment (currently the four
Rust entries that set `ENV PATH`) have a per-entry thin image. The registry
stores the family layers once and every tag built on them shares those layers.

Two things to know before pulling a whole set:

* **Docker Hub counts a pull per image.** An anonymous client may pull 100
  images per six hours and an authenticated personal account 200, so pulling
  every family toolchain image and the four per-entry images can exhaust the
  budget of one client. Pull only the family image and the entry images you
  need; the layers are shared, so the other images cost almost nothing.
* **The published images are a convenience, not the contract.** The images are
  rebuilt from the pinned sources by the recipes in `docker/`; a local rebuild
  produces the same environment, while its local image id can differ from the
  registry config digest recorded in `metadata.json`.

## Step 2 — use (user side)

```bash
# Is this candidate still interesting?
datasets/clang/clang-22382/predict.sh candidate.c
#   exit 0   the candidate still reproduces the defect
#   exit 1   the candidate does not reproduce the defect
#   exit 125 infrastructure failure (container or harness problem)

# Judge a batch of candidates concurrently
PREDICT_JOBS=16 datasets/clang/clang-22382/predict.sh candidates/

# Keep the machine-readable records
PREDICT_OUTPUT=/tmp/results.jsonl datasets/clang/clang-22382/predict.sh candidates/
```

The entry script can also be called directly:

```bash
cd datasets/clang/clang-22382
./predict.sh input/small.c
```

Results are printed to stdout as JSONL, one record per candidate:

```json
{"candidate":"candidate.c","candidate_sha256":"...","verdict":"preserved","harness_exit_code":"0","container_exit_code":0,"elapsed_seconds":0.352,"workdir":"..."}
```

`verdict` is one of `preserved`, `invalid_or_early_exit`, `timeout`,
`infrastructure_failure`.

### Check that an entry reproduces its own defect

The seed program of an entry is a program that reproduces the defect, so the
entry must judge it as interesting:

```bash
datasets/clang/clang-22382/predict.sh datasets/clang/clang-22382/input/small.c   # expect exit 0
datasets/rust/rust-44800/predict.sh datasets/rust/rust-44800/input/mutant.rs   # expect exit 0
datasets/xml/xml-071d221-1/predict.sh datasets/xml/xml-071d221-1/input/input.xml # expect exit 0
datasets/kotlin/kotlin-74147/predict.sh datasets/kotlin/kotlin-74147/input/program.json # expect exit 0
```

Several `predict.sh` processes of the same entry may run at the same time: the
candidate directories are unique across processes, not only within one call.

### Quick smoke test

`smoke_test.py` checks that the local setup is complete before a reduction
run. From the repository root:

```bash
python3 smoke_test.py                 # about 10s: metadata, images, four seeds
python3 smoke_test.py --no-run        # metadata and image presence only
python3 smoke_test.py --hashes        # also verify every recorded sha256
python3 smoke_test.py --all           # seed-check all entries (slower)
python3 smoke_test.py rust/rust-164141
```

The default seed check picks one representative entry per toolchain environment
(C/C++, JVM, Go, Rust). It exits 0 only when every check passes.

### Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `PREDICT_JOBS` | 1 | how many candidates are judged concurrently |
| `PREDICT_IMAGE` | from metadata | docker image to run |
| `PREDICT_CPUS` | 2 | cpu limit per container |
| `PREDICT_MEMORY` | 2g | memory limit per container |
| `PREDICT_TIMEOUT` | 90 | per-candidate timeout in seconds |
| `PREDICT_WORKDIR` | a fresh temp dir | where attempt artifacts are written |
| `PREDICT_OUTPUT` | — | also write the JSONL records to this file |
| `PREDICT_KEEP_WORK` | — | keep the attempt directory instead of deleting it |
| `PREDICT_POOL_STATE` | `<entry>/.docker-pool.state` | pool state file |
| `PREDICT_POOL_DIR` | `<entry>/.docker-pool` | host directory mounted at `/results` in pool containers |

### Concurrency control

Two knobs, at two levels:

* **Candidates** — `PREDICT_JOBS=N` judges N candidates at the same time.
  Every candidate gets its own container, so the judgements stay isolated.
* **Containers** — `docker/pool.sh up` pre-starts a pool of long-lived containers
  that `predict.sh` then reuses with `docker exec`, instead of paying the
  container start-up for every candidate:

  ```bash
  ./docker/pool.sh up datasets/clang/clang-22382 16  # 16 containers, sharing .docker-pool/
  PREDICT_JOBS=16 datasets/clang/clang-22382/predict.sh candidates/
  ./docker/pool.sh down datasets/clang/clang-22382
  ```

  The pool containers share the host directory `.docker-pool/`, mounted at
  `/results` inside the container; `predict.sh` copies each candidate there and
  runs the oracle inside it.

Both levels are optional and independent: with no pool, `predict.sh` starts a
fresh container per candidate.

## Using the dataset without breaking it

The entries are a **frozen artifact**. Use them as they are:

* do not edit an entry's `predict.sh`, its seed program or `metadata.json`, or
  the repository-level `docker/pool.sh`;
* do not edit the image recipes in `docker/` to make an experiment work.

The only reason to change an entry is a **reproducibility problem** in the
dataset itself, and it has to be backed by evidence:

1. the entry no longer reproduces its own defect
   (`datasets/<compiler>/<bug-id>/predict.sh datasets/<compiler>/<bug-id>/input/<seed>`
   no longer exits 0), or
2. the sha256 recorded in `metadata.json` no longer matches the file.

Report such a problem with the failing command and its output; do not hand-edit
the entry.

## Provenance

Every entry records where it came from in `metadata.json`:

```json
"source": {
  "repo": "https://github.com/<owner>/<repo>",
  "path": "CLF-IR",
  "git_head": "e8b42294883c396e5c8032db3df1d3ac0a540c5b"
}
```

The CLF-IR entries additionally record the upstream repository commit that contains
their source programs; the other entries record their upstream repository and
path without a `git_head`.

The entry's `metadata.json` also records the sha256 of every file in the entry
directory, so a user can check that the entry is the one the dataset shipped.

## Rebuilding the dataset

Rebuilding the dataset from upstream sources is a producer-side task and is not
part of this repository; a checkout is self-contained for users.
