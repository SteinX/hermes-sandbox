# External Services

The sandbox image includes clients for external services. It does not start these services automatically.

## OpenCLI

OpenCLI is used for browser-backed channels such as Twitter/X, Reddit, Bilibili full features, and Xiaohongshu.

Recommended runtime model:

- Run OpenCLI and browser extension on the host or in a sidecar that owns browser state.
- Forward the service URL with `OPENCLI_BASE_URL` when a bridge URL is available.
- Keep browser cookies outside the image.

## Browser CDP

For browser automation, run a browser provider outside the sandbox and forward `BROWSER_CDP_URL`.

## SearXNG and Firecrawl

Run SearXNG or Firecrawl as sidecars on the same Docker network and pass:

```yaml
terminal:
  docker_forward_env:
    - SEARXNG_URL
    - FIRECRAWL_API_URL
    - FIRECRAWL_API_KEY
```

## Docker Socket

The image includes the Docker client in `dev` and `all`. It cannot control the host daemon unless the user explicitly mounts `/var/run/docker.sock`. Do not mount the socket by default.
