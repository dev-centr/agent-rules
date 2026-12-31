# harness.example.md (committed template)

Copy to **`$CODE_ROOT/harness.md`** on each workstation. That file is **machine-local** (harness rules for this user's machine) and must **not** be committed.

Your agent discovers how this workstation runs AI assistants and writes concrete values here — **never** into forkable templates (`user.md`, `AGENTS.md`, `profiles/*.md` in upstream, skill bodies).

Polyglot harness use is normal: one machine may run Cursor, Claude Code, Hermes, or T3code on different days. Record what applies **on this machine**; re-probe when the harness changes.

## Structure (`## Shared` + explicit `## Harness: <slug>` sections)

Prefer running `agent-rules bootstrap` (`dev-centr/agent-rules-manager`) to generate this structure deterministically with zero token spend before any agent edits it. See [`general/machine-files-catalog.md`](general/machine-files-catalog.md) for the full catalog of machine-local files created on a user's behalf.

Never leave an unlabeled top block that silently implies one harness's settings apply to another. Put workstation-wide settings under `## Shared (all harnesses on this machine)`, and put every harness's own rules, discovery root, sync stamp, and sign-off under an explicit `## Harness: <slug>` header.

- Single-harness block: set `HARNESS_NAME = <slug>` and `SIGNED_OFF_BY = <slug> (YYYY-MM-DD)`.
- Multi-harness shared block (ONLY when multiple harnesses genuinely share the exact same rules/discovery paths): use `HARNESS_NAMES = <slug1>, <slug2>` and list `SIGNED_OFF_BY = <slug1> (YYYY-MM-DD), <slug2> (YYYY-MM-DD)` — never assume one harness inherits another's block silently.
- Unprobed harness installed on disk: add a `## Harness: <slug>` stub with `SIGNED_OFF_BY = pending` so the gap is visible until that harness probes and signs off itself.

## Variables (fill on this machine)

```text
## Shared (all harnesses on this machine)

# Dependency & PATH health (checked by sync-agent-rules)
# GIT_AI_STATUS = installed (<version>) | hold (git-ai#2399 and #2485 open; checked YYYY-MM-DD) | unavailable
# GIT_AI_UPGRADE_ALERTED = <version> (YYYY-MM-DD)   # set once when a released build is a superior replacement; do not repeat the alert
# WINDOWS_PATH_TRUNCATION = ok (base+auto shims at User PATH idx 0..1) | detected (shim layout missing; process <N> vs Machine <M> + User <U>; <K> entries dropped)

# Agent workspace (see general/agent-workspace.md; temp/scratch in general/agent-temp.md)
AGENT_WORKSPACE_ROOT = %LOCALAPPDATA%\AgentWorkspace
AGENT_WORKSPACE_LINK = %USERPROFILE%\AgentWorkspace
AGENT_TEMP_ROOT = %AGENT_WORKSPACE_ROOT%\temp
AGENT_UTILITIES_ROOT = %AGENT_WORKSPACE_ROOT%\utilities

# Hive remote fetch (machine-local; skill hive-watch — prefer scheduler over per-chat fetch)
HIVE_WATCH_STATUS = $CODE_ROOT/hive-watch.status.json
HIVE_WATCH_REPO = $CODE_ROOT/github.com/dev-centr/hive-watch

# Optional — Bitwarden CLI session persist for agents (not default; see docs bitwarden-cli-agents)
# BITWARDEN_SESSION_PERSIST = enabled
# BITWARDEN_AGENT_ENTRY = ensure_bw_unlocked.ps1

# Optional — gcloud for agents (user login persists in Cloud SDK config; SA only for headless)
# GCLOUD_AGENT_ENTRY = ensure_gcloud_auth.ps1
# See docs/modules/agent-rules/pages/gcloud-cli-agents.adoc
```

```text
## Harness: <slug>

HARNESS_NAME = <cursor | claude-code | hermes | t3code | windsurf | grok-bot | antigravity | harness | other>
# Or, ONLY when multiple harnesses genuinely share this exact block:
# HARNESS_NAMES = <slug1>, <slug2>
HARNESS_VERSION = <optional; if the harness exposes a version string>
SIGNED_OFF_BY = <slug> (YYYY-MM-DD) | pending

# Where always-on rules are injected (Settings field, CLAUDE.md, system prompt file, etc.)
ALWAYS_ON_RULES = <description or path>

# Where this harness discovers installed agent skills (if any)
# Do NOT cross-import or edit another harness's files.
SKILLS_DISCOVERY_ROOT = <path or "none — load from $AGENT_RULES_PATH/skills/<name>/ directly">

# Optional comma-separated skills intentionally omitted for this harness
# SKILLS_EXCLUDED = <e.g. writing-blog, writing-news>

# Machine-local rules overlay — does not sync across machines or harness accounts
LOCAL_RULES_DIR = <path or none>

# How to link canonical skills into SKILLS_DISCOVERY_ROOT (examples below)
SKILLS_INSTALL = <junction | symlink | copy | shim | harness-native | none>

# Chat / editor behaviors (see general/harness.md)
CHAT_FILE_LINKS = markdown-workspace-links | plain-paths | harness-default
CODE_CITATION = line-range-fence | none | harness-default
IDE_PROJECT_RULES = mdc-in-repo | claude-rules | none

# Integrations probed on this machine
MCP_CONTEXT7 = available | unavailable
MCP_OTHER = <optional list>

# Human task list (skill human-task-list) - overrides user.md for this machine
# HUMAN_TASKS_BACKEND = ticktick | file | none
# HUMAN_TASKS_FILE = <path>/human-tasks.md

# Last successful sync-agent-rules run (machine-local stamp; skill sync-agent-rules)
AGENT_RULES_SYNCED_SHA = <git SHA of $AGENT_RULES_PATH HEAD after sync, or empty>
AGENT_RULES_SYNCED_LABEL = <skills-set/YYYY.MM.DD from nearest tag, or empty>
AGENT_RULES_SYNCED_AT = <ISO-8601 date, or empty>

# Token provenance — inline heuristic vs grounded marks (HCI Nerdz contract)
TOKEN_PROVENANCE = emit-spans | consume-spans | off

# Actor-model agentic UI — persisted node graph (HCI Nerdz contract; DevCentr harness routing)
ACTOR_AGENTIC_UI = graph-grid | serialized | off
ACTOR_GRAPH_EPOCHS = on | off
ACTOR_WAIT_GRAPH = warn | enforce | off
ACTOR_NODE_STORE = jsonl-per-node | off

# Git close-out for parallel / swarm work (see general/parallel-git-closeout.md)
GIT_CLOSEOUT = coordinator-batch | per-node | off

# Harness-only — Mixr model router (see docs Agent harness / Harness, Mixr routing and cost)
# MIXR_ROUTING = on | off
# MIXR_ROUTER = on-device | api | auto
# MIXR_ROUTER_BASE_URL = http://127.0.0.1:11434/v1
# MIXR_ROUTER_MODEL = <local OpenAI-compat router model id>
# MIXR_ROUTER_RAM_MIN_MB = 2048
# MIXR_DEFAULT_POLICY = balanced | cheap | quality | byok-only
# MIXR_SUPPRESS_PROVIDERS = anthropic
# MIXR_SUPPRESS_MODELS =
# MIXR_ALLOW_SUPPRESSED = explicit-only

# Headless Cursor CLI (skill quota-aware-delegation).
# CURSOR_CLI = %LOCALAPPDATA%\cursor-agent\versions\<build>\node.exe
# CURSOR_CLI_INDEX = %LOCALAPPDATA%\cursor-agent\versions\<build>\index.js
# CURSOR_CLI_CONFIG = %USERPROFILE%\.cursor\cli-config.json
# HEADLESS_SYNC_STAMP = YYYY-MM-DD cursor app=<build> cli=<build> permissions,mcp,rules
```

## Example: Cursor on Windows

```text
## Harness: cursor

HARNESS_NAME = cursor
SIGNED_OFF_BY = cursor (YYYY-MM-DD)
ALWAYS_ON_RULES = Cursor Settings → User Rules (composed via rules-manager)
SKILLS_DISCOVERY_ROOT = C:\Users\<you>\.cursor\skills
LOCAL_RULES_DIR = C:\Users\<you>\.cursor\rules
SKILLS_INSTALL = junction from $AGENT_RULES_PATH/skills/<name>/ to SKILLS_DISCOVERY_ROOT/<name>/
CHAT_FILE_LINKS = markdown-workspace-links
CODE_CITATION = line-range-fence
IDE_PROJECT_RULES = mdc-in-repo
MCP_CONTEXT7 = available
TOKEN_PROVENANCE = off
ACTOR_AGENTIC_UI = serialized
ACTOR_GRAPH_EPOCHS = off
ACTOR_WAIT_GRAPH = off
ACTOR_NODE_STORE = off
GIT_CLOSEOUT = coordinator-batch
AGENT_RULES_SYNCED_SHA =
AGENT_RULES_SYNCED_LABEL =
AGENT_RULES_SYNCED_AT =
```

## Example: direct filesystem load (no skill discovery dir)

```text
HARNESS_NAME = other
ALWAYS_ON_RULES = pasted user.md preamble in harness system prompt
SKILLS_DISCOVERY_ROOT = none — read $AGENT_RULES_PATH/skills/<name>/SKILL.md on demand
LOCAL_RULES_DIR = none
SKILLS_INSTALL = none
CHAT_FILE_LINKS = plain-paths
CODE_CITATION = none
IDE_PROJECT_RULES = none
MCP_CONTEXT7 = unavailable
TOKEN_PROVENANCE = off
ACTOR_AGENTIC_UI = serialized
ACTOR_GRAPH_EPOCHS = off
ACTOR_WAIT_GRAPH = off
ACTOR_NODE_STORE = off
GIT_CLOSEOUT = per-node
AGENT_RULES_SYNCED_SHA =
AGENT_RULES_SYNCED_LABEL =
AGENT_RULES_SYNCED_AT =
```

## Relationship to other layers

See **Layer names vs harness vocabulary** in https://docs.devcentr.org/tools/agent-rules/harness-neutral/ — how `user.md`, `harness.md`, and `machine.md` map to Cursor User Rules, `CLAUDE.md`, etc.

| File | Role |
| --- | --- |
| `$CODE_ROOT/harness.md` | **Harness rules** — discovery paths, chat behaviors, always-on slot, sync stamp |
| `$CODE_ROOT/machine.md` | **Machine rules** — tool paths, PATH gaps, hardware (see `machine.example.md`) |
| `user.md` in **agent-rules** | **User rules** — portable preamble (forkable) |
| `profiles/<machine>.md` in **your fork** | Machine constants: `CODE_ROOT`, `GITHUB_USER`, `ENVIRONMENT`, `ISSUES_REPO` |
| `LOCAL_RULES_DIR` overlay | Per-harness local rules (e.g. `%USERPROFILE%\.cursor\rules\*.mdc`) |

## Agent obligation

Before editing anything under `$AGENT_RULES_PATH`, read **`general/harness-boundary.md`**. When setup is missing or stale, run skill **`harness-setup`**. When skills/discovery/`AGENT_RULES_SYNCED_SHA` drift, run skill **`sync-agent-rules`**.
