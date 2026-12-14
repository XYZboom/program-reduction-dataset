# program-reduction-dataset

**程序缩减**（program reduction）数据集仓库：收录缩减起点程序，以及用于判定
「候选是否仍复现缺陷」的 oracle。

数据集**与缩减工具无关**。`predict.sh` 是唯一接口，任何缩减引擎——Perses、WDD、CDD、
DRReduce，或一个普通 shell 循环——都能直接驱动它。

[English version](README.md)

## 本仓库放什么

只放两件事，且都是**使用者**需要的：

1. **用户构建**：oracle 镜像的构建配方，位于 `docker/`。
2. **用户使用**：条目与判定脚本，位于 `datasets/`。

只有**数据集生产者**才需要的东西一律不在本仓库：导入脚本、条目 schema、索引 manifest、
设计说明、轨迹抽取脚本全部放在独立的 `reduction-dataset-tools` 仓库。因此本仓库的
一份 checkout 就是使用者所需的全部内容，不含任何构建期残留。

## 目录布局

```
docker/                        oracle 镜像的构建配方
  Dockerfile.base              工具链的构建基础镜像
  Dockerfile.runtime           oracle 镜像的运行时基础镜像
  Dockerfile.llvm              单个 LLVM/Clang 版本，从源码构建
  Dockerfile.gcc               单个 GCC 版本，从源码构建
  Dockerfile.compcert          CompCert 参考编译器，从源码构建
  Dockerfile.compilerrt         clang 的 sanitizer 运行时
  Dockerfile.rust-base         Rust 类 oracle 的运行时基础镜像
  Dockerfile.rust-toolchain    单个 rustc 版本，从官方组件压缩包构建
  Dockerfile.xml-base          XML 类 oracle 的运行时基础镜像
  Dockerfile.xml-jars          BaseX、Saxon 与 resolver 的 jar
  Dockerfile.toolchain-<set>   某个编译器家族的工具链集合
  Dockerfile.<entry-id>        单个条目的镜像
  build-toolchain.sh           构建工具链镜像
  build-all.sh                 构建工具链和/或条目镜像
  build-rust-xml.sh            构建 Rust 与 XML 的工具链镜像
  build-rust-xml-entries.sh    构建 Rust 与 XML 的条目镜像
datasets/
  <compiler>/                  一级目录 = 编译器家族
                               （clang / gcc / rust / xml）
    <bug-id>/                  一个 bug = 一个条目
      predict.sh               条目自己的入口（自包含）
      input/<seed>             缩减起点程序
                               （small.c / mutant.rs / input.xml）
      metadata.json            镜像名与镜像 ID、出处、全部文件 sha256
      docker-up.sh             可选：预热容器池
      docker-down.sh           可选：停掉该容器池
```

条目目录是自洽的：把 `datasets/<compiler>/<bug-id>/` 复制到任何地方，
其中的 `predict.sh` 依然可用。

## oracle 是什么

每个条目都内嵌了**该 bug 的 oracle**：上游 Perses 的 oracle 脚本
（`benchmark/<bug-id>/r.sh`），但把其中**互相独立的编译阶段改成并发调度**。
检查项、检查语义与退出码含义与上游一致，改的只是调度。oracle 被写进条目自己的
`predict.sh`，在容器里落成 `r.sh` 执行：

| oracle 退出码 | 含义 |
|---|---|
| 0 | 候选仍然复现缺陷（interesting） |
| 1 | 候选不再复现缺陷（rejected） |

`metadata.json` 记有上游脚本的 sha256（`oracle.upstream_sha256`）与 oracle 的调度方式
（`oracle.scheduling`），可与上游 benchmark 对齐核对。并发版 oracle 只允许改变**检查项何时跑**，
判决必须与上游脚本逐条一致；这一点由「同一种子 + 若干变异体上比较两个 oracle 的判决」来验证
（见下文 *重建数据集*）。

## 第一步：用户构建（镜像）

```bash
cd docker
./build-all.sh --toolchain         # 构建工具链镜像（各编译器）
./build-all.sh --entries           # 构建条目镜像
./build-all.sh --entries --family clang   # 只构建 clang 类条目
./build-all.sh --entry clang-22382 # 只构建一个条目
./build-all.sh --push              # 构建并推送到镜像仓库
```

镜像是**自持**的：所有编译器都由本目录里的配方从固定 sha256 的源码自行编译，
并按层组织，让昂贵的层可以共享：

```
program-reduction/base:14.04            构建基础镜像（系统 + 构建工具）
program-reduction/llvm-<version>        每个 LLVM/Clang 版本一个零件
program-reduction/gcc-<version>         每个 GCC 版本一个零件
program-reduction/compcert-3.5          CompCert 参考编译器
program-reduction/compilerrt-<version>  clang 的 sanitizer 运行时
program-reduction/rust-base:22.04       Rust 类 oracle 的运行时基础镜像
program-reduction/rust-<version>        每个 rustc 版本一个零件
program-reduction/toolchain-rust        rust 类条目的工具链集合
program-reduction/xml-base:22.04        XML 类 oracle 的运行时基础镜像
program-reduction/xml-jars              BaseX、Saxon 与 resolver 的 jar
program-reduction/toolchain-xml         xml 类条目的工具链集合
program-reduction/toolchain-clang       clang 类条目的工具链集合
program-reduction/toolchain-gcc         gcc 类条目的工具链集合
program-reduction/<entry-id>:latest     每个条目一个薄镜像
```

