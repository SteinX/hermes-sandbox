# Hermes Sandbox

Docker images for Hermes Agent's Docker terminal backend.

Hermes runs the image as a long-lived sandbox container and executes commands with `docker exec`. This repo provides the terminal environment, not the Hermes runtime.

## Images

| Tag | Contents |
|---|---|
| `hermes-sandbox:base` | Shell, Git, Python 3.12, Node 22, package managers, core utilities |
| `hermes-sandbox:search` | Base plus Agent Reach, `yt-dlp`, `mcporter`, OpenCLI, Bilibili CLI, Jina helper |
| `hermes-sandbox:docs` | Base plus PDF, Office, OCR, image, media, and data tools |
| `hermes-sandbox:dev` | Base plus build, debug, database clients, Docker CLI |
| `hermes-sandbox:all` | Full image |

## Build

```bash
./scripts/build.sh all
```

Build every target:

```bash
./scripts/build.sh all-targets
```

## Smoke Tests

```bash
./scripts/test-offline.sh hermes-sandbox:base
./scripts/test-offline.sh hermes-sandbox:all
./scripts/test-online-public.sh hermes-sandbox:search
./scripts/test-hermes-backend.sh hermes-sandbox:all
```

Docker must be running. The smoke scripts use local images only and pass `--pull=never`.

## Hermes Config

```yaml
terminal:
  backend: docker
  docker_image: "hermes-sandbox:all"
  docker_mount_cwd_to_workspace: true
  container_persistent: true
  docker_persist_across_processes: true
  docker_forward_env:
    - GITHUB_TOKEN
    - EXA_API_KEY
    - FIRECRAWL_API_KEY
    - FIRECRAWL_API_URL
    - TAVILY_API_KEY
    - OPENCLI_BASE_URL
    - BROWSER_CDP_URL
    - SEARXNG_URL
```

See `docs/` for Agent Reach and external service notes.
