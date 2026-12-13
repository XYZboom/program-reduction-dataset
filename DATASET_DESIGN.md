# Program Reduction Dataset - 目录结构规划

## 整体架构

```
program-reduction-dataset/
├── README.md                    # 英文版说明
├── README.zh-CN.md              # 中文版说明
├── predict.sh                   # 统一入口（兼容性）
├── .gitignore
├── docker/
│   ├── Dockerfile.base          # 基础镜像：Ubuntu 14.04 + build deps
│   ├── Dockerfile.clang-3.4.2   # clang-3.4.2 (release+debug)
│   ├── Dockerfile.clang-3.5.0   # clang-3.5.0 (release+debug)
│   ├── Dockerfile.clang-3.6.0   # clang-3.6.0 (release+debug) ← 核心层
│   ├── Dockerfile.clang-3.7.0   # clang-3.7.0
│   ├── Dockerfile.clang-3.7.0   # clang-3.7.0
│   ├── Dockerfile.clang-3.8.0   # clang-3.8.0
│   ├── Dockerfile.clang-7.1.0   # clang-7.1.0 (共享参考层)
│   ├── Dockerfile.gcc-4.8.0     # gcc-4.8.0
│   ├── Dockerfile.gcc-4.8.2     # gcc-4.8.2
│   ├── Dockerfile.gcc-4.9.0     # gcc-4.9.0
│   ├── Dockerfile.gcc-5.1.0     # gcc-5.1.0
│   ├── Dockerfile.gcc-7.1.0     # gcc-7.1.0
│   ├── build-all.sh             # 统一构建脚本
├── schemas/
│   └── dataset-entry.schema.json
├── datasets/
│   ├── manifest.json            # 索引（生成）
│   └── clang/
│       ├── clang-18556/
│       │   ├── metadata.json
│       │   ├── predict.sh
│       │   ├── docker-up.sh
│       │   ├── docker-down.sh
│       │   ├── input/
│       │   │   └── small.c
│       │   └── oracle/
│       │       └── r_parallel-equivalence-report.json
│       ├── clang-18596/
│       ├── clang-19595/
│       ├── clang-20680/
│       ├── clang-21467/
│       ├── clang-21582/
│       ├── clang-22337/
│       ├── clang-22382/         # 已完成
│       │   ├── metadata.json
│       │   ├── predict.sh
│       │   ├── docker-up.sh
│       │   ├── docker-down.sh
│       │   ├── input/
│       │   │   └── small.c
│       │   └── oracle/
│       │       └── r_parallel-equivalence-report.json
│       ├── clang-22337/
│       ├── clang-22704/
│       ├── clang-23309/
│       ├── clang-23353/
│       ├── clang-25900/
│       ├── clang-26350/
│       ├── clang-26760/
│       ├── clang-27137/
│       ├── clang-27747/
│       ├── clang-31259/
│   ├── gcc/
│       ├── gcc-58731/
│       ├── gcc-59903/
│       ├── gcc-59903-parallel/
│       ├── gcc-60116/
│       ├── gcc-60452/
│       ├── gcc-61047/
│       ├── gcc-61383/
│       ├── gcc-61917/
│       ├── gcc-64990/
│       ├── gcc-65383/
│       ├── gcc-66186/
│       ├── gcc-66375/
│       ├── gcc-66412/
│       ├── gcc-66691/
│       ├── gcc-70127/
│       ├── gcc-70586/
│       └── gcc-71626/
└── tools/                        # (在独立仓库 reduction-dataset-tools/)
    ├── import_target.py
    ├── extract_trajectory.py
    ├── validate_dataset.py
    ├── build_manifest.py
    ├── check_oracle_equivalence.py
    ├── extract_trajectory.py
    ├── measure_*.sh
    └── ...
```

## 条目元数据结构 (metadata.json)

每个条目包含：
```json
{
  "entry_id": "clang-22382",
  "compiler": "clang",
  "bug_id": "22382",
  "language": "c",
  "defect_class": "compiler-ice",
  "image": "program-reduction/clang-22382:latest",
  "image_id": "sha256:...",
  "image_build": {
    "dockerfile": "docker/Dockerfile.clang-22382",
    "base_image": "program-reduction/oracle-base:14.04",
    "base_dockerfile": "docker/Dockerfile.base",
    "required_layers": ["clang-3.6.0-debug", "clang-7.1.0", "gcc-7.1.0"],
    "build_script": "docker/build-all.sh"
  },
  "source": {
    "repo": "https://github.com/XYZboom/perses",
    "path": "benchmark/clang-22382",
    "git_head": "1275732e73dee92807f966be269727f26a53a452",
    "imported_at": "2026-12-13T06:25:28+00:00",
    "notes": "seed program and oracle imported from the upstream perses benchmark"
  },
  "entry_point": "predict.sh",
  "input": {
    "directory": "input",
    "files": ["input/small.c"],
    "note": "the program(s) to be reduced; predict.sh judges a candidate against these"
  },
  "scripts": {
    "predict.sh": "the single entry point: judges a candidate and exits 0 (still reproduces) or 1 (rejected)",
    "docker-up.sh": "pre-start the containers predict.sh reuses",
    "docker-down.sh": "stop those containers again"
  },
  "oracle": {
    "canonical": "predict.sh",
    "canonical_sha256": "e74dea55dcf138465ecd1c076a98cf0423eb149f487707e2fff21a782d2e220b",
    "upstream_sha256": "63669ff55601ef774e1483ba0c31749c35220abc337a9e95fc0de92e808ffd0f",
    "upstream_note": "predict.sh runs the same checks as the upstream benchmark oracle, with the independent compile stages scheduled concurrently",
    "exit_codes": {
      "0": "interesting: candidate still reproduces the defect",
      "1": "rejected: candidate does not reproduce the defect",
      "125": "infrastructure failure: harness or container problem"
    }
  },
  "files": {
    "docker-down.sh": "sha256:...",
    "docker-up.sh": "sha256:...",
    "input/small.c": "sha256:...",
    "predict.sh": "sha256:..."
  }
}
```

