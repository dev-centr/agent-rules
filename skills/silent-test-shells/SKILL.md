---
name: silent-test-shells
description: >-
  Use when running tests, benchmarks, smoke tests, stress tests, test suites,
  multi-shell verification loops, repeated shell commands, powershell test
  scripts, subprocess test harnesses, flashing console windows, hidden shell
  execution, CREATE_NO_WINDOW, WindowStyle Hidden, windowsHide, or silent
  benchmark runs.
---

# Silent test and benchmark shells

Run tests, smoke suites, and benchmarks **silently and headlessly** — never flash console windows or steal desktop focus when executing a series of shell commands or spawning subprocesses.

Canonical detail: `general/silent-test-shells.md`.

## Checklist

- [ ] When `rundock` is available and running a multi-step test/benchmark series, prefer a **Rundock transient battery**: `rundock run --name verify --transient --archive-on-exit --wait --step "Step 1::..." --step "Step 2::..."` (or `--steps-json` / `--steps-file`). It runs silently under a Job Object and archives automatically after completion.
- [ ] Otherwise, combine sequential test/benchmark steps into a single headless shell invocation instead of firing many separate shells.
- [ ] On Windows, suppress child console windows (`CREATE_NO_WINDOW` / `-WindowStyle Hidden` / `windowsHide: true` / `Config.suppressConsole`).
- [ ] Pass `-NoProfile -NonInteractive` (PowerShell) and `CI=true` (or non-interactive runner flags) so nothing prompts or steals focus.
- [ ] Capture stdout/stderr to pipes or scratch logs (under `$AGENT_TEMP_ROOT/scratch/`) and report concise results plus any failure details.
- [ ] Run browser/GUI checks headless unless the user explicitly asks for a visible window.

## Per-runtime flags (Windows)

| Runtime / tool | Silent / no-window invocation |
| --- | --- |
| PowerShell child | `Start-Process ... -WindowStyle Hidden -PassThru` or `ProcessStartInfo` with `CreateNoWindow = $true`, `UseShellExecute = $false` |
| PowerShell script | Run inline in the headless runner or `powershell -NoProfile -NonInteractive -WindowStyle Hidden -File ...` |
| D (`std.process`) | `execute(..., Config.suppressConsole)` / `spawnProcess(..., Config.suppressConsole)` / Win32 `CREATE_NO_WINDOW` (`0x08000000`) |
| Rust (`std::process`) | `cmd.creation_flags(0x0800_0000)` (`#[cfg(windows)]`) + `Stdio::null()` / `Stdio::piped()` |
| Python (`subprocess`) | `subprocess.run(..., creationflags=subprocess.CREATE_NO_WINDOW, stdin=subprocess.DEVNULL)` |
| Node (`child_process`) | `spawn(..., { windowsHide: true, stdio: "pipe" })` |
| Go (`os/exec`) | `cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true}` |

## Anti-patterns to avoid

- Firing 5–20 sequential `run_command` calls for a benchmark or matrix when one script loop in a single shell call handles all iterations silently.
- Using `Start-Process` without `-WindowStyle Hidden` (or `-NoNewWindow`) in smoke/benchmark scripts.
- Passing `CREATE_NEW_CONSOLE` in test helpers or benchmark drivers.
- Leaving interactive progress bars or pager prompts enabled during automated runs.
