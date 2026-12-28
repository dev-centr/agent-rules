---
name: service-manager
description: >-
  Use when starting, checking, reusing, or cleaning up any server, dev server,
  app server, mock server, preview server, localhost listener, or port, or after
  deleting or merging a git worktree; "start the server", "run the dev server",
  "reuse existing server", "check running servers", "query rundock", "probe
  rundock", "clean up rundock runs", "delete worktree", "merge worktree",
  "git worktree remove", "stale rundock cards", "orphaned worktree server",
  astro dev, pnpm exec astro, pnpm dev, npm start, vite, vinxi, next dev,
  next start, wrangler dev, workerd, node server, dub run, flutter run,
  cargo run, uvicorn, gunicorn, http.server, bun run, rundock, rundock ensure,
  rundock serve, rundock stop, rundock archive, rundock destroy, detach the
  server, do not run the server in the terminal, background server,
  registry.json, Live Output, -listen, server 1, stop an instance, SM-1.
---

# Service manager

Every **development or test** server an agent starts on this machine goes through Rundock and stays detached. Rundock is strictly for development and testing (never installed, real machine services or daemons such as `agent-bus`, `pkgpublish`, `hived`, or host-managed sidecars). Do not run `pnpm dev`, `astro dev`, `vite`, `next`, `npm start`, `wrangler dev`, `workerd`, `node <server/mock script>`, `dub run`, `flutter run`, `cargo run`, `uvicorn`, `gunicorn`, `http.server`, or `bun run` in the agent terminal, and **never spawn a duplicate Rundock server card** when a matching running **or stopped** server card already exists (including helper/mock servers alongside a main dev server in the same worktree — e.g. `wrangler dev` + `node scripts/mock-*.mjs`). A card with `observed: true` was found after a bare start. Stop it and `ensure` again so the card has a log.

A service that can have more than one process on one machine follows the FreeCLI Service Manager standard. That page is the rule. Do not copy it into the tool's docs. Cite `SM-n`.

https://docs.freecli.org/freecli/standard-service-manager/

Source: https://github.com/FreeCLI/docs/blob/main/docs/modules/ROOT/pages/standard-service-manager.adoc

House pointer: `general/service-manager.md`.

## Project dev servers, app servers, and previews

An agent that needs a dev server, app server, or preview (vinxi, vite, next, `pnpm dev`, `npm start`, and the same kind of command) uses Rundock when `rundock` is on `PATH`.

### Step 1: Check existing server cards first (mandatory)

Before calling `ensure`, **inspect existing Rundock cards** so you reuse a live server or turn on a stopped one instead of creating a duplicate:

1. **Read-only state file first (zero shell/token churn):** read `<stateDir>/registry.json` directly (Windows: `%LOCALAPPDATA%\DevCentr\Rundock\registry.json`; Unix: `$XDG_STATE_HOME/rundock/registry.json` or `~/.local/state/rundock/registry.json`) and check `cards[]` (`id`, `project`, `variant`, `name`, `status`, `port`, `url`, `cwd`, `command`). Never write `registry.json` by hand.
2. **CLI (primary control path):** `rundock status -json` (plus `rundock restart <id>`, `rundock ensure ... -json`, `rundock run ...`). Do **not** install `rundock mcp` in shell-capable local harnesses (`general/agent-tool-protocols.md`).
3. **Optional MCP (shell-less hosts):** if `rundock_status` is already active in a shell-less harness, it drives the same engine.

Then pick the first matching action (compare `cwd` / `worktree.path` case-insensitively on Windows so `Z:\...` and `z:\...` match):

