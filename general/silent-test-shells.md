# Silent test and benchmark shells

When running tests, smoke scripts, benchmarks, or verification suites across a series of shells or subprocesses, run them **silently (headless, with no visible console windows)** so flashing terminals and stolen window focus never interrupt the user.

## Core requirements

1. **Prefer a Rundock transient battery CLI run when `rundock` is available.**
   When running a multi-step test, verification, or benchmark series on a machine with `rundock`, launch it as a single transient battery via CLI (`rundock run --transient --archive-on-exit --wait --step "Label::cmd ..." ...` or `--steps-json ...`). Rundock runs every step silently (`CREATE_NO_WINDOW` + whole-tree Job Object teardown on Windows), records per-step timing, exit codes, and colorized output slices, and archives the transient card out of Active/Unused once finished. (Prefer CLI over registering `rundock mcp` in local shell-capable harnesses.) When a linked worktree is deleted or merged, stop and clean up any `rundock run` cards created in that worktree path (even stopped or archived ones) via `rundock stop` / `rundock destroy "<id>" --yes` (`general/service-manager.md`, skill `git-worktrees`).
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

## GUI test instances: launch, track, and always close (binding)

Agents that launch a GUI app for screenshots, self-tests, smoke tests, UI checks, or icon proof shots have left windows running on the user's desktop. Leftover windows pile up (dozens of unresponsive windows, several copies of one app) and make the machine very slow. These rules are binding for every launch of a GUI app, browser window, or installer UI that the user did not ask to keep open.

1. **One instance at a time.** Run at most one instance of a GUI app under test at a time. Before starting another, check for an existing agent-launched instance of that app (the PIDs you recorded, or a process whose executable path is under your worktree, `dist`, or build output). If one is still running, reuse it or close it first. Never start a second copy while an earlier one is alive.
2. **Record the PID, and close the whole tree in `try`/`finally`.** Record the PID of every process you launch, plus its executable path and start time, in a per-run list (for example a scratch file under `$AGENT_TEMP_ROOT/scratch/`). Close it right after the screenshot or check, inside `try`/`finally` (or the language or shell equivalent), so the close also happens on failure, exception, or timeout. Close the whole process tree, including child processes and helper or renderer processes: Windows `taskkill /PID <pid> /T /F`; POSIX kill the process group (`kill -- -<pgid>`) or walk the children. A plain `Stop-Process -Id <pid>` leaves children behind.
3. **Use timeouts.** Put a timeout on every self-test, smoke launch, and screenshot wait (for example `Start-Process -PassThru` followed by `Wait-Process -Timeout`, or a wrapper with a deadline). When the timeout fires, kill the tree and report the hang. A hung or "not responding" window is never left open for the next step.
4. **Sweep before ending the run.** Before the run ends, whether it finished, failed, or was cut short, sweep for processes you started that are still running and kill their trees. Match only by the PIDs you recorded (confirm the start time, so a recycled PID is not hit) or by the executable path under your own worktree, `dist`, or build output. Never kill instances the user started themselves: never kill by process or window name alone, and never touch an installed copy under `Program Files` or the user's own install path unless you recorded that PID yourself.
5. **Verify.** After cleanup, confirm that none of the recorded PIDs and none of the processes under your build paths are still running, and say so in the hand-off when GUI launches were part of the work.

Prefer headless or offscreen capture where the toolkit supports it, so no window appears at all (requirement 5 above). A GUI session the user asked to open and use is not a test instance: leave it open.

## Exceptions

- Interactive debugging explicitly requested by the user (e.g., attaching a visible console or launching an interactive browser session).
- Launching a user-requested GUI app session meant to be seen and used.

## Related

- Skill: `silent-test-shells` (`skills/silent-test-shells/SKILL.md`)
- App icon proof screenshots: `general/app-icon.md` (rule 5)
- Windows environment: `general/windows.md`
