#!/usr/bin/env bash
set -euo pipefail

AGENT_REACH_VERSION="1.5.0"
YT_DLP_VERSION="2025.10.14"
MCPORTER_VERSION="0.12.0"
OPENCLI_VERSION="1.8.4"
UNDICI_VERSION="8.5.0"
BILI_CLI_VERSION="0.3.2"
EXA_MCP_URL="https://mcp.exa.ai/mcp"

apt-get update
apt-get install -y --no-install-recommends \
  ffmpeg \
  gh

python -m pipx install "https://github.com/Panniantong/agent-reach/archive/v${AGENT_REACH_VERSION}.zip"
python -m pipx install "yt-dlp==${YT_DLP_VERSION}"

npm install -g \
  "mcporter@${MCPORTER_VERSION}" \
  "@jackwener/opencli@${OPENCLI_VERSION}" \
  "undici@${UNDICI_VERSION}" \
  "@renmu/bili-cli@${BILI_CLI_VERSION}"

mkdir -p /opt/hermes-sandbox/bin /opt/hermes-sandbox/config
cat >/usr/local/bin/jina-read <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: jina-read <url>" >&2
  exit 2
fi
curl -fsSL "https://r.jina.ai/$1"
EOF
chmod +x /usr/local/bin/jina-read

cat >/usr/local/bin/hermes-sandbox-ensure-search-config <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

EXA_NAME="${MCPORTER_EXA_NAME:-exa}"
EXA_URL="${MCPORTER_EXA_URL:-https://mcp.exa.ai/mcp}"
CONFIG_PATH="${MCPORTER_CONFIG:-$HOME/.mcporter/mcporter.json}"

if ! command -v mcporter >/dev/null 2>&1; then
  echo "mcporter is required but is not installed" >&2
  exit 1
fi

mkdir -p "$(dirname "${CONFIG_PATH}")"

has_exact_exa_config() {
  local config_json
  config_json="$(MCPORTER_CONFIG="${CONFIG_PATH}" mcporter config list --json --source local "${EXA_NAME}")"
  MCPORTER_CONFIG_JSON="${config_json}" python3 - "${EXA_NAME}" "${EXA_URL}" <<'PY'
import json
import os
import sys

name = sys.argv[1]
url = sys.argv[2]
payload = json.loads(os.environ["MCPORTER_CONFIG_JSON"])
for server in payload.get("servers", []):
    if server.get("name") == name and server.get("transport") == "http" and server.get("baseUrl") == url:
        sys.exit(0)
sys.exit(1)
PY
}

if ! has_exact_exa_config; then
  MCPORTER_CONFIG="${CONFIG_PATH}" mcporter config add "${EXA_NAME}" "${EXA_URL}" >/dev/null
fi

if ! has_exact_exa_config; then
  echo "failed to configure ${EXA_NAME} at ${EXA_URL} in ${CONFIG_PATH}" >&2
  exit 1
fi
EOF
chmod +x /usr/local/bin/hermes-sandbox-ensure-search-config

MCPORTER_EXA_URL="${EXA_MCP_URL}" hermes-sandbox-ensure-search-config

apt-get clean
rm -rf /var/lib/apt/lists/*
