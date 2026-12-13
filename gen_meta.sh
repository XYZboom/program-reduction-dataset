#!/bin/bash
set -e

ENTRIES=(
    "clang-18556:clang:18556:c:clang-3.4.2:program-reduction/clang-18556:latest"
    "clang-18596:clang:18596:c:clang-3.4.2:program-reduction/clang-18596:latest"
    "clang-19595:clang:19595:c:clang-3.4.2:program-reduction/clang-19595:latest"
    "clang-20680:clang:20680:c:clang-3.4.2:program-reduction/clang-20680:latest"
    "clang-21467:clang:21467:c:clang-3.4.2:program-reduction/clang-21467:latest"
    "clang-21582:clang:21582:c:clang-3.4.2:program-reduction/clang-21582:latest"
    "clang-22337:clang:22337:c:clang-3.6.0:program-reduction/clang-22337:latest"
    "clang-22704:clang:22704:c:clang-3.6.0:program-reduction/clang-22704:latest"
    "clang-23309:clang:23309:c:clang-3.6.0:program-reduction/clang-23309:latest"
    "clang-23353:clang:23353:c:clang-3.6.0:program-reduction/clang-23353:latest"
    "clang-25900:clang:25900:c:clang-3.6.0:program-reduction/clang-25900:latest"
    "clang-26350:clang:26350:c:clang-3.6.0:program-reduction/clang-26350:latest"
    "clang-26760:clang:26760:c:clang-3.6.0:program-reduction/clang-26760:latest"
    "clang-27137:clang:27137:c:clang-3.7.0:program-reduction/clang-27137:latest"
    "clang-27747:clang:27747:c:clang-3.6.0:program-reduction/clang-27747:latest"
    "clang-31259:clang:31259:c:clang-3.8.0:program-reduction/clang-31259:latest"
    "gcc-58731:gcc:58731:c:gcc-4.8.2:program-reduction/gcc-58731:latest"
    "gcc-59903:gcc:59903:c:gcc-4.8.2:program-reduction/gcc-59903:latest"
    "gcc-59903-parallel:gcc:59903-parallel:c:gcc-4.8.2:program-reduction/gcc-59903-parallel:latest"
    "gcc-60116:gcc:60116:c:gcc-4.8.2:program-reduction/gcc-60116:latest"
    "gcc-60452:gcc:60452:c:gcc-5.1.0:program-reduction/gcc-60452:latest"
    "gcc-61047:gcc:61047:c:gcc-4.9.0:program-reduction/gcc-61047:latest"
    "gcc-61383:gcc:61383:c:gcc-4.9.0:program-reduction/gcc-61383:latest"
    "gcc-61917:gcc:61917:c:gcc-4.9.0:program-reduction/gcc-61917:latest"
    "gcc-64990:gcc:64990:c:gcc-4.8.0:program-reduction/gcc-64990:latest"
    "gcc-65383:gcc:65383:c:gcc-4.8.0:program-reduction/gcc-65383:latest"
    "gcc-66186:gcc:66186:c:gcc-4.9.0:program-reduction/gcc-66186:latest"
    "gcc-66375:gcc:66375:c:gcc-4.8.0:program-reduction/gcc-66375:latest"
    "gcc-66412:gcc:66412:c:gcc-5.1.0:program-reduction/gcc-66412:latest"
    "gcc-66691:gcc:66691:c:gcc-5.1.0:program-reduction/gcc-66691:latest"
    "gcc-66375:gcc:66375:c:gcc-4.8.0:program-reduction/gcc-66375:latest"
    "gcc-66412:gcc:66412:c:gcc-5.1.0:program-reduction/gcc-66412:latest"
    "gcc-66691:gcc:66691:c:gcc-5.1.0:program-reduction/gcc-66691:latest"
    "gcc-66375:gcc:66375:c:gcc-4.8.0:program-reduction/gcc-66375:latest"
    "gcc-66412:gcc:66412:c:gcc-5.1.0:program-reduction/gcc-66412:latest"
    "gcc-66691:gcc:66691:c:gcc-5.1.0:program-reduction/gcc-66691:latest"
    "gcc-66375:gcc:66375:c:gcc-4.8.0:program-reduction/gcc-66375:latest"
    "gcc-66412:gcc:66412:c:gcc-5.1.0:program-reduction/gcc-66412:latest"
    "gcc-66691:gcc:66691:c:gcc-5.1.0:program-reduction/gcc-66691:latest"
    "gcc-70127:gcc:70127:c:gcc-4.8.0:program-reduction/gcc-70127:latest"
    "gcc-70586:gcc:70586:c:gcc-4.9.0:program-reduction/gcc-70586:latest"
    "gcc-71626:gcc:71626:c:gcc-4.9.0:program-reduction/gcc-71626:latest"
)

for entry in "${ENTRIES[@]}"; do
    IFS=':' read -r entry_id compiler bug_id lang defect image <<< "$entry"
    prefix="clang"
    if [[ "$entry_id" == gcc-* ]]; then
        prefix="gcc"
    fi
    
    entry_dir="/home/xyzboom/Code/program-reduction-dataset/datasets/${prefix}/${entry_id}"
    mkdir -p "${entry_dir}/input"
    
    cat > "${entry_dir}/metadata.json" <<EOF
{
  "entry_id": "${entry_id}",
  "compiler": "${compiler}",
  "bug_id": "${bug_id}",
  "language": "c",
  "defect_class": "compiler-ice",
  "image": "${image}",
  "image_id": "sha256:PLACEHOLDER_TO_BE_FILLED_AFTER_BUILD",
  "image_build": {
    "dockerfile": "Dockerfile",
    "base_image": "program-reduction/oracle-base:14.04",
    "base_dockerfile": "docker/Dockerfile.base",
    "required_layers": [],
    "build_script": "docker/build-all.sh",
    "note": "Layer sharing: base image contains Ubuntu 14.04 + build tools; this image adds required compilers"
  },
  "source": {
    "repo": "https://github.com/XYZboom/perses",
    "path": "benchmark/${entry_id}",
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
    "canonical_sha256": "PLACEHOLDER",
    "upstream_sha256": "PLACEHOLDER",
    "upstream_note": "predict.sh runs the same checks as the upstream benchmark oracle, with the independent compile stages scheduled concurrently",
    "exit_codes": {
      "0": "interesting: candidate still reproduces the defect",
      "1": "rejected: candidate does not reproduce the defect",
      "125": "infrastructure failure: harness or container problem"
    }
  },
  "files": {}
}
EOF
    echo "Created metadata for ${entry_id}"
done