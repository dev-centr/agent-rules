# GUI updates and diagnostics standard

Every GUI application (desktop or mobile) ships built-in debugging capabilities and a standardized **Settings -> Updates & Diagnostics** page or section from the first working scaffold.

Canonical skill: `gui-updates-and-diagnostics`. Product architecture context: `general-knowledge` (`explanation/architecture/types/gui-apps.adoc`, `explanation/architecture/automatic-updates.adoc`, and `explanation/architecture/diagnostics-and-support.adoc`).

## Reuse shared libraries first

Do not re-implement bespoke updaters, rotating log files, or ad-hoc debug dumps per app:

- **Core engine (`dev-centr/app-essentials`)**: channel detection, `<APP>_UPDATE_POLICY` enforcement, canonical `latest.json` (`devcentr.update-feed/v1`) + legacy object map + GitHub Releases + `SHA256SUMS.txt` fallback, SHA-256 verification before staging, silent quit-first PID-wait apply, companion daemon drain/handoff helpers, rotating logs with startup banner, secret redaction, external log/folder opener, and clipboard copy.
  - D: DUB `app-essentials` (`WinHTTP` on Windows — no `libcurl.dll` runtime dependency)
  - Rust / Tauri v2: Cargo `app-essentials` (with optional `tauri` feature & ready-made commands)
  - Electron / TypeScript / Node: npm `@devcentr/app-essentials` (`./core`, `./electron`, `./electron/preload`, `./tauri`)
  - Flutter / .NET 9 / Go / Python: matching packages under `packages/{flutter,dotnet,go,python}`
- **UI binders**:
  - `dlang-supplemental/dui`: `dui.updates_diagnostics` (`UpdatesDiagnosticsSection`)
  - `dev-centr/configui-binders`: `configui-dui` (`buildAppEssentialsSection`), `configui-dlangui` (`buildDlanguiUpdatesDiagnosticsTab`), and `@devcentr/configui-web` (`./solid/updates`, `./dom`, `./react`)
- **CI release feed scripts**: `scripts/emit-update-feed.ps1` and `scripts/emit-update-feed.mjs` emit `latest.json` and `SHA256SUMS.txt` in release workflows.

## Standardized Settings -> Updates & Diagnostics layout

Mount the view directly inside the app's **Settings** surface (as an **Updates & Diagnostics** tab/section; tray-only apps expose it via **Settings…** / **Updates & Diagnostics…**) with three clear cards:

### 1. Version & Updates

- Current version (`vX.Y.Z`), build ID / commit SHA, and install channel badge (`direct`, `winget`, `msstore`, `homebrew`, `package_manager`, `scoop`, `store`, `dev`). Show the current version on this Settings card. Do not put it in the window top bar, title bar, or header chip (`general/ux-defaults.md`).
- Live status line (idle, checking, up to date, update available, externally managed, disabled by policy, error) plus download progress or native upgrade command when externally managed
- **Check for updates** button (always present)
- **Install update & restart** button when `canApply` is true (verified SHA-256 direct install), or **View release** / Store link when externally managed
- **Check for updates automatically on startup** toggle

### 2. Debug Information

- Structured, redacted summary: OS / arch, UI toolkit, install channel & update policy, companion daemon / IPC health (`standalone` if none), config dir, and app-specific diagnostic fields
- **Copy debug info** button copying the Markdown diagnostics report to the clipboard with confirmation feedback
- **Export debug dump…** button writing a timestamped redacted report under `<logsDir>/dumps/`

### 3. Application Logs

- Visible active log file path (`<logsDir>/<appId>.log`) and logs directory path
- Clickable **Open log file** and **Open logs folder** buttons/links (silent launch, zero console flash)
- **Debug logging (verbose)** toggle elevating log threshold from `INFO` to `DEBUG` immediately

## Mandatory diagnostics & update safety rules

- **Startup banner**: every launch writes a version/build/target/channel header to the rotating log file.
- **Strict redaction**: strip tokens (`ghp_`, `github_pat_`, `sk-`), `Bearer`/`Basic` auth headers, URL credentials, and secret-named config keys before displaying, copying, or exporting dumps or logs.
- **Install-channel awareness**: never self-replace binaries installed via Microsoft Store, `winget`, Homebrew, Scoop, distro package managers, or `dev` build trees; surface the native upgrade instruction or Store URL instead.
- **Enterprise policy opt-out**: honor `<UPPER_APP_ID>_UPDATE_POLICY` and `DEVCENTR_UPDATE_POLICY` (`disabled` | `notify_only` | `auto`).
- **Silent helper execution**: child processes (`powershell.exe`, clipboard helpers, external openers, daemon handoff scripts) always run headlessly (`CREATE_NO_WINDOW` / `Config.suppressConsole` / `windowsHide: true`).
- **Daemon handoff**: apps backed by a resident daemon/service drain/checkpoint active sessions cleanly before swapping the daemon binary (`app_essentials.handoff`).
- **Light & dark modes**: diagnostics cards and controls must remain legible in both light and dark themes (`ux-defaults`).
- **In-app changelog pairing**: pair Settings **Updates & Diagnostics** with a revisitable **What's new** in-app changelog (shown once on next launch after update, with curated cards, `Open this setting` links, and a link to full release notes) per skill `in-app-changelog` (`general/in-app-changelog.md`).
