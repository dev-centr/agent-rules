# CLI shims

CLIs we ship, and apps that expose a public command, register that command through the **OpenShellOrg CLI Shims standard**: https://docs.opensh.org/open-shell-org/standard-cli-shims/
(source: https://github.com/openshellorg/docs/blob/main/docs/modules/ROOT/pages/standard-cli-shims.adoc).
Conformance: https://docs.opensh.org/open-shell-org/certification-cli-shims/
(source: https://github.com/openshellorg/docs/blob/main/docs/modules/ROOT/pages/certification-cli-shims.adoc).

The standard is canonical. Do not copy it here. Read it when writing an installer, package, or `PATH` hook, or when a shipped command is not found on `PATH`.

## Default

- Do **not** append an application's private install folder to `PATH` solely to expose public CLI executables (`SH-1`).
- Register each public command in the **canonical shim directory** for the install scope, and ensure BOTH the canonical shim directory and its `auto` subfolder (`<shim-dir>\auto` / `<shim-dir>/auto`) are present at the **highest priority** (positions 0 and 1, base dir before `auto`, each at most once) on that scope's `PATH` so they never get truncated or omitted (`SH-1`, `SH-17`).
- Do **not** invent a per-vendor or per-package-manager shim directory (`SH-2`).
- Raw `PATH` mutation (appending a private `bin\` or install directory) is an explicit **legacy escape hatch** only — never the default in installers or package scripts we write (`SH-15`).
- Expose the canonical human command name (for example `rundock`, never `rundock-v1.2.3-windows-amd64`) (`SH-7`).

| Scope | Windows (top of `PATH`) | Unix (Linux / macOS, top of `PATH`) |
| --- | --- | --- |
| User (default, no elevation) | `%USERPROFILE%\.local\bin`, then `%USERPROFILE%\.local\bin\auto` | `$XDG_BIN_HOME` (or `~/.local/bin`), then `<base>/auto` |
| Machine (elevated / system-wide) | `%ProgramData%\osh\bin`, then `%ProgramData%\osh\bin\auto` | `/usr/local/bin`, then `/usr/local/bin/auto` |

These are the standard's documented locations, not workstation-specific paths. If a machine differs, record that fact in `$CODE_ROOT/machine.md`.

## Implementation (short)

- Windows Strict: deploy the same immutable Authenticode-signed dispatcher (`osh-shim.exe`) as `<command>.exe`, plus a sibling `<command>.shim.kdl` manifest; spawn the real target by absolute path so sibling DLLs load without adding the private directory to `PATH` (`SH-3`, `SH-6`). Do not use `.cmd` / `.bat` wrappers for Strict conformance (`SH-5`).
- Unix: an atomic symlink `<shim-dir>/<command> -> <real-target>` plus `.osh-shims/<command>.shim.kdl` (`SH-4`). A POSIX `exec` wrapper is allowed when fixed arguments or environment setup are required.
- Inspect ownership before replacing a shim; refuse silent clobbering of a different `owner` or `package` (`SH-11`). On uninstall, remove only shims you own and leave no stale `PATH` entries (`SH-12`).
- Preserve the caller's working directory, stdio, TTY, environment, raw arguments, and the target's exact exit code (`SH-8`–`SH-10`).

Cite requirement ids (`SH-n`) in reviews and issues.

## Tools

- Installer builders (DevCentr **Ibex**, `msi-generator`, Inno Setup templates, NSIS headers, WiX, and ad-hoc install scripts) default to shim registration. Ibex: `ibex shim add`, `remove`, `list`, `verify`, and `emit-template`. Run `ibex shim verify --strict` in CI before a release (`SH-16`).
- **pathman** (`dev-centr/pathman`) is the Windows `PATH` editor, health tool, and overflow shim extender (`pathman extend sync|watch|add|remove|list|conflicts`, `pathman which|where`). It auto-imports binaries from overflowed `PATH` directories (or explicitly extended directories) into `<shim-dir>\auto` with precedence-preserving deduplication (`SH-13`, `SH-14`, `SH-17`). Do not use `setx` to edit `PATH`.

## Related

- Skill `cli-shims`. Stack index: `general/openshell-cli.md`.
- Skills `ship-app`, `package-formats`, and `openshell-cli`.
- Why per-app `PATH` entries fail on Windows: `general/windows-path-safety.md` and https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/