Rust 与 XML 两族由自己的脚本构建：

```bash
cd docker
./build-rust-xml.sh rust-base       # Rust 类 oracle 的运行时基础镜像
./build-rust-xml.sh rust-versions   # 全部 rustc 版本
./build-rust-xml.sh toolchain-rust  # rust 类条目的工具链集合
./build-rust-xml.sh xml-base        # XML 类 oracle 的运行时基础镜像
./build-rust-xml.sh xml-jars        # jar
./build-rust-xml.sh toolchain-xml   # xml 类条目的工具链集合
./build-rust-xml-entries.sh         # 两族的条目镜像
```

Rust 类的 oracle 与上游脚本一样调用 `rustup`。oracle 容器没有网络，所以工具链
直接烘进镜像，镜像里的 `rustup` 从本地解析；版本就是上游脚本要的那些，压缩包
的 sha256 全部钉死。调用裸 `rustc` 的那些条目，其条目镜像把 bug 报告里写明的
那个 nightly 设为默认工具链。

XML 类的 oracle 跑一个 Java 程序，把它的答案与参考实现的答案比对。镜像带 Java
运行时与 jar；`$XML_JAR_DIR` 指向 jar 所在目录，与上游脚本的预期一致。

工具链构建很慢（编译器都要从源码编译，整套下来几个小时），条目镜像只是叠在
工具链之上的薄层，几秒就完成。所有源码包的 sha256 都钉死，记录在
`docker/build-toolchain.sh` 里。

镜像里的编译器就是 oracle 会调用的那些：clang 3.4.2 … 7.1.0、gcc 4.8.0 … 7.1.0，
每个版本在 `/usr/bin` 下有对应的包装脚本，以及 CompCert 的参考编译器 `ccomp`
（gcc 类 bug 的 oracle 用它当参考编译器）。全部开启断言编译，因为 oracle 期望
编译器在缺陷处直接 abort。

`ccomp` 是 CompCert 3.5 的 C 编译器（解释模式，<https://github.com/AbsInt/CompCert>），
连同它需要的 OCaml 编译器、menhir、findlib、camlp5 和 Coq 一起从源码编译。
CompCert 只以源码形式发布，许可证是 INRIA Non-Commercial License Agreement
（研究/评测用途），据此构建的镜像同样受其约束。

镜像里有两个细节值得注意，因为 oracle 依赖它们：

* oracle 会用 `-m32` 编译，所以镜像里带了 32 位运行时（自建 gcc 的 32 位
  libgcc 与 crt 对象），并且 `clang` 通过 `/usr/bin/gcc` 链接，那个路径指向自建的 gcc；
* oracle 会用 `-fsanitize=undefined`（还有一个用 `-fsanitize=memory`）编译，
  所以 clang 镜像里带了对应的 sanitizer 运行时，64 位与 32 位都有。

条目的镜像是 `program-reduction/<entry-id>:latest`，镜像名与镜像 ID 都记在条目的
`metadata.json` 里。

### 已发布的镜像

镜像也发布在 Docker Hub 上，一个仓库、每个镜像一个 tag —— 与上游 benchmark
镜像的布局一致：

```bash
docker pull xyzboom123/program-reduction:toolchain-rust
docker pull xyzboom123/program-reduction:rust-44800
```

tag 就是本地镜像名去掉 `program-reduction/` 前缀。条目镜像只是家族镜像之上的
薄层，注册表只存一份家族层、每个条目镜像引用它们，所以拉一个条目镜像传的是
家族层加一个薄层。

拉整套之前有两点要知道：

* **Docker Hub 按镜像计拉取次数。** 匿名客户端每 6 小时 100 次，已登录的个人
  账号 200 次，所以一次性拉全部 88 个条目可能把一个客户端的额度用光。拉家族
  镜像和自己要用的条目即可；层是共享的，第二个条目镜像几乎不占带宽。
* **已发布的镜像只是便利，不是契约。** 镜像由 `docker/` 里的配方从钉死的
  源码重建，`metadata.json` 里的镜像名与镜像 ID 才是构建要复现的东西。

## 第二步：用户使用（判定候选）

```bash
# 这个候选程序是否仍然「有意思」？
datasets/clang/clang-22382/predict.sh candidate.c
#   exit 0   候选仍然复现缺陷
#   exit 1   候选不再复现缺陷
#   exit 125 基础设施故障（容器或 harness 出问题）

# 并发判定一批候选
PREDICT_JOBS=16 datasets/clang/clang-22382/predict.sh candidates/

# 额外把 JSONL 结果落盘
PREDICT_OUTPUT=/tmp/results.jsonl datasets/clang/clang-22382/predict.sh candidates/
```

也可以直接调用条目脚本：

