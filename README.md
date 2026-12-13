# program-reduction-dataset

程序缩减（program reduction）数据集仓库。

目标：构建一个**足够大、足够有用、可复现**的程序缩减数据集，用来
1. 复现已有缩减实验（Perses / WDD / CDD / DRReduce / veto 等），
2. 训练与评测「oracle 预拒绝（veto）」类的预测器，
3. 支撑**并行**缩减实验：oracle 支持批量并发调用，机器多核能被真正用上。

## 一句话用法

```bash
# 判定一个候选程序是否仍然复现缺陷
./predict.sh clang-22382 candidate.c          # exit 0 = 仍复现，exit 1 = 不复现

# 批量并发判定（并发度由环境变量控制）
PREDICT_JOBS=16 PREDICT_MODE=pool ./predict.sh clang-22382 candidates/
```

`predict.sh` 是数据集的**唯一接口**，与任何缩减工具解耦：Perses、WDD、CDD、
DRReduce、veto 预测器或一个普通 shell 循环都能驱动它。

## 目录布局

```
predict.sh                     统一入口（批量 + 并发 + docker 执行模型）
datasets/
  manifest.json                全量条目索引（生成物，不要手改）
  <compiler>/                  一级目录 = 编译器名称（clang / gcc / ecj / javac / rust / go ...）
    <bug-id>/                  一个 bug = 一个数据集条目
      metadata.json            元数据：编译器、bug id、镜像与镜像 ID、全部文件 sha256
      input/
        small.c                缩减起点（= 上游 benchmark 的种子输入）
      oracle/
        r.sh                   canonical oracle 脚本（与上游逐字节相同，sha256 钉死）
        r_parallel.sh          可选：并发版 oracle（语义等价，有等价性报告背书）
      golden/
        golden_perses.c        已知合法终态，用来确认 oracle 语义仍然正确
tools/                         导入 / 校验 / 测量 / 等价性检查
docs/CONCURRENCY.md           并发与执行模型的全部实测数字
schemas/dataset-entry.schema.json
```

**分类原则**：一级目录是**编译器名称**，不是项目名。同一编译器的多个 bug
共享同一套 oracle 镜像与编译器版本，因此可以并行跑。

### 缩减轨迹（按需生成，不入库）

带标签的缩减轨迹（每个候选程序 + oracle 判决）是 veto 预测器的训练数据，
但体积大（clang-22382：3558 个候选 = 81 MB），因此**不放在仓库里**。
需要时从一次真实 run 重新抽取：

```bash
python3 tools/extract_trajectory.py \
    --run ~/Code/SemaShrink/reproductions/clang-22382-cdd-veto-20261212-233000/arm-t4-baseline \
    --out datasets/clang/clang-22382/trajectory
```

该命令产出 `trajectory/candidates/*.c`（候选程序）与 `trajectory/labels.jsonl`
（逐候选判决：preserved / invalid）。`tools/check_oracle_equivalence.py` 的
`--labels` 参数直接吃这个 `labels.jsonl`。

## 数据集条目契约

一个条目必须自洽可复现，缺一不可：

| 项 | 要求 |
|---|---|
| `metadata.json` | 编译器、bug id、语言、上游出处、镜像与镜像 ID、全部文件 sha256 |
| `input/small.c` | 缩减起点，sha256 与 metadata 一致 |
| `oracle/r.sh` | canonical oracle。**必须与上游 benchmark 逐字节相同** |
| `golden/` | 至少一个已知合法终态，用来验证 oracle 语义 |
| `image` + `image_id` | docker 镜像名与镜像 ID（ID 钉死，避免镜像漂移） |

## 环境变量

| 变量 | 默认 | 作用 |
|---|---|---|
| `PREDICT_JOBS` | 8 | 同时判定的候选数 |
| `PREDICT_MODE` | `docker-run` | `docker-run` = 每候选一个容器；`pool` = 常驻容器 + exec（更快） |
| `PREDICT_ORACLE` | `oracle/r.sh` | 相对条目目录的 oracle 脚本路径 |
| `PREDICT_IMAGE` | 取自 metadata | docker 镜像 |
| `PREDICT_CPUS` | 2 | 每个容器的 CPU 上限 |
| `PREDICT_MEMORY` | `2g` | 每个容器的内存上限 |
| `PREDICT_TIMEOUT` | 90 | 单候选超时（秒） |
| `PREDICT_WORKDIR` | 临时目录 | 落盘位置 |
| `PREDICT_OUTPUT` | — | 额外把 JSONL 结果写到该文件 |

## 当前条目

| 条目 | 编译器 | 镜像 | golden |
|---|---|---|---|
| `clang-22382` | clang | `semashrink/lpr-clang-22382:role-correct` | `golden_perses.c` |

轨迹来源：一次真实的 Perses CDD 缩减 run（`--threads 4`，3558 个候选，
preserved 639 / rejected 2919），可用上面的命令随时重建。

## 工具

```bash
# 导入 / 刷新一个条目
python3 tools/import_target.py --compiler clang --bug 22382 \
    --source-dir ~/Code/perses-semashrink/benchmark/clang-22382 \
    --image semashrink/lpr-clang-22382:role-correct

# 从一次真实 run 抽取带标签轨迹
python3 tools/extract_trajectory.py --run <run dir> --out <entry>/trajectory

# 校验全库（sha256 一致性、契约完整性）
python3 tools/validate_dataset.py

# 重建 manifest.json
python3 tools/build_manifest.py

# oracle 等价性检查（canonical vs 并发版 vs 记录 label）
python3 tools/check_oracle_equivalence.py --entry clang-22382 \
    --variant oracle/r_parallel.sh \
    --labels datasets/clang/clang-22382/trajectory/labels.jsonl --jobs 24

# 吞吐测量
bash tools/sweep_throughput.sh 400 "docker-run pool" "2" "1 4 16 32"
```

## 并发

见 `docs/CONCURRENCY.md`。要点：

- oracle 的**单次调用**内部是串行的（每个编译阶段都是单线程），给容器多分核无效；
- 机器利用率来自**候选之间**的并发：`PREDICT_JOBS` 控制；
- 实测 32 核机器上，批量并发判定可达 **80 cand/s**（串行 7.3 cand/s，约 11×）；
- `PREDICT_MODE=pool`（常驻容器 + exec）省掉重复的容器创建：串行时 **105ms → 61ms**
  每候选（1.7×），低并发下整体吞吐 1.5×。