- **Matching card is `running`:** reuse its `url` and `port` (optionally subscribe via `rundock subscribe <id> --as <harness>:<chatId>`). **Do not spawn a new server.**
- **Matching card is `stopped`, `exited`, or `frozen`:** turn that existing card back on via `rundock restart <id>` / `rundock wake <id>` (or `rundock_control` if using MCP). **Do not spawn a new card when a stopped card fits the bill.**
- **No matching card exists:** only then start one with `rundock ensure` / `rundock folder` (or `rundock_ensure` / `rundock_folder`). Use a canonical role name (`web`, `api`, `docs`, or the `.devcentr.kdl` name) — **never** pass a harness/agent name as `--name` (such as `agy`, `antigravity-ide`, `cursor`, `claude`), which creates a new card key and spawns duplicates.

`rundock serve` is that same engine's detach, status, and stop surface. `rundock folder` serves a built preview folder. The MCP tools (`rundock_status`, `rundock_control`, `rundock_subscribe`, `rundock_ensure`, `rundock_folder`) and HTTP `POST /v1/cards/ensure` are clients of that engine.

Run the CLI with its working directory set to the project. The CLI records that directory as `cwd`.

```
rundock ensure [--project P] [--variant V] [--name N] [--branch B | --worktree PATH] [--create-branch] [--port auto|N] [--icon PATH] --as harness:chatId [-json] [-- <command>]
```

`{port}` in the command is replaced with the card's port, and the child gets `PORT`. Pass `--as harness:chatId` (or set `RUNDOCK_AS`). `-json` prints `{action, card}`. `action` is `spawned`, `reused`, `restarted`, or `thawed`. Read `card.url`, `card.port`, `card.cwd`, `card.command`, and `card.logPath`. A `reused` card is the server to test. Leave it running.

`rundock_ensure` takes the same fields. `cwd` is required. `command` is an argv array, for example `["pnpm", "dev", "--port", "{port}"]`. The HTTP route needs `Content-Type: application/json` and a non-empty `X-Rundock-Client` header.

### Step 2: Clean up old runs after deleting or merging a worktree (mandatory)

Whenever you delete a linked worktree (`git worktree remove`), merge a worktree branch and retire its checkout, or move a worktree (`git worktree move`), clean up all Rundock cards (`server`, `folder-server`, `gui`, and `cli-run`) tied to that worktree path:

