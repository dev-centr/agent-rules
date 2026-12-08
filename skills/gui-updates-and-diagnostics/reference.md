# GUI Updates & Diagnostics — Reusable Packages & Coordinates

## Core Engine (`dev-centr/app-essentials`)

Repository: `https://github.com/dev-centr/app-essentials`

- **D (`dui`, `dlangui`, Win32, headless daemons)**: DUB package `app-essentials` (`dub.sdl` at repo root; `WinHTTP` on Windows, silent curl fallback on POSIX, zero `libcurl.dll` dependency).
  - Modules: `app_essentials.manager`, `app_essentials.updater`, `app_essentials.logging`, `app_essentials.diagnostics`, `app_essentials.redaction`, `app_essentials.versioning`, `app_essentials.handoff`.
- **Rust (`Tauri v2`, `iced`)**: Cargo crate `app-essentials` (`packages/rust-core`, optional feature `tauri` providing `setup_app_essentials` + `app_essentials_*` Tauri commands).
- **TypeScript / Electron / Node**: npm `@devcentr/app-essentials` (`./core`, `./electron`, `./electron/preload`, `./tauri`; prebuilt `dist/` + CJS preload bridge for `pnpm` Git or registry installs).
- **Flutter / Dart**: `app_essentials` (`packages/flutter`) with `AppEssentialsController` and `UpdatesAndDiagnosticsSection` Material 3 widget (desktop + mobile store aware).
- **.NET 9 (WPF / Core)**: `DevCentr.AppEssentials.Core` and `DevCentr.AppEssentials.Wpf` (`UpdatesDiagnosticsView` UserControl under `packages/dotnet/`).
- **Go (`systray` / `walk`)**: `github.com/dev-centr/app-essentials/packages/go/appessentials`.
- **Python (`PyQt5`)**: `devcentr-app-essentials` (`packages/python`, `UpdatesDiagnosticsWidget` under `devcentr_app_essentials.qt_panel`).

## UI Binders

- **D `dui` / `dew`**:
  - `dlang-supplemental/dui`: `dui.updates_diagnostics` (`UpdatesDiagnosticsSection`, `UpdatesDiagnosticsModel`, `UpdatesDiagnosticsActions`).
  - `dev-centr/configui-binders` (`configui-dui`): `configui.dui.updates_diagnostics.buildAppEssentialsSection`.
- **D `dlangui`**:
  - `dev-centr/configui-binders` (`configui-dlangui`): `configui.dlangui.updates_diagnostics.buildDlanguiUpdatesDiagnosticsTab`.
- **Web / Solid / React / Plain Electron DOM**:
  - `dev-centr/configui-binders` (`@dev-centr/configui-web`):
    - `@dev-centr/configui-web/solid/updates` (`UpdatesDiagnosticsPanel` — compatible with Solid 1.9 and 2.0)
    - `@dev-centr/configui-web/dom` (`mountUpdatesDiagnosticsPanel` — zero-framework Electron/HTML)
    - `@dev-centr/configui-web/react` (`createReactUpdatesDiagnosticsPanel` — React 18+)

## Standard Policy Environment Variables

- `<UPPER_APP_ID>_UPDATE_POLICY` or `DEVCENTR_UPDATE_POLICY`: `auto` | `notify_only` | `disabled`
- `<UPPER_APP_ID>_DISABLE_AUTO_UPDATE`: `1` | `true`
- `DEVCENTR_INSTALL_CHANNEL`: test override (`direct` | `winget` | `msstore` | `homebrew` | `package_manager` | `scoop` | `cargo` | `npm` | `dev`)
