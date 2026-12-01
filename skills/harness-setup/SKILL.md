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

Probe **this workstation's active harness**, populate **`$CODE_ROOT/harness.md`**, and respect the **template vs machine-local** division in `general/harness-boundary.md`.

## When to run

- First clone of `agent-rules` on a machine
- User switches harness (Cursor → Claude Code, etc.)
- Agent is about to edit templates and machine paths are not yet recorded
- `$CODE_ROOT/harness.md` is missing or clearly stale

## Step 1 — Resolve CODE_ROOT

Read the active machine profile in the user's fork (`profiles/<machine>.md`) or probe:

- Windows: `$env:code`, `$env:CODE_ROOT`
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

Never write these values into `user.md`, `AGENTS.md`, `general/*`, `agents/*`, or upstream `profiles/*` templates.

## Step 4 — Install skills (if applicable)

When `SKILLS_DISCOVERY_ROOT` is set and `SKILLS_INSTALL` supports linking:

1. Read `skills/CATALOG.md` for team skills needed.
2. Link `$AGENT_RULES_PATH/skills/<name>/` → discovery root per `harness.md`.
3. Follow `skills/BOOTSTRAP.md` for house conventions (includes **hive-watch** install for scheduled remote fetch).

**Every machine, whether or not skills are linked:** install the encoding guard machine-wide: `node $AGENT_RULES_PATH/tools/encoding-guard/install-global-hooks.mjs`, then confirm with `--status`. Record it in `$CODE_ROOT/machine.md`. If `SHELL_ENCODING` is a legacy code page, agents must follow `general/text-encoding.md` (UTF-8 without BOM via `UTF8Encoding($false)` or `pwsh` 7).

Ongoing drift (missing links, behind origin, stale `AGENT_RULES_SYNCED_SHA`): skill **`sync-agent-rules`**. Routine git remote awareness: **`hive-watch`** + `machine.md` stamp — not per-chat fetch.

## Step 4a - Install and verify Git AI

Load skill `code-provenance`. During authorized machine bootstrap, detect
`git-ai` on PATH and install it if missing using the upstream Windows or POSIX
installer documented there. Do not install merely because a documentation task
mentions it. Run `git ai install-hooks` for the current supported harness and
verify with an actual harness edit in a disposable scratch repository. For a
new/unsupported harness, wire the generic `agent-v1` before/after adapter instead;
use the exact exposed model ID or `unknown`, never a guessed identity.

**Guard:** before installing, follow skill `git-ai-guest-repos` and check
[git-ai#2399](https://github.com/git-ai-project/git-ai/issues/2399) yourself. While it is
unresolved, do not install Git AI on a machine that holds guest repositories or forks
of third-party projects; record the hold in `harness.md` instead.

Record actual Git AI version, native/generic/unavailable mode, verification and
notes-sharing policy in machine-local `harness.md`; record the installation via
`tool-inventory` in `machine.md`. No Git config changes or hook replacement without
authorization. Missing transcript access or failed verification is a documented
gap, not a successful setup. Do not publish notes to third-party upstreams.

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
