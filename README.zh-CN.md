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

只有**数据集生产者**才需要的东西一律不在本仓库。因此本仓库的一份 checkout
就是使用者所需的全部内容，不含任何构建期残留。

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
  Dockerfile.toolchain-clf     CLF-IR 条目的 IR 打印器与编译器（CLF v0.2.0）
  clf-print/ClfPrint.kt        CLF-IR oracle 调用的小型 IR 打印辅助程序
  Dockerfile.<entry-id>        需要额外镜像环境的单个条目镜像
  build-toolchain.sh           构建工具链镜像
  build-all.sh                 构建工具链和/或条目镜像
  build-rust-xml.sh            构建 Rust 与 XML 的工具链镜像
  build-rust-xml-entries.sh    构建 Rust 与 XML 的条目镜像
  pool.sh                      可选：为某个条目启动/停止容器池
datasets/
  <compiler>/                  一级目录 = 编译器家族
                               （clang / gcc / rust / xml / kotlin / groovy / scala3 / javac）
    <bug-id>/                  一个 bug = 一个条目
      predict.sh               条目自己的入口（自包含）
      input/<seed>             缩减起点程序
                               （small.c / mutant.rs / input.xml / program.json）；
                               CLF-IR 条目还可以包含额外的缩减程序
                               input/program_NNN.json，它们共享本条的 oracle
                               与基础镜像
      metadata.json            镜像名与镜像 ID、出处、全部文件 sha256
