---
name: harness-setup
description: >-
  Use when setting up agent rules on a new machine or harness, probing harness
  capabilities, populating harness.md, harness-neutral setup, discovering
  SKILLS_DISCOVERY_ROOT, LOCAL_RULES_DIR, ALWAYS_ON_RULES, first-time
  agent-rules install, polyglot harness, Cursor Claude Hermes T3code,
  template vs machine boundary, or before editing templates with machine paths.
---

# Harness setup

Probe **this workstation's active harness** and session permissions, populate **`$CODE_ROOT/harness.md`**, and respect the **template vs machine-local** division in `general/harness-boundary.md`. Canonical universal bootstrap spec: [`INSTALL-AGENT.md`](../../INSTALL-AGENT.md).

## Session permission probe & filename extrapolation (run first)

1. Check session permissions and choose one of the three modes in `INSTALL-AGENT.md`:
   - **Mode 1 (Direct host FS):** read `$CODE_ROOT/AGENT-BOOTSTRAP.md`, `$AGENT_RULES_PATH`, personal fork, and org `AGENTS.md` directly.
   - **Mode 2 (Workspace-jailed FS + shell):** run `agent-rules mount --workspace .` to surface `.agent-rules/{canonical,personal,org,skills}` cleanly inside the workspace (auto-gitignored).
   - **Mode 3 (Strict sandbox / shell-less):** read via `agent-rules bundle -json`, `agent-rules read <ref> -json`, UTCP `http://127.0.0.1:17355/v1/utcp.json`, Stateless Streamable HTTP MCP `http://127.0.0.1:17355/v1/mcp`, or stdio `agent-rules mcp`.
2. **Extrapolate rule filenames:** never assume `RULES.md` exists; map to this harness's native surface (`AGENTS.md` for OpenCode/Codex, `CLAUDE.md` for Claude Code, `GEMINI.md` for Antigravity, `.cursor/rules/*.mdc` for Cursor, etc.).
3. **Incompatibility gate:** if the harness cannot load persistent instructions or access any of Modes 1–3, stop immediately with `AGENT-RULES-INCOMPATIBLE`.
4. **Non-destructive harness edits:** always inspect before editing (`agent-rules harnesses inspect <id>`), preview unified diff (`agent-rules harnesses diff <id>`), preserve custom user rules outside `<!-- agent-rules:begin --> ... <!-- agent-rules:end -->`, and re-read after writing (`agent-rules harnesses apply <id> --yes`, or output merged text when read-only).

## When to run

- First clone of `agent-rules` on a machine
- User switches harness (Cursor → Claude Code, etc.)
- Agent is about to edit templates and machine paths are not yet recorded
- `$CODE_ROOT/harness.md` is missing or clearly stale

## Step 0 — Deterministic zero-token init (run first when available)

If `$CODE_ROOT/harness.md`, `$CODE_ROOT/machine.md`, or `$CODE_ROOT/always-push-repos.json5` is missing and `agent-rules` (`dev-centr/agent-rules-manager`) is installed, run **`agent-rules bootstrap`** first (or `agent-rules bootstrap --sync-stubs` to append missing `SIGNED_OFF_BY = pending` harness stubs without modifying existing signed-off sections). That avoids spending agent tokens creating boilerplate machine-local files and guarantees identical structure across installations. Full inventory: [`general/machine-files-catalog.md`](../../general/machine-files-catalog.md).

## Step 1 — Resolve CODE_ROOT

Read the active machine profile in the user's fork (`profiles/<machine>.md`) or probe:

- Windows: `$env:CODE_ROOT`
- Else: common hive roots the user mentions

If unknown, ask once; then record in the fork profile **and** reference from `harness.md` — not in upstream templates.

## Step 2 — Discover harness capabilities

Best-effort probe (use whatever the harness exposes):

| Question | Record as |
| --- | --- |
| What harness is running? | `HARNESS_NAME` |
| Where are always-on rules injected? | `ALWAYS_ON_RULES` |
| Is there a skill discovery directory? | `SKILLS_DISCOVERY_ROOT` |
| Machine-local rules overlay path? | `LOCAL_RULES_DIR` |
| How to link canonical skills? | `SKILLS_INSTALL` |
| File links in chat? | `CHAT_FILE_LINKS` |
| Line-range code citations? | `CODE_CITATION` |
| In-repo IDE rules format? | `IDE_PROJECT_RULES` |
| Context7 MCP available? | `MCP_CONTEXT7` |
| Token provenance emit/consume? | `TOKEN_PROVENANCE` (`emit-spans`, `consume-spans`, `off`) |
| Shell that agent commands run in, and its file-write encoding (e.g. Windows PowerShell 5.1 = ANSI/OEM defaults) | `SHELL_ENCODING` |

On Windows, record two facts and do not collapse them. The process the tool actually started (`$PSVersionTable`) is separate from whether `pwsh` is installed (`Get-Command pwsh`). A one-time `pwsh` launch failure is a dated triage note. Do not store `no pwsh` as a standing fact. The next session re-checks `Get-Command pwsh` before repeating it. File writes still follow `general/text-encoding.md`.
| Agent workspace root | `AGENT_WORKSPACE_ROOT` (default `%LOCALAPPDATA%\AgentWorkspace` — `general/agent-workspace.md`) |
| Workspace discoverability link | `AGENT_WORKSPACE_LINK` — `%USERPROFILE%\AgentWorkspace` junction or `$HOME/AgentWorkspace` symlink to canonical root |
| Temp / scratch subfolder | `AGENT_TEMP_ROOT` (= `%AGENT_WORKSPACE_ROOT%/temp` — `general/agent-temp.md`) |
| Agent utilities folder | `AGENT_UTILITIES_ROOT` (= `%AGENT_WORKSPACE_ROOT%/utilities`) |
| Optional spill-root cheat sheet | `$AGENT_TEMP_ROOT/harness-registry.json5` — one spill root per `HARNESS_NAME` (`general/agent-temp.md`) |
| Legacy flat temp / missing workspace | If only flat `AgentTemp` or utilities in profile — suggest skill **`agent-workspace-migrate`** (`general/agent-workspace-migrate.md`) |

