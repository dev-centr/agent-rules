# Harness-neutral operations

<!---
HARNESS MANIFEST — how portable rules interact with any AI coding harness.
Machine-specific values live in $CODE_ROOT/harness.md (see harness.example.md).
--->

## Principles

- **Templates are forkable; machine files are not.** Never commit `$CODE_ROOT/harness.md`, `$CODE_ROOT/machine.md`, or filled `profiles/<machine>.md` paths into upstream `dev-centr/agent-rules`.
- **Polyglot harness use:** one workstation may alternate harnesses. Re-read `$CODE_ROOT/harness.md` when the active harness changes. Structure `$CODE_ROOT/harness.md` with `## Shared (all harnesses on this machine)` for machine-wide settings followed by explicit `## Harness: <slug>` sections — never leave an unlabeled top block.
- **Skills are canonical in this repo** under `$AGENT_RULES_PATH/skills/<name>/`. Harness-specific install/discovery is recorded in `harness.md`, not duplicated in skill bodies.
- **Layer precedence is not automatic.** Harnesses do not rank portable vs org vs project rules — the agent must follow explicit stacking instructions in `AGENTS.md` / `user.md`.

## Layer names vs harness vocabulary

Harness UIs say *rules*; our filenames say *layer*. Teaching translation (full table in docs):

| Layer | Path | Role | Examples in products |
| --- | --- | --- | --- |
| User | `user.md` | Portable always-on policy (content) | Cursor User Rules; Claude user `CLAUDE.md`; custom instructions |
| Harness | `$CODE_ROOT/harness.md` | Where content is injected; discovery | `ALWAYS_ON_RULES`; `~/.cursor/skills`; local `.mdc` dir |
| Machine | `$CODE_ROOT/machine.md` | Workstation facts | Tool paths — not User Rules, usually not synced |
| Org | `AGENTS.md` | Org override | Stack after `user.md` |
| Project | `<repo>/AGENTS.md` | Repo-only | `.cursor/rules/*.mdc`, project `CLAUDE.md` |

**`user.md` is not "about the human"** — it is user-*layer* policy. **Payload** (`user.md`) vs **injection** (`harness.md` → `ALWAYS_ON_RULES`) stay separate.

Core files stay **`.md`** for harness-neutral paste; **`.mdc`** (YAML frontmatter) is Cursor adapter format only — see `.cursor/rules/` and https://docs.devcentr.org/tools/agent-rules/harness-neutral/

## First read on session start

When `$CODE_ROOT` is known, read in parallel:

1. `$CODE_ROOT/harness.md` (create from `harness.example.md` via skill `harness-setup` if missing)
2. `$CODE_ROOT/machine.md` (create from `machine.example.md` if missing)
3. Active machine profile in your fork: `profiles/<machine>.md`

On Windows (`ENVIRONMENT = windows`), also run the mandatory **Windows `PATH` truncation safety check** (`general/windows-path-safety.md`, skill `windows-path-safety`) on the first shell command of every new conversation (or natively on process launch in owned harnesses such as `dev-centr/harness`, which auto-repair process `PATH` and surface the fix or error in the UI with a link to https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/).

## Variables (resolved from harness.md)

