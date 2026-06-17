#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-hermes-sandbox:search}"

docker image inspect "${IMAGE}" >/dev/null

docker run --pull=never --rm "${IMAGE}" bash -lc '
set -euo pipefail

EXPECTED_AGENT_REACH_VERSION="1.5.0"
EXPECTED_YT_DLP_VERSION="2025.10.14"
EXPECTED_MCPORTER_VERSION="0.12.0"
EXPECTED_OPENCLI_VERSION="1.8.4"
EXPECTED_UNDICI_VERSION="8.5.0"
EXPECTED_BILI_CLI_VERSION="0.3.2"

agent-reach --help >/dev/null
test "$(agent-reach --version)" = "Agent Reach v${EXPECTED_AGENT_REACH_VERSION}"
test "$(yt-dlp --version)" = "${EXPECTED_YT_DLP_VERSION}"
gh --version >/dev/null
test "$(mcporter --version)" = "${EXPECTED_MCPORTER_VERSION}"
test "$(opencli --version)" = "${EXPECTED_OPENCLI_VERSION}"
bili --version
npm list -g --depth=0 --json >/tmp/npm-global.json
python3 - <<PY
import json
from pathlib import Path

data = json.loads(Path("/tmp/npm-global.json").read_text())
dependencies = data.get("dependencies", {})
expected = {
    "mcporter": "${EXPECTED_MCPORTER_VERSION}",
    "@jackwener/opencli": "${EXPECTED_OPENCLI_VERSION}",
    "undici": "${EXPECTED_UNDICI_VERSION}",
    "@renmu/bili-cli": "${EXPECTED_BILI_CLI_VERSION}",
}
for package, version in expected.items():
    actual = dependencies.get(package, {}).get("version")
    assert actual == version, (package, actual, version)
print("npm package pins ok")
PY
mcporter config list --json --source local exa >/tmp/mcporter-exa.json
python3 - <<PY
import json
from pathlib import Path

data = json.loads(Path("/tmp/mcporter-exa.json").read_text())
servers = data.get("servers", [])
assert any(
    server.get("name") == "exa"
    and server.get("transport") == "http"
    and server.get("baseUrl") == "https://mcp.exa.ai/mcp"
    for server in servers
), data
print("mcporter exa config ok")
PY
agent-reach doctor --json >/tmp/agent-reach-doctor.json
python3 - <<PY
import json
from pathlib import Path

data = json.loads(Path("/tmp/agent-reach-doctor.json").read_text())
required_channels = ["web", "youtube", "github", "rss", "exa_search", "bilibili"]
for required in required_channels:
    assert required in data, f"missing channel {required}"
for channel in ["web", "youtube", "rss", "exa_search"]:
    assert data[channel]["status"] == "ok", (channel, data[channel])
assert data["github"]["status"] in {"ok", "warn"}, data["github"]
assert data["bilibili"]["status"] in {"ok", "warn"}, data["bilibili"]
assert "bili-cli" in data["bilibili"].get("backends", []), data["bilibili"]
print("agent-reach public channels ok:", ",".join(required_channels))
PY
jina-read https://example.com >/tmp/example.md
test -s /tmp/example.md
hermes-sandbox-doctor --mode online-public --json >/tmp/hermes-sandbox-doctor.json
python3 - <<PY
import json
from pathlib import Path

data = json.loads(Path("/tmp/hermes-sandbox-doctor.json").read_text())
assert data["network"]["status"] == "ok", data["network"]
assert data["agent_reach"]["installed"] is True
assert data["agent_reach"]["doctor"] == "ok", data["agent_reach"]
for command in ["agent-reach", "bili", "gh", "mcporter", "opencli", "yt-dlp"]:
    assert data["commands"][command]["status"] == "ok", (command, data["commands"][command])
channels = data["agent_reach"]["channels"]
for channel in ["web", "youtube", "rss", "exa_search"]:
    assert channels[channel]["status"] == "ok", (channel, channels[channel])
print("doctor online-public ok")
PY
'
