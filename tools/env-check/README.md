# env-check

One-shot environment check for agent sessions on Windows. It prints nothing (hook mode) or a compact summary (command mode), so an agent spends at most one turn learning its shell, encoding defaults, PATH shims and mismatches, then trusts the result.

The checks cover **agent-use tweaks** (profile and settings patches made so agents behave), not neutral defaults. Rule text: `general/text-encoding.md`.

## What it checks

- `pwsh` 7 launches through the version-stable alias (`%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe`).
- Windows PowerShell 5.1, with profiles loaded: where `>` really writes (probed by writing a file and reading its bytes): UTF-16LE is a mismatch, UTF-8 (with BOM) is fine for logs and scratch.
- `pwsh` 7 (`-NoProfile`): `>` must be UTF-8 without BOM.
- Shim directories at User `PATH` indexes 0 and 1 and no registry `PATH` entries missing from the process (skill `windows-path-safety`).
- Machine-local checks: every `checks.d\*.ps1` beside the script is dot-sourced and may call `Add-Bad '<mismatch>'`, `Add-Info '<fact>'`, or set `$hintPattern` (regex of environment variable names to list as harness hints; names only, never values). Keep harness and machine facts there, not in this repository. See `checks.d.example\`.

## Modes

```text
env-check                       # summary + mismatches (run once at session start where no hook can inject context)
env-check.ps1 -Hook cursor      # silent when OK ('{}' for cursor and gemini); else {"additional_context": "..."}
env-check.ps1 -Hook claude      # same, as hookSpecificOutput.additionalContext (also codex, gemini)
env-check.ps1 -Hook plain       # plain text, nothing when OK
```

Runtime: about 1.5 s (the 5.1 and pwsh probes run in parallel).

## Install (per machine; record the paths in `$HARNESS`)

1. Copy `env-check.ps1` to `$AGENT_UTILITIES_ROOT/env-check/` (skill `agent-workspace-global`). Put machine-local checks in `checks.d` next to it.
2. Optional command: compile `env-check-launcher.cs` with the .NET Framework `csc.exe` to `env-check.exe` in the same folder, then `ibex shim add env-check <that exe>` (skill `cli-shims`). The launcher runs the script with Windows PowerShell 5.1 and passes the calling shell's name as `-Caller`.
3. Harness with session-start context injection: register `env-check.ps1 -Hook <format>` as the session-start hook.