```

条目目录是自洽的：把 `datasets/<compiler>/<bug-id>/` 复制到任何地方，
其中的 `predict.sh` 依然可用。

少数 bug id 在上游 tracker 中被标为 `RESOLVED DUPLICATE`（重复于本数据集里的
另一个 bug），这些目录只保留一份 `DUPLICATE.md` 指向规范条目目录，自身不再
带种子、oracle 或 metadata。

## oracle 是什么

每个条目都内嵌了**该 bug 的 oracle**：它以上游该 bug 的 oracle 为基础
（Perses benchmark 条目即 `benchmark/<bug-id>/r.sh`），把其中**互相独立的编译阶段改成并发调度**。
bug 专属的判定检查内嵌在每个条目的 `predict.sh` 中；`metadata.json` 记录 oracle 的
`canonical_sha256` 和 bad/good 行为的 `observed` 描述。对于有固定栈证据的 hang 或编译时间问题，
证据记录在 `oracle.stack_evidence`（并附 `oracle.stack_evidence_source`、`oracle.issue_symptom`）。
退出码含义：

| oracle 退出码 | 含义 |
|---|---|
| 0 | 候选仍然复现缺陷（interesting） |
| 1 | 候选不再复现缺陷（rejected） |

`metadata.json` 记有该条目 oracle 的 sha256（`oracle.canonical_sha256`）和观察到的
bad/good 行为（`oracle.observed`）；可选的栈证据记录在 `oracle.stack_evidence` 中。
上游说明作为出处保留在 `oracle.upstream_note` 中；条目 oracle 可能在上游脚本之外追加检查。

对 **CLF-IR 条目**（`kotlin`、`groovy`、`scala3`、`javac`），oracle 不是上游
`r.sh`：候选是 CLF IR 程序（JSON），oracle 用钉死的 CLF v0.2.0 IR 打印器把它
打印成源文件，用该 bug 对应的钉死编译器编译，再把诊断信息与 `metadata.json`
里 `clf.defect_signature` 记录的归一化**缺陷签名**比较。退出码含义相同：
0 = 候选仍触发所记录的缺陷，1 = 拒绝（包括不是合法 IR 程序的候选）。缺陷
签名是编译器诊断的正则表达式：匹配诊断类别与结构特征（修饰符、是否泛型、类型形态），
不含程序标识符。

## 第一步：用户构建（镜像）

```bash
cd docker
./build-all.sh --toolchain         # 构建工具链镜像（各编译器）
./build-all.sh --entries           # 构建 per-entry 条目镜像（仅需要的条目）
./build-all.sh --entries --family rust    # 只构建 rust 类 per-entry 条目镜像
./build-all.sh --entry rust-70746  # 只构建一个 per-entry 条目
./build-all.sh --push              # 构建并通过 push-images.sh 发布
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
program-reduction/toolchain-c-cpp   gcc-13、clang-15/18、LLVM 21.1.0（unknown-location C/C++ 条目）
program-reduction/toolchain-jvm-compilers  JDK 8/17/21、ECJ、Checker Framework、kotlinc（JVM 条目）
program-reduction/toolchain-go  Go 1.22–1.28-devel、gccgo-14、qemu-riscv64（Go 条目）
program-reduction/toolchain-rustc-compilers Rust 条目使用的 rustup 工具链（2017–2026）
program-reduction/<entry-id>:latest     需要额外镜像环境的条目使用薄镜像；环境相同的条目直接共享家族 toolchain 镜像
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
./build-rust-xml-entries.sh         # 需要 ENV PATH 的 Rust per-entry 镜像
```

Rust 类的 oracle 与上游脚本一样调用 `rustup`。oracle 容器没有网络，所以工具链
直接烘进镜像，镜像里的 `rustup` 从本地解析；版本就是上游脚本要的那些，压缩包
的 sha256 全部钉死。调用裸 `rustc` 的那些条目，其条目镜像把 bug 报告里写明的
那个 nightly 设为默认工具链。

XML 类的 oracle 跑一个 Java 程序，把它的答案与参考实现的答案比对。镜像带 Java
运行时与 jar；`$XML_JAR_DIR` 指向 jar 所在目录，与上游脚本的预期一致。

工具链构建很慢（编译器都要从源码编译，整套下来几个小时），少数需要额外环境的
per-entry 条目镜像只是叠在工具链之上的薄层，几秒就完成。所有源码包的 sha256 都钉死，
记录在 `docker/build-toolchain.sh` 与 `docker/build-rust-xml.sh` 里。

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

条目的镜像记录在 `metadata.json` 中：环境相同的条目直接共享家族的
`program-reduction/toolchain-*` 镜像；只有需要额外镜像环境的条目才使用
`program-reduction/<entry-id>:latest` 薄镜像。

### 已发布的镜像

镜像也发布在 Docker Hub 上，一个仓库、每个镜像一个 tag —— 与上游 benchmark
镜像的布局一致：

```bash
docker pull <account>/program-reduction:toolchain-clf
docker pull <account>/program-reduction:rust-70746
```

tag 就是本地镜像名去掉 `program-reduction/` 前缀。大多数条目直接使用家族的
`program-reduction/toolchain-*` 镜像；只有需要额外镜像环境的条目（目前是 4 个
设置 `ENV PATH` 的 Rust 条目）才有 per-entry 薄镜像。注册表只存一份家族层，
基于它的每个 tag 共享这些层。

拉整套之前有两点要知道：

* **Docker Hub 按镜像计拉取次数。** 匿名客户端每 6 小时 100 次，已登录的个人
  账号 200 次，所以一次性拉全部家族工具链镜像和 4 个 per-entry 镜像可能把一个
  客户端的额度用光。只拉自己需要的家族镜像和条目镜像即可；层是共享的，其余镜像
  几乎不占带宽。
* **已发布的镜像只是便利，不是契约。** 镜像由 `docker/` 里的配方从钉死的
  源码重建；本地重建得到等价环境，本地镜像 ID 可能与 `metadata.json` 记录的
  注册表 config digest 不同。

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

### 快速冒烟测试

`smoke_test.py` 用于在做缩减实验前快速检查本机环境是否完整。在仓库根目录运行：

```bash
python3 smoke_test.py                 # 约 10 秒：metadata、镜像、四个代表性 seed
python3 smoke_test.py --no-run        # 只检查 metadata 与镜像是否存在
python3 smoke_test.py --hashes        # 同时校验 metadata 中记录的全部 sha256
python3 smoke_test.py --all           # 检查所有条目的 seed（较慢）
python3 smoke_test.py rust/rust-164141
```

默认 seed 检查从每个工具链环境（C/C++、JVM、Go、Rust）选一个代表性条目；全部通过才返回 0。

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
| `PREDICT_KEEP_WORK` | — | 保留尝试目录，不删除 |
| `PREDICT_POOL_STATE` | `<entry>/.docker-pool.state` | 容器池状态文件 |
| `PREDICT_POOL_DIR` | `<entry>/.docker-pool` | 池容器中挂载为 `/results` 的宿主目录 |

### 并发控制

两个层次，互相独立：

* **候选级**：`PREDICT_JOBS=N` 同时判定 N 个候选。每个候选独占一个容器，判定之间互不干扰。
* **容器级**：`docker/pool.sh up` 预先拉起一批常驻容器，`predict.sh` 用 `docker exec` 复用它们，
  不必为每个候选付一次容器启动开销：

  ```bash
  ./docker/pool.sh up datasets/clang/clang-22382 16  # 起 16 个容器，共享 .docker-pool/
  PREDICT_JOBS=16 datasets/clang/clang-22382/predict.sh candidates/
  ./docker/pool.sh down datasets/clang/clang-22382
  ```

  池里的容器共享宿主目录 `.docker-pool/`，在容器内挂载为 `/results`；`predict.sh` 把每个候选
  复制进去，再在容器里执行 oracle。

两者都可省略：不起池时，`predict.sh` 为每个候选新建一个容器。

## 如何使用而不破坏数据集

条目是**冻结的制品**，按原样使用：

* 不要改动条目的 `predict.sh`、起点程序、`metadata.json`，或仓库级的 `docker/pool.sh`；
* 不要为了让某个实验跑通而改动 `docker/` 里的镜像配方。

唯一可以改动条目的理由是**数据集本身的可复现性问题**，且必须有证据：

1. 条目在自己的种子上不再复现缺陷
   （`datasets/<compiler>/<bug-id>/predict.sh datasets/<compiler>/<bug-id>/input/<seed>`
   不再返回 exit 0）；
2. `metadata.json` 里记录的 sha256 与实际文件不再相符。

遇到这类问题，请连同失败的命令与输出一起报告；不要手改条目。

## 出处

每个条目都在 `metadata.json` 里记录了出处：

```json
"source": {
  "repo": "https://github.com/<owner>/<repo>",
  "path": "CLF-IR",
  "git_head": "e8b42294883c396e5c8032db3df1d3ac0a540c5b"
}
```

CLF-IR 条目额外记录包含其源程序的上游仓库提交；其他条目记录上游仓库与路径，
不带 `git_head`。

`metadata.json` 还记录了条目目录下每个文件的 sha256，使用者据此可以确认手上的条目
就是数据集发出的那一份。

## 重建数据集

从上游源码重建数据集是生产者侧的任务，不属于本仓库；本仓库的一份 checkout
对使用者是自包含的。
