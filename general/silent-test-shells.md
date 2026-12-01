# Silent test and benchmark shells

When running tests, smoke scripts, builds, benchmarks, or verification suites across a series of shells or subprocesses, run them **silently (headless, with no visible console windows)** so flashing terminals and stolen window focus never interrupt the user.

## Core requirements

1. **House multi-step batch runs in Rundock whenever `rundock` is available.**
   Use one canonical term: **batch run**. When running a multi-step test, build, verification, or benchmark series on a machine with `rundock`, launch it as a single transient **batch run** in Rundock:
   - **CLI:** `rundock run --name verify --transient --archive-on-exit --wait --step "Step 1::cmd ..." --step "Step 2::cmd ..."` (or `--steps-json` / `--steps-file`).
   - **MCP:** `rundock_run` with `steps: [...]`, `transient: true`, `archiveOnExit: true`, `wait: true`.
   Rundock runs every step silently (`CREATE_NO_WINDOW` + whole-tree Job Object teardown on Windows), captures per-step timing, exit codes, and colorized output slices, and auto-archives the transient card out of Active/Unused once finished.
2. **Fall back to one headless shell (never a rapid sequence of separate shells).**
   When `rundock` is unavailable (or for a quick single-command check), combine sequential steps into a **single** non-interactive shell invocation instead of firing multiple separate tool/shell calls. Capture stdout/stderr and exit codes cleanly.
3. **Never flash console windows on Windows.**
   - Do not spawn visible `cmd.exe`, `powershell.exe`, `pwsh.exe`, or `wt.exe` windows for tests, builds, or benchmarks.
   - Avoid `CREATE_NEW_CONSOLE` in test runners and benchmark harnesses.
   - Prefer `CREATE_NO_WINDOW` (`0x08000000`) over `DETACHED_PROCESS` (`0x00000008`) for long-lived headless daemons/helpers on Windows: a `DETACHED_PROCESS` has no console at all, so any console child spawned without `CREATE_NO_WINDOW` / `Config.suppressConsole` causes Windows to allocate and flash a new visible `conhost.exe` window.
   - Redirect stdin from null and capture stdout/stderr to pipes or log files.
4. **Use window-hiding flags in subprocess APIs.**
   - **PowerShell:** invoke directly inside the existing headless shell (or `-NoProfile -NonInteractive`), or when spawning a child process use `Start-Process ... -WindowStyle Hidden` (or `.NET` `ProcessStartInfo` with `CreateNoWindow = $true` and `UseShellExecute = $false`).
   - **D (`std.process`):** always pass `Config.suppressConsole` to `execute(...)` / `spawnProcess(...)`, or Win32 `CREATE_NO_WINDOW = 0x08000000` in `CreateProcessW`.
   - **Rust (`std::process::Command`):** `.creation_flags(0x0800_0000)` (`CREATE_NO_WINDOW`) on Windows with `Stdio::null()` / `Stdio::piped()`.
   - **Python (`subprocess`):** `creationflags=subprocess.CREATE_NO_WINDOW` on Windows and `stdin=subprocess.DEVNULL`.
   - **Node.js (`child_process`):** `{ windowsHide: true, stdio: "pipe" }`.
   - **Go (`os/exec`):** `cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true}` on Windows.
5. **Keep output non-interactive and clean.**
   Set `CI=true` or equivalent non-interactive flags so test/benchmark runners do not prompt, beep, or spam interactive spinners, while still preserving failure diagnostics and benchmark numbers.
6. **Run GUI and browser tests headless by default.**
   Only open a visible GUI or browser window when the user explicitly requests visual inspection or interactive debugging.

## Exceptions

- Interactive debugging explicitly requested by the user (e.g., attaching a visible console or launching an interactive browser session).
- Launching a user-requested GUI app session meant to be seen and used.

## Related

- Skill: `silent-test-shells` (`skills/silent-test-shells/SKILL.md`)
- Docs hub: [Silent test and benchmark shells](https://docs.devcentr.org/tools/agent-rules/silent-test-shells/)
- Windows environment: `general/windows.md`
