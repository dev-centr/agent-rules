---
name: harness-bridges
description: >-
  Use when setting up harness bridges, running agent-bus bridges, checking
  whether a harness needs a sidecar or IPC bridge, Antigravity sidecar bridge,
  agent-bus-bridge, agentapi, grok-bot-bridge, wiring a watcher daemon or
  cross-harness trigger to prompt Antigravity/Codex/Hermes/Cursor/Claude,
  keeping threads visible in the Antigravity App UI instead of headless agy,
  or installing agent-bus bridges on a new machine.
---

# Harness bridges

Audit and set up local bridges for every harness detected on the machine using `agent-bus` (`dev-centr/agent-bus`). Detail: `general/harness-bridges.md`.

Only desktop apps with isolated UI stores or cold-gateway overhead need a local IPC bridge process:
- **Antigravity App:** requires official `"command"` sidecar (`agent-bus antigravity-bridge serve` hosting `agentapi`).
- **Grok Bot Desktop:** optional warm IPC bridge (`agent-bus grok-bot-bridge serve`); cold gateway already works.
- **Codex, Hermes, Claude Code, Grok CLI, Cursor CLI/ACP, DevCentr Harness:** native CLI/ACP/MCP doors—no custom sidecar needed.

## Workflow

1. **Check for `agent-bus`.** Confirm `agent-bus` is on `PATH`. If missing, suggest installing `dev-centr/agent-bus` (via release package or building from `$CODE_ROOT`) before continuing.
2. **Audit installed harnesses.** Run `agent-bus bridges status --json` (read-only; never prints secrets or tokens).
3. **Facilitate setup per state:**
   - **`antigravity` → `needs-install`**: run `agent-bus bridges setup` (or `agent-bus antigravity-bridge install-sidecar`). **Never** edit app `config.json` or auto-enable the sidecar. Present `<automation-card sidecar-id="agent-bus-bridge"></automation-card>` on its own line (or direct the user to **Automations → Agent Bus Bridge → Enable**), then verify with `agent-bus antigravity-probe`.
   - **`antigravity` → `needs-enable`**: direct the user to enable **Agent Bus Bridge** in Automations and confirm **Run in background** is on if they want threads delivered with the window closed.
   - **`grok-bot` → `cold-gateway-only`**: offer to run `agent-bus grok-bot-bridge serve` as a normal OS background/startup daemon (not Rundock) if low-latency warm IPC is desired; otherwise cold gateway works out of the box.
   - **`grok-bot` → `needs-login`**: ask the user to sign in to the Grok Bot desktop app.
   - **`cursor` → `needs-cli`**: suggest installing the `cursor-agent` CLI (and using skill `cursor-session-sync` if CLI auth lapses).
   - **`codex`, `hermes`, `claude`, `grok`, `harness` → `ready`**: confirm via `agent-bus resolve --app <app> --version <ver> --operation <op>`; no bridge process is needed.
4. **Preserve Antigravity UI visibility.** When a daemon/watcher/email route targets the Antigravity App UI, use `--app antigravity` (Option 1: App-only `ipc` door with auto-launch and persistent `antigravity-queue.json` auto-drain). Use `--app agy` only when headless CLI sessions are explicitly wanted.
5. **Record machine state locally.** Log machine-specific bridge status in `$CODE_ROOT/harness.md` or `$CODE_ROOT/machine.md` — never in forkable templates (`general/harness-boundary.md`).

## Do not

- Run installed bridges (`agent-bus`) inside Rundock — Rundock is only for development and testing
- Auto-enable Antigravity sidecars or write app `config.json`
- Scrape `ANTIGRAVITY_CSRF_TOKEN` or Language Server ports from outside Antigravity's process tree
- Silently fall back from Antigravity App UI triggers to headless `agy -p` (separate conversation store)
- Put machine paths, usernames, or drive letters into upstream skill/rule files
