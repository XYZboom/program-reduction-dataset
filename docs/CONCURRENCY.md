# 并发与执行模型

本文件记录数据集侧的全部实测数字。每个数字都来自仓库里的工具脚本，可复跑。

机器：32 核 / 60 GB 内存 / Ubuntu 24.04（宿主 glibc 2.39）。
镜像：`semashrink/lpr-clang-22382:role-correct`
（`sha256:5e56a833fe8d27f33e09df001d4434fed587cad4af74ec5f095e7d197792eca7`，Ubuntu 14.04，glibc 2.19）。

---

## 1. 单个候选的 oracle 内部耗时

clang-22382 的 canonical oracle 顺序执行 7 个阶段。容器内实测（`--cpus 2`，80 KB 种子程序）：

| 阶段 | 墙钟 |
|---|---|
| sanity-clang（`clang -pedantic -c`） | 0.032 s |
| sanity-gcc（`gcc -Wall`） | 0.073 s |
| ref-build（`clang -fsanitize=undefined`） | 0.060 s |
| ref-run | 0.001 s |
| good-build（`clang -O0`） | 0.034 s |
| good-run | 0.001 s |
| bad-build-ice（`clang-3.6.0 -O3`） | 0.096 s |
| **合计** | **≈ 0.30 s** |

**给单个候选多分核无效**：把容器从 `--cpus 2` 改成 `--cpus 8`，各阶段墙钟不变
（0.032/0.073/0.060/… 完全一致）——每个编译阶段本身都是单线程的。
⇒ 机器利用率只能靠**候选之间**的并发来提升，不能靠单个候选吃更多核。

---

## 2. 候选之间并发：吞吐随 PREDICT_JOBS 变化

工具：`tools/measure_throughput.sh`，300 个真实候选（取自 clang-22382 轨迹）。

| PREDICT_JOBS | 墙钟 | 吞吐 | 相对串行 |
|---|---|---|---|
| 1 | 42.80 s | 7.01 cand/s | 1.0× |
| 4 | 11.56 s | 25.95 cand/s | 3.7× |
| 8 | 7.16 s | 41.90 cand/s | 6.0× |
| **16** | **5.40 s** | **55.56 cand/s** | **7.9×** |
| 24 | 5.58 s | 53.76 cand/s | 7.7× |
| 32 | 5.84 s | 51.37 cand/s | 7.3× |

16 之后不再提升（甚至略降）：瓶颈转到 docker 容器创建本身（见下节）。
**推荐默认 `PREDICT_JOBS=16`**（= 核数的一半，留出余量给宿主与编译器的子进程）。

---

## 3. 执行模型对比：docker 启动开销占 78%

工具：`tools/measure_execution_models.sh`，同一批候选、同一份 canonical `r.sh`。

| 模型 | 每候选耗时 | 说明 |
|---|---|---|
| A. `docker run --rm`（每候选一个新容器） | **105 ms** | 当前默认 |
| B. 常驻容器 + `docker exec` | **61 ms** | 省掉重复的容器创建 |
| C. 原生执行（工具链导出到宿主，不用 docker） | 见 §5 | docker 完全退出链路 |

对照：**空容器启动**（`docker run ... exit 0`）单独就要 **82 ms**。
⇒ A 的 105 ms 里，82 ms 是容器创建，只有约 20 ms 是真正的编译工作。

**结论：省 docker 启动开销是这里最大的一块可优化空间。**

---

## 4. 踩坑：exec 时 PATH 变了会让每个候选等满 10 s timeout

第一次做「常驻容器 + exec」时每候选 10.3 s，比 `docker run` 还慢 100 倍。根因：

- provider 的容器脚本会把 `/opt/llvm-3.6.0-debug/bin/clang` 软链成
  `/tmp/semashrink-source-compiler/clang-3.6.0`，并把该目录放在 `PATH` **最前面**。
