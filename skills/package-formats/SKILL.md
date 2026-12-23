---
name: package-formats
description: >-
  Use when choosing installer or package formats, "which package managers",
  "should we ship a snap", Snap, Flatpak, AppImage, MSI, MSIX, winget, .pkg,
  .dmg, Homebrew tap, brew formula, .deb, .rpm, nfpm, AUR, PKGBUILD, -bin
  package, Nix flake, nix run, container image, systemd unit, packaging a CLI,
  GUI app, library, service, daemon, SDK, or toolchain for release,
  "release in standard package formats", add install dir to PATH, CLI
  registration, or canonical shim directory.
---

# Package formats by software type

The explanation (defaults per type, and why) lives in general-knowledge. Read it before choosing formats:

- Published: https://docs.devcentr.org/general-knowledge/explanation/architecture/distribution-and-packaging/package-formats-by-software-type/
- Local clone: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/distribution-and-packaging/package-formats-by-software-type.adoc`

Architectures come from skill `release-targets`. CI wiring comes from skill `polyglot-ci`. Product features come from skill `ship-app`. Libraries: skill `library-registry-choice`. Deviate only with a reason recorded in the repo's changelog details.

## Agent rules

- Unless explicitly standalone-only, web-only, or internal-only, automatically wire appropriate OS package managers when releasing software:
  - **Desktop apps & CLIs:** automatically configure **both** **WinGet** (CI `winget-releaser@v2` + initial `microsoft/winget-pkgs` PR via `gh` on first release) and **Homebrew** (tap formula updated from `SHA256SUMS` in CI). Requesting WinGet or package-manager release automatically includes Homebrew; mentioning Homebrew automatically includes WinGet too.
  - **Libraries (nuanced):** publish first to the language's primary registry (skill `library-registry-choice`); also evaluate Linux (`.deb`/`.rpm`/AUR), macOS (Homebrew), and BSD packages when shipping native C/ABI libs, headers, SDKs, or CLI tools.
- Public CLI commands are registered in the FreeCLI canonical shim directory; packages and installers do not append a private install folder to `PATH`. Skill `cli-shims`; detail `general/cli-shims.md`.
- Publishing to winget-pkgs, Homebrew tap/core, AUR, or nixpkgs: submit initial WinGet PR automatically for shippable desktop/CLI releases (and curated upstream PRs when requested), validate manifests (`winget validate`), open the PR via `gh`, and return its fetched URL. A local manifest is not a submission. Org winget updates use `WINGET_TOKEN` (`secrets.WINGET_TOKEN` on public repos). Detail: `general/winget-submission.md`.
- Generate tap formulas, PKGBUILD, `.SRCINFO` and Nix sources from `SHA256SUMS` with scripts in `packaging/`. Do not hand-edit checksums.
- A missing tap-push token warns and documents the manual bump; it never fails the release.
- Never move a tag. If a release run fails after tagging, fix it and cut the next patch version.

Reference implementation: `dev-centr/envsafe` (`packaging/`, `.github/workflows/release.yml`, `flake.nix`) and `dev-centr/homebrew-tap`. For multi-org Homebrew tap setup, WinGet PR sweeps, and `pkgpublish` tracking, load skill `org-package-publishing` (`general/org-package-publishing.md`).