1. **Find matching cards (including stopped and archived):** read `<stateDir>/registry.json` (read-only) or run:
   ```
   rundock status --all -json
   ```
   Match every card whose normalized `cwd` or `worktree.path` equals or is inside the target worktree path (normalize `/` and `\`, and compare case-insensitively on Windows). Never match by project or branch name alone.
2. **Before `git worktree remove <path>` (or `git worktree move <old> <new>`):** stop every live (`running` or `frozen`) matching card so child process trees release locks:
   ```
   rundock stop "<id>"
   ```
3. **After deleting the worktree (including merge + delete) or moving off `<old>`:** destroy every matching card pointing at the removed/old path so dead cards do not accumulate:
   ```
   rundock destroy "<id>" --yes
   ```
   In a shell-less MCP host where `rundock_control` does not expose `destroy`, call `stop` then `archive` and report the remaining card ids.
4. **After merging a worktree whose checkout is kept temporarily (not yet deleted):** unsubscribe yourself and check `subscribers[]`:
   ```
   rundock unsubscribe "<id>" --as <harness>:<chatId>
   ```
   If another chat is still actively connected (`status == "connected"`), leave the card running and note it. Otherwise stop any live card and archive it:
   ```
   rundock stop "<id>"
   rundock archive "<id>"
   ```
   Destroy the cards (`rundock destroy "<id>" --yes`) once the worktree is retired/deleted.
5. **Never touch main-clone or other-worktree cards.** Outside a deleted, merged-and-retired, or moved worktree, `rundock destroy` remains a user-only action. Never edit `registry.json` by hand.

### Meta file: `<stateDir>/registry.json`

Rundock's meta file is `<stateDir>/registry.json`. The engine reads and writes that file. Calling `ensure` or `serve` is what fills it. Leave the file to the engine.

State directory (`stateDir()`):

- `RUNDOCK_STATE_DIR` when set
- Windows: `%LOCALAPPDATA%\DevCentr\Rundock`
- otherwise `$XDG_STATE_HOME/rundock`, or `~/.local/state/rundock`

Top-level object:

| Field | Meaning |
| --- | --- |
| `schema` | `"rundock/1"` |
| `seq` | event sequence |
| `nextIds` | next numeric id per id space (`server`, `app`, `run`) |
| `cards` | card array |

Each card is the v1 card. The fields that tie the server to its project, port, command, and log are:

| Field | Meaning |
| --- | --- |
| `cwd` | directory the command was started in |
| `worktree.path` | checkout path (`worktree` also has `label`, `branch`, `head`, `dirtyHash`, `repoCommonDir`, `linked`) |
| `command` | argv; `{port}` stays in the stored command |
| `port` | listening port |
| `portAuto` | true when Rundock chose the port |
| `url` | page URL when the port is up |
| `logPath` | `<stateDir>/logs/<idSpace>-<num>.log` (`server 1` uses `logs/server-1.log`) |
| `logOffset` | byte offset where the current run starts |
| `observed` | false when Rundock started the process |

The engine also writes the rest of the v1 card (`id`, `num`, `idSpace`, `key`, `project`, `variant`, `name`, `kind`, `status`, `pid`, `initiator`, `subscribers`, `provenance`, and the other card fields). The same directory holds `events.jsonl` and, while the engine is up, `engine.json` (pid, pipe, HTTP port).

A listener Rundock did not start can appear with `observed: true`, no Rundock log, and a port taken from the OS probe. Live Output then has no log for that process. `ensure` is what records `command`, `port`, and `logPath` on a managed card.

### Rundock missing

When `rundock` is not on `PATH`, say that Rundock is missing. A process started with a bare dev command is an unmanaged process: no card, no `logPath`, and no tracked port in `registry.json`.

## Decide first

Starting a project's dev server, app server, or preview on this machine is the Rundock section above.

A singleton has at most one process for that role on the machine. A second start finds that process and reports it. Stop takes no id. Do not assign `server 1`.

Every other service you are writing follows the standard below. Read it before writing that service's start command. `rundock serve` is the standard for a server already docked.

## What the command does

- `serve` detaches. It prints the id, the process id, the address, the terminal that spawned it, `serve stop 1`, `serve status`, and a line that names `-listen`. The log path is the last line. The command then exits. The instance keeps running.
- `serve -listen` stays in this terminal and prints output as it happens. The manager still records it, with mode `listen`, and records that this terminal is showing the output.
- `serve status` lists every instance. Each row says `detached` or `listen`, who spawned it, and which terminal is showing it. A detached row says the output is in the log. A second block groups those rows by terminal.
- `serve stop 1`, `serve stop server 1`, and `serve stop` with no id (that stops every instance).

One manager holds the set. It starts with the first instance and exits when the last one is gone. The person does not start the manager by a separate name.

The first screen of that command follows skill `new-user-text`, and the words live in `help.kdl` rendered by prohelp (skill `freecli-cli`). The sentence says the instance is in the background, or that this window is showing it. The id and the stop command come next.

## Do not

Do not run installed, real machine services or daemons (such as `agent-bus`, `pkgpublish`, `hived`, or host sidecars) in Rundock — Rundock is strictly for development and testing.

Do not start a project dev server, app server, or preview with a bare shell when `rundock` is available. Do not spawn a new Rundock server card when a matching running **or stopped** card already exists for that project/worktree. Do not pass a harness/agent name (`agy`, `antigravity-ide`, `cursor`, etc.) as `--name` when calling `rundock ensure`. Do not write `registry.json` by hand (reading it as a fallback when MCP is unavailable is fine). Do not add a second start script beside `rundock`. Do not leave orphaned Rundock cards or live processes behind after deleting or merging a worktree, and do not destroy cards belonging to the main checkout or other active worktrees.

Do not make the process id the way a person stops an instance. Do not leave a detached instance's output only in a terminal that has already returned. Do not invent a second id scheme beside `1` and `server 1`. Do not keep the manager running after the last instance is gone.
