---
name: polyglot-ci
description: >-
  Use when generating GitHub Actions CI/CD, release.yml, workflow matrix,
  win/mac/lin/BSD, x64, arm64, macos-15, macos-14, macos-13, ubuntu-24.04-arm,
  windows-11-arm, cosmocc, APE, binary-tailor, polyglot pack, GitHub Intel Mac
  runners, action versions (@v4 / @v5 bumps), Node 20 deprecation warning,
  dependabot.yml, upload-artifact, retention-days, artifact storage, or
  removing retired runners from workflows.
---

# Polyglot CI matrix

House release matrix for owned apps and CLIs. Expand **named patterns** from skill `release-targets` (`patterns.sdl`) — default **`common`** / GUI **`desktop`**. Detail: [workflow.yml](workflow.yml), [matrix.md](matrix.md), [dependabot.yml](dependabot.yml). Artifact policy: `general/ci-artifact-retention.md`. **Retired runners:** skill `deprecation-db` + `catalogs/deprecations/`. Docs: https://docs.devcentr.org/general-knowledge/latest/how-to/polyglot-ci.html · https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/release-target-patterns.html

## Do this

1. Resolve the release-target pattern (`common`, `desktop`, `lab`, dated `common/2026`, …) via skill `release-targets`.
2. **Load skill `deprecation-db`** and reject any `runs-on` / matrix `os` the catalog marks `retired` (or past `retired_on`). Use catalog replacements and cite the `press` URL when migrating. Never copy a dead label from an old workflow or from memory.
3. Copy [workflow.yml](workflow.yml) to `.github/workflows/release.yml` (or merge the `matrix.include` into an existing workflow) so it matches that pattern’s triplets. Trigger release packaging on `v*` tags and `workflow_dispatch` only — not on routine `push` / `pull_request`. Keep a separate artifact-free `ci.yml` (lint, typecheck, unit tests, encoding guard) on pushes and PRs, with `concurrency` / `cancel-in-progress: true`.
4. Replace the `Build` step with the compiler of the project's own language (from the org design docs; never assume pnpm/TypeScript for a library, runtime, framework or CLI) (`dub build`, `cargo build --release`, `pnpm build`, …). On a `v*` tag, fail the job if the tag (without the leading `v`) does not equal the primary version source (skill `version-source`). After that check, stamp derived artifacts from that same value — `${GITHUB_REF_NAME#v}` is a valid shorthand only once the check has passed.
5. Upload **per-triplet** artifacts named `app-${{ matrix.triplet }}` with **`retention-days: 1`** (release handoff). Never omit `retention-days`.
6. On tags, a `pack` job builds installers (using **Ibex** `installer.kdl` for owned org-umbrella apps) and runs `binary-tailor pack` if used. Whenever shipping a desktop app or public CLI (unless standalone-only), include **both** WinGet (`vedantmgoyal9/winget-releaser@v2` with `secrets.WINGET_TOKEN`, submitting initial PR via `gh`) and Homebrew (`Formula/*.rb` tap update from `SHA256SUMS`); requesting either WinGet or Homebrew automatically enables the other (`general/winget-submission.md`, skill `package-formats`).
7. Optional job: `cosmocc` APE **in addition to** native slices — never instead of native GUI/GPU builds.
8. **Action versions:** every `uses:` is the latest major on the current runner Node runtime (`node24` in 2026), verified with `gh api` against the release and `action.yml` at that tag, never from memory. Reference table, verify commands and breaking changes: `general/github-actions-versions.md`.
9. **Dependabot:** copy [dependabot.yml](dependabot.yml) to `.github/dependabot.yml` (ecosystem `github-actions`, one group `patterns: ["*"]`, `interval: "monthly"`, prefix `ci`). Merge into an existing file without dropping its ecosystems.
10. After the first push, open the run and confirm there is no "Node.js 20 is deprecated" annotation.
11. **pnpm:** put `pnpm/action-setup` before `actions/setup-node`. Omit `with.version` whenever `package.json` has `packageManager: "pnpm@…"`. Prefer reading `packageManager` only; a hard-coded `version` that disagrees fails the job. Pass `package_json_file` only when package.json is not at the repo root.

