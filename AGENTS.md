# Agent Instructions

This repository builds the `hermes-sandbox:*` Docker image family for Hermes Agent's Docker terminal backend.

## Rules

- Keep changes scoped to the image, install scripts, smoke tests, and runtime docs.
- Do not bake secrets, cookies, OAuth state, or browser profiles into images.
- Do not start long-running services in the image; Hermes owns container lifecycle.
- Keep browser/OpenCLI/CDP/SearXNG/Firecrawl as host or sidecar services.
- Prefer pinned tool versions for network-installed CLI dependencies.
- Use image-owned tool state under `/opt` or `/usr/local/bin`; persistent `/root` mounts must not hide required tools.
- Run the smallest relevant checks before reporting success.

## Checks

```bash
bash -n scripts/*.sh docker/*.sh bin/hermes-sandbox-version
shellcheck scripts/*.sh docker/*.sh bin/hermes-sandbox-version
PYTHONPYCACHEPREFIX=/tmp/hermes-sandbox-pycache python3 -m py_compile bin/hermes-sandbox-doctor
```

When Docker is running:

```bash
./scripts/build.sh all-targets
./scripts/test-offline.sh hermes-sandbox:base
./scripts/test-offline.sh hermes-sandbox:all
./scripts/test-hermes-backend.sh hermes-sandbox:all
```
