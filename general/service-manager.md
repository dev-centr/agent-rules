# Service manager

A service that can run more than once follows the **OpenShellOrg Service Manager standard**: https://docs.opensh.org/open-shell-org/standard-service-manager/
(source: https://github.com/openshellorg/docs/blob/main/docs/modules/ROOT/pages/standard-service-manager.adoc).

The standard is canonical. Do not copy it here. Read it when a command starts a process that is not a singleton.

Short version:

- One manager remembers every instance. It exits when the last instance is gone.
- Ids are `1` and `server 1`. The person stops an instance with that id, not with the process id.
- Start detaches. The command prints the id, the stop command, which terminal spawned it, and the log path. `-listen` keeps the output in this window.
- The manager records `detached` or `listen`, which terminal spawned the instance, and which terminal is showing the output.
- A singleton stays one process and does not use this id space.

Cite requirement ids (`SM-n`) in reviews and issues.

## Project servers go through Rundock

Every server an agent starts (dev server, app server, preview, or other listener) starts with `rundock` when that command is on `PATH`. The start command is `rundock ensure`, and the process stays detached. Do not run it in the agent terminal. `rundock serve` is the same engine's detach, status, and stop surface. `rundock folder` serves a built preview. `rundock_ensure` and `POST /v1/cards/ensure` are clients of that engine. Skill `service-manager` has the flag list.

Run `ensure` in the project directory (the CLI stores that directory as `cwd`):

```
rundock ensure [--project P] [--variant V] [--name N] [--branch B | --worktree PATH] [--create-branch] [--port auto|N] [--icon PATH] --as harness:chatId [-json] [-- <command>]
```

`{port}` in the command is replaced, and the child gets `PORT`. `--as harness:chatId` records the subscriber. `-json` returns `{action, card}` (`spawned`, `reused`, `restarted`, or `thawed`). Use `card.url`, `card.port`, `card.cwd`, `card.command`, and `card.logPath`. A reused card stays up.

### Meta file

The meta file Rundock reads is `<stateDir>/registry.json`. The engine writes it. Agents leave the file to the engine.

- `RUNDOCK_STATE_DIR` when set
- Windows: `%LOCALAPPDATA%\DevCentr\Rundock`
- otherwise `$XDG_STATE_HOME/rundock`, or `~/.local/state/rundock`

Top-level object: `schema` (`"rundock/1"`), `seq`, `nextIds`, `cards`.

On each card, the project path is `cwd` and `worktree.path` (`label`, `branch`, `head`, `dirtyHash`, `repoCommonDir`, `linked`). The start command is `command` (argv; `{port}` stays stored). The port is `port`, `portAuto`, and `url`. The log is `logPath` (`<stateDir>/logs/<idSpace>-<num>.log`, so `server 1` is `logs/server-1.log`) and `logOffset`. `observed` is false when Rundock started the process. The engine also writes the rest of the v1 card. `events.jsonl` and `engine.json` sit beside the session file and are separate records.

A process started outside Rundock can be adopted with `observed: true` and no Rundock log. The port on that card is the OS probe. Live Output then has nothing from the process. `ensure` is what records the command, the port, and `logPath`.

When `rundock` is missing, say so. A bare `pnpm dev`, `npm start`, vite, next, or vinxi process is unmanaged: no card, no `logPath`, and no tracked port in `registry.json`.