## 编译器层复用矩阵

| 编译器层 | 大小 | 共享的 bug 条目 | 关键标记 |
|---------|------|----------------|---------|
| clang-3.4.2 (rel+dbg) | ~1.5GB | 6 clang bugs | BADCC |
| clang-3.5.0 (rel+dbg) | ~1.5GB | 3 clang bugs | BADCC |
| **clang-3.6.0 (rel+dbg)** | **~1.5GB** | **9 clang bugs** | **BADCC (debug 必需)** |
| clang-3.7.0 | ~1.5GB | 1 clang bug | BADCC |
| clang-3.8.0 | ~1.5GB | 1 clang bug | BADCC |
| **clang-7.1.0** | **~1.5GB** | **35 bugs (全部)** | **CLANGFC/GOODCC (共享参考层)** |
| gcc-4.8.0 | ~1.5GB | ~10 bugs | BADCC/GOODCC |
| gcc-4.8.2 | ~1.5GB | 2 bugs | BADCC (gcc-59903) |
| gcc-4.9.0 | ~1.5GB | 6 bugs | BADCC/GOODCC |
| gcc-5.1.0 | ~1.5GB | 3 bugs | BADCC/GOODCC |
| gcc-7.1.0 | ~1.5GB | 4 bugs | GOODCC |

## 预计存储占用

| 层级 | 预计大小 | 说明 |
|------|---------|------|
| oracle-base:14.04 | ~2 GB | Ubuntu 14.04 + build deps |
| 11 编译器层 | ~16 GB | 11 × ~1.5GB |
| 35 条目组合层 | ~350 MB | 35 × ~10MB (predict.sh + input + metadata) |
| **总计** | **~18 GB** | vs 单独构建 35×10GB=350GB，**节省 95%+** |

## 条目列表 (35 个)

### Clang (17 个)
- clang-18556, clang-18596, clang-19595, clang-20680
- clang-21467, clang-21582, clang-22337, clang-22382 ✓
- clang-22337, clang-22704, clang-23309, clang-23353
- clang-25900, clang-26350, clang-26760, clang-27137
- clang-27747, clang-31259

### GCC (18 个)
- gcc-58731, gcc-59903, gcc-59903-parallel
- gcc-60116, gcc-60452, gcc-61047
- gcc-61383, gcc-61917, gcc-64990
- gcc-65383, gcc-66186, gcc-66375
- gcc-66412, gcc-66691, gcc-70127
- gcc-70586, gcc-71626

## 实现顺序建议

1. **基础设施** (已完成)
   - oracle-base:14.04
   - clang-3.6.0 (debug) - 核心层
   - clang-7.1.0 - 共享参考层
   - gcc-4.8.0, gcc-7.1.0

2. **优先条目** (clang-3.6.0 核心层复用率最高)
   - clang-22382 ✓, 22337, 22704, 23309, 23353
   - clang-25900, clang-26350, clang-26760, clang-27747

3. **clang-3.4.2 系列** (6 个)
   - clang-18556, 18596, 19595, 20680, 21467, 21582

4. **其他 clang** (clang-3.5.0, 3.7.0, 3.8.0, 31259)

5. **GCC 系列** (18 个)
   - gcc-4.8.0, 4.8.2, 4.9.0, 5.1.0, 7.1.0 编译器层
   - 18 个 gcc bug 条目

## 每个条目的标准文件

```
datasets/<compiler>/<bug-id>/
├── metadata.json          # 元数据 (必需)
├── predict.sh             # 入口点脚本 (必需)
├── docker-up.sh           # 预启动容器池 (可选)
├── docker-down.sh         # 停止容器池 (可选)
├── input/
│   └── small.c            # 种子程序 (必需)
└── oracle/
    └── r_parallel-equivalence-report.json  # 等价性报告 (可选)
```

## 环境变量标准

| 变量 | 默认值 | 说明 |
|------|--------|------|
| PREDICT_JOBS | 1 | 并发候选数 |
| PREDICT_STAGE_JOBS | 0 | 单候选内部阶段并发 (0=无限) |
| PREDICT_MODE | docker-run | docker-run / pool |
| PREDICT_IMAGE | 从 metadata 读取 | docker 镜像 |
| PREDICT_CPUS | 2 | 容器 CPU 限制 |
| PREDICT_MEMORY | 2g | 容器内存限制 |
| PREDICT_TIMEOUT | 90 | 单候选超时(秒) |
| PREDICT_WORKDIR | 临时目录 | 工作目录 |
| PREDICT_OUTPUT | - | 额外输出 JSONL 文件 |

## 验证清单

每个新条目必须通过：
- [ ] `python3 tools/validate_dataset.py` 通过
- [ ] `python3 tools/build_manifest.py` 生成 manifest.json
- [ ] 单候选测试：`PREDICT_MODE=pool PREDICT_JOBS=1 ./predict.sh input/small.c` → exit 0
- [ ] 单候选拒绝：`PREDICT_MODE=pool PREDICT_JOBS=1 ./predict.sh /tmp/trivial.c` → exit 1
- [ ] 批量并发：`PREDICT_JOBS=8 ./predict.sh candidates/` → 无 infrastructure_failure
- [ ] 镜像构建：`./docker/build-all.sh <bug-id>` 成功
- [ ] 等价性验证：`python3 tools/check_oracle_equivalence.py --entry <id> --variant predict.sh --labels trajectory/labels.jsonl` → 0 分歧