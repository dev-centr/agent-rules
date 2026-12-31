# Windows PATH truncation safety check

<!---
Portable mandatory rule for Windows AI coding harnesses (both third-party hosts
and DevCentr-owned runtimes). Canonical explanation:
https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/
--->

## Rule

On Windows (`ENVIRONMENT = windows`), checking for Windows `PATH` truncation is **mandatory at the start of every session / conversation** — not only after a CLI fails.

Windows Explorer and legacy launchers silently truncate `PATH` or drop the entire `User` `PATH` when the expanded value exceeds ~2,047 characters. Because AI harnesses inherit the parent launcher's environment block, agents routinely conclude installed CLIs (`uv`, `pnpm`, `dub`, `rg`, `nu`, `git-ai`, etc.) are missing and enter broken reinstall or fallback loops.

Canonical reference article: https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/

## Session start vs. conversation start (third-party harnesses)

Inside third-party harnesses (Cursor, Antigravity, Claude Code, Codex, Windsurf), an agent generally **cannot tell whether a new chat shares an already-checked host process or started a fresh one** — and several harnesses spawn a new shell subprocess on every command so in-shell `$env:Path` edits do not persist across calls.

Follow this contract on Windows:

1. **Treat every new conversation as a session boundary.** On the first shell command of a conversation (or via a native `SessionStart` hook when the harness runs it in the same inherited environment), compare process `$env:Path` against expanded Registry `Machine` + `User` `PATH` (skill `windows-path-safety`).
2. **If the overflow shim is already installed** (User `PATH` index 0 is `%USERPROFILE%\.local\bin` and index 1 is `%USERPROFILE%\.local\bin\auto`; `pathman` installs this), record `WINDOWS_PATH_TRUNCATION = ok` under `## Shared (all harnesses on this machine)` in `$CODE_ROOT/harness.md` and **stay completely silent in chat** (do not emit an `ℹ️` note or mention `PATH` length, truncation risk, or `pathman`). A long Registry `PATH` is expected. If entries are still missing from the process, refresh `$env:Path` from Registry so commands work, and stay silent.
3. **If that shim layout is missing and Registry `PATH` is over 2,047 characters or entries are dropped,** tell the user once to install `pathman` (it includes the path shim) and link https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/. Refresh process `PATH` when entries are dropped. Record `WINDOWS_PATH_TRUNCATION = detected (...)`.
4. **Never conclude a CLI is missing or re-install a tool** before verifying against expanded Registry `Machine` + `User` `PATH`.

## Owned / native harness requirement (DevCentr Harness)

Any agent harness we own and build (including `dev-centr/harness`) must enforce this check **natively on process launch / harness run** rather than relying on LLM prompts:

1. **Detect on launch:** Read `HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment\Path` and `HKCU\Environment\Path` directly from the Windows Registry, expand `REG_EXPAND_SZ` references, and compare against the inherited process `PATH`.
2. **Automatically repair:** When entries from Registry are missing from process `PATH`, merge and deduplicate `Machine` + `User` + any process-only additions and update the harness process's own `PATH` so every spawned tool and subshell inherits the full `PATH`.
3. **Report visibly in the UI (and `stderr` on CLI runs):**
   - When repaired: display a visible alert in the app interface stating that Windows truncated `PATH` and the harness automatically repaired it for this process (with dropped-entry counts / details) and linking to https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/.
   - When the check or repair fails: display an error alert in the app interface explaining the failure and linking to the same reference article.
   - Do **not** hide the auto-fix silently: surfacing the defect helps developers trim their Registry `PATH` and keeps visibility on the Windows Explorer 2,047-character bug.

## Related

- Skill **`windows-path-safety`** (`skills/windows-path-safety/SKILL.md`)
- `general/windows.md`
- `general/harness.md`
- Reference article: https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/
- Long-term fix when shipping CLIs: register them in the canonical shim directory instead of appending private install folders to `PATH` — `general/cli-shims.md` (skill `cli-shims`)