- 镜像自带的 `PATH` 里 `/usr/local/bin/clang-3.6.0` 指向 **release** 版编译器
  （`/opt/clang-3.6.0-release/bin/clang`），**release 版不会 ICE**。
- `docker exec` 不继承 entrypoint 里 `export PATH=...` 的效果 ⇒ 命中 release 版
  ⇒ `bad-build-ice` 阶段永远等满 `TIMEOUTCC=10` 才失败。

修法：`docker exec -e PATH=/tmp/semashrink-source-compiler:/usr/local/bin:/usr/bin:/bin`。
修正后是 61 ms/候选。

**推论（写给任何要改 oracle 链路的人）**：容器的 `PATH` 是 oracle 语义的一部分。
镜像里同时存在 release 与 debug 两个 clang-3.6.0，只有 debug 版会复现 ICE。

---

## 5. 原生执行（不使用 docker）—— **判决不等价，已否决**

工具：`tools/export_toolchain.sh <image> <root>` 把 `/opt/llvm-3.6.0-debug/bin`、
`/opt/clang-7.1.0`、`/compilers/gcc/7.1.0` 从镜像导出到宿主，并建立
`clang-3.6.0 → debug 版` 的软链。

- 导出体积：≈ 3.5 GB。
- 三个二进制在宿主上都能跑（宿主 glibc 2.39 跑镜像里针对 2.19 链接的二进制），
  且 **debug 版 clang 仍然 ICE**（rc=254 + `PLEASE ATTACH...`）。
- 速度确实最好：**16 ms/候选**（docker 105 ms，6.6×）。
- **但判决不等价**：`tools/check_native_equivalence.py` 在 800 个真实候选上对比
  docker 与原生，**大量候选的判决不同**（docker=preserved，native=invalid）。

⇒ **原生执行被否决**：编译器行为在两个 glibc 环境下不完全一致，
用它会让缩减实验的接受/拒绝判定不可比。**继续用 docker。**

---

## 6. 并发执行模型：docker-run vs 常驻容器池

`predict.sh` 提供两种模式：

| 模式 | 做法 | 每候选耗时（串行） |
|---|---|---|
| `PREDICT_MODE=docker-run` | 每候选 `docker run --rm` | 105 ms |
| `PREDICT_MODE=pool` | 常驻容器 + `docker exec` | **61 ms** |

**判决一致性**：两种模式在 `PREDICT_JOBS` = 4/8/16/24/32 下判决**逐条完全一致**
（`tools/compare_execution_modes.sh`）。全量 3558 个候选用 pool 模式跑出的结果
与原始 run 记录的 label **3558/3558 一致**。

### 吞吐对比（400 个真实候选，32 核机器）

| PREDICT_JOBS | docker-run | pool | 说明 |
|---|---|---|---|
| 1 | 7.29 cand/s | **10.83 cand/s** | 串行形态：pool 快 1.49× |
| 2 | 14.29 | **21.63** | pool 快 1.51× |
| 4 | 26.75 | **41.70** | pool 快 1.56× |
| 8 | 46.24 | 50.41 | 差距缩小 |
| 16 | **71.61** | 59.99 | pool 略慢 |
| 24 | **79.96** | 66.44 | pool 略慢 |
| 32 | **80.62** | 73.29 | pool 略慢 |

**结论**：
- **低并发（≤4）用 pool 更快**：省掉了重复的容器创建（省 44 ms/候选）。
- **高并发（≥16）用 docker-run 更快**：此时容器创建与其它候选的编译工作**重叠**了，
  不再是串行关键路径上的额外开销；而 pool 的每个 exec 仍要付一次 dockerd 往返。
- 真实缩减场景里，Perses 一次只问一个候选（`AbstractSparTreeReducer` 生成一个
  候选 → 测试 → 拿判决 → 再生成下一个），**属于低并发形态** ⇒ 用 pool 收益最大。
  若改成并行 ddmin（同时评估多个候选），则 jobs 会升高，届时 docker-run 更优。

### pool 模式的一个坑：容器必须并行启动

