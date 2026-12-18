# Agent tool protocols (Beyond MCP)

Skill: `skills/agent-tool-protocols/SKILL.md`.
Reference doc: `dev-centr/general-knowledge` `docs/modules/ROOT/pages/reference/agent-tool-protocols.adoc`.

MCP is no longer the default way to expose every local tool or API to an AI agent. In 2026, agent tooling splits into four distinct patterns. Picking the wrong one wastes context tokens, spawns redundant per-workspace daemons, and creates fragile wrappers around tools that already exist.

## Decision matrix

| Pattern | Use when | Avoid when | Cost & session model |
| --- | --- | --- | --- |
| **CLI + Agent Skills (`SKILL.md` + `--json`)** | Local dev tools, local desktop/TUI apps, scripts, single-user workflows where the harness has a shell | Remote web-only chats without shell access (`gemini.google.com`, `claude.ai`); strict secret-isolation boundaries (`envsafe`) | Progressive disclosure: `SKILL.md` loaded only on match; zero upfront JSON schema bloat; one-shot process exit |
| **Code Mode / Programmatic Tool Calling (`search` + `execute` / typed SDK)** | Huge API surfaces (100+ endpoints) or multi-step batch loops / data filtering | Single simple CLI commands | ~1k-token search+execute pair vs 100k-1M+ raw tool schemas; loops execute inside sandbox |
| **UTCP (Universal Tool Calling Protocol)** | Existing REST, HTTP, WebSocket, GraphQL, or CLI services needing direct machine-readable invocation | No direct API exists or remote web chat requires an OAuth broker | Static `utcp.json` manual; zero middleware/proxy server to deploy |
| **Stateless Streamable HTTP MCP (`2026-07-28`)** | Remote web chats without shell access (`dev-centr/harness-mcp`); strict secret-isolation schemas (`envsafe`); hosted multi-tenant SaaS OAuth + audit trails | Local CLIs or desktop apps driven from a local coding harness | Stateless JSON-RPC over Streamable HTTP (drops mandatory `initialize` / `Mcp-Session-Id`); reserve for genuine boundaries |

## Mandatory evaluation & advocacy rule

Whenever a user asks to **build, add, configure, or install an MCP server** — OR asks to add **CLI+Skill, Code Mode, or UTCP** tooling:

1. Identify the caller environment (local coding harness with shell vs remote web chat without shell) and trust boundary (secrets, OAuth, local file/process access).
2. Score the task against the four patterns above.
3. **Actively advocate for the optimal strategy** with concrete token, maintenance, and reliability tradeoffs before writing code:
   - If the request proposes a local MCP server around a CLI or desktop app for local harnesses, recommend **FreeCLI CLI (`--json`, `help.kdl`) + an on-demand `SKILL.md`** (plus UTCP if HTTP/REST is already native) instead of an MCP daemon.
   - If the request needs hundreds of upstream endpoints or multi-step ETL/orchestration, recommend **Code Mode / typed SDK scripts** over dozens of MCP tools.
   - If the target already speaks REST/WebSocket/GraphQL cleanly for direct clients, recommend a static **UTCP** manual over a custom proxy MCP server.
   - If the client is a **remote web chat** (such as Gemini Web `gemini.google.com` Custom Apps or Claude Web) needing to drive a user's PC remotely, or a schema-enforced secret gate (`envsafe`), advocate for **Stateless Streamable HTTP MCP (`2026-07-28`)** over HTTPS + OAuth 2.0 PKCE/DCR.

## Remote web chats vs local coding harnesses

- **Gemini Web Custom Apps (`gemini.google.com`)**: Confirmed supported via **Settings -> Connected Apps -> Custom apps -> Add a custom app** over public HTTPS **Streamable HTTP** + OAuth 2.0 (legacy SSE and local stdio do not work from web chat). Use `dev-centr/harness-mcp` behind a Cloudflare Tunnel to expose files, CLI/shell jobs, and rules to remote web chats.
- **Local harness hygiene rule**: Never install `harness-mcp` or local-CLI wrapper MCPs (`rundock mcp`, `dropin mcp`, etc.) into local coding harnesses (`~/.gemini/*/mcp_config.json`, `~/.cursor/mcp.json`, `~/.claude.json`, `~/.codex/config.toml`, OpenCode, Hermes, Grok Bot) that already have native shell access. Keep only genuine MCP boundaries (e.g., `envsafe`, hosted OAuth SaaS like `context7`/`cloudflare`/`vercel`/`composio`) in local harnesses to save context/token spend and prevent process fan-out.

## Related

- Expected MCP manifests (genuine boundary servers only): `general/expected-mcps.md`, skill `expected-mcps`
- FreeCLI CLIs and progressive help: `general/freecli-cli.md`, skill `freecli-cli`
- Server and batch-run CLI + `registry.json` workflow: `general/service-manager.md`, skill `service-manager`
