# Silent test and benchmark shells

When running tests, smoke scripts, benchmarks, or verification suites across a series of shells or subprocesses, run them **silently (headless, with no visible console windows)** so flashing terminals and stolen window focus never interrupt the user.

## Core requirements

1. **Prefer a Rundock transient battery CLI run when `rundock` is available.**
   When running a multi-step test, verification, or benchmark series on a machine with `rundock`, launch it as a single transient battery via CLI (`rundock run --transient --archive-on-exit --wait --step "Label::cmd ..." ...` or `--steps-json ...`). Rundock runs every step silently (`CREATE_NO_WINDOW` + whole-tree Job Object teardown on Windows), records per-step timing, exit codes, and colorized output slices, and archives the transient card out of Active/Unused once finished. (Prefer CLI over registering `rundock mcp` in local shell-capable harnesses.)
2. **Batch sequential steps in one headless shell.**
   Prefer running a series of test, build, or benchmark commands inside a single non-interactive shell invocation rather than spawning a rapid sequence of separate shells. Capture stdout/stderr and exit codes cleanly.
2. **Never flash console windows on Windows.**
   - Do not spawn visible `cmd.exe`, `powershell.exe`, `pwsh.exe`, or `wt.exe` windows for tests or benchmarks.
   - Avoid `CREATE_NEW_CONSOLE` in test runners and benchmark harnesses.
   - Redirect stdin from null and capture stdout/stderr to pipes or log files.
3. **Use window-hiding flags in subprocess APIs.**
   - **PowerShell:** invoke directly inside the existing headless shell (or `-NoProfile -NonInteractive`), or when spawning a child process use `Start-Process ... -WindowStyle Hidden` (or `.NET` `ProcessStartInfo` with `CreateNoWindow = $true` and `UseShellExecute = $false`).
   - **D (`std.process`):** pass `Config.suppressConsole` (or Win32 `CREATE_NO_WINDOW = 0x08000000` in `CreateProcessW`).
   - **Rust (`std::process::Command`):** `.creation_flags(0x0800_0000)` (`CREATE_NO_WINDOW`) on Windows with `Stdio::null()` / `Stdio::piped()`.
   - **Python (`subprocess`):** `creationflags=subprocess.CREATE_NO_WINDOW` on Windows and `stdin=subprocess.DEVNULL`.
   - **Node.js (`child_process`):** `{ windowsHide: true, stdio: "pipe" }`.
   - **Go (`os/exec`):** `cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true}` on Windows.
4. **Keep output non-interactive and clean.**
   Set `CI=true` or equivalent non-interactive flags so test/benchmark runners do not prompt, beep, or spam interactive spinners, while still preserving failure diagnostics and benchmark numbers.
5. **Run GUI and browser tests headless by default.**
   Only open a visible GUI or browser window when the user explicitly requests visual inspection or interactive debugging.

## Exceptions

- Interactive debugging explicitly requested by the user (e.g., attaching a visible console or launching an interactive browser session).
- Launching a user-requested GUI app session meant to be seen and used.

## Related

- Skill: `silent-test-shells` (`skills/silent-test-shells/SKILL.md`)
- Windows environment: `general/windows.md`
