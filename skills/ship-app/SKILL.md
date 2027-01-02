---
name: ship-app
description: >-
  Use when scaffolding (new app, scaffold app), building, shipping, packaging, or maintaining an
  application, GUI, CLI, TUI, library, game client, or service; login,
  password reset, forgot password; Software
  Product Essentials; About dialog; Help; debug dump; auto-update; installer;
  MSI; MSIX; winget; add to PATH; CLI registration; canonical shim; CI release
  pipeline; calling 1.0 done.
---

# Ship an application

Read [reference.md](reference.md), then adhere to local Software Product Essentials — do not invent shipping architecture from memory.

If `$CODE_ROOT/github.com/dev-centr/general-knowledge` is missing, clone `https://github.com/dev-centr/general-knowledge` there before improvising a checklist.

When the product is a **publishable library** (or depends on an owned/unpublished library), also load skill `library-registry-choice` before locking dependency metadata.

**Language:** libraries, runtimes, frameworks and CLIs use the org's primary language from its design docs (for example D for FreeCLI and dlang-supplemental). If the design docs do not settle it, ask the human. Never default to TypeScript. The SolidStart/pnpm web stack from skill `bootstrap-org` applies only to sites, docs and web apps.

## Local source of truth

- Hub: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/software-product-essentials.adoc`
- Index, auxiliary features, delivery classes (`classes/desktop.adoc`, `web.adoc`, `mobile.adoc`), and checklists live in the same `explanation/architecture/` tree
- Type pages: `explanation/architecture/types/` (libraries, gui-apps, cli, tui, games, services)
- How-tos: `windows-auto-updates.adoc`, `unix-auto-updates.adoc`
- Interactive CentrMark checklists: `examples/product-essentials/` → project `.devcentr/checklists/` with progress in `.cmk.checks/`
- Published: https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/software-product-essentials.html

## Core (not polish)

Treat these as required or adapted per the delivery-class matrix **before** calling 1.0:

- About / version + build id
- Help
- In-app changelog (What's new — revisitable; skill `in-app-changelog`)
- Debug dump (redacted)
- Update path
- Installer / package
- **App icon (blocking):** a designed logo wired into the exe resource, window and taskbar, Start-menu shortcut, installer, and web favicon. Skill `app-icon`; `node $AGENT_RULES_PATH/skills/app-icon/check-app-icon.mjs <repo>` must pass. The shipping checklist fails, and the app is not tagged, released or called 1.0, while it does not.
- **Single-instance design & exact-version scoping:** During initial app design and scaffolding, always explicitly decide whether the app should be a singleton or multi-instance. If it is a singleton, scope its single-instance lock (mutex, window class / lookup key, lockfile, Tauri single-instance id) to its **exact version string** so different versions can run side by side for comparison while re-launching the same exact version brings its window forward with foreground activation and pulse glow (`general/ux-defaults.md`).
- CI release pipeline (current action majors per `general/github-actions-versions.md`; `.github/dependabot.yml` for github-actions, grouped, monthly; split fast artifact-free CI from tag/`workflow_dispatch` packaging, and set `retention-days` on every upload — `general/ci-artifact-retention.md`, skill `polyglot-ci`)

Copy the matching **delivery-class** auxiliary matrix (desktop / web / mobile) into the project plan; ship Band A first.

Windows GUI: plan MSI/MSIX or winget-friendly installers and auto-update (or Store/winget) before 1.0. Unix GUI: Store/Sparkle/Homebrew or distro/Flatpak/AppImage; never overwrite a running binary — quit -> replace -> relaunch. All GUI apps also load skill `gui-updates-and-diagnostics` (`general/gui-updates-and-diagnostics.md`) so the Settings **Updates & Diagnostics** 3-card layout, redacted debug copy/dump, rotating logs with startup banner, and channel-aware auto-update are wired via `dev-centr/app-essentials`, `dlang-supplemental/dui`, and `dev-centr/configui-binders`.

Package format defaults per artifact type (CLI, GUI, library, service, SDK), with reasons — plus automatic **WinGet <-> Homebrew** pairing, WinGet CI + initial `gh` PR submission, and the nuanced library OS-packaging rule: skill `package-formats` (`general/winget-submission.md`, explanation: https://docs.devcentr.org/general-knowledge/explanation/architecture/distribution-and-packaging/package-formats-by-software-type/). Inside the owned org-umbrella (`general/org-umbrella.md`), build app installers with **Ibex** (`dev-centr/ibex-install-builder`, `installer.kdl`).

**CLI registration:** installers and packages that expose a public command register it in the FreeCLI canonical shim directory. They do not append the application's private install folder to `PATH`. Raw `PATH` mutation is a legacy escape hatch only. Skill `cli-shims`; detail `general/cli-shims.md`.

**Config files:** if the app reads or writes config files or config keys, load skill `config-file-ownership` when you create them and when you change them later. Update `.devcentr/file-ownership.kdl` in the same change. Do not keep a second list.

Stamp build metadata at CI/compile time. About, `--version`, crash headers, and updaters share one version truth (skill `version-source`; detail `general/version-source.md`). Prefer platform-native distribution first; add in-app updaters when the channel needs them. Follow type pages instead of forcing GUI patterns onto libraries or services.

CLI and TUI apps: load skill `freecli-cli` before writing the command, and skill `cli-shims` when the installer or package must put the command on `PATH`. Help is an authored `help.kdl` rendered by prohelp. A new D command uses prohelp-cli and arsd.cli. A service that can run more than once also loads skill `service-manager`. A singleton does not use that id space.

**Login:** a password, passphrase, or PIN is unfinished until the sign-in surface can reset it. That surface may be a website, an app screen, or a CLI command. Provider-only sign-in with no local password does not add a password reset. Detail: `general/login-reset.md`.

Functional shipping notes: skill `owned-changelog`. Revisitable in-app What's new changelog: skill `in-app-changelog` (`general/in-app-changelog.md`, `explanation/architecture/in-app-changelog.adoc` in `general-knowledge`). Version tags: skill `tag-release`. Docs hub: skill `antora-org-site`.

Public web apps and sites: load skill `web-crawlability`. Content-first routes need meaningful raw HTML, generated sitemap/robots artifacts, and Schema.org JSON-LD that matches the visible page. Hydration and transitions remain client enhancements.

All web sites and apps (Web Band A): load skill `agent-operable-web-ui` to ship mandatory feature-detected WebMCP (`document.modelContext`)—entry-point/navigation and declarative form tools on marketing, landing, and docs sites, plus domain tools or a structured UI bridge (e.g. Vercel UI SDK / shadcn UI SDK, beta reference) on interactive apps, with `allow` safety gates and server authz intact. SolidJS / SolidStart web projects MUST target **SolidJS v2.0+ (`solid-js >=2.0.0 <3`, `@solidjs/web >=2.0.0 <3`)** for `@ui-sdk/solid` compatibility (never Solid 1.x).

**App icon (required, new apps):** design the icon at scaffold time, before the first build, and never ask the user for it later. Load skill **`logo-svg-marks` on the first brand pass** (Opus design subagent; glyph + tile + mono; no parent-authored placeholder SVG), then skill **`app-icon`** to wire it into every surface and run its gate. Rule: `general/app-icon.md`.
