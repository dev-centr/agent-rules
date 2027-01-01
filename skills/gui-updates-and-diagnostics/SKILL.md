---
name: gui-updates-and-diagnostics
description: >-
  Use when creating, scaffolding, or updating any GUI application (desktop or
  mobile, Tauri, Electron, dui/dew, dlangui, Flutter, Iced, WPF, Avalonia,
  Go, or PyQt), adding a Settings screen or tab, implementing auto-update,
  Check for updates button, current version display, redacted debug info or
  Copy debug info clipboard action, Export debug dump, Open log file / Open
  logs folder links, rotating app logs, or daemon update handoff.
---

# GUI Updates & Diagnostics

Canonical detail: [general/gui-updates-and-diagnostics.md](../../general/gui-updates-and-diagnostics.md).

Whenever you create or substantially modify a GUI application, wire **auto-update** and **debugging diagnostics** directly into **Settings -> Updates & Diagnostics** using the shared reusable libraries instead of writing bespoke per-app code.

See [reference.md](reference.md) for package coordinates across every stack.

## Mandatory checklist for every GUI app

1. **Core library (`dev-centr/app-essentials`)**:
   - Initialize `AppEssentials` / `AppEssentialsManager` / `AppEssentialsController` at startup with single-source version metadata (skill `version-source`), build ID / commit SHA, toolkit name, and companion daemon status provider (if applicable).
   - Emit the rotating startup banner (`vX.Y.Z`, build ID, target triplet, install channel) into `<appId>.log`.
2. **Standardized 3-card Settings -> Updates & Diagnostics page**:
   - Mount inside Settings (dedicated Settings tab/section, or tray **Settings…** / **Updates & Diagnostics…** window for tray apps).
   - **Card 1 — Version & Updates**: current version (`vX.Y.Z`), build ID, install channel badge, status text, **Check for updates** button, **Install update & restart** (direct verified installs only) or native upgrade instructions / **View release** link, and **Check automatically on startup** toggle. Show that version on this Settings card. Do not put the current version in the window top bar, title bar, or header chip (`ux-defaults`).
   - **Card 2 — Debug Information**: redacted OS/arch, toolkit, channel/policy, daemon health, config dir summary, **Copy debug info** button, and **Export debug dump…** button.
   - **Card 3 — Application Logs**: active log file path + logs folder path, clickable **Open log file** and **Open logs folder** actions, and **Debug logging (verbose)** toggle.
3. **Update safety & handoff**:
   - Respect install channels (`winget`, `msstore`, `homebrew`, `package_manager`, `scoop`, `store`, `dev`) and `<APP>_UPDATE_POLICY`.
   - Verify SHA-256 checksums before applying updates; launch quit-first installers silently (`CREATE_NO_WINDOW` / `Config.suppressConsole` / `windowsHide: true`).
   - If the app drives a companion daemon, drain/handoff cleanly before binary swap (`app_essentials.handoff`).
4. **Release pipeline feed (`emit-update-feed`)**:
   - Emit canonical `latest.json` (`devcentr.update-feed/v1`) and `SHA256SUMS.txt` using `scripts/emit-update-feed.ps1` or `.mjs` from `app-essentials`.
5. **Config ownership & theme parity**:
   - Update `.devcentr/file-ownership.kdl` for config/log claims (`config-file-ownership`).
   - Verify light and dark modes keep all Updates & Diagnostics cards readable (`ux-defaults`, `view-conformance`).
6. **In-app changelog (What's new)**:
   - Pair Settings **Updates & Diagnostics** with a revisitable **What's new** changelog per skill `in-app-changelog` (`general/in-app-changelog.md`), baseline shown once on next launch after an update.
