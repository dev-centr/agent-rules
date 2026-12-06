# Headless harness sync

Skill: `skills/headless-harness-sync/SKILL.md`.

A harness that ships a desktop app and a headless command-line twin is two installs with separate state. The twin does not inherit the app's permissions, and only some config files are shared. Treat the sync as a deliberate, repeatable step: diff, decide, back up, change, verify, record.

Machine paths, usernames, and device names stay in `$CODE_ROOT/harness.md` and `$CODE_ROOT/machine.md`, never here (`general/harness-boundary.md`).

## Config map

Verified means read from the vendor docs on the date shown, or observed from the installed CLI's `--help` or config file. Anything else is marked TODO. Do not add a key that is not in a cited source.

| Harness | App (GUI) side | Headless CLI side | Shared by both | Not shared |
| --- | --- | --- | --- | --- |
| Cursor (verified 2026-12-05, app 3.33.23, CLI 2026.12.04) | App settings and per-chat auto-run and allowlist state. The allowlist state sits in the app's `state.vscdb`. That is observed, not documented. | `~/.cursor/cli-config.json` (Windows `%USERPROFILE%\.cursor\cli-config.json`; `CURSOR_CONFIG_DIR` overrides the folder; `XDG_CONFIG_HOME` on Linux and BSD). Project `<project>/.cursor/cli.json` takes permissions only. | `~/.cursor/mcp.json` and `<project>/.cursor/mcp.json`; `.cursor/rules`; `~/.cursor/skills`; project `AGENTS.md` and `CLAUDE.md` | Servers installed as app plugins (they are not in `mcp.json`); app mode profiles; chat stores (CLI chats live under `~/.cursor/chats`, app chats in the app database); app permissions |
| Claude Code (verified from docs 2026-12-05; not installed on the reference desktop) | The terminal, VS Code and JetBrains extensions, and the desktop app all read the same settings files, so there is no separate headless config. | `claude -p` reads the same files. | `~/.claude/settings.json`; `.claude/settings.json`; `.claude/settings.local.json`; managed settings | A cloud session reads only some of these files |
| Codex (verified from `codex --help` 2026-12-05) | Desktop app (`codex app`). TODO: confirm whether the app reads the same `config.toml`. | `~/.codex/config.toml` (`CODEX_HOME` named in `--help`), `-c key=value` per run, `-p <name>` layers `$CODEX_HOME/<name>.config.toml` | TODO | TODO |
| Antigravity `agy` (verified from `agy --help` 2026-12-05; run observed 2026-12-06, 1.5.25) | Antigravity IDE | `agy` flags below. Headless: prompt on stdin (or `--print=<text>`), `--model`, `--effort low|medium|high|xhigh|max`, `--mode accept-edits|auto|plan`, `--dangerously-skip-permissions`, `--add-dir`, `--output-format text|json|stream-json`, `--print-timeout`. An unknown `--model` prints the accepted model list. TODO: config file location, and whether the IDE and `agy` share `settings.json`. `--settings` accepts settings.json keys for one session. | Google account sign-in and quota (observed: `agy` ran Gemini 4 Neon while Cursor's Gemini usage was exhausted). Folders under `~/.gemini/antigravity*` exist; sharing not verified. | TODO |
| Gemini CLI (observed 2026-12-06, 0.11.0) | none | `~/.gemini/settings.json`; `security.auth.selectedType` was `oauth-personal` | TODO | TODO |
| Grok Build `grok` | TODO | The 2026-12-05 pages at `cursor.com/docs/cli/` describe `~/.grok/config.toml`, `GROK_HOME`, `[permission]` rules, `permission_mode`, and `--always-approve`. The same pages say `cursor-agent update --channel grok` points `agent` and `cursor-agent` at that build and `--channel cursor` moves back. Not exercised here. | TODO | TODO |

Cursor channel caveat. As of 2026-12-05 the live `cursor.com/docs/cli/*` pages and the old `docs.cursor.com/cli/*` addresses serve the Grok Build documentation. The `cli-config.json` schema below comes from the archived copy `https://web.archive.org/web/20261008031741/https://cursor.com/docs/cli/reference/configuration` and from the file the installed CLI wrote. Before relying on a key, read the file on this machine and run `agent about`. If a build moved to the grok channel, redo the map for that channel.

Sources:

- Cursor CLI configuration: https://cursor.com/docs/cli/reference/configuration
- Cursor CLI permissions: https://cursor.com/docs/cli/reference/permissions
- Cursor CLI parameters: https://cursor.com/docs/cli/reference/parameters
- Cursor CLI headless: https://cursor.com/docs/cli/headless
- Cursor CLI modes and MCP: https://cursor.com/docs/cli/using
- Cursor `mcp.json`, `${env:NAME}`, `envFile`, OAuth static credentials: https://cursor.com/docs/context/mcp
- Claude Code settings: https://code.claude.com/docs/en/settings
- Claude Code permissions: https://code.claude.com/docs/en/permissions
- Claude Code CLI flags: https://code.claude.com/docs/en/cli-reference
- Claude Code headless: https://code.claude.com/docs/en/headless
- Codex configuration reference: https://developers.openai.com/codex/config-reference

## Cursor in detail

### `cli-config.json`

- `permissions.allow` and `permissions.deny`: string tokens `Shell(commandBase)`, `Read(pathOrGlob)`, `Write(pathOrGlob)`, `WebFetch(domainOrPattern)`, `Mcp(server:tool)`. `*` is a wildcard (`Shell(*)`, `Read(**)`, `Write(**)`, `WebFetch(*)`, `Mcp(*:*)`). Deny wins over allow.
- `approvalMode`: `allowlist`, `auto-review`, or `unrestricted`.
- `sandbox.mode`, `sandbox.networkAccess`, `sandbox.readBoundary` (`system` or `workspace`).
- `autoAcceptWebSearch` appears in the file the CLI 2026.12.04 wrote. It is not in the archived field table. Treat it as observed.
- The file holds the signed-in account block (`authInfo`). It is secret-bearing. Never print it, commit it, or paste it. Report key names and counts only.
- Some fields are CLI-managed and may be rewritten. A file with invalid JSON is moved aside as `.bad` and recreated.

### Headless flags (read from `agent --help`, CLI 2026.12.04)

`-p`/`--print`, `--output-format text|json|stream-json`, `--model`, `--list-models`, `--mode plan|ask`, `--plan`, `-f`/`--force`/`--yolo`, `--auto-review`, `--sandbox enabled|disabled`, `--approve-mcps`, `--trust`, `--workspace`, `--add-dir`, `-w`/`--worktree`. `--api-key` puts a key on the command line, so use `CURSOR_API_KEY` or skill `cursor-session-sync`.

`-p` has access to every tool, including write and shell, subject to the permissions in `cli-config.json`. With a config that is `unrestricted` and allows `Shell(*)`, `Read(**)`, and `Write(**)`, `--force` is not needed. A `deny` entry still wins.

`--mode ask` and `--mode plan` are read-only. `ask` also disables Shell, so an `ask` run cannot run `git diff`.

### Provider keys and quota (observed 2026-12-06)

The desktop app's bring-your-own-key provider keys (Settings > Models; stored in SecretStorage in `state.vscdb`, for example `secret://cursorAuth/googleKey`) are **not** shared with the CLI. The CLI has no Google or OpenAI key option; its only provider BYOK is `agent bedrock` (AWS Bedrock, credentials in OS secure storage). `--api-key` and `CURSOR_API_KEY` authenticate the Cursor account. When the CLI reports a usage limit, its own remedy is a Spend Limit in the Cursor web dashboard. Probe sibling harnesses before giving up on the model (`general/quota-aware-delegation.md`).
### MCP

`mcp.json` is shared. Servers installed as app plugins are not in it, so the CLI does not see them. MCP configs are not copied across: each harness stores them its own way, and sign-ins are bound to an account or web console. Compare by server name against the expected-MCP manifest and let the agent set up what is missing (skill `expected-mcps`, `general/expected-mcps.md`). `agent mcp list`, `list-tools <id>`, `login <id>`, `enable <id>` and `disable <id>` manage what is configured. `--approve-mcps` approves every configured server for one run.

## Sync procedure

1. **Name the pair and the builds.** App version, CLI version (`agent about`), channel, and which config files exist.
2. **Read the app side without touching it.** Files (`mcp.json`, rules, skills) are read in place. App state that lives in a database is read from a copy made in scratch, opened read-only, and deleted afterward. Never write the live database. Never point `agent-bus --db` at it without the explicit yes in skill `agent-bus`.
3. **Diff on six axes:** permissions, MCP servers, rules, skills, model defaults, sandbox. For MCP servers, compare names with the manifest (skill `expected-mcps`) instead of diffing configs. Record only names and counts.
4. **Decide per axis:** mirror the app, widen the CLI, or narrow it. Widening beyond the app (for example `unrestricted` with `Shell(*)`) needs the user's accepted risk, stated in the chat, with the date recorded. Keep any deny entries the user wants. Say plainly what a headless run can now do without asking: run any command and delete files.
5. **Back up first.** Copy the config file to the dated scratch folder (`general/agent-temp.md`). The copy is as secret as the original. Do not commit or share it.
6. **Change the smallest set of keys.** Parse the JSON, change those keys, write UTF-8 without a BOM (`general/text-encoding.md`), and keep CLI-managed keys.
7. **MCP and secrets.** Missing servers are set up by the agent itself, by name, through skill `expected-mcps` (plugin route first in the app; `mcp.json` for a headless-only need, which may show up twice in the app). Secrets are not stored on disk: refer to them by name (`${env:NAME}`), never a literal value, and get them into the environment through the envsafe MCP and skill `secret-pipe`. A sign-in bound to an account or web console is left to the person as a `human-task-list` item. `mcp.json` is shared with the app, so an edit there changes the app too.
8. **Verify** with the probe below.
9. **Record** the date, builds, and axes in `$HARNESS` (`HEADLESS_SYNC_STAMP`). Do not commit that file.

## Verify with a harmless probe

- Read-only: `agent --mode ask -p --trust --workspace <scratch> "Reply with the word ready."` returns without a prompt.
- Tool list: `agent mcp list` shows each mirrored server, and `agent mcp list-tools <id>` answers for one.
- Write path: in a scratch folder, a default-mode `-p` run creates a file, then deletes it, and runs `git --version`, with no approval prompt and no hang. Put a timeout on the process.
- Refusal path: a read-only run asked to create a file does not create it.
- A clean exit with no stuck prompt is the pass. A hung process or an approval prompt means the permissions did not change as intended.

## Read-only versus write runs for delegated work

| Job | Mode | Notes |
| --- | --- | --- |
| Review, diagnosis, evaluation, plan | `--mode ask` (or `plan`) | Cannot edit. `ask` has no Shell, so give it the diff in the prompt file. If the review needs a shell, use the default mode, instruct no edits, and confirm `git status` and `HEAD` are unchanged afterward. |
| Implementation | default mode | Local branch, logical commits, no push, no tags. The delegating agent then builds and tests the result itself. |
| Push, publish, release, secret handling | Not delegated | The delegating agent does these with the user's go-ahead. |

Pass the prompt from a file. A multi-line prompt passed as an argument is cut at its first line break when it goes through the `agent` or `cursor-agent` shim (`cmd.exe`). A PowerShell run that passed one lost everything after the first line. The house driver `skills/model-style-profiles/cursor-agent.ps1` takes `-PromptFile` and `-Mode`.

## Preference

The user prefers that implementation is delegated to a stronger headless model (for example Gemini 4 Neon through the Cursor CLI), which then reports back. That is fine and often preferred. Its tokens bill to that harness's plan. The delegating agent still reproduces the result itself. See `general/quota-aware-delegation.md`.

## Related

- Skill `harness-setup`: probing a new machine or harness and writing `harness.md`
- Skill `cursor-session-sync`: CLI sign-in
- Skill `quota-aware-delegation`: which model implements and which evaluates
- Skill `model-style-profiles`: the driver and per-model briefs
- Skill `agent-bus`: doors into another harness, including `start-headless`
- Skill `secret-pipe`: secrets that must not be seen
- Skill `expected-mcps`: the MCP names a harness should have, and how to set up a missing one
