---
name: cli-shims
description: >-
  Use when registering a CLI on PATH, adding an install folder to PATH,
  shared shim folder, canonical shim directory, osh-shim, .shim.kdl,
  SH-1, OpenShellOrg CLI Shims, ibex shim, pathman shim, NSIS PATH,
  Inno Setup PATH, WiX PATH, MSI PATH, installer PATH append, "why isn't
  this command on PATH", per-app PATH pollution, or packaging a CLI so
  users can invoke it from any shell.
---

# CLI shims

Public commands are registered through the OpenShellOrg **canonical shim directory**, not by appending a private install folder to `PATH`. Detail: `general/cli-shims.md`.

## Before writing an installer or PATH hook

Read the standard that matches the change:

- Registration and format: [CLI Shims](https://docs.opensh.org/open-shell-org/standard-cli-shims/) (`SH-n`). House pointer `general/cli-shims.md`.
- Conformance tests: [CLI Shims Conformance](https://docs.opensh.org/open-shell-org/certification-cli-shims/).
- Why extra `PATH` entries fail on Windows: skill `windows-path-safety` and https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/.

Do not copy those pages into the product repository. Cite `SH-n` in the change notes.

## Default

- Register each public command in the canonical shim directory for the install scope (user: `%USERPROFILE%\.local\bin` or `~/.local/bin`; machine: `%ProgramData%\osh\bin` or `/usr/local/bin`) and ensure BOTH the base shim directory and its `auto` subfolder (`<shim-dir>\auto` / `<shim-dir>/auto`) are placed at the **highest priority** (indices 0 and 1, base dir first) on `PATH` (`SH-1`, `SH-2`, `SH-17`).
- Do not invent a per-app, per-vendor, or per-package-manager shim directory, and do not append the application's private install folder to `PATH`.
- Raw `PATH` mutation is a legacy escape hatch only, never the default in Ibex, NSIS, Inno Setup, WiX, MSI, or ad-hoc install scripts (`SH-15`).
- Expose the canonical human command name. Version, architecture, and platform tags belong in the private target path (`SH-7`).

Windows Strict uses the signed `osh-shim.exe` dispatcher plus `<command>.shim.kdl` — not `.cmd` / `.bat` wrappers. Unix uses a symlink (or an `exec` wrapper) plus `.osh-shims/<command>.shim.kdl`. Check ownership before replacing a shim; uninstall only what you own.

When Ibex is available: `ibex shim add|remove|list|verify` and `ibex shim emit-template` for installer snippets. Run `ibex shim verify --strict` in CI before a release. For `PATH` health, overflow auto-shimming (`pathman extend sync|watch`), shim-aware command resolution (`pathman which`), and legacy cleanup on Windows, use `pathman` — never `setx`.

Shipping a product: also load skills `ship-app` and `package-formats`. Authoring the command itself: skill `openshell-cli`.

Creating or changing a `<command>.shim.kdl` source file in the product repo loads skill `config-file-ownership` and updates that repo's `.devcentr/file-ownership.sdl` in the same change. The installed copy under the shim directory is not a project claim.
