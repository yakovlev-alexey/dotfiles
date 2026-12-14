# Plugins

On macOS, run `./scripts/install-plugins` with the Codex CLI and Node.js
24.15+ on PATH. The installer uses the official [Context Mode](https://github.com/mksglu/context-mode)
marketplace in `plugins.json`. The macOS Codex template keeps the marketplace
and plugin enabled when `install-mcp` regenerates the config.

The native plugin includes MCP, skills and hooks. Review the hooks in
`/hooks` in a new Codex session. Prompts and tool output can be stored
locally under `~/.context-mode`. No separate global npm install is needed.

Verify with `codex plugin list` and `codex mcp list`. To stop using the plugin,
run `codex plugin remove context-mode@context-mode` and remove its installation
step and template entries before the next sync.
