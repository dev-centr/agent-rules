# Agent host performance

Agentic workflows can freeze a developer's machine — causing audio stutter, single-digit FPS, and input lag — **even when plenty of RAM is free**. Memory exhaustion is rarely the only culprit.

## Common causes (beyond RAM)

1. **Orphaned spinning shells (kernel CPU starvation):** Timed-out or early-closed shell pipelines can leave agent-spawned shells spinning near 100% of a core in kernel (`% Privileged Time`) mode, elevating `System` CPU and starving real-time audio (`audiodg.exe` / CoreAudio / PipeWire) and desktop scheduling.
2. **Electron / Chromium GPU software fallback:** After a GPU process crash or driver reset, an IDE or browser can respawn `--type=gpu-process` on a software renderer (e.g., Windows WARP) or pass `--disable-gpu-compositing`, pushing compositing CPU and page faults onto the CPU and dragging the desktop compositor (`dwm`) down to 1–2 FPS.
3. **Daemon kernel handle leaks:** A long-running background service or watcher with an unclosed handle leak can accumulate tens of thousands of kernel handles, driving non-paged pool growth and kernel overhead.
4. **Antivirus real-time scan storms:** Spawning many short-lived processes (`npx`, `node`, build scripts) on unscanned/untrusted volumes triggers aggressive real-time scanning (`MsMpEng` CPU and metadata I/O spikes).
5. **Desktop capture / overlay contention:** Always-on screen recorders, overlays, or heavy tray docks competing for GPU/kernel time alongside compositing fallback.

## Preventive rules (always on)

1. **Bound every external CLI and network command with timeouts and non-interactive flags.**
   - Pass explicit timeouts (`-TimeoutSec`, `--max-time`, `--timeout`, `curl --max-time`) and non-interactive env/flags (`CI=true`, `GH_PROMPT_DISABLED=1`, `GIT_TERMINAL_PROMPT=0`).
2. **Avoid early-closing pipes in Windows PowerShell 5.1.**
   - Do **not** pipe native CLIs (`gh`, `wrangler`, `node`, `git`, etc.) directly into `Select-Object -First N` in Windows PowerShell 5.1. Closing the downstream pipe early under ConPTY/5.1 can hang or orphan the shell spinning in kernel mode.
   - Use the tool's native limiting flags (`--limit`, `--jq`, `--max-count`, `-n`) or capture output to a variable first and slice in memory.
3. **Clean up timed-out or orphaned agent shells.**
   - Treat lingering background agent shells like leftover GUI test instances (`general/silent-test-shells.md`): do not leave dead or hung shells running past the task that spawned them.
4. **Minimize process-spawn storms.**
   - Batch independent read-only checks into a single headless shell invocation.
   - Use `bun run <file>` for short-lived JS/TS scripts when `bun` is installed, and avoid repeated `npx` calls (`general/js-script-runner.md`).
   - Avoid tight polling/spawning loops; use event listeners (`general/github-ci-monitoring.md`) or keep hot helpers persistent.

## Triage and safe remediation

Whenever a user reports freezes, audio stutter, or low FPS despite free RAM, load skill **`host-perf-triage`** (`skills/host-perf-triage/SKILL.md`).

- Gather live 2-second CPU/kernel deltas, handle counts, GPU renderer assignment, and orphaned shell command lines.
- **Only** terminate verified orphaned agent shells (confirming PID, start time, parent PID, and zero live children).
- **Never** blindly kill the user's IDE, browser, background daemons, or recorders — report those offenders with concrete telemetry and recommend the safe restart or fix.

## Related

- Skill `host-perf-triage` (`skills/host-perf-triage/SKILL.md`)
- `general/js-script-runner.md` — faster JS/TS script execution (`bun run`)
- `general/silent-test-shells.md` — silent headless execution and GUI test cleanup
