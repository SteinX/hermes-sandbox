#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

TARGET="${1:-all}"
VERSION="${HERMES_SANDBOX_VERSION:-0.1.0}"
IMAGE_PREFIX="${HERMES_SANDBOX_IMAGE_PREFIX:-hermes-sandbox}"
BUILD_DATE="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
VCS_REF="$(git -C "${REPO_ROOT}" rev-parse --short HEAD 2>/dev/null || echo unknown)"

case "${TARGET}" in
  base|search|docs|dev|all)
    docker build \
      --target "${TARGET}" \
      --build-arg "SANDBOX_VERSION=${VERSION}" \
      --build-arg "BUILD_DATE=${BUILD_DATE}" \
      --build-arg "VCS_REF=${VCS_REF}" \
      -t "${IMAGE_PREFIX}:${TARGET}" \
      -t "${IMAGE_PREFIX}:${VERSION}-${TARGET}" \
      "${REPO_ROOT}"
    ;;
  all-targets)
    for name in base search docs dev all; do
      "${BASH_SOURCE[0]}" "${name}"
    done
    ;;
  *)
    echo "usage: $0 [base|search|docs|dev|all|all-targets]" >&2
    exit 2
    ;;
esac
