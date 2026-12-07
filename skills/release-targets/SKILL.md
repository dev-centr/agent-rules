---
name: release-targets
description: >-
  Use when choosing release architectures, build/release target patterns,
  common/desktop/lab/omnibus/all matrices, common/2026, default 2025,
  win/lin/mac/freebsd x64 x86 arm64 defaults, desktop installers and packages,
  release target patterns, patterns.sdl, ISA catalog, or which triplets to ship
  on a GitHub Release.
---

# Release target patterns

Which package formats to build per software type: skill `package-formats` (explanation: https://docs.devcentr.org/general-knowledge/explanation/architecture/distribution-and-packaging/package-formats-by-software-type/).

Read [patterns.sdl](patterns.sdl) and [../../general/release-target-patterns.md](../../general/release-target-patterns.md).

Changing `patterns.sdl` loads skill `config-file-ownership`. The claim lives in this repo's `.devcentr/file-ownership.sdl`. Update that claim if the path or the role sentence changes.
Docs: https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/release-target-patterns.html

## Do this

1. Resolve the pattern name:
   - Bare (`common`, `desktop`, …) → `current_year` block in `patterns.sdl`.
   - Dated (`common/2026`, “lab 2025”) → that `year` block only.
   - Unspecified → **`common`** (alias **`default`**) for CLIs/services; **`desktop`** for GUI/desktop apps.
2. For **`desktop`** apps, ship **installers/packages** (not just raw binaries) across all valid targets unless otherwise restricted or invalid for the app:
   - **Windows:** `windows-x64` and `windows-arm64` (32-bit Windows `x86` is heritage only).
   - **macOS:** `.dmg` / `.pkg` built on GitHub-hosted runners for all major architectures whose runners still work (e.g., `macos-arm64` on `macos-15`, plus `macos-x64` on `macos-15-intel` only while that label works). Consult skill `deprecation-db` — never schedule retired labels (`macos-13`, `macos-14`, …).
   - **Linux:** `.deb`, `.rpm`, AppImage / archive for `linux-x64`, `linux-arm64`, and `linux-x86` (when toolchain/deps support 32-bit x86).
   - **FreeBSD:** `.pkg` / archive for `freebsd-x64`, `freebsd-arm64`, and `freebsd-x86` (via Cirrus, FreeBSD VM runner action, self-hosted, or cross-compile).
3. Apply the **platform-restriction carve-out**: if the app only runs on or makes sense on specific platforms (e.g., a companion tool for software restricted to Windows and macOS), omit the invalid platforms and document why in the README or changelog.
4. Expand `triplets` from the pattern. Map each to `github_runs_on` when generating CI (skill `polyglot-ci`).
5. Empty `github_runs_on` → Cirrus / `vmactions/freebsd-vm` / self-hosted / cross-compile; document “untested on kernel” if cross-only.
6. **`omnibus` / `all`**: confirm with the user — it is deliberately unusual.
7. After changing `patterns.sdl`, update the published docs page in `dev-centr/general-knowledge` in the same effort when practical.

## Do not

- Schedule retired macOS runners (`macos-13`, `macos-14`, or any label skill `deprecation-db` marks retired).
- Ship only raw zips/binaries for `desktop` apps without native installers/packages.
- Silently replace a dated citation (`common/2025`) with living `common`.
- Drop `windows-arm64` or `linux-arm64` from `common` without bumping `current_year` and freezing the old year block.
- Silently drop valid `desktop` OS/arch targets without documenting the platform or toolchain restriction.

## Related

- Skill `polyglot-ci` — workflow YAML + runner notes
- Skill `deprecation-db` — retired runner labels + official press links
- Skill `package-formats` — installer and package formats per OS
- Skill `tag-release` — SemVer tags for the release that carries these slices
- Skill `ship-app` — installers / About still required