## Matrix (hosted + VM/cross) — pattern `desktop` / `common` (2026)

| Triplet | `runs-on` | In `common` | In `desktop` | Desktop installers / packages |
| --- | --- | --- | --- | --- |
| `windows-x64` | `windows-latest` | yes | yes | Inno Setup / MSI / MSIX + portable zip |
| `windows-arm64` | `windows-11-arm` (omit if org cannot use it or deps lack ARM64; document why) | yes | yes | Inno Setup / MSI / MSIX + portable zip |
| `macos-arm64` | `macos-15` (not `macos-14` / `macos-13` — retired; see `deprecation-db`) | no | yes | `.dmg` / `.pkg` |
| `macos-x64` | `macos-15-intel` (include only while that label works; drop the arch after Intel retirement — no `macos-26-intel`) | no | yes | `.dmg` / `.pkg` |
| `linux-x64` | `ubuntu-latest` | yes | yes | `.deb`, `.rpm`, AppImage / tar.gz |
| `linux-arm64` | `ubuntu-24.04-arm` | yes | yes | `.deb`, `.rpm`, AppImage / tar.gz |
| `linux-x86` | `ubuntu-latest` (cross/multilib or container when toolchain & deps support 32-bit x86) | no | yes | `.deb`, `.rpm`, tar.gz |
| `freebsd-x64` | Cirrus / `vmactions/freebsd-vm` / self-hosted / cross | no | yes | `.pkg` / tar.xz |
| `freebsd-arm64` | Cirrus / FreeBSD VM / self-hosted / cross | no | yes | `.pkg` / tar.xz |
| `freebsd-x86` | Cirrus / FreeBSD VM / self-hosted / cross (where valid) | no | yes | `.pkg` / tar.xz |

**macOS runners:** build for all major macOS architectures whose hosted runners currently work. Consult skill `deprecation-db` (`catalogs/deprecations/github-actions-runners.sdl`) before choosing labels — `macos-13` and `macos-14` are **retired**; do not schedule them.

**Platform restrictions:** if an app only applies to a subset of OSes/architectures (e.g., a companion app for Windows/macOS-only software), restrict the matrix to the valid platforms and document the exclusion reason in the README/changelog.

**BSD / lab ISAs:** no GitHub-hosted native images for FreeBSD, ppc64le, riscv64, s390x. Use Cirrus, `vmactions/freebsd-vm`, or self-hosted; or cross-compile **and** document that the slice is untested on that kernel. See pattern `desktop` / `lab` / `omnibus` in `patterns.sdl`.

## Delivery

Users download one pack. [Binary Tailor](https://github.com/dev-centr/binary-tailor) writes a host PE/ELF/Mach-O. Do not grow a 12-button Download page unless Tailor is unavailable.

## Do not

- One workflow per OS as twelve copy-pasted files
- Claim APE is AV-safe; Tailor exists because it is not
- Replace `ship-app` Product Essentials (About, installer, signing) with a zip pack
- Ship only x64 Windows/Linux when the project uses living `common` / `desktop` (2026+)
- Write `actions/checkout@v4`-style versions from memory, or ship a workflow without `.github/dependabot.yml`
- Use a weekly Dependabot schedule (house default is monthly; weekly is noise)
- Hard-code `pnpm/action-setup` `version:` when `package.json` already has `packageManager`
- Omit `retention-days` on `actions/upload-artifact`, or upload multi-OS installers / packs on routine push/PR CI (`general/ci-artifact-retention.md`)
- Schedule retired runner labels (`macos-13`, `macos-14`, …) listed in `catalogs/deprecations/`
