---
name: headless-harness-sync
description: >-
  Use when a harness has a desktop app and a headless CLI twin and their
  permissions, MCP servers, rules, or skills must match; CLI does not inherit
  GUI permissions; cli-config.json, cli.json, mcp.json, approvalMode,
  permissions.allow, Shell(*), Read(**), Write(**), unrestricted, allowlist,
  auto-review, sandbox.mode; sync Cursor CLI with Cursor desktop; GUI plugin
  MCP servers missing in the CLI; agent mcp list; agy, claude -p, codex exec
  settings; headless run read-only versus write; --mode ask, --mode plan,
  --trust, --approve-mcps; delegate implementation to a stronger headless
  model; prompt from a file; verify a headless config with a harmless probe;
  BYOK key shared or not, usage limit in the CLI but not the app.
---

# Headless harness sync

Detail, the per-harness config map, and doc URLs: `general/headless-harness-sync.md`. Read it before changing any config.

The headless twin of a harness does not inherit the desktop app's permissions. Some files are shared (for Cursor: `mcp.json`, rules, skills, project `AGENTS.md`). Plugin-installed MCP servers, mode profiles, chat stores, and permissions are not.

## Procedure

1. Name the pair, builds, and channel (Cursor: `agent about`; the CLI may be on the cursor or the grok channel).
2. Look up the harness in the config map. A cell marked TODO is unknown. Probe it with the CLI's `--help` and the config file on this machine before touching anything, and add the verified fact to the map with a doc URL.
3. Read the app side without writing it. Files are read in place. App state held in a database is read from a copy in the dated scratch `quarantine-secrets\` folder (skill `agent-temp`), opened read-only, and left there, not deleted. Never write a live app database. Never run `agent-bus --worst-case` on it without the yes that skill requires.
4. Diff permissions, MCP servers, rules, skills, model defaults, and sandbox. For MCP servers compare names against the manifest with skill `expected-mcps`. Do not diff or copy their configs. Record names and counts, never values.
5. Decide: mirror, widen, or narrow. Widening past the app (for example `approvalMode` `unrestricted` with `Shell(*)`, `Read(**)`, `Write(**)`) needs the user's accepted risk in the chat. Record the date. Tell the user a headless run can then run any command and delete files without asking. Keep deny entries the user wants.
6. Back up the CLI config to the dated scratch folder first. It holds the signed-in account block, so do not print, commit, or share it.
7. Change the smallest set of keys. Parse the JSON, change those keys, write UTF-8 without a BOM, keep CLI-managed keys.
8. Missing MCP servers are set up by the agent through skill `expected-mcps`. Secrets are not stored on disk: refer to them by name (`${env:NAME}`), get them into the environment through the envsafe MCP and skill `secret-pipe`, and leave account-bound sign-ins to the person as a `human-task-list` item. `mcp.json` is shared with the app, so say that an edit there changes the app too, and that a plugin server added there may show up twice.
9. Verify with a harmless probe (below). Then record the date, builds, and axes as `HEADLESS_SYNC_STAMP` in `$CODE_ROOT/harness.md`. Do not commit that file.

## Keys and quota are not shared either

A BYOK provider key saved in the desktop app (Cursor: Settings > Models, SecretStorage `secret://cursorAuth/googleKey`) does not reach the CLI. The Cursor CLI has no Google key option; `agent bedrock` is its only provider BYOK, and `--api-key` is a Cursor account key. So a CLI usage limit is not fixed by the app's key. Check presence only (from a copy of the database), never values, and run the quota-fallback probe in skill `quota-aware-delegation` before declaring a model unavailable.
## Probe

Run each with a timeout, in a scratch workspace:

- Read-only run returns without a prompt: `agent --mode ask -p --trust --workspace <scratch> "Reply with the word ready."`
- `agent mcp list` shows every mirrored server. `agent mcp list-tools <id>` answers for one.
- A default-mode `-p` run creates and deletes a scratch file and runs `git --version`, with no prompt and no hang.
- A read-only run asked to create a file does not create it.

A hang or an approval prompt means the permissions did not change as intended. Restore the backup and report.

## Pick the mode for delegated work

- Review, diagnosis, evaluation, plan: `--mode ask` (or `plan`). It cannot edit. `ask` has no Shell, so put the diff in the prompt file. If the review needs a shell, use the default mode, say no edits, and check that `git status` and `HEAD` are unchanged afterward.
- Implementation: default mode, on a local branch, logical commits, no push, no tags. Then build, test, and read the diff yourself before reporting.
- Push, publish, release, and secret handling stay with the delegating agent and the user's go-ahead.
- Pass the prompt from a file. Through the `agent` or `cursor-agent` shim, `cmd.exe` cuts an argument at its first line break. Use `skills/model-style-profiles/cursor-agent.ps1 -PromptFile <file> [-Mode ask|plan] -Model <slug> -Workspace <repo>` (skill `model-style-profiles`). Choose the slug from `agent --list-models` (skill `quota-aware-delegation`).

## Preference

The user prefers delegating implementation to a stronger headless model (for example Gemini 4 Neon through the Cursor CLI) and having it report back. That is fine and often preferred. Its tokens bill to that harness's plan. Still reproduce and evaluate the result before calling it done.

## Other harnesses

The map covers Claude Code, Codex, and Antigravity `agy` only where a doc page or `--help` output was read. Everything else is TODO. Do not guess a config key. Cite the URL for each fact you add.

## Missing operation in agent-bus

If the harness profile in `dev-centr/agent-bus` lacks a headless operation you need (for example a read-only run), follow skill `agent-bus`: fork, patch `profiles/<app>/<version>.json`, and open a pull request only with the user's yes.

## Related

- Skill `harness-setup`, `cursor-session-sync`, `quota-aware-delegation`, `model-style-profiles`, `agent-bus`, `secret-pipe`, `expected-mcps`
