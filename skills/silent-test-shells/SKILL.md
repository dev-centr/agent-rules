---
name: silent-test-shells
description: >-
  Use when running tests, benchmarks, smoke tests, stress tests, test suites,
  multi-shell verification loops, repeated shell commands, powershell test
  scripts, subprocess test harnesses, flashing console windows, hidden shell
  execution, CREATE_NO_WINDOW, WindowStyle Hidden, windowsHide, silent
  benchmark runs, GUI screenshots, app screenshots, self-test, launching a GUI
  app for testing, leftover windows, leftover GUI processes, unresponsive windows,
  multiple copies of an app running, kill process tree, hung window.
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
- [ ] **GUI test instances (binding):** when a screenshot, self-test, smoke test, or UI check launches a GUI app, run at most one instance at a time and check for an existing agent-launched instance before starting another.
- [ ] Record the PID of every GUI process you launch. Close it right after the screenshot or check inside `try`/`finally`, so cleanup also runs on failure or timeout, and kill the whole process tree including children (Windows `taskkill /PID <pid> /T /F`; POSIX kill the process group).
- [ ] Put a timeout on self-tests and screenshot waits so hung or unresponsive windows get killed.
- [ ] Before ending the run, sweep and kill any remaining processes you started, matched only by recorded PID or by your worktree/`dist`/build path. Never kill instances the user started themselves, and never kill by process name alone.
- [ ] When deleting or merging a worktree, stop and clean up any `rundock run` cards tied to that worktree path (including stopped or archived ones) using skills `service-manager` and `git-worktrees`.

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
- Launching a GUI app for a screenshot or self-test and moving on without closing it, or relaunching it while an earlier copy is still open.
- Killing GUI processes by name (for example `Get-Process perfalyzer | Stop-Process`), which can close the user's own window.
