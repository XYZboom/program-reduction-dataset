# program-reduction-dataset

**程序缩减**（program reduction）数据集仓库：收录缩减起点程序、用于判定「候选是否仍复现缺陷」的
oracle，以及已知的合法终态程序。

数据集**与缩减工具无关**。`predict.sh` 是唯一接口，任何缩减引擎——Perses、WDD、CDD、
DRReduce、veto 预测器，或一个普通 shell 循环——都能直接驱动它。

[English version](README.md)

## 目录布局

```
predict.sh                     唯一入口（批量 + 并发 + docker 执行）
datasets/
  manifest.json                全量条目索引（生成物，不要手改）
  <compiler>/                  一级目录 = 编译器家族（clang / gcc / ecj / javac / ...）
    <bug-id>/                  一个 bug = 一个条目
      metadata.json            编译器、bug id、镜像与镜像 ID、全部文件 sha256
      input/small.c            缩减起点程序
      oracle/r.sh              canonical oracle，与上游 benchmark 逐字节相同
      oracle/r_parallel.sh     可选变体：检查项相同，调度方式改为并发
      golden/golden_*.c        已知的合法终态程序
schemas/dataset-entry.schema.json
```

一级目录是**编译器家族**，不是项目名：同一编译器的多个 bug 共享同一套工具链与同一个
docker 镜像，因此可以并排跑。

一个条目自洽且可复现的条件（缺一不可）：

| 部分 | 要求 |
|---|---|
| `metadata.json` | 编译器、bug id、语言、出处、镜像**与镜像 ID**、全部被跟踪文件的 sha256 |
| `input/small.c` | 缩减起点，其 sha256 与 metadata 一致 |
| `oracle/r.sh` | canonical oracle，与上游 benchmark 逐字节相同 |
| `golden/` | 至少一个已知合法终态程序 |

## 环境要求

需要 Docker，以及条目 metadata 里钉死的镜像：

```bash
docker pull semashrink/lpr-clang-22382:role-correct
docker image inspect semashrink/lpr-clang-22382:role-correct --format '{{.Id}}'
# 必须等于 datasets/<compiler>/<bug-id>/metadata.json 里的 image_id
```

## 使用条目

```bash
# 这个候选程序是否仍然「有意思」？
./predict.sh clang-22382 candidate.c
#   exit 0   候选仍然复现缺陷
#   exit 1   候选不再复现缺陷
#   exit 125 基础设施故障（容器或 harness 出问题）

# 并发判定一批候选
PREDICT_JOBS=16 ./predict.sh clang-22382 candidates/
```

结果以 JSONL 打到 stdout，每个候选一行：

```json
{"candidate":"candidate.c","candidate_sha256":"...","verdict":"preserved","harness_exit_code":"0","container_exit_code":0,"elapsed_seconds":0.352,"workdir":"..."}
```

`verdict` 取值：`preserved`、`invalid_or_early_exit`、`timeout`、`infrastructure_failure`。

### 环境变量

| 变量 | 默认 | 含义 |
|---|---|---|
| `PREDICT_JOBS` | 8 | 同时判定的候选数 |
| `PREDICT_MODE` | `docker-run` | `docker-run`：每个候选新建一个容器；`pool`：常驻容器，每候选一次 `docker exec` |
| `PREDICT_ORACLE` | `oracle/r.sh` | oracle 脚本路径，相对条目目录 |
| `PREDICT_IMAGE` | 取自 metadata | 使用的 docker 镜像 |
| `PREDICT_CPUS` | 2 | 每个容器的 CPU 上限 |
| `PREDICT_MEMORY` | 2g | 每个容器的内存上限 |
| `PREDICT_TIMEOUT` | 90 | 单候选超时（秒） |
| `PREDICT_WORKDIR` | 临时目录 | 每次尝试的落盘位置 |
| `PREDICT_OUTPUT` | — | 额外把 JSONL 结果写到该文件 |

按调用方的并发度选 `PREDICT_MODE`：一次只问一个候选的缩减器适合 `pool`；
同时评估多个候选的适合 `docker-run`。

## 复现数据集

辅助脚本放在独立的 **`reduction-dataset-tools`** 仓库，因此本仓库只存放数据。
脚本通过 `DATASET_ROOT` 指向本仓库（默认 `~/Code/program-reduction-dataset`）。

### 校验数据集是否完整

```bash
cd reduction-dataset-tools
python3 validate_dataset.py
```

它会重新计算每个被跟踪文件的 sha256，并与条目 metadata 比对。

### 复核起点程序与 golden 程序

```bash
cd program-reduction-dataset
./predict.sh clang-22382 datasets/clang/clang-22382/input/small.c           # 期望 exit 0
./predict.sh clang-22382 datasets/clang/clang-22382/golden/golden_perses.c  # 期望 exit 0
```

### 重新生成带标签的缩减轨迹

缩减轨迹（每个候选程序 + oracle 判决）是 veto 预测器的训练数据。体积较大，
因此**不入库**；从记录下来的 run 重新生成：

```bash
cd reduction-dataset-tools
python3 extract_trajectory.py \
    --run <缩减 run 目录>/<arm> \
    --out /tmp/traj
```

产出 `candidates/*.c`（候选程序）与 `labels.jsonl`（逐候选判决）。

### 从上游重新导入条目

每个条目都在 `metadata.json` 里记录了出处：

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

## 修改 oracle

`oracle/r.sh` 必须与上游 benchmark 逐字节相同：它的 sha256 记在条目 metadata 里，
一旦 oracle 被改动，实验结果就无法与已发表的工作对比。

若要改变检查项的**调度方式**，请另存一个**变体文件**（例如 `oracle/r_parallel.sh`），
并证明它与 canonical 的判决逐条一致：

```bash
python3 check_oracle_equivalence.py --entry clang-22382 \
    --variant oracle/r_parallel.sh --labels /tmp/traj/labels.jsonl --jobs 24
```

只有当所有候选的判决都一致时，变体才可使用。检查结果保存在 oracle 旁边的
`oracle/<变体名>-equivalence-report.json`，并由条目 metadata 引用。

## 当前条目

| 条目 | 编译器 | 语言 | 缺陷类型 | golden 程序数 |
|---|---|---|---|---|
| `clang-22382` | clang | C | 编译器 ICE | 1 |
