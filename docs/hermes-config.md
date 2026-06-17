# Hermes Docker Backend Configuration

Use this image as a Hermes Agent Docker terminal backend image:

```yaml
terminal:
  backend: docker
  docker_image: "hermes-sandbox:all"
  docker_mount_cwd_to_workspace: true
  container_persistent: true
  docker_persist_across_processes: true
  container_memory: 4096
  container_cpu: 2
  docker_forward_env:
    - GITHUB_TOKEN
    - EXA_API_KEY
    - FIRECRAWL_API_KEY
    - FIRECRAWL_API_URL
    - TAVILY_API_KEY
    - OPENCLI_BASE_URL
    - BROWSER_CDP_URL
    - SEARXNG_URL
  docker_env:
    PYTHONUNBUFFERED: "1"
    PIP_DISABLE_PIP_VERSION_CHECK: "1"
    UV_LINK_MODE: "copy"
```

Hermes starts one long-lived Docker container and runs commands through `docker exec`. The image does not run Hermes itself and does not start services automatically.

Use `hermes-sandbox-doctor --mode offline --json` inside the sandbox for a no-network check. Use `--mode online-public` when network access is available.
