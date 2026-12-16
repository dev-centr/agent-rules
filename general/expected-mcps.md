# Expected MCP servers

Skill: `skills/expected-mcps/SKILL.md`.
Protocol policy: `general/agent-tool-protocols.md` (skill `agent-tool-protocols`).

Only genuine MCP boundary servers belong in expected-MCP manifests (strict secret isolation such as `envsafe`, remote web-chat PC doors such as `harness-mcp`, or hosted SaaS OAuth integrations such as Context7, Cloudflare, Composio, Vercel, and Stripe). Do **not** add local CLI or desktop-app wrapper MCPs (`rundock mcp`, `dropin mcp`, etc.) when the harness has a local shell and can run FreeCLI CLIs + on-demand `SKILL.md` skills instead.

MCP configs cannot be copied from one harness to another: each harness stores them differently, binds sign-ins to its own account or web console, and may install the same server through a plugin route that `mcp.json` never sees. So the rules keep a manifest of server NAMES that an agent should expect, and the agent checks its own harness against it. When a name is missing, the agent sets that server up the way its harness does it natively. The manifest never holds a config, a token, or a secret.

## Layers

Names are listed at the layer that owns the need, using the house layering (`AGENTS.md`, "Layering").

| Layer | File | Holds |
| --- | --- | --- |
| User (portable) | `catalogs/expected-mcps.kdl` | Servers every agent of this user expects, whatever the org or repo |
| Org | `agents/expected-mcps.kdl` in this repo for `dev-centr`; `{org}/agent-rules/agents/expected-mcps.kdl` for another org | Servers a whole org's work needs |
| Project | `<repo>/.devcentr/expected-mcps.kdl`, copied from `templates/expected-mcps.project.kdl` | Servers one repo needs (a backend, a deploy target, billing) |
| Directory of hints | `catalogs/mcp-servers.kdl` | For each known name: default layer, transport, endpoint or command hint, auth kind, Cursor route. Hints only. |

The files are KDL, the house format for node documents (`general/creator.md`). A project claims its own file in `.devcentr/file-ownership.sdl` (skill `config-file-ownership`).

A narrower layer adds names and may change a name's `status`. A name that appears at two layers is one server.

## Status

| Status | Meaning when the name is missing |
| --- | --- |
| `required` | Set it up |
| `recommended` | Set it up when the route needs no secret and no sign-in. Otherwise say so once |
| `optional` | Set it up only when the task needs it |
| `planned` | Not a gap. Ignore |

## Seeded names (2026-12-05)

| Name | Layer | Status | Why that layer |
| --- | --- | --- | --- |
| `envsafe` | user | required | Secret references so secrets stay off disk. Already in the shared Cursor `mcp.json`. |
| `context7` | user | recommended | The stale-API rule in `AGENTS.md` uses it for every language and repo |
| `cloudflare` | user | recommended | The owner's Workers, DNS, and email routing span orgs |
| `composio` | user | optional | App connections bound to the owner's account |
| `linear` | org `dev-centr` | planned | Work is tracked on GitHub Projects and Issues until Linear is integrated. FTN's overlay lists it when its cofounder integrates it |
| `convex` | project | per repo | Run from the Convex project's folder, with that project's login |
| `vercel` | project | per repo | Only for a repo deployed on Vercel |
| `stripe` | project | per repo | Only for a repo that bills through Stripe |

The layer for `stripe` and `vercel` is a judgment: no doc here ties them to every repo of an org. Move one up a layer when a person says it is org-wide.

## Matching

Compare by name, case-insensitively. A harness may prefix its own namespace (this runtime lists `user-Context7` and `user-Composio`), so also accept the name after such a prefix. When a name does not match, compare the endpoint host or the command from the directory hint before declaring the server missing. Do not add a second server for one that is already there under another name.

## Setting a missing server up

Take the first route this harness supports, in this order:

1. **The harness's own plugin, marketplace, or connector route.** Cursor app: the Customize page and Cursor Marketplace (https://cursor.com/docs/context/mcp). Grok Bot: skill `add-connector`. An agent that cannot click through a sign-in leaves that step on the person's list (below).
2. **The harness's native config or command.** A command or file the harness documents for itself:
   - Cursor CLI: edit `~/.cursor/mcp.json` or `<project>/.cursor/mcp.json`. `agent mcp list`, `list-tools <id>`, `login <id>`, `enable <id>`, and `disable <id>` manage what is there. The help lists no `add`. (https://cursor.com/docs/cli/using, `agent mcp --help` 2026.12.04)
   - Claude Code: `claude mcp add --transport http <name> <url>`, `claude mcp add --transport stdio <name> -- <command> [args]`, `.mcp.json`, and `claude mcp login <name>` (https://code.claude.com/docs/en/mcp).
   - Antigravity `agy`: `agy mcp` with add, remove, list, enable, and disable (from `agy --help` 2026-12-05). TODO: argument shapes.
   - Codex: `codex mcp` (from `codex --help` 2026-12-05). TODO: argument shapes and `config.toml` keys. See https://developers.openai.com/codex/config-reference.
3. Otherwise, a task on the person's list.

Take the hint from `catalogs/mcp-servers.kdl` only as a starting point and read the vendor's current setup page first. The hint can be stale.

### Cursor: the plugin duplicate

The Cursor app installs servers as plugins, and those are not in `mcp.json`. The headless CLI reads `mcp.json` and does not see plugins. The app also reads `mcp.json`. So a server added to `mcp.json` for the CLI can show up twice in the app.

- In the Cursor app, prefer the plugin route. Add to `mcp.json` there only when the person accepts a possible duplicate.
- For a headless-only need (the CLI, or a machine with no app), add to `mcp.json` and say that the app may now list it twice.
- After an add, list the servers in the app and in `agent mcp list`. If the app shows two for one name, remove the new `mcp.json` entry and tell the person. How Cursor resolves two servers of one name is not documented here. TODO: record what a test shows.
- Back up the file first. Change only the entry you add.

## Secrets

Secrets are not stored on disk. A config never holds a value.

- Refer by name: `${env:NAME}` in Cursor `mcp.json` (values go in `env`, `url`, `headers`, `args`, `command`; `envFile` is for stdio servers only), or the harness's documented expansion (Claude Code expands variables in `.mcp.json`). Never pass the value in a flag such as `claude mcp add --env KEY=value`, which writes it to the config.
- Get the value into the process environment through the envsafe MCP and skill `secret-pipe`, which never print a value. Do not ask the person to paste one, and do not copy one from another harness.
- Credentials bound to a person's account or a web console (OAuth, a vendor dashboard, an `auth` of `oauth` or `unverified` in the directory) are not minted or copied by an agent. Add a task for the person through skill `human-task-list`: the server name, the harness, the route taken, and the one step they must do (for example the sign-in). Then continue without that server.

## Do not

- Put an endpoint, command, token, or any secret into the manifest files. The directory's hints are hints.
- Rewrite another harness's config, or a live app database, to set a server up.
- Treat a missing `planned` or `optional` server as a failure.
- Run the check on every turn. Run it at session start, and when a tool the task needs is missing.

## Related

- Skill `agent-tool-protocols` (`general/agent-tool-protocols.md` — evaluate CLI+Skills, Code Mode, UTCP, and Stateless MCP before adding any MCP)
- Skill `headless-harness-sync` (the MCP axis of a desktop versus CLI sync)
- Skill `secret-pipe`, skill `human-task-list`, skill `add-connector` (Grok Bot), skill `config-file-ownership`
