---
name: app-icon
description: >-
  Use when an agent creates, scaffolds or initializes a new app: "new app",
  "scaffold app", "create an app", "new GUI", "new CLI", "new tray app",
  "new installer", "installer", MSI, MSIX, Inno Setup, NSIS, WiX; app icon, exe
  icon, .ico, .icns, .rc, .res, resource file, taskbar icon, window icon,
  title-bar icon, Start-menu shortcut icon, favicon, web manifest icons,
  "no icon", "missing icon", "generic icon", "default icon", "add an icon";
  before calling a new app done, tagging or releasing it.
---

# App icon

Every new app gets its own icon, designed up front and wired into every surface. The user must never have to ask for it afterwards. Binding rule: `general/app-icon.md`.

## When

- Scaffolding any GUI, CLI or TUI with an executable, tray app, service with an exe, installer or package, or web app.
- Touching an existing app that still shows the generic icon.
- Before tagging, releasing or calling an app 1.0 (the gate below).

Libraries, docs-only repos and scripts skip this skill.

## Steps

1. **Design first.** Load `logo-svg-marks` and run its design subagent in the scaffold run, before the first build. Output: `assets/icons/<app>-glyph.svg`, `<app>-mark.svg`, `<app>-glyph-mono.svg`. Do not stop to ask the user for an icon and do not ship a placeholder.
2. **Make the `.ico`.** Render PNGs at 16, 24, 32, 48, 64, 128 and 256 px (Inkscape), using the tile-less glyph for 16 and 24 px and the tile mark from 32 px up, then combine them (ImageMagick: `magick 16.png ... 256.png app.ico`). Keep the steps in a committed script such as `tools/make-icon.ps1`.
3. **Compile it into the exe.** Windows: `app.rc` with `1 ICON "app.ico"` (and `GLFW_ICON ICON "app.ico"` for GLFW windows), compile with the Windows SDK `rc.exe`, and link the `.res` (D: `sourceFiles "assets/icons/app.res" platform="windows"` in each executable configuration; Rust: `winresource`; .NET: `<ApplicationIcon>`; Tauri and Electron: the icon setting). Commit the `.res` or build it in a pre-build step.
4. **Set the window icon at runtime** for GUIs: load resource 1 with `LoadImageW` and send `WM_SETICON` (big and small), or the toolkit's own call.
5. **Installer, shortcut and package.** Give the installer, uninstall entry and Start-menu shortcut the icon; for MSIX add the logo assets. macOS `.icns` and Linux hicolor PNGs with `Icon=` when those targets exist.
6. **Web apps.** `favicon.ico`, SVG icon, `apple-touch-icon`, `<link rel="icon">`, manifest `icons`.
7. **Run the gate** (below) and take the screenshots: title bar and taskbar for a GUI, Start-menu shortcut and installer window for an installer. Report what you saw. Launch the app for those screenshots under the GUI test-instance rules in skill `silent-test-shells` (`general/silent-test-shells.md`): one instance at a time, record the PID, and kill the whole process tree right after the capture in `try`/`finally`.

## Gate

```
node $AGENT_RULES_PATH/skills/app-icon/check-app-icon.mjs <repo>
```

It prints PASS, FAIL, WARN and SKIP per surface and exits 1 on any FAIL (missing logo SVG family, an `.ico` without 16/32/48/256 px frames, no exe icon resource, an installer or `.desktop` or `Info.plist` without an icon, a web app without a favicon). It skips libraries. The `ship-app` shipping checklist stays unchecked while it fails. A WARN about window-icon code is not a pass for a GUI: confirm with the screenshot.

## Anti-patterns

- Scaffolding the app first and adding "an icon later".
- A placeholder or free-library icon left in the shipped app.
- Icon on disk but not compiled into the exe, or exe resource without the runtime window icon on toolkits that register their own window class.
- Only a 32 px or 256 px frame in the `.ico`.
- Asking the user to supply the icon.
