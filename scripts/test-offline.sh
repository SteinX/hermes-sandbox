#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-hermes-sandbox:base}"
IMAGE_TAG="${IMAGE##*:}"

docker image inspect "${IMAGE}" >/dev/null

docker run --pull=never --network=none --rm -i -e "HERMES_EXPECTED_IMAGE_TAG=${IMAGE_TAG}" "${IMAGE}" bash -s <<'SMOKE'
set -euo pipefail

check() {
  echo "+ $*"
  "$@"
}

check_command() {
  echo "+ command -v $1"
  command -v "$1" >/dev/null
}

has_layer() {
  case ",${LAYERS}," in
    *,"$1",*) return 0 ;;
    *) return 1 ;;
  esac
}

check_search_layer() {
  check_command agent-reach
  check_command bili
  check_command gh
  check_command yt-dlp
  check_command mcporter
  check_command opencli
  check test -x /usr/local/bin/jina-read
  check test -x /usr/local/bin/hermes-sandbox-ensure-search-config
}

check_docs_layer() {
  check_command pdftotext
  check_command qpdf
  check_command gs
  check_command pandoc
  check_command libreoffice
  check_command tesseract
  check_command magick
  check_command exiftool
  check_command ffmpeg
  check python3 -c "import docx, matplotlib, openpyxl, pandas, pdfplumber, PIL, pptx, pypdf"
}

check_dev_layer() {
  check_command gcc
  check_command g++
  check_command make
  check_command cmake
  check_command ninja
  check_command pkg-config
  check_command gdb
  check_command strace
  check_command sqlite3
  check_command psql
  check_command redis-cli
  check_command docker

  tmpdir="$(mktemp -d)"
  trap 'rm -rf "${tmpdir}"' EXIT
  cat >"${tmpdir}/hello.c" <<'C'
#include <stdio.h>
int main(void) { puts("hello"); return 0; }
C
  check gcc "${tmpdir}/hello.c" -o "${tmpdir}/hello"
  check test "$("${tmpdir}/hello")" = "hello"
  check sqlite3 :memory: "select 1;"
  check docker --version
}

check test -x /bin/bash
check python3 --version
check python -m pip --version
check uv --version
check pipx --version
check node --version
check test "$(node -p '"'"'process.versions.node.split(".")[0]'"'"')" = "22"
check npm --version
check pnpm --version
check yarn --version
check git --version
check git lfs version
check rg --version
check fd --version
check jq --version
check yq --version
check mkdir -p /workspace/.offline-smoke "$HOME/.cache/hermes-sandbox"
check test -w /workspace
check test -w "$HOME/.cache"

echo "+ hermes-sandbox-version"
version_output="$(hermes-sandbox-version)"
printf "%s\n" "${version_output}"

echo "+ hermes-sandbox-doctor --mode offline --json"
doctor_status=0
doctor_json="$(hermes-sandbox-doctor --mode offline --json)" || doctor_status=$?
printf "%s\n" "${doctor_json}" >/tmp/hermes-sandbox-doctor.json
printf "%s\n" "${doctor_json}"

echo "+ python3 -m json.tool /tmp/hermes-sandbox-doctor.json"
python3 -m json.tool /tmp/hermes-sandbox-doctor.json >/dev/null

LAYERS="$(
  HERMES_DOCTOR_JSON="${doctor_json}" \
  HERMES_VERSION_OUTPUT="${version_output}" \
  python3 - <<'PY'
import json
import os
import re


def normalized(value):
    if isinstance(value, list):
        parts = value
    else:
        parts = str(value).split(",")
    return [
        str(part).strip()
        for part in parts
        if str(part).strip() and str(part).strip() != "unknown"
    ]


candidates = [os.environ.get("HERMES_SANDBOX_LAYERS", "")]

try:
    payload = json.loads(os.environ.get("HERMES_DOCTOR_JSON", "{}"))
except json.JSONDecodeError:
    payload = {}
candidates.append(payload.get("layers", ""))

match = re.search(r"(?:^|\s)layers=([^\s]+)", os.environ.get("HERMES_VERSION_OUTPUT", ""))
if match:
    candidates.append(match.group(1))

layers = []
for candidate in candidates:
    for layer in normalized(candidate):
        if layer not in layers:
            layers.append(layer)

print(",".join(layers) if layers else "unknown")
PY
)"
echo "layers=${LAYERS}"

case "${HERMES_EXPECTED_IMAGE_TAG:-}" in
  all)
    for expected_layer in base search docs dev; do
      if ! has_layer "${expected_layer}"; then
        echo "expected all image to report layer: ${expected_layer}" >&2
        exit 1
      fi
    done
    ;;
esac

if has_layer search; then
  check_search_layer
fi
if has_layer docs; then
  check_docs_layer
fi
if has_layer dev; then
  check_dev_layer
fi

if [ "${doctor_status}" -ne 0 ]; then
  echo "hermes-sandbox-doctor exited with ${doctor_status}" >&2
  exit "${doctor_status}"
fi
SMOKE
