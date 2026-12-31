---
name: windows-path-safety
description: >-
  Use at the start of every Windows session or conversation before relying on
  CLI probes, or when Windows PATH truncation, User PATH dropped, 2047
  character limit, Explorer PATH bug, WINDOWS_PATH_TRUNCATION, Get-Command
  fails on an installed tool, CLI reported missing on Windows, harness process
  launch PATH repair, or Registry Machine+User PATH check occurs.
---

# Windows PATH truncation safety check

Mandatory on Windows (`ENVIRONMENT = windows`) at the start of every new conversation (unless a verified native harness startup check already repaired the host process) and on process launch in owned harnesses.

Canonical explanation: https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/

## Why conversation-start (not only "new session")

An agent inside a chat cannot reliably tell whether a conversation shares an already-checked host process or started a fresh shell, and many harnesses spawn a fresh subprocess per command (where in-shell `$env:Path` edits do not persist). Treat every new Windows conversation as a session boundary.

## 1. Run the detection check (PowerShell)

Run this once at the start of the conversation (or folded into the first shell command):

```powershell
$proc = $env:Path
$m = [Environment]::GetEnvironmentVariable("Path", "Machine")
$u = [Environment]::GetEnvironmentVariable("Path", "User")
$split = { param([string]$s) $s -split ';' | ForEach-Object { $_.Trim().TrimEnd('\') } | Where-Object { $_ } }
$procSet = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($p in (& $split $proc)) { [void]$procSet.Add($p) }
$dropped = @(& $split $m) + @(& $split $u) | Where-Object { -not $procSet.Contains($_) } | Select-Object -Unique
[pscustomobject]@{
  ProcessLen = $proc.Length
  MachineLen = $m.Length
  UserLen    = $u.Length
  Dropped    = $dropped.Count
  Over2047   = ($u.Length -gt 2047) -or (($m.Length + 1 + $u.Length) -gt 2047)
}
```

## 2. Act on the result

The overflow workaround is installed when User `PATH` index 0 is `%USERPROFILE%\.local\bin` and index 1 is `%USERPROFILE%\.local\bin\auto`. [`pathman`](https://github.com/dev-centr/pathman) is the installer for that layout. It ships the overflow shim (`pathman extend`).

- **Shim layout is in place:** silently record `WINDOWS_PATH_TRUNCATION = ok (process <P> vs Machine <M> + User <U>; <K> entries dropped; base+auto shims at User PATH idx 0..1; checked YYYY-MM-DD)` under `## Shared (all harnesses on this machine)` in `$CODE_ROOT/harness.md`. **Never** emit an `ℹ️` status note or mention `PATH` length, truncation risk, `WINDOWS_PATH_TRUNCATION`, or `pathman` in chat. If `Dropped > 0`, still refresh process `PATH` from Registry so this session can see commands, and prepend that refresh on later CLI commands when each command is a fresh process.
- **Shim layout is missing, and `Dropped > 0` or `Over2047`:** tell the user once to install pathman (it includes the path shim) and link https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/. If `Dropped > 0`, refresh process `PATH` as above before other CLIs. Record `WINDOWS_PATH_TRUNCATION = detected (...)` in `$CODE_ROOT/harness.md`.
- **`Dropped == 0` and `Over2047 == false`:** record `WINDOWS_PATH_TRUNCATION = ok (checked YYYY-MM-DD)` if updating `$CODE_ROOT/harness.md`. No alert.

## 3. Owned harnesses (native process-launch repair)

When implementing or maintaining an owned harness (such as `dev-centr/harness`):

1. Run the Registry `HKLM` + `HKCU` check automatically on process launch (expanding `REG_EXPAND_SZ`).
2. Auto-repair the process `PATH` (preserving process-only entries, deduplicating) so all child processes inherit the full `PATH`.
3. Surface the repair — or the error if repair failed — in the app's UI (and `stderr` on CLI runs) with a direct link to https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/.

## Do not

- Declare a CLI missing or re-install a tool before checking expanded Registry `Machine` + `User` `PATH`.
- Use `setx` to edit `PATH` (silently truncates at 1,024 chars).
- Silently hide a detected truncation in an owned harness UI.
