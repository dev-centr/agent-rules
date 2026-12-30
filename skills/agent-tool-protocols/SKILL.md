---
name: agent-tool-protocols
description: >-
  Use when asked to build an MCP server, add an MCP server, remove or replace
  MCP, reduce MCP token bloat, evaluate MCP vs CLI and Agent Skills, UTCP,
  Code Mode, Programmatic Tool Calling, Streamable HTTP MCP, Stateless MCP
  2026-07-28, make an app agent-drivable, Gemini chat remote MCP, Custom apps,
  harness-mcp, or decide which integration protocol an agent tool should use.
---

# Agent tool protocols (Beyond MCP)

Canonical policy: `general/agent-tool-protocols.md`. Reference doc: `dev-centr/general-knowledge` `docs/modules/ROOT/pages/reference/agent-tool-protocols.adoc`.

When a request asks for an MCP server or any alternative tool protocol, **always evaluate and advocate** for the best-fit pattern before scaffolding.

## 1. Classify the caller & boundary

Ask two questions first:

1. **Does the calling agent already have a local shell?**
   - **Yes** (Antigravity, Cursor, Claude Code, Codex, OpenCode, Hermes, Grok Bot): do not add a local MCP wrapper when a CLI + `SKILL.md` works.
   - **No** (remote web chat such as `gemini.google.com` or `claude.ai`, or a shell-less sandbox): use **Stateless Streamable HTTP MCP (`2026-07-28`)** over HTTPS + OAuth 2.0 (or `dev-centr/harness-mcp` as the single remote PC door).
2. **Does the tool enforce a hard trust boundary or manage massive multi-step loops?**
   - **Secret-argument prohibition** (model must never hold a secret in argv/context): keep an explicit MCP boundary (`envsafe mcp`).
   - **100+ endpoints or multi-step batch pipelines**: use **Code Mode / Programmatic Tool Calling** (`search` + `execute` / typed SDK in sandbox).
   - **Direct REST/HTTP/WebSocket/GraphQL endpoints**: emit a static **UTCP** JSON manual (`utcp.json`) instead of writing a proxy server.
   - **Local desktop app or developer CLI**: expose a **FreeCLI CLI** (`--json`, `help.kdl` via `prohelp`, registered shim in `~/.local/bin/`) plus an on-demand **`SKILL.md`**.

## 2. Advocate clearly

Before coding:

- State which of the four strategies fits and why (token overhead, daemon fan-out, auth/isolation, transport support).
- If the user asked for an MCP for a local app or CLI, explicitly push back with concrete benefits of **CLI (`--json`) + `SKILL.md`** and get alignment (or execute that pattern when already requested).
- Never add `harness-mcp` or local-CLI wrapper MCPs (`dropin`, `rundock`, app wrappers) into local harness MCP configs unless a shell-less harness explicitly requires it.

## 3. Implementation checklist

- **CLI + Skill path:** deterministic `--json` stdout, non-zero exit codes on error, `help.kdl` via `prohelp`, canonical shim via `cli-shims` / `ibex`, minimal `SKILL.md` with trigger keywords.
- **Stateless Streamable HTTP MCP path (`2026-07-28`):** accept `tools/list` and `tools/call` without requiring stateful `initialize` / `Mcp-Session-Id`, support `MCP-Protocol-Version: 2026-07-28` (and `2025-06-18` compat), advertise OAuth 2.0 PKCE + RFC 9728 + RFC 7591 DCR for web chat clients.
- **Keep `SKILL.md` concise:** describe only the verbs, flags, and `--json` contract so progressive disclosure costs tens of tokens, not thousands.
