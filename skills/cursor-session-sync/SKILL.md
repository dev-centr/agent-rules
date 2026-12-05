---
name: cursor-session-sync
description: >-
  Use when the Cursor CLI is signed out while the desktop app is signed in,
  CURSOR_API_KEY, cursor-session-sync, agent status unable to fetch user
  details, policy.sdl boundary, worker secret, CLI version boundary, exit 10,
  do not use agent ls, do not resume IDE chats with the CLI.
---

# Cursor CLI sign-in

Run `cursor-session-sync` with no arguments. It signs the Cursor CLI in on Windows from the desktop login.

Success prints the account email. The API key is not printed. Do not copy the key, a session token, or ciphertext into chat, git, logs, or `policy.sdl`. Length, prefix class (`crsr_` or `cursor_`), email, CLI version, and exit code are enough.

If the user environment already has a working key, leave it. The command still checks the secret-store prefix.

## Exit codes

- **0.** The CLI is signed in.
- **1.** Local or network problem. Do not edit `policy.sdl`.
- **10.** Stop. The CLI build is older than the first boundary, or the secret-store shape changed. If `policy.sdl` changed, commit that file. Do not add a row for a build that still matches. Do not keep using a suspended range. Do not invent a new recovery.

## Boundaries

A boundary is the CLI build where a rule starts. Later builds keep that rule until a build behaves differently. Compare the date in the version (`YYYY.MM.DD`), not the commit hash. One new boundary is enough when the shape changes. The same calendar day updates that boundary in place.

`cursor-session-sync status` prints the covering boundary and the key length. `cursor-session-sync --verify` decrypts again only when the covering boundary is still active and the prefix still matches.

## Install

`cursor-session-sync install` copies the program into the utilities folder and registers an OpenShell shim. It does not append an install folder to PATH.

## Permissions are separate

This command signs the CLI in. It does not copy the desktop app's permissions, MCP servers, or approval settings. `~/.cursor/cli-config.json` sets what a headless run may do without asking. To bring the two in line, use skill `headless-harness-sync`. That file holds the signed-in account block, so treat it as a secret.

## Chats

Do not call `agent ls` or `agent --resume` to read IDE chats. Those are a different store. This command does not open, list, or resume chats.