| Variable | Purpose |
| --- | --- |
| `HARNESS_NAME` | Active harness identifier inside a single-harness `## Harness: <slug>` block |
| `HARNESS_NAMES` | Comma-separated harness identifiers ONLY when multiple harnesses genuinely share the exact same rules/discovery block (each must sign off in `SIGNED_OFF_BY`) |
| `SIGNED_OFF_BY` | Per-harness sign-off stamp (`<slug> (YYYY-MM-DD)` or `pending`) proving the harness probed and verified its own block rather than inheriting silently |
| `ALWAYS_ON_RULES` | Where thin preamble / composed rules are injected |
| `SKILLS_DISCOVERY_ROOT` | Where harness auto-discovers linked skills, or `none` |
| `LOCAL_RULES_DIR` | Machine-local overlay rules (never sync) |
| `SKILLS_INSTALL` | How to link canonical skills into discovery root |
| `CHAT_FILE_LINKS` | How to reference files in chat |
| `CODE_CITATION` | Line-range citation format, if any |
| `IDE_PROJECT_RULES` | In-repo IDE rule format (`.mdc`, etc.) |
| `MCP_CONTEXT7` | Whether Context7 MCP is available on this machine |
| `TOKEN_PROVENANCE` | Inline heuristic vs grounded token marks — `emit-spans`, `consume-spans`, or `off` (see https://hci-nerdz.github.io/docs/hci-nerdz/grounded-tokens.html) |
| `ACTOR_AGENTIC_UI` | Node graph UI — `graph-grid`, `serialized`, or `off` (see https://docs.devcentr.org/tools/agent-rules/actor-model-agentic-ui/) |
| `ACTOR_GRAPH_EPOCHS` | Immutable grid epochs when coherence breaks — `on` or `off` |
| `ACTOR_WAIT_GRAPH` | Dependency gating between node mailboxes — default **`warn`**; `enforce` for irreversible gates |
| `ACTOR_NODE_STORE` | Per-node disk layout — `jsonl-per-node` or `off` |
| `GIT_CLOSEOUT` | Who commits after parallel work — `coordinator-batch` (default for swarms; still no automatic push), `per-node` (commit locally; push only if asked), or `off` (see `general/parallel-git-closeout.md`) |
| `AGENT_WORKSPACE_ROOT` | Agent utilities + temp on this machine (`general/agent-workspace.md`) |
| `AGENT_TEMP_ROOT` | Workspace `temp/` subfolder — scratch + optional spill registry (`general/agent-temp.md`) |
| `AGENT_UTILITIES_ROOT` | Workspace `utilities/` — scripts agents invoke (paths in `harness.md`, e.g. `BITWARDEN_AGENT_ENTRY`) |
| `AGENT_WORKSPACE_LINK` | Optional home discoverability path (junction/symlink to `AGENT_WORKSPACE_ROOT`) |
| `CURSOR_CLI` | Path to this machine's Cursor CLI `node.exe` for headless runs (skill `quota-aware-delegation`). Prefer the CLI build, not the `agent` / `cursor-agent` shims. |
| `CURSOR_CLI_INDEX` | Path to the matching `index.js`. Defaults to a sibling of `CURSOR_CLI` when omitted. |
| `CURSOR_CLI_CONFIG` | Path to the Cursor CLI's `cli-config.json`. Defaults to `~/.cursor/cli-config.json` (`CURSOR_CONFIG_DIR` overrides the folder). Secret-bearing; never commit or print (skill `headless-harness-sync`). |
| `HEADLESS_SYNC_STAMP` | Date, app and CLI builds, and axes last synced between a desktop harness and its headless CLI, for example `2026-12-05 cursor app=3.33.23 cli=2026.12.04 permissions,mcp`. Skill `headless-harness-sync`. |
| `PROJECT_INBOX` | *Deprecated alias* for `ACTOR_AGENTIC_UI` (`grid-forks` → `graph-grid`) |

## Token provenance

When `TOKEN_PROVENANCE` is not `off`, follow the HCI Nerdz contract:

* **Heuristic** spans — assumed, not verified (dashed underline in UI)
* **Grounded** spans — confirmed by tool output, file read, or API
* **User-stated** spans — from prompt or pinned context

Emit JSON span annotations alongside streamed assistant text when `emit-spans`. Consume and render when `consume-spans`. Full spec: https://hci-nerdz.github.io/docs/hci-nerdz/grounded-tokens.html

DevCentr's lightweight harness (see docs **Agent harness**) treats this as the first cross-org UX contract in harness metadata.

## Actor-model agentic UI

When `ACTOR_AGENTIC_UI = graph-grid`, persist a **node graph on disk** and project UI views from it:

* **Node** = **actor** — typed context (`discussion`, `task`, `coordinator`, `disambiguation`, …) with `address`, `spawnedBy`, `spawned[]`, mailbox summary; struct 1:1 with disk
* **Spawn on drift** — model-proposed spawn is primary; disambiguation node when boundary is unclear
* **Metathread** — `orchestrator/meta.jsonl` holds coordinator voice + line refs into `nodes/{id}/chat.jsonl`
* **Grid view** — task nodes with status dots; own scroll region
* **Fork panel** — `nodes/{id}/chat.jsonl` for the selected node
* **Wait graph** — default `warn`; subagents subscribe to maybes vs enforced blocks
* **Git close-out** — parallel `task` nodes default to `GIT_CLOSEOUT=coordinator-batch` (commit locally; coordinator also commits only unless the user asked to push). Inject a system addendum on spawn so inherited push language does not fire on every leaf. Detail: `general/parallel-git-closeout.md`
* **Temporal layout** — planned view engine (global + sub-timeline scopes); not v1 harness

Storage under `$CHAT_ROOT/`: `graph.json`, `orchestrator/meta.jsonl`, `nodes/{id}/meta.json`, `nodes/{id}/chat.jsonl`, optional `views/epoch-N.json`.

Wait-graph (`ACTOR_WAIT_GRAPH`): default **`warn`** when graph-grid is on; `enforce` blocks until terminal sibling status.

Full spec: docs **Actor-model agentic UI**; UX: https://hci-nerdz.github.io/docs/hci-nerdz/actor-model-agentic-ui.html

Deprecated: `PROJECT_INBOX*` variable names (see docs redirect page).

## Model style

Safety, harness rendering, and prose are three layers. Prose is one paragraph for the active model and replaces the host stock writing-style guidelines. Most models are told the behavior to use. Gemini 4 Neon may be given a prohibition. The catalog is `catalogs/model-style-profiles.kdl`. Skill `model-style-profiles`. Detail: `general/model-style-profiles.md`.

`dev-centr/harness` stamps that brief onto a node at spawn, after Mixr or an explicit model. A Cursor CLI run prepends the same brief. A subagent receives the brief for its own model. Skill `quota-aware-delegation` chooses the slug when the agent is routing by quota and strength.

## Loading agent skills

1. **Prefer discovery** when `SKILLS_DISCOVERY_ROOT` is set and skills are installed per `SKILLS_INSTALL`.
2. **Else read directly:** `$AGENT_RULES_PATH/skills/<name>/SKILL.md` using native file tools.
3. **Never paste** full skill bodies into always-on rules — one-line pointers only.

Shop entry: `skills/BOOTSTRAP.md`. Inventory: `skills/CATALOG.md`.

## Chat file references

Default behavior is skill `chat-file-links` (`CHAT_FILE_LINKS` = `markdown-workspace-links`).

Follow `CHAT_FILE_LINKS` and `CODE_CITATION` from `$CODE_ROOT/harness.md`:

- **`markdown-workspace-links`** — skill `chat-file-links`.
- **`line-range-fence`** — code regions use the harness line-range citation format when citing existing code.
- **`plain-paths`** — workspace-relative paths in backticks; no special link syntax.
- **`harness-default`** — use whatever link/citation behavior this harness documents; record the choice in `harness.md` after probing.

## Stale APIs

When `MCP_CONTEXT7 = available`, prefer Context7 MCP for library docs. When unavailable, use skill **`outdated-code-protocol`**.

## Boundary awareness

Read **`general/harness-boundary.md`** before editing template files. Skill **`harness-setup`** probes the machine and populates `$CODE_ROOT/harness.md`.