最初 pool 实现是**串行**启动 `PREDICT_JOBS` 个容器，每个约 100 ms
⇒ 32 jobs 时有 ~3.2 s 的纯前置死时间，pool 在高并发下反而比 docker-run 慢得多
（44 vs 58 cand/s）。改成并行启动后恢复到 73 cand/s。

### 另一个坑：`PREDICT_CPUS` 调大无用

`--cpus 1` 与 `--cpus 2` 的吞吐完全相同（71.07 vs 70.77 cand/s @ jobs=16）——
因为 oracle 的每个编译阶段本身是单线程的，多给的核没有用武之地。

---

## 7. oracle 语义等价性（并发改造的硬约束）

工具：`tools/check_oracle_equivalence.py`，在 clang-22382 的**全部 3558 个真实候选**
上，把 canonical `oracle/r.sh` 与并发版 `oracle/r_parallel.sh` 的判决逐一对比：

| 项 | 结果 |
|---|---|
| 候选数 | 3558（preserved 639 / rejected 2919） |
| canonical vs 并发版 **判决分歧** | **0** |
| canonical vs 原始 run 记录的 label **不一致** | **0**（3558/3558 一致） |

⇒ 并发版 oracle 可用于真实缩减实验，不改变任何候选的接受/拒绝判定。

报告落盘在 `datasets/clang/clang-22382/oracle/equivalence-report.json`。

---

## 8. 并发版 oracle 的实现要点

`oracle/r_parallel.sh` 与 canonical 的**检查集合完全相同**，只改调度：

- 每个阶段在自己的临时目录里跑（canonical 用 `rm -f out*.txt` + 复用同一目录，
  并发版用目录隔离来避免互相踩踏）。
- 阶段划分：
  - Wave 1（互不依赖）：sanity-clang、sanity-gcc、reference-build+run、bad-cc-ice
  - Wave 2（依赖 Wave 1 的 reference 输出 `out0.txt`）：good-cc 比较、bad-cc 输出比较
- canonical 是「第一个失败立刻退出」；并发版是「跑完所有阶段再汇总」——
  判决相同，但**被拒绝的候选会多跑几个阶段**，总 CPU 消耗略高、墙钟更短。

**踩坑（bash 4.3 + `set -u`）**：`BADCC2=()` 为空数组时，`"${BADCC2[@]}"` 会触发
`unbound variable` 直接退出脚本（bash 4.3 的行为，bash 4.4+ 才修）。
表现为：**所有 preserved 候选被判成 invalid**——因为脚本在到达真正判定前就崩了。
修法：统一用 `${ARR[@]+"${ARR[@]}"}` 形式展开。

---

## 9. 复跑这些测量

所有测量脚本都在独立的工具仓库 `~/Code/reduction-dataset-tools` 里
（`DATASET_ROOT` 指向本数据集仓库，`CAND_DIR` 指向候选目录）：

```bash
cd ~/Code/reduction-dataset-tools
export DATASET_ROOT=~/Code/program-reduction-dataset
export CAND_DIR=/tmp/traj/candidates      # 先用 extract_trajectory.py 生成

# oracle 内部各阶段耗时
bash measure_stage_timings.sh clang-22382

# 吞吐 vs PREDICT_JOBS
bash measure_throughput.sh 300 "1 4 8 16 24 32"

# 执行模型对比（docker-run vs pool vs 原生）
bash measure_execution_models.sh 20

# 两种 docker 执行模式的吞吐与判决一致性
bash compare_execution_modes.sh 300 "4 8 16 24 32"

# 全参数扫描（模式 × cpus × jobs）
bash sweep_throughput.sh 400 "docker-run pool" "2" "1 4 16 32"

# dockerd 侧成本（容器创建 vs exec 附加）
bash measure_daemon_cost.sh

# oracle 等价性
python3 check_oracle_equivalence.py \
    --entry clang-22382 --variant oracle/r_parallel.sh \
    --labels /tmp/traj/labels.jsonl --jobs 24
```
