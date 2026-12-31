# User-Created Machine Files Catalog

Every workstation/machine-local file created on a user's behalf across the `agent-rules` and `agent-rules-manager` stack.

> **Zero-token deterministic init first:** On a new workstation, run **`agent-rules bootstrap`** ([`dev-centr/agent-rules-manager`](https://github.com/dev-centr/agent-rules-manager)) **before** asking any AI agent to run `harness-setup`. That creates the directory layout and baseline files deterministically with zero token spend and zero formatting drift. An agent then only probes live runtime capabilities and signs off its own `## Harness: <slug>` block (`SIGNED_OFF_BY = <slug> (YYYY-MM-DD)`).

Use `agent-rules bootstrap --sync-stubs` later to append `SIGNED_OFF_BY = pending` stubs for newly installed harnesses without modifying any existing signed-off block. Use `--bootstrap-only` if you only want to regenerate `$CODE_ROOT/AGENT-BOOTSTRAP.md`.

## Catalog

| Path | Owner / Creator | Schema / Template | Committed? | Purpose |
| --- | --- | --- | --- | --- |
| `$CODE_ROOT/AGENT-BOOTSTRAP.md` | `agent-rules bootstrap` (regenerated) | Generated Markdown | Never | Discovered rule repos, 9-layer precedence, workflow modes 1–3, and initialized-file summary |
| `$CODE_ROOT/harness.md` | Created by `agent-rules bootstrap`; signed off per-harness via `harness-setup`; stamped by `sync-agent-rules` / `agent-rules sync` | [`harness.example.md`](../harness.example.md) | Never | `## Shared` workstation settings + explicit `## Harness: <slug>` blocks (`HARNESS_NAME` / `HARNESS_NAMES`, `SIGNED_OFF_BY`, discovery roots, `AGENT_RULES_SYNCED_*`) |
| `$CODE_ROOT/machine.md` | Created by `agent-rules bootstrap`; updated by `hive-watch`, `github-repo-access`, and `tool-inventory` | [`machine.example.md`](../machine.example.md) | Never | Workstation facts, tool paths, `<!-- hive-watch:begin/end -->`, and `<!-- github-access:begin/end -->` stamps |
| `$CODE_ROOT/always-push-repos.json5` | Created by `agent-rules bootstrap`; maintained by skill `always-push-repos` | `devcentr.always-push-repos/v1` (JSON5) | Never | Local catalog of repos committed **and** pushed in the same run |
| `$CODE_ROOT/hive-watch.status.json` | `hive-watch` / `hived` | JSON status snapshot | Never | Scheduled remote fetch results (read before fetching hive remotes) |
| `%LOCALAPPDATA%\AgentWorkspace\` (+ `%USERPROFILE%\AgentWorkspace` junction) | Dirs created by `agent-rules bootstrap`; content managed by agents & harnesses | `general/agent-workspace.md`, `general/agent-temp.md` | Never | Canonical root for `temp/scratch/`, `utilities/`, `sessions/<chat-id>/plan-stack.kdl`, and read-only `harness-registry.json5` |
| `~/.cursor/`, `~/.gemini/`, `~/.claude/`, `~/.codex/`, `~/.config/opencode/`, `~/.grok/` | Each harness + `agent-rules sync` / `sync-agent-rules` | Harness-native rules & `skills/` junctions | Never | Per-harness always-on rules, local overlays, and skill discovery links |
| `%LOCALAPPDATA%\DevCentr\AgentRulesManager\backups\<harness>\` | `agent-rules harnesses apply --yes` | Timestamped backups | Never | Pre-edit safety backups before non-destructive managed-block merges |
| `<workspace>/.agent-rules/` | `agent-rules mount --workspace .` | Virtual mount + `mount.kdl` | Gitignored | Temporary workspace-jailed view of canonical, personal, org, and skill layers |
| `<workspace>/AI-LOCAL-LIBRARY-DOCS.local.json5`, `.env.local` | Local dev / skill `outdated-code-protocol` | JSON5 / dotenv | Gitignored | Machine-specific library-doc clones and local secrets (never committed) |

## Non-Destructive Invariants

1. **Never overwrite existing user files during init:** `agent-rules bootstrap` only creates missing files (except regenerating `$CODE_ROOT/AGENT-BOOTSTRAP.md`). Existing `harness.md`, `machine.md`, and `always-push-repos.json5` are preserved verbatim.
2. **Explicit per-harness sign-off:** Never leave an unlabeled top block in `harness.md`. Shared machine settings live under `## Shared (all harnesses on this machine)`. Each harness owns its own `## Harness: <slug>` block (`HARNESS_NAMES` only when multiple harnesses genuinely share identical rules/discovery paths, with every participating slug listed in `SIGNED_OFF_BY`).
3. **Never commit machine-local files:** Always keep `harness.md`, `machine.md`, `always-push-repos.json5`, `hive-watch.status.json`, and `AGENT-BOOTSTRAP.md` outside git commits (and never add `!` exceptions for them in allow-list `.gitignore` files).
4. **Single managed block & idempotent upsert in `machine.md`:** Keep at most **one** `<!-- hive-watch:begin/end -->` block and **one** canonical `<!-- github-access:begin/end -->` block (no scoped variants like `<!-- github-access:<topic>:begin -->`, one row per `owner/repo`). Prefer `agent-rules machine record-access` for access cache updates and `agent-rules machine sanitize` to repair/dedupe drift — never rewrite `machine.md` through PowerShell 5.1 regex/`Set-Content`.
