#!/usr/bin/env bash
set -euo pipefail

IMAGE="${1:-hermes-sandbox:all}"
NAME="hermes-sandbox-smoke-$$"
WORKDIR="$(mktemp -d)"
HOMEDIR="$(mktemp -d)"

cleanup() {
  docker rm -f "${NAME}" >/dev/null 2>&1 || true
  rm -rf "${WORKDIR}" "${HOMEDIR}"
}
trap cleanup EXIT

docker image inspect "${IMAGE}" >/dev/null

mkdir -p "${HOMEDIR}/.local/bin"
for stale_tool in agent-reach yt-dlp pnpm yarn; do
  cat >"${HOMEDIR}/.local/bin/${stale_tool}" <<'EOF'
#!/usr/bin/env bash
echo "stale persistent-home shim should not be used" >&2
exit 42
EOF
  chmod +x "${HOMEDIR}/.local/bin/${stale_tool}"
done

docker run --pull=never -d \
  --name "${NAME}" \
  --cap-drop ALL \
  --cap-add DAC_OVERRIDE \
  --cap-add CHOWN \
  --cap-add FOWNER \
  --cap-add SETUID \
  --cap-add SETGID \
  --security-opt no-new-privileges \
  --pids-limit 256 \
  --tmpfs /tmp:rw,nosuid,size=512m \
  --tmpfs /var/tmp:rw,noexec,nosuid,size=256m \
  --tmpfs /run:rw,noexec,nosuid,size=64m \
  -v "${WORKDIR}:/workspace" \
  -v "${HOMEDIR}:/root" \
  -w /workspace \
  -e HERMES_SANDBOX_SMOKE_ENV=ok \
  "${IMAGE}" \
  sleep infinity >/dev/null

docker exec "${NAME}" bash -lc 'set -euo pipefail; pwd | grep -qx /workspace'
docker exec "${NAME}" bash -lc 'set -euo pipefail; test "${HERMES_SANDBOX_SMOKE_ENV}" = ok'
docker exec "${NAME}" bash -lc 'set -euo pipefail; pnpm --version >/dev/null; yarn --version >/dev/null'
docker exec "${NAME}" bash -lc 'set -euo pipefail; agent-reach --version >/dev/null; yt-dlp --version >/dev/null'
docker exec "${NAME}" bash -lc 'set -euo pipefail; echo persisted > /workspace/persist.txt'
docker exec "${NAME}" bash -lc 'set -euo pipefail; test "$(cat /workspace/persist.txt)" = persisted'
docker exec "${NAME}" bash -lc 'set -euo pipefail; echo home > "$HOME/home.txt"; test "$(cat "$HOME/home.txt")" = home'
docker exec "${NAME}" bash -lc 'set -euo pipefail; (sleep 60 > /tmp/bg-sleep.log 2>&1 & echo $! > /tmp/bg.pid)'
docker exec "${NAME}" bash -lc 'set -euo pipefail; kill -0 "$(cat /tmp/bg.pid)"'
docker exec "${NAME}" bash -lc 'set -euo pipefail; hermes-sandbox-doctor --mode offline --json >/tmp/doctor.json'
