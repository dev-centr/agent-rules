# Harness bridges

Cross-harness triggers, watcher daemons, quota resumes, and email replies route through `agent-bus` (`dev-centr/agent-bus`). Not every harness needs a custom background bridge process—only desktop apps whose interactive UI store is isolated from CLI/ACP sessions (or whose gateway benefits from a warm local client) need one.

## Bridge matrix

| Harness | Needs local bridge? | Primary door | Notes |
| --- | --- | --- | --- |
| Antigravity App | **Yes** (required for visible UI threads) | `sidecar-ipc` (`agentapi`) | Official `"command"` sidecar (`agent-bus antigravity-bridge install-sidecar` → `serve`). |
| Grok Bot Desktop | **Optional** (warm IPC) | `ipc` → `gateway` → `cli` | `agent-bus grok-bot-bridge serve` keeps the decrypted session warm; cold gateway works without it. |
| Cursor | No (CLI/ACP native) | `acp` / `cli` | Desktop composers have no official bridge; use skill `cursor-session-sync` if CLI auth lapses. |
| Codex CLI | No | `native cli` (`exec` / `queue`) | Shared session store across CLI invocations. |
| Hermes Agent | No | `acp` / `cli` | Native `hermes acp` and `hermes chat -q`. |
| Claude Code | No | `native cli` (`-p` / `--resume`) | Shared session store across CLI invocations. |
| Grok Build CLI | No | `native cli` (`-p` / `--resume`) | Standalone CLI (separate quota from Grok Bot / Cursor). |
| DevCentr Harness | No | `mcp` / `cli` | Native MCP and CLI doors. |

## Policy

1. **Audit on setup and before cross-harness wiring.** During `harness-setup`, when wiring a watcher/daemon/email route to another harness, or when an installed harness lacks a reachable door, check `agent-bus bridges status --json`. If `agent-bus` is missing, suggest installing `dev-centr/agent-bus` first (do not install silently without user approval).
2. **Use official extension surfaces.** Never scrape internal CSRF tokens or ports from outside a harness's own process tree, and never write a live harness state database without the explicit warning and yes required by skill `agent-bus`.
3. **Never auto-enable sidecars.** When installing the Antigravity sidecar (`agent-bus bridges setup` or `agent-bus antigravity-bridge install-sidecar`), leave the sidecar disabled and direct the user to enable **Agent Bus Bridge** in Automations (never edit app `config.json`).
4. **Preserve UI visibility (Option 1 for Antigravity App).** When targeting the Antigravity App UI, keep `new-conversation` / `send-message` on the App-only `ipc` door: auto-launch the App and wait briefly, or queue in `antigravity-queue.json` to drain automatically on next startup—never silently drop App jobs into `agy`'s separate CLI store. Callers that explicitly want headless CLI sessions target `--app agy`.
5. **Installed bridges are not dev servers.** Installed harness bridges (such as `agent-bus grok-bot-bridge serve` or the Antigravity sidecar bridge) are real machine services and run as OS background/startup daemons or host-managed sidecars — **never** inside Rundock (which is strictly for development and testing).
6. **Template boundary.** Record machine-specific probe outcomes and enablement status in `$CODE_ROOT/harness.md` or `$CODE_ROOT/machine.md`, never in forkable templates.

## Related

- Skill `harness-bridges` — audit/setup checklist
- Skill `agent-bus` — door resolution, profiles, and `removed-features.md`
- Skill `harness-setup` — probing a new machine or harness
- Skill `cursor-session-sync` — keeping Cursor CLI auth synced with Cursor desktop
