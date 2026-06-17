# Agent Reach in Hermes Sandbox

`hermes-sandbox:search` and `hermes-sandbox:all` include Agent Reach as a search capability acceptance target.

Run:

```bash
hermes-sandbox-ensure-search-config
agent-reach doctor --json
```

Expected zero-config or public channels:

- Web/Jina Reader
- RSS
- YouTube metadata and subtitles where public access allows it
- GitHub public queries
- Exa through `mcporter` when Exa MCP config is present
- Bilibili public search API or `bili` command

Expected external-dependency channels:

- Twitter/X: OpenCLI browser bridge and browser login state
- Reddit: OpenCLI bridge or CLI auth
- Xiaohongshu: OpenCLI bridge and browser login state
- Bilibili full subtitles: OpenCLI bridge
- LinkedIn: external MCP/service
- Xueqiu: cookie/config mount
- Xiaoyuzhou: Groq key or transcription service

The image does not store cookies or API keys. Use Hermes `docker_forward_env`, skill credential mounts, or explicit `docker_volumes`.
