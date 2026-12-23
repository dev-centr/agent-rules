# App icon (required for every new app)

Binding rule. Skill: `app-icon` (`skills/app-icon/SKILL.md`). Design craft: skill `logo-svg-marks`. Shipping gate: skill `ship-app`.

The user should never have to ask for an icon after the fact. An app without its own icon shows the generic Windows or desktop icon in Explorer, the taskbar, shortcuts and the installer, and it reads as unfinished.

## When this applies

An agent creates or scaffolds any of these:

- a GUI app (desktop, mobile, Electron or Tauri shell);
- a CLI or TUI that ships an executable;
- a tray app, background service or daemon that has an executable;
- an installer or package (MSI, MSIX, Inno Setup, NSIS, dmg, AppImage, Flatpak);
- a web app or site (favicon and manifest icons).

Libraries, docs-only repos and scripts have no app artifact and skip this rule. A library that later gains an executable, installer or demo site is an app from that change on.

An existing app that has no icon gets one in the next change that touches it, in that same change.

## Rules

1. **Design the icon up front.** At scaffold time, before the first build, release workflow or installer is written, run skill `logo-svg-marks` (design subagent, first pass) to produce `*-glyph.svg`, `*-mark.svg` and `*-glyph-mono.svg` in `assets/icons/`. Do not start with a placeholder and plan to replace it.
2. **Never stop the build over a missing icon, and never ask the user to supply one.** Design it. This replaces the older "missing icon: stop and ask" habit.
3. **Wire it into every surface the app has.** Not just the file on disk.

| Surface | What to wire |
| --- | --- |
| Windows executable | Multi-size `.ico` (16, 24, 32, 48, 64, 128, 256 px) compiled into the exe as resource ID 1 (`.rc` + `.res`, or the toolchain's own icon setting). Console-only CLIs get it too, so Explorer and shortcuts show it. |
| Window and taskbar | The running window sets its title-bar and taskbar icon (for example `WM_SETICON`, `glfwSetWindowIcon`, Tauri or Electron window icon). The exe resource alone is not enough for toolkits that register their own window class. |
| Start-menu shortcut | The shortcut shows the app icon (it points at the exe icon or the installed `.ico`). |
| Installer and package | The installer's own icon, the Add or remove programs icon, and the package logo (WiX `Icon` and `ARPPRODUCTICON`, Inno `SetupIconFile` and `UninstallDisplayIcon`, NSIS `MUI_ICON`, MSIX `Square44x44Logo` and `Square150x150Logo`). |
| macOS and Linux | `.icns` in the bundle with `CFBundleIconFile`; PNG sizes under hicolor and `Icon=` in the `.desktop` file. |
| Web app or site | `favicon.ico`, an SVG icon, `apple-touch-icon`, `<link rel="icon">` tags and `icons` in the web manifest. |
| Mobile | Launcher and adaptive icons for each platform. |

4. **Keep it reproducible.** Commit a script that rebuilds the `.ico` and resource from the SVGs (for example `tools/make-icon.ps1`). Use the tile-less glyph for the 16 and 24 px frames so they stay readable.
5. **Prove it.** For a GUI, save a screenshot showing the title bar and taskbar icon. For an installer, show the Start-menu shortcut and the installer window. Describe what you saw in the hand-off. Launching the app for these screenshots follows the GUI test-instance rules in `general/silent-test-shells.md`: one instance at a time, record the PID, and kill the whole process tree right after the capture in `try`/`finally`, so no test window is left on the user's desktop.

## Shipping gate

The app is not done, and must not be tagged, released or called 1.0, while any applicable surface lacks its icon. Run:

```
node $AGENT_RULES_PATH/skills/app-icon/check-app-icon.mjs <repo>
```

A non-zero exit fails the shipping checklist in skill `ship-app`. The script checks files only; the screenshot in rule 5 covers the rest.

## Related

- Skill `logo-svg-marks` (design), `github-profile-assets` (org marks), `ship-app` (checklist), `gui-updates-and-diagnostics`, `in-app-changelog`.
