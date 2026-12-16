---
name: expected-mcps
description: >-
  Use when an MCP server or connector is missing from the harness, a tool the
  task needs is not listed, at session start to check this harness's MCP list,
  expected MCPs, MCP manifest, expected-mcps.kdl, mcp-servers.kdl, set up a
  missing MCP, add an MCP server by name, envsafe, context7, cloudflare,
  composio, linear, stripe, vercel, convex, plugin MCP duplicate in Cursor,
  mcp.json versus plugin, agent mcp list, claude mcp add, agy mcp, codex mcp,
  MCP secrets must not be on disk, OAuth MCP sign-in for the human.
---

# Expected MCPs

Detail, layers, seeded names, and setup routes: `general/expected-mcps.md`. Read it first. Protocol selection policy: `general/agent-tool-protocols.md` (`skill agent-tool-protocols`).

Only add genuine MCP boundary servers (secret isolation `envsafe`, hosted OAuth SaaS, or remote web-chat doors) — do not register local CLI/app wrapper MCPs in harnesses that already have a shell.

The rules keep MCP server names, not configs. An agent compares its own harness to those names and sets up what is missing, the way its harness does it. A config is never copied between harnesses.

## When

At session start, and whenever a tool the task needs is absent. Not every turn.

## Self-check

1. **Expected set.** Read these, in order, and merge by name (a narrower layer may change `status`):
   - User: `$AGENT_RULES_PATH/catalogs/expected-mcps.kdl`
   - Org: `$AGENT_RULES_PATH/agents/expected-mcps.kdl` for `dev-centr`, or `{org}/agent-rules/agents/expected-mcps.kdl` for another org the repo belongs to
   - Project: `<repo>/.devcentr/expected-mcps.kdl`, when the repo has one
   Hints for a name: `$AGENT_RULES_PATH/catalogs/mcp-servers.kdl`.
2. **Live set.** List what this harness has loaded, by its own means (Cursor CLI `agent mcp list`; Grok Bot `GetMcpServerStatus`; Claude Code `claude mcp list`; otherwise the harness's own server listing or tool catalog). Record the harness and which scope each server came from.
3. **Compare by name,** case-insensitively, also after a harness prefix such as `user-`. On a miss, compare the endpoint host or command from the hint before declaring it missing.
4. **For each missing name, act on its `status`:** `required` set it up; `recommended` set it up when the route needs no secret or sign-in, else say so once; `optional` only when the task needs it; `planned` ignore.
5. **Set it up in the harness's native way,** first match wins: its plugin, marketplace, or connector route; then its documented command or config file; otherwise a task on the person's list. Read the vendor's current setup page. The hint may be stale.
6. **Cursor duplicate rule.** Plugin servers are not in `mcp.json`, and the app also reads `mcp.json`. In the Cursor app, prefer the plugin route and add to `mcp.json` only when duplicates are accepted. For a headless-only need, add to `mcp.json` and say the app may list it twice. After an add, list in the app and in `agent mcp list`. If the app now shows the name twice, remove your new entry and tell the person.
7. **Back up** any config file before editing it, change only the entry you add, and name what you changed.
8. **Secrets stay off disk.** Refer to them by name (`${env:NAME}` in Cursor `mcp.json`, or the harness's own expansion). Never pass a value in a flag or write one to a file. Get values into the environment through the envsafe MCP and skill `secret-pipe`. Never copy a credential from another harness.
9. **Human-bound credentials** (OAuth, vendor web console, or an `auth` of `oauth` or `unverified` in the hints) are not minted or copied. Add a task through skill `human-task-list`: server name, harness, route taken, and the one step the person must do. Continue without that server.
10. **Report** names found, names missing, what you set up, and what you left for the person. One short line each.

## Rules

- Do not put an endpoint, command, token, or secret into the manifest files.
- Do not rewrite another harness's config or a live app database.
- When a layer needs a new name, edit that layer's file and `catalogs/mcp-servers.kdl` in this repo's rules, then follow skill `record-rule`.

## Related

- Skill `headless-harness-sync`, `secret-pipe`, `human-task-list`, `add-connector`, `config-file-ownership`
