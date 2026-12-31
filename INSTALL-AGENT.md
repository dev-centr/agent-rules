# Install Agent Rules (`INSTALL-AGENT.md`)

**Universal bootstrap specification for any AI coding agent or harness** (`agent-rules bootstrap` / `agent-rules install-prompt` in [`dev-centr/agent-rules-manager`](https://github.com/dev-centr/agent-rules-manager)).

> Read this specification first before configuring a harness, creating rule files, or editing code in any layered workspace.

---

## 1. Never Skip Layers — 9-Layer Precedence Model

Harnesses do **not** automatically understand multi-repo policy layers. Always discover and apply **all** relevant layers rather than reading only canonical `dev-centr/agent-rules` and ignoring personal or org rules:

| # | Layer | Where It Lives | Rule |
| --- | --- | --- | --- |
| 1 | **Portable** | `$AGENT_RULES_PATH/user.md` + `general/*.md` | Baseline cross-org policy |
| 2 | **Personal** | `$CODE_ROOT/github.com/<user>/agent-rules/{user.md,RULES.md}` + `profiles/*.md` | Personal fork/deltas (never overrides Org policy) |
| 3 | **Org** | `$CODE_ROOT/<host>/<org>/agent-rules/AGENTS.md` | **Wins over Portable & Personal on conflict** |
| 4 | **Project** | `<workspace>/AGENTS.md` (or IDE adapter files) | Repo-local facts (never weakens Org policy) |
| 5 | **House** | `$AGENT_RULES_PATH/general/creator.md` | Active when Org overlay adopts house defaults |
| 6 | **Machine** | `$CODE_ROOT/machine.md` | Workstation tool paths (never commit) |
| 7 | **Harness** | `$CODE_ROOT/harness.md` | Per-harness paths & `AGENT_RULES_SYNCED_SHA` / `LABEL` stamps (never commit) |
| 8 | **Product** | `$CODE_ROOT/github.com/dev-centr/devcentr-agent-rules/AGENTS.md` | Active when Dev-Centr automation acts for the user |
| 9 | **Skills** | `$AGENT_RULES_PATH/skills/CATALOG.md` + personal catalog | On-demand curricula (`SKILL.md`), never dumped into always-on rules |

On hosts where `agent-rules bootstrap` ran, check `$CODE_ROOT/AGENT-BOOTSTRAP.md` first — it lists every discovered repository on the machine and its paths.

### Step 0 — Deterministic Zero-Token Init (Before Agent Edits)

On a new workstation (or when `$CODE_ROOT/harness.md`, `machine.md`, or `always-push-repos.json5` is missing), run **`agent-rules bootstrap`** first (add `--sync-stubs` to append `SIGNED_OFF_BY = pending` stubs for newly installed harnesses without altering signed-off sections). That initializes every machine-local file deterministically with zero token spend and zero drift before any LLM runs `harness-setup`. Full inventory: [`general/machine-files-catalog.md`](general/machine-files-catalog.md).

---

## 2. Session Permission Probe — Choose Workflow Mode 1, 2, or 3

Different sessions give different filesystem and tool permissions. **Probe what you can access before giving up or ignoring external layers:**

### Mode 1 — Unrestricted Host Filesystem (Default when outside-workspace read works)
1. Read `$CODE_ROOT/AGENT-BOOTSTRAP.md`, `$AGENT_RULES_PATH/user.md`, personal `user.md`/`RULES.md`, org `AGENTS.md`, `$CODE_ROOT/machine.md`, and `$CODE_ROOT/harness.md` directly.
2. Run `agent-rules status --direct -json` (or `agent-rules sync`) as needed.
3. Load skills from `$SKILLS_DISCOVERY_ROOT/<skill>/` or directly from `$AGENT_RULES_PATH/skills/<skill>/`.

### Mode 2 — Workspace-Jailed Filesystem (Shell allowed, outside-workspace paths blocked)
When the session confines file reads to the current workspace folder, run:

```text
agent-rules mount --workspace .
```

(`--copy` copies files cleanly when junctions/symlinks are blocked; `--local-exclude` writes `.git/info/exclude` instead of touching tracked `.gitignore`.)

This creates `./.agent-rules/{canonical,personal,org,skills}` plus `./.agent-rules/BOOTSTRAP.md` and `mount.kdl` inside your workspace while automatically keeping `.agent-rules/` ignored by Git (respecting allow-list `*` `.gitignore` files without adding `!.agent-rules/`). Read `./.agent-rules/...` natively. Run `agent-rules unmount --workspace .` when finished if desired (junction removal never deletes source repos).

### Mode 3 — Strict Sandbox / Shell-less / Aggregator Interface
When neither outside-workspace file reads nor `mount` are usable, pull aggregated content cleanly over one of:
- **CLI aggregator (preferred when CLI runs):** `agent-rules bundle --workspace . -json` and `agent-rules read <ref> -json` (`canonical/user.md`, `personal/user.md`, `org:<owner>/AGENTS.md`, `skill:<name>`, `bootstrap`)
- **UTCP loopback manual:** `GET http://127.0.0.1:17355/v1/utcp.json`
- **Stateless Streamable HTTP MCP (`2026-07-28`):** `POST http://127.0.0.1:17355/v1/mcp` (read-only aggregator & inspect/diff tools)
- **Stdio MCP (shell-less local MCP hosts only):** `agent-rules mcp`

---

## 3. Conditional Skill & Rule Adaptation

When a rule or skill asks you to read or link outside `$WORKSPACE`:
- In **Mode 1**, follow canonical host paths normally.
- In **Mode 2**, resolve those references through `./.agent-rules/{canonical,personal,org,skills}/...` without leaving the workspace boundary.
- In **Mode 3**, fetch them via `agent-rules read <ref> -json` or the aggregator MCP/UTCP tools, and avoid claiming write verification for files you cannot access.

---

## 4. Harness Rule Filename Extrapolation (Never Hardcode `RULES.md`)

Always extrapolate from **this harness's native configuration filenames** instead of expecting every harness to support `RULES.md` or `$LOCAL_RULES_DIR`:

| Harness | Always-On Global File | Repo / Local Rules | Skills Discovery Root |
| --- | --- | --- | --- |
| OpenCode | `~/.config/opencode/AGENTS.md` | `<repo>/AGENTS.md` | `~/.config/opencode/skills/` |
| Codex CLI / App | `~/.codex/AGENTS.md` | `<repo>/AGENTS.md` | `~/.codex/skills/` |
| Claude Code | `~/.claude/CLAUDE.md` | `<repo>/CLAUDE.md`, `~/.claude/rules/` | `~/.claude/skills/` |
| Antigravity | `~/.gemini/GEMINI.md` | `<repo>/GEMINI.md`, plugin `rules/` | `~/.gemini/config/skills/` |
| Cursor | User Rules / `~/.cursor/rules/` | `.cursor/rules/*.mdc` | `~/.cursor/skills/` |
| Windsurf | `~/.codeium/windsurf/memories/global_rules.md` | `.windsurfrules` | direct read (`SKILLS_INSTALL = none`) |
| GitHub Copilot | `.github/copilot-instructions.md` | `.github/instructions/*.instructions.md` | direct read |

If your harness isn't in this table, inspect its config folder (`$HOME/.<harness>`, `$HOME/.config/<harness>`) or official docs before creating rule files.

---

## 5. Incompatibility Rejection & Alert Gate

If **any** of the following hold, **STOP immediately** and output a clear **`AGENT-RULES-INCOMPATIBLE`** alert rather than silently ignoring layers or failing partway through:

1. The harness provides no persistent instruction surface (and drops per-repo `AGENTS.md` / custom instructions).
2. Session permissions block **all three modes** (no Mode 1 direct read, no Mode 2 `.agent-rules` mount, no Mode 3 `agent-rules bundle`/`read`/UTCP/MCP).
3. The harness ignores or strips user/org overrides on conflict.

Include in the alert: which check failed, which modes were probed, and the exact command or UI step Ryan needs to grant permissions or run `agent-rules install-prompt`.

---

## 6. Non-Destructive Before/After Merge Protocol

Users customize their harness rules (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`, Cursor User Rules). **Never overwrite existing rules blindly:**

1. **Read & probe before:** `agent-rules harnesses inspect <id> -json` (checks target path, readability, writability, existing content, and whether user customizations exist outside managed markers).
2. **Preview diff:** `agent-rules harnesses diff <id> [--mode managed-block|append|replace]` (updates ONLY `<!-- agent-rules:begin --> ... <!-- agent-rules:end -->` in default `managed-block` mode, keeping 100% of custom user lines intact).
3. **Apply safely (or hand to user if read-only):** `agent-rules harnesses apply <id> --yes` writes a timestamped backup under `%LOCALAPPDATA%\DevCentr\AgentRulesManager\backups\<harness>\`, writes UTF-8 (no BOM), and re-reads disk afterward to verify the final SHA. If write permission is restricted, emit the merged content and diff so the user can review and paste or save via the Agent Rules Manager GUI editor.
