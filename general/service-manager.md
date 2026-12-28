# Service manager

A service that can run more than once follows the **FreeCLI Service Manager standard**: https://docs.freecli.org/freecli/standard-service-manager/
(source: https://github.com/FreeCLI/docs/blob/main/docs/modules/ROOT/pages/standard-service-manager.adoc).

The standard is canonical. Do not copy it here. Read it when a command starts a process that is not a singleton.

Short version:

- One manager remembers every instance. It exits when the last instance is gone.
- Ids are `1` and `server 1`. The person stops an instance with that id, not with the process id.
- Start detaches. The command prints the id, the stop command, which terminal spawned it, and the log path. `-listen` keeps the output in this window.
- The manager records `detached` or `listen`, which terminal spawned the instance, and which terminal is showing the output.
- A singleton stays one process and does not use this id space.

Cite requirement ids (`SM-n`) in reviews and issues.

## Dev and test project servers go through Rundock

Rundock is **only for development and testing** — project dev servers, mock/helper servers, previews, and transient build/test runs. Never run installed, real machine services or daemons (such as `agent-bus`, `pkgpublish`, `hived`, or host-managed sidecars) inside Rundock; those run natively as OS background/startup services or host-managed sidecars.

Every development or test server an agent starts (dev server, app server, mock/helper server, preview, or other project listener — including `pnpm dev`, `npm start`, `astro dev`, `vite`, `next`, `wrangler dev`, `workerd`, `node <server/mock script>`, `dub run`, `flutter run`, `cargo run`, `uvicorn`, `gunicorn`, `http.server`, and `bun run`) goes through `rundock` when that command is on `PATH`, and stays detached. Do not run those listeners directly in the agent terminal, and do not spawn unmanaged helper/mock servers alongside a main dev server in the same worktree (e.g. `wrangler dev` + `node scripts/mock-*.mjs` — dock/reuse them cleanly via Rundock).

### Check and reuse existing server cards first (mandatory)

Before starting any server in Rundock, **always inspect existing server cards first** so you never spawn a duplicate card for a project/worktree that already has one:

1. **Inspect current cards (lowest churn & lowest token overhead first):**
   - **Zero-shell fallback (preferred — zero token/daemon overhead):** read `<stateDir>/registry.json` directly with your file-read tool (Windows: `%LOCALAPPDATA%\DevCentr\Rundock\registry.json`; Unix: `$XDG_STATE_HOME/rundock/registry.json` or `~/.local/state/rundock/registry.json`). Inspect `cards[]` (`id`, `project`, `variant`, `name`, `status`, `port`, `url`, `cwd`, `command`). Never write `registry.json` by hand.
   - **CLI (primary control path):** `rundock status -json` (or `rundock ensure ... -json`, `rundock restart <id>`, `rundock subscribe ...`). Prefer the CLI + `service-manager` skill over registering `rundock mcp` in local shell-capable harnesses (`general/agent-tool-protocols.md`).
   - **Optional MCP (shell-less hosts or existing setups):** if `rundock` MCP tools (`rundock_status`, `rundock_control`, `rundock_subscribe`, `rundock_ensure`, `rundock_folder`) are already loaded in a shell-less harness, they talk to the same engine. Do not add `rundock mcp` to local coding harnesses just to inspect or run cards.
2. **Matching card is already `running`:** match by project / worktree `cwd` (compare paths case-insensitively on Windows so `Z:\...` and `z:\...` match) and role/command. **Reuse its existing `url` / `port`** (and optionally run `rundock subscribe <id> --as "<harness>:<chatId>"`). Do **not** launch a second server card.
3. **Matching card is `stopped`, `exited`, or `frozen`:** **turn that existing card back on** with `rundock restart <id>` / `rundock wake <id>` (or `rundock_control` if using MCP in a shell-less host, or pass its exact `project`, `variant`, `name`, and canonical `cwd` to `rundock ensure`). Do **not** spawn a brand-new card when a stopped card already fits the bill.
4. **No matching card exists:** only then start a new card with `rundock ensure` / `rundock folder` (or `rundock_ensure` / `rundock_folder` where MCP is required). Use a canonical role name (`web`, `api`, `docs`, or the name in `.devcentr.kdl`) — **never** invent a harness/agent-specific `--name` (such as `agy`, `antigravity-ide`, `cursor`, `claude`, etc.), because changing `--name` or `--variant` creates a new card key and bypasses deduplication.

`rundock serve` is the same engine's detach, status, and stop surface. `rundock folder` serves a built preview. `rundock_ensure` and `POST /v1/cards/ensure` are clients of that engine. Skill `service-manager` has the flag list.

Run `ensure` in the project directory (the CLI stores that directory as `cwd`):

```
rundock ensure [--project P] [--variant V] [--name N] [--branch B | --worktree PATH] [--create-branch] [--port auto|N] [--icon PATH] --as harness:chatId [-json] [-- <command>]
```

`{port}` in the command is replaced, and the child gets `PORT`. `--as harness:chatId` records the subscriber. `-json` returns `{action, card}` (`spawned`, `reused`, `restarted`, or `thawed`). Use `card.url`, `card.port`, `card.cwd`, `card.command`, and `card.logPath`. A reused card stays up.

### Clean up old runs after deleting or merging a worktree (mandatory)

Whenever an agent deletes a linked worktree (`git worktree remove`), merges a worktree branch and retires that worktree, or moves a worktree (`git worktree move`), it must stop and clean up every Rundock card (`server`, `folder-server`, `gui`, and `cli-run`) tied to that worktree so live processes do not hold directory locks and dead cards do not accumulate:

1. **Discover matching cards (including stopped and archived):** read `<stateDir>/registry.json` directly (read-only; Windows: `%LOCALAPPDATA%\DevCentr\Rundock\registry.json`; Unix: `$XDG_STATE_HOME/rundock/registry.json` or `~/.local/state/rundock/registry.json`) or run `rundock status --all -json`. Match every card whose normalized `cwd` or `worktree.path` equals or is inside the target worktree path (normalize `/` and `\`; compare case-insensitively on Windows).
2. **Before `git worktree remove <path>` (or `git worktree move <old> <new>`):** stop every live (`running` or `frozen`) matching card first with `rundock stop "<id>"` so child process trees exit cleanly and release file/directory locks.
3. **After deleting the worktree (including merge + delete):** remove every matching card (active, stopped, or archived) with `rundock destroy "<id>" --yes` so dead cards pointing at a nonexistent directory do not linger in Rundock. In a shell-less MCP host where `destroy` is not exposed on `rundock_control`, call `stop` then `archive` and report the remaining card ids.
4. **After merging a worktree whose checkout is kept temporarily (not yet deleted):** unsubscribe yourself (`rundock unsubscribe "<id>" --as "<harness>:<chatId>"`) and inspect `subscribers[]`. If another chat is still actively connected (`status == "connected"`), leave the card running for that chat and note it in your hand-off. Otherwise stop any live card (`rundock stop "<id>"`) and archive it (`rundock archive "<id>"`); destroy it (`rundock destroy "<id>" --yes`) once the worktree is retired or deleted.
5. **After moving a worktree (`git worktree move <old> <new>`):** clean up stale `<old>`-path cards with `rundock destroy "<id>" --yes` (or re-dock under `<new>` with `rundock ensure`).
6. **Guardrails:**
   - Match strictly by normalized `cwd` or `worktree.path` inside the target worktree — never match by project name or branch name alone across the main clone (`worktree.linked == false`) or other active worktrees.
   - Never destroy cards belonging to the main checkout or any active/unmerged worktree. Outside a deleted, merged-and-retired, or moved worktree, `rundock destroy` remains a user-only action.
   - Never edit `registry.json` by hand; always use the `rundock` CLI (or MCP in shell-less hosts).

### Meta file

The meta file Rundock reads is `<stateDir>/registry.json`. The engine writes it. Agents leave the file to the engine.

- `RUNDOCK_STATE_DIR` when set
- Windows: `%LOCALAPPDATA%\DevCentr\Rundock`
- otherwise `$XDG_STATE_HOME/rundock`, or `~/.local/state/rundock`

Top-level object: `schema` (`"rundock/1"`), `seq`, `nextIds`, `cards`.

On each card, the project path is `cwd` and `worktree.path` (`label`, `branch`, `head`, `dirtyHash`, `repoCommonDir`, `linked`). The start command is `command` (argv; `{port}` stays stored). The port is `port`, `portAuto`, and `url`. The log is `logPath` (`<stateDir>/logs/<idSpace>-<num>.log`, so `server 1` is `logs/server-1.log`) and `logOffset`. `observed` is false when Rundock started the process. The engine also writes the rest of the v1 card. `events.jsonl` and `engine.json` sit beside the session file and are separate records.

A process started outside Rundock can be adopted with `observed: true` and no Rundock log. The port on that card is the OS probe. Live Output then has nothing from the process. `ensure` is what records the command, the port, and `logPath`.

When `rundock` is missing, say so. A bare `pnpm dev`, `npm start`, vite, next, or vinxi process is unmanaged: no card, no `logPath`, and no tracked port in `registry.json`.
