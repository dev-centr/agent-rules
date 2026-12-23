=# App architecture

Canonical skill: `ship-app`.

Read this when you **scaffold, build, ship, package, or maintain** an application, CLI, TUI, library intended for publish, game client, or long-running service—for repositories the user owns. Skip it for pure infra/docs-only tasks with no product surface.

## Local source of truth

Consult and **adhere** to the Software Product Essentials framework in the local general-knowledge clone (do not reinvent shipping architecture from memory):

- **Hub:** `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/software-product-essentials.adoc`
- **Index:** `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/index.adoc`
- **Auxiliary features:** `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/auxiliary-features.adoc`
- **Delivery classes:** `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/classes/` (`desktop.adoc`, `web.adoc`, `mobile.adoc`)
- **Checklists:** `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/reference/app-essentials-checklist.adoc` and `auxiliary-features-checklist.adoc`

Deep dives in the same `explanation/architecture/` folder cover About/build info, automatic updates (Windows + macOS/Linux apply safety), distribution/installers, build pipeline, and diagnostics. Type-specific pages live under `explanation/architecture/types/` (libraries, gui-apps, cli, tui, games, services). How-tos include `windows-auto-updates.adoc` and `unix-auto-updates.adoc` (quit/replace, package timers, AppImage).

Published mirror (when online): `https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/software-product-essentials.html`

If the local clone is missing, clone `https://github.com/dev-centr/general-knowledge` to `$CODE_ROOT/github.com/dev-centr/general-knowledge` before inventing an alternate checklist.

## Obligations when building apps

- **App icon (blocking):** a new app gets a designed icon at scaffold time (skills `logo-svg-marks`, then `app-icon`; rule `general/app-icon.md`), wired into the exe resource, window and taskbar icon, Start-menu shortcut, installer, and web favicon. Add it to the project's shipping checklist as an unchecked item that only `node $AGENT_RULES_PATH/skills/app-icon/check-app-icon.mjs <repo>` (exit 0) plus the title-bar, taskbar and shortcut screenshots can check off. Take those screenshots under the GUI test-instance rules in skill `silent-test-shells` (`general/silent-test-shells.md`): one instance at a time, record the PID, and kill the whole process tree right after the capture. Do not tag, release or call 1.0 while it is unchecked.
- Treat **About / version + build id**, **Help**, **debug dump** (redacted), **update path**, **installer/package**, and **CI release pipeline** as core features—not polish—for the artifact types where the matrix marks them required or adapted.
- Copy the matching **delivery-class** auxiliary matrix (desktop / web / mobile) into the project plan; ship Band A before calling 1.0.
- On **Windows GUI apps**, plan MSI/MSIX or winget-friendly installers and auto-update (or Store/winget updates) before calling 1.0 done.
- For **every GUI app**, follow skill `gui-updates-and-diagnostics` (`general/gui-updates-and-diagnostics.md`): include rotating logs with startup banner, redacted **Copy debug info** + **Export debug dump…**, clickable log links, and the standardized 3-card Settings **Updates & Diagnostics** layout backed by `dev-centr/app-essentials`, `dlang-supplemental/dui`, and `dev-centr/configui-binders`.
- For **every end-user app** (desktop GUI, mobile, signed-in web app; adapted for TUIs), follow skill `in-app-changelog` (`general/in-app-changelog.md`): include a revisitable **What's new** in-app changelog (baseline: in Settings + shown once on next launch after update; curated `rustyfiles`-style cards, `Open this setting` buttons, and full release notes link; freedom to craft nicer app-native surfaces).
- Public CLI commands (including a GUI app that ships one) are registered in the FreeCLI canonical shim directory — not by appending a private install folder to `PATH`. Skill `cli-shims`; detail `general/cli-shims.md`.
- On **macOS/Linux GUI apps**, prefer Store/Sparkle/Homebrew or distro/Flatpak/AppImage; never overwrite a running binary—quit → replace → relaunch (or let the package manager stop/start).
- Stamp build metadata at CI/compile time; About, `--version`, crash headers, and updaters must share one version truth (skill `version-source`; detail `general/version-source.md`).
- Prefer platform-native distribution first; add in-app updaters when channels or UX require it.
- Follow type-specific pages instead of forcing GUI patterns onto libraries or services.
- For **all** web sites and apps (Web Band A, including marketing, landing, and docs sites), ship mandatory feature-detected **WebMCP** (`document.modelContext`) via skill `agent-operable-web-ui` (`reference/agent-operable-web-ui.adoc` and `how-to/add-agent-operable-web-ui.adoc` in `general-knowledge`): entry-point/navigation and declarative form tools on marketing/docs sites, and domain tools or a structured UI bridge with safety gates on interactive apps. Enforce **SolidJS v2.0+ (`solid-js >=2.0.0 <3`, `@solidjs/web >=2.0.0 <3`)** on all new SolidJS / SolidStart projects for `@ui-sdk/solid` compatibility.

## Relationship to other layers

- Documentation structure (Diátaxis, Antora) remains in `general/documentation.md`.
- Changelog/README expectations remain in `general/creator.md`.
- This layer is about **product architecture for shippable software**, not Dev-Centr app automation (`devcentr-agent-rules`).