```bash
cd datasets/clang/clang-22382
./predict.sh input/small.c

cd datasets/rust/rust-44800
./predict.sh input/mutant.rs

cd datasets/xml/xml-071d221-1
./predict.sh input/input.xml
```

同一个条目的多个 `predict.sh` 进程可以同时跑：候选目录的命名在进程之间也唯一，
不只是单次调用之内唯一。

结果以 JSONL 打到 stdout，每个候选一行：

```json
{"candidate":"candidate.c","candidate_sha256":"...","verdict":"preserved","harness_exit_code":"0","container_exit_code":0,"elapsed_seconds":0.352,"workdir":"..."}
```

`verdict` 取值：`preserved`、`invalid_or_early_exit`、`timeout`、`infrastructure_failure`。

### 验证条目确实复现它自己的缺陷

条目的起点程序本身就是复现缺陷的程序，所以条目必须判它「有意思」：

```bash
datasets/clang/clang-22382/predict.sh datasets/clang/clang-22382/input/small.c   # 期望 exit 0
```

### 环境变量

| 变量 | 默认 | 含义 |
|---|---|---|
| `PREDICT_JOBS` | 1 | 同时判定的候选数 |
| `PREDICT_IMAGE` | 取自 metadata | 使用的 docker 镜像 |
| `PREDICT_CPUS` | 2 | 每个容器的 CPU 上限 |
| `PREDICT_MEMORY` | 2g | 每个容器的内存上限 |
| `PREDICT_TIMEOUT` | 90 | 单候选超时（秒） |
| `PREDICT_WORKDIR` | 临时目录 | 每次尝试的落盘位置 |
| `PREDICT_OUTPUT` | — | 额外把 JSONL 结果写到该文件 |

### 并发控制

两个层次，互相独立：

* **候选级**：`PREDICT_JOBS=N` 同时判定 N 个候选。每个候选独占一个容器，判定之间互不干扰。
* **容器级**：`docker-up.sh` 预先拉起一批常驻容器，`predict.sh` 用 `docker exec` 复用它们，
  不必为每个候选付一次容器启动开销：

  ```bash
  cd datasets/clang/clang-22382
  ./docker-up.sh 16        # 起 16 个容器，共享 .docker-pool/
  cd -
  PREDICT_JOBS=16 datasets/clang/clang-22382/predict.sh candidates/
  cd datasets/clang/clang-22382 && ./docker-down.sh
  ```

  池里的容器共享宿主目录 `.docker-pool/`，在容器内挂载为 `/results`；`predict.sh` 把每个候选
  复制进去，再在容器里执行 oracle。

两者都可省略：不起池时，`predict.sh` 为每个候选新建一个容器。

## 如何使用而不破坏数据集

条目是**冻结的制品**，按原样使用：

* 不要改动条目的 `predict.sh`、起点程序、`metadata.json`、`docker-up.sh` / `docker-down.sh`；
* 不要为了让某个实验跑通而改动 `docker/` 里的镜像配方。

唯一可以改动条目的理由是**数据集本身的可复现性问题**，且必须有证据：

1. 条目在自己的种子上不再复现缺陷
   （`datasets/<compiler>/<bug-id>/predict.sh datasets/<compiler>/<bug-id>/input/<seed>`
   不再返回 exit 0）；
2. 条目的 oracle 与上游 Perses oracle 在同一候选上判决不一致；
3. `metadata.json` 里记录的 sha256 与实际文件不再相符。

遇到这类问题，请连同失败的命令与输出一起报告；修复应落在生产者侧的
`reduction-dataset-tools` 仓库，而不是手改条目。

## 出处

每个条目都在 `metadata.json` 里记录了出处：

```json
"source": {
  "repo": "https://github.com/XYZboom/perses",
  "path": "benchmark/clang-22382",
  "git_head": "1275732e73dee92807f966be269727f26a53a452"
}
```

`metadata.json` 还记录了条目目录下每个文件的 sha256，使用者据此可以确认手上的条目
就是数据集发出的那一份。

## 重建数据集（生产者侧，不在本仓库）

辅助脚本放在独立的
**[`reduction-dataset-tools`](https://github.com/XYZboom/reduction-dataset-tools)** 仓库，
通过 `DATASET_ROOT` 指向本仓库（指向本仓库的检出目录）：

```bash
git clone https://github.com/XYZboom/reduction-dataset-tools.git
cd reduction-dataset-tools
export DATASET_ROOT=/path/to/program-reduction-dataset
python3 generate_entries.py \
    --family-images clang=program-reduction/toolchain-clang:latest,gcc=program-reduction/toolchain-gcc:latest
python3 scripts/gen_rust_xml_oracles.py   # 两族的并发版 oracle
python3 scripts/gen_rust_xml_entries.py --family rust
python3 scripts/gen_rust_xml_entries.py --family xml
python3 update_entry.py --entry clang-22382
python3 build_manifest.py
python3 validate_dataset.py
python3 check_entries.py --jobs 8      # 每个条目都必须复现它自己的缺陷
python3 check_equivalence.py --jobs 8  # 并发版 oracle 必须与上游判决一致
```
