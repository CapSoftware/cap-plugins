# Cap for coding agents

Cap is an open source screen recorder (https://cap.so). This plugin gives your coding agent two things:

- **The Cap connection.** A hosted MCP server at `https://cap.so/api/mcp`. Your agent can search and read your recordings, transcripts, summaries and comments, and, with the permissions you choose when you sign in, comment, rename, share, organize, upload and process them. You sign in to Cap in your browser the first time it is used. Deleting recordings and managing your organization are off unless you turn them on.
- **The `cap` skill.** It teaches your agent the `cap` command that comes with Cap Desktop, so it can record your screen, export and upload projects, and manage your library from the terminal.

One folder works in Claude Code, Codex, Grok Build, Antigravity, Gemini CLI, GitHub Copilot, VS Code and Cursor.

## Install

Claude Code

```sh
claude plugin marketplace add CapSoftware/cap-plugins && claude plugin install cap@cap
```

Codex

```sh
codex plugin marketplace add CapSoftware/cap-plugins && codex plugin add cap@cap
```

Grok Build

```sh
grok plugin install CapSoftware/cap-plugins --trust
```

Antigravity

```sh
git clone https://github.com/CapSoftware/cap-plugins && agy plugin install ./cap-plugins
```

Gemini CLI

```sh
gemini extensions install https://github.com/CapSoftware/cap-plugins
```

GitHub Copilot CLI

```sh
copilot plugin marketplace add CapSoftware/cap-plugins && copilot plugin install cap@cap
```

VS Code: open `vscode://chat-plugin/install?source=CapSoftware%2Fcap-plugins&plugin=cap`

Cursor: install **Cap** from the plugin marketplace, or add the server by hand in `~/.cursor/mcp.json` with `{"mcpServers": {"cap": {"url": "https://cap.so/api/mcp"}}}`.

OpenCode (server only)

```sh
opencode mcp add cap --url https://cap.so/api/mcp
```

Any other MCP client: add `https://cap.so/api/mcp` as a remote (Streamable HTTP) server. It uses OAuth, so there is no key to paste.

## Record and edit on your computer (optional)

The hosted server works with your Cap library in the cloud. To let an agent record and edit on your own computer, install [Cap Desktop](https://cap.so/download), then add the local server that ships with it:

```sh
cap agents install --target claude --component mcp
```

Use `--target codex` or `--target cursor` for those agents. Add `--dry-run` first to see what will change. In Cap Desktop, **Settings > MCP & CLI** controls whether a local agent may record or edit.

## What is in this repo

| Path | Used by |
| --- | --- |
| `plugin.json`, `mcp.json` | Agent Plugins clients: Codex, VS Code, Copilot, Kiro |
| `.claude-plugin/`, `.mcp.json` | Claude Code (Grok Build and Factory read these too) |
| `.antigravity-plugin/plugin.json`, `mcp_config.json` | Antigravity |
| `.cursor-plugin/plugin.json` | Cursor |
| `gemini-extension.json`, `GEMINI.md` | Gemini CLI |
| `.agents/plugins/`, `.github/plugin/` | Marketplace files for Codex and Copilot |
| `server.json` | Official MCP Registry entry |
| `skills/cap/SKILL.md` | The skill, copied from the Cap repo |

To refresh the skill from the Cap repo, run `scripts/sync-skill.sh <path-to-Cap-checkout> [ref]`. To check every manifest, run `scripts/validate.sh`.

## Links

- Docs: https://cap.so/agents
- Support: https://cap.so/support
- Privacy: https://cap.so/privacy
- Terms: https://cap.so/terms

MIT licensed.
