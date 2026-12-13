# program-reduction-dataset

A dataset for **program reduction** research: seed programs, oracles that decide
whether a candidate still reproduces a defect, and known-valid reduced programs.

The dataset is **tool-agnostic**. `predict.sh` is the only interface, so any
reduction engine — Perses, WDD, CDD, DRReduce, a veto predictor, or a plain shell
loop — can drive it.

[中文版](README.zh-CN.md)

## Layout

```
predict.sh                     the single entry point (batch + concurrent + docker)
datasets/
  manifest.json                index of every entry (generated; do not hand-edit)
  <compiler>/                  first level is the compiler family (clang, gcc, ecj, javac, ...)
    <bug-id>/                  one bug = one entry
      metadata.json            compiler, bug id, image + image id, sha256 of every file
      input/small.c            the seed program the reduction starts from
      oracle/r.sh              canonical oracle, byte-identical to the upstream benchmark
      oracle/r_parallel.sh     optional variant: same checks, scheduled concurrently
      golden/golden_*.c        known-valid reduced programs
schemas/dataset-entry.schema.json
```

The first level is the **compiler family**, not the project name: several bugs of
the same compiler share one toolchain and one docker image, so they can be run
side by side.

An entry is self-contained and reproducible when it has all of:

| Part | Requirement |
|---|---|
| `metadata.json` | compiler, bug id, language, provenance, image **and image id**, sha256 of every tracked file |
| `input/small.c` | the seed program; its sha256 matches the metadata |
| `oracle/r.sh` | canonical oracle, byte-identical to the upstream benchmark |
| `golden/` | at least one known-valid reduced program |

## Requirements

Docker, and the image pinned by the entry's metadata:

```bash
docker pull semashrink/lpr-clang-22382:role-correct
docker image inspect semashrink/lpr-clang-22382:role-correct --format '{{.Id}}'
# must equal the image_id in datasets/<compiler>/<bug-id>/metadata.json
```

## Using an entry

```bash
# Is this candidate still interesting?
./predict.sh clang-22382 candidate.c
#   exit 0   the candidate still reproduces the defect
#   exit 1   the candidate does not reproduce the defect
#   exit 125 infrastructure failure (container or harness problem)

# Judge a batch of candidates concurrently
PREDICT_JOBS=16 ./predict.sh clang-22382 candidates/
```

Results are printed to stdout as JSONL, one record per candidate:

```json
{"candidate":"candidate.c","candidate_sha256":"...","verdict":"preserved","harness_exit_code":"0","container_exit_code":0,"elapsed_seconds":0.352,"workdir":"..."}
```

`verdict` is one of `preserved`, `invalid_or_early_exit`, `timeout`,
`infrastructure_failure`.

### Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `PREDICT_JOBS` | 8 | how many candidates are judged concurrently |
| `PREDICT_MODE` | `docker-run` | `docker-run`: one fresh container per candidate. `pool`: long-lived containers, one `docker exec` per candidate |
| `PREDICT_ORACLE` | `oracle/r.sh` | oracle script, relative to the entry directory |
| `PREDICT_IMAGE` | from metadata | docker image to run |
| `PREDICT_CPUS` | 2 | cpu limit per container |
| `PREDICT_MEMORY` | 2g | memory limit per container |
| `PREDICT_TIMEOUT` | 90 | per-candidate timeout in seconds |
| `PREDICT_WORKDIR` | a fresh temp dir | where attempt artifacts are written |
| `PREDICT_OUTPUT` | — | also write the JSONL records to this file |

Pick `PREDICT_MODE` by the concurrency of your caller: a reducer that asks the
oracle one candidate at a time benefits from `pool`; one that evaluates many
candidates at once is better served by `docker-run`.

## Reproducing the dataset

The helper scripts live in the separate **`reduction-dataset-tools`** repository
so that this repository contains only data. They reach this repository through
`DATASET_ROOT` (default: `~/Code/program-reduction-dataset`).

### Verify the dataset is intact

```bash
cd reduction-dataset-tools
python3 validate_dataset.py
```

This re-hashes every tracked file and checks it against the entry metadata.

### Re-check the seed and the golden program

```bash
cd program-reduction-dataset
./predict.sh clang-22382 datasets/clang/clang-22382/input/small.c           # expect exit 0
./predict.sh clang-22382 datasets/clang/clang-22382/golden/golden_perses.c  # expect exit 0
```

### Rebuild the labelled trajectory

The recorded reduction trajectory (candidate program + oracle verdict per
candidate) is the training data for veto predictors. It is large, so it is
**not** kept in the repository; regenerate it from the recorded run:

```bash
cd reduction-dataset-tools
python3 extract_trajectory.py \
    --run <path-to-recorded-reduction-run>/<arm> \
    --out /tmp/traj
```

This writes `candidates/*.c` and `labels.jsonl` (one verdict per candidate).

### Re-import an entry from its upstream source

Every entry records where it came from in `metadata.json`:

```json
"source": {
  "repo": "https://github.com/XYZboom/perses",
  "path": "benchmark/clang-22382",
  "git_head": "1275732e73dee92807f966be269727f26a53a452"
}
```

```bash
git clone https://github.com/XYZboom/perses
cd reduction-dataset-tools
python3 import_target.py --compiler clang --bug 22382 \
    --source-dir ../perses/benchmark/clang-22382 \
    --image semashrink/lpr-clang-22382:role-correct \
    --source-repo ../perses
python3 update_entry.py --entry clang-22382
python3 build_manifest.py
python3 validate_dataset.py
```

## Changing an oracle

`oracle/r.sh` must stay byte-identical to the upstream benchmark: its sha256 is
recorded in the entry metadata, and any experiment that changes the oracle stops
being comparable to published results.

To change how the checks are scheduled, add a **separate variant file** (for
example `oracle/r_parallel.sh`) and prove it decides exactly like the canonical
one, on real candidates:

```bash
python3 check_oracle_equivalence.py --entry clang-22382 \
    --variant oracle/r_parallel.sh --labels /tmp/traj/labels.jsonl --jobs 24
```

The variant may only be used when the verdicts agree on every candidate. The
result is stored next to the oracle as `oracle/<variant>-equivalence-report.json`
and referenced from the entry metadata.

## Current entries

| Entry | Compiler | Language | Defect | Golden programs |
|---|---|---|---|---|
| `clang-22382` | clang | C | compiler ICE | 1 |