**Cursor-like harnesses** often expose: User Rules, `~/.cursor/skills`, `~/.cursor/rules`, `.mdc` project rules, markdown workspace links, line-range citation fences.

**Other harnesses** may load skills only by direct file read — set `SKILLS_DISCOVERY_ROOT = none` and document that in `harness.md`.

Do not assume Cursor. Discover and record.

## Step 3 — Write `$CODE_ROOT/harness.md`

Create or update from `harness.example.md` at `$AGENT_RULES_PATH`. Use concrete paths on **this machine only**.

- Put workstation-wide settings (`AGENT_WORKSPACE_*`, `GIT_AI_STATUS`, `WINDOWS_PATH_TRUNCATION`, `BITWARDEN_*`, `ENV_CHECK`, `ENCODING_GUARD`, `AGENT_SHELL*`) under `## Shared (all harnesses on this machine)`.
- Give **every** harness its own explicit `## Harness: <slug>` section — never leave an unlabeled top block.
- Use `HARNESS_NAME = <slug>` for a single-harness block, or `HARNESS_NAMES = <slug1>, <slug2>` ONLY when multiple harnesses genuinely share the exact same rules/discovery paths. Every participating harness must record its own `SIGNED_OFF_BY = <slug> (YYYY-MM-DD)`.
- When another harness is installed on disk but not yet probed, add a `## Harness: <slug>` stub with `SIGNED_OFF_BY = pending` instead of assuming it shares another harness's block.

Never write these values into `user.md`, `AGENTS.md`, `general/*`, `agents/*`, or upstream `profiles/*` templates.

## Step 4 — Install skills (if applicable)

When `SKILLS_DISCOVERY_ROOT` is set and `SKILLS_INSTALL` supports linking:

1. Read `skills/CATALOG.md` for team skills needed.
2. Link `$AGENT_RULES_PATH/skills/<name>/` → discovery root per `harness.md`.
3. Follow `skills/BOOTSTRAP.md` for house conventions (includes **hive-watch** install for scheduled remote fetch).

**Every machine, whether or not skills are linked:** install the encoding guard machine-wide: `node $AGENT_RULES_PATH/tools/encoding-guard/install-global-hooks.mjs`, then confirm with `--status`. Record it in `$CODE_ROOT/machine.md`. If `SHELL_ENCODING` is a legacy code page, agents must follow `general/text-encoding.md` (UTF-8 without BOM via `UTF8Encoding($false)` or `pwsh` 7).

Ongoing drift (missing links, behind origin, stale `AGENT_RULES_SYNCED_SHA`): skill **`sync-agent-rules`**. Routine git remote awareness: **`hive-watch`** + `machine.md` stamp — not per-chat fetch.

## Step 4 (headless twins) - desktop app versus CLI

When the harness has a desktop app and a headless CLI (Cursor and `agent`, Antigravity and `agy`, Codex app and `codex`), do not assume the CLI shares the app's permissions. Record the CLI paths (`CURSOR_CLI`, `CURSOR_CLI_INDEX`, `CURSOR_CLI_CONFIG`) and the last sync (`HEADLESS_SYNC_STAMP`) in `harness.md`. Run skill `headless-harness-sync` to diff and align them. Do not commit `cli-config.json` or its backups: they hold the signed-in account block.

## Step 4a - Git AI stays a maintainer decision

Load skill `code-provenance`. Do not install `git-ai` during bootstrap. Do not
mention a missing binary or the hold in chat. Record `GIT_AI_STATUS` in
`harness.md`.

While [git-ai#2399](https://github.com/git-ai-project/git-ai/issues/2399) or
[git-ai#2485](https://github.com/git-ai-project/git-ai/issues/2485) is open, a
machine that holds guest repositories or forks does not get Git AI. Follow
skill `git-ai-guest-repos`. The house path is the `agent-v1` checkpoints; a
harness that already writes its own attribution trail is comparable, so stay
silent.

Run the **When to speak** test in `code-provenance` here. Alert once if a
published release is a superior replacement, then set
`GIT_AI_UPGRADE_ALERTED` in `harness.md`. Install only after the maintainer
asks, then verify with a real harness edit in a disposable scratch repository
and record the result via `tool-inventory` in `machine.md`. No Git config
changes or hook replacement without authorization. Do not publish notes to
third-party upstreams.

## Step 5 — Verify boundary awareness

Confirm the agent will:

- Load `general/harness.md` + `general/harness-boundary.md` during MAIN assembly
- Route workstation facts → `$CODE_ROOT/machine.md`
- Route harness config → `$CODE_ROOT/harness.md`
- Load skills from `$AGENT_RULES_PATH/skills/<name>/` on demand when discovery is unavailable

## Editing templates — stop checklist

Before committing changes under `$AGENT_RULES_PATH`:

- [ ] No concrete paths, usernames, or harness names in forkable files (unless placeholder)
- [ ] Harness-specific install steps live in `harness.md` or harness-local overlay, not in skill policy bodies
- [ ] New always-on content is a one-line pointer, not a skill body dump

## Do not

- Paste `harness.md` into always-on rules — at most one line: “Read `$CODE_ROOT/harness.md` when harness behavior matters.”
- Commit `$CODE_ROOT/harness.md` or `$CODE_ROOT/machine.md`
- Hardcode Cursor paths in upstream PRs
