---
name: silent-test-shells
description: >-
  Use when running tests, builds, benchmarks, smoke tests, stress tests, test
  suites, batch runs, multi-step verification loops, repeated shell commands,
  powershell test scripts, subprocess test harnesses, flashing console windows,
  hidden shell execution, CREATE_NO_WINDOW, WindowStyle Hidden, windowsHide, or
  silent benchmark runs.
---

# Silent test and benchmark shells

Run tests, builds, smoke suites, benchmarks, and multi-step **batch runs** **silently and headlessly** — never flash console windows or steal desktop focus when executing shell sequences or spawning subprocesses.

Canonical detail: `general/silent-test-shells.md`.

## Checklist

- [ ] When `rundock` is available and running a multi-step test, build, or benchmark **batch run**, house it in a single transient Rundock card instead of firing multiple host shells:
  - CLI: `rundock run --name verify --transient --archive-on-exit --wait --step "Step 1::..." --step "Step 2::..."` (or `--steps-json` / `--steps-file`)
  - MCP: `rundock_run` with `steps: [...]`, `transient: true`, `archiveOnExit: true`, `wait: true`
- [ ] When `rundock` is unavailable, combine sequential steps into a **single** headless shell invocation instead of firing many separate shell tool calls.
- [ ] On Windows, suppress child console windows (`CREATE_NO_WINDOW` / `-WindowStyle Hidden` / `windowsHide: true` / `Config.suppressConsole`) and prefer `CREATE_NO_WINDOW` over `DETACHED_PROCESS` for headless daemons so child tools (`git`, etc.) never pop `conhost.exe` windows.
- [ ] Pass `-NoProfile -NonInteractive` (PowerShell) and `CI=true` (or non-interactive runner flags) so nothing prompts or steals focus.
- [ ] Capture stdout/stderr to pipes or scratch logs (under `$AGENT_TEMP_ROOT/scratch/`) and report concise results plus any failure details.
- [ ] Run browser/GUI checks headless unless the user explicitly asks for a visible window.

## Per-runtime flags (Windows)

| Runtime / tool | Silent / no-window invocation |
| --- | --- |
| Rundock batch run | `rundock run --name verify --transient --archive-on-exit --wait --step "Build::..." --step "Test::..."` (or MCP `rundock_run` with `steps`) |
| PowerShell child | `Start-Process ... -WindowStyle Hidden -PassThru` or `ProcessStartInfo` with `CreateNoWindow = $true`, `UseShellExecute = $false` |
| PowerShell script | Run inline in the headless runner or `powershell -NoProfile -NonInteractive -WindowStyle Hidden -File ...` |
| D (`std.process`) | `execute(..., null, Config.suppressConsole)` / `spawnProcess(..., Config.suppressConsole)` / Win32 `CREATE_NO_WINDOW` (`0x08000000`) |
| Rust (`std::process`) | `cmd.creation_flags(0x0800_0000)` (`#[cfg(windows)]`) + `Stdio::null()` / `Stdio::piped()` |
| Python (`subprocess`) | `subprocess.run(..., creationflags=subprocess.CREATE_NO_WINDOW, stdin=subprocess.DEVNULL)` |
| Node (`child_process`) | `spawn(..., { windowsHide: true, stdio: "pipe" })` |
| Go (`os/exec`) | `cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true}` |

## Anti-patterns to avoid

- Firing 3–20 sequential `run_command` shell calls for a build/test/verify series when one Rundock **batch run** (or one combined headless shell script) handles all steps silently.
- Calling `std.process.execute(...)` in D or spawning helpers from a `DETACHED_PROCESS` daemon on Windows without `Config.suppressConsole` / `CREATE_NO_WINDOW` (flashes visible `conhost.exe` windows).
- Using `Start-Process` without `-WindowStyle Hidden` (or `-NoNewWindow`) in smoke/benchmark scripts.
- Passing `CREATE_NEW_CONSOLE` in test helpers or benchmark drivers.
- Leaving interactive progress bars or pager prompts enabled during automated runs.
