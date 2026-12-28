---
name: agent-bus
description: >-
  Use when a harness MCP or CLI is missing a feature, agent-bus,
  harness-commander, agent bus, hack profile, removed-features.md,
  profiles/<app>/<version>.json, prompt an existing desktop chat,
  inherit the previous hack, commits between releases, fork the catalog
  and open a pull request, repair-needed, worst-case state database,
  --worst-case --i-understand, polyglot MCP CLI wrapper, session-router,
  harness interconnect, agent interconnect, agentic interconnect,
  harness router, harness manager, harness talker, agent commander.
---

# Agent bus

The catalog is `dev-centr/agent-bus`, file `removed-features.md`. Read it before choosing a door. Do not copy a hack into this skill. The next run reads the catalog again.

An agent drives a harness, including the one it is in. `layer=mcp` stays on the harness's own MCP, which may route inside the harness. `layer=harness-commander` is every hop outside that pattern.

## Loop

1. Run `dub run --compiler=ldc2 -- resolve --app <app> --version <release> --operation <name>` from that repo. Pass `--compiler=ldc2` when DMD is not on `PATH`.
2. Use the first door it prints.
   - `layer=mcp`: call the harness MCP tool it names. Do not add a second copy on the polyglot MCP.
   - `layer=harness-commander` and `cli`: the polyglot MCP may wrap that command, and only that command.
   - `layer=harness-commander` and `hack`: follow the signal in the profile for that release.
   - `layer=harness-commander` and `worst_case`: stop and offer. Include the warning the command printed, in full. Wait for a yes before `--worst-case --i-understand`. Never point `--db` at the live Cursor `state.vscdb` without that yes.
3. A version with no profile, or a build of commits between releases, sets `inherited=true` and prints the repair checklist. Try that profile.
4. If the inherited profile fails or needs a fix, fork `dev-centr/agent-bus` (not the harness), patch `profiles/<app>/<version>.json`, and open a pull request upstream. Name the app, the version that failed, the older profile, and the change. `agent-bus repair-needed` prints that checklist.

## Headless runs

The headless CLI of a harness is a door of its own. For Cursor, `profiles/cursor/<version>.json` lists `start-headless` (`cursor-agent -p --trust ...`) and the read-only variant `start-headless-readonly` (`--mode ask`), plus `model_args` for `--model`. Resolve the operation first. Do not hand-build the command line.

The profile records the command, not the permissions. Whether `-p` may write or run shell commands is decided by the CLI's own config (`cli-config.json`), which does not follow the desktop app. Check or sync it with skill `headless-harness-sync` before relying on a headless run. Pass long prompts from a file (skill `model-style-profiles`, `-PromptFile`), because the `cmd.exe` shim cuts a prompt at its first line break.

If an operation you need is missing (for example a read-only or plan-mode run for another harness), that is a profile patch: fork `dev-centr/agent-bus` and propose it as a pull request, only with the user's yes.

## Self-update

The pull request is the self-update. After it merges, the next resolve reads the new profile. Do not record the patched hack only in the chat.

## Bridges & native profiles

Run `agent-bus bridges status --json` to inspect which installed harnesses need a local IPC bridge (`antigravity` sidecar for `agentapi`, optional warm `grok-bot-bridge`) versus native CLI/ACP/MCP doors (`codex`, `hermes`, `claude`, `cursor`, `grok`, `harness`). Use `agent-bus bridges setup` and skill `harness-bridges` to install missing sidecar manifests safely without auto-enabling them.

## Related

After a quota outage, downtime, or handoff, skill `catchup-takeover` drives other harnesses through a supported door. Do not type into an existing desktop chat or a live state database without a yes.
