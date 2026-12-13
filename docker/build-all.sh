#!/usr/bin/env bash
# Build all oracle images for the dataset
#
# Usage:
#   ./build-all.sh                    # Build all images
#   ./build-all.sh clang-22382        # Build specific image
#   ./build-all.sh --push             # Build and push to registry
#   ./build-all.sh --base             # Build base image only

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DATASET_ROOT=$(cd "${SCRIPT_DIR}/.." && pwd)

REGISTRY="program-reduction"
BASE_IMAGE="${REGISTRY}/oracle-base:14.04"
BASE_DOCKERFILE="${SCRIPT_DIR}/Dockerfile.base"

build_base() {
    echo "=== Building base image: ${BASE_IMAGE} ==="
    docker build -t "${BASE_IMAGE}" -f "${BASE_DOCKERFILE}" "${SCRIPT_DIR}"
}

build_entry() {
    local entry="$1"
    local dockerfile="${SCRIPT_DIR}/Dockerfile.${entry}"
    local image="${REGISTRY}/${entry}:latest"

    if [ ! -f "${dockerfile}" ]; then
        echo "No Dockerfile for ${entry} at ${dockerfile}"
        return 1
    fi

    echo "=== Building ${entry}: ${image} ==="
    docker build -t "${image}" -f "${dockerfile}" "${SCRIPT_DIR}"
}

push_image() {
    local image="$1"
    echo "=== Pushing ${image} ==="
    docker push "${image}"
}

main() {
    local push=false
    local targets=()

    for arg in "$@"; do
        case "${arg}" in
            --push) push=true ;;
            --base) targets=("base") ;;
            *) targets+=("${arg}") ;;
        esac
    done

    if [ ${#targets[@]} -eq 0 ] || [[ " ${targets[@]} " =~ " base " ]]; then
        build_base
        ${push} && push_image "${BASE_IMAGE}"
    fi

    for entry in "${targets[@]}"; do
        if [ "${entry}" = "base" ]; then continue; fi
        build_entry "${entry}"
        ${push} && push_image "${REGISTRY}/${entry}:latest"
    done
}

main "$@"