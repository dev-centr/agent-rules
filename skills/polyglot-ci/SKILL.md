---
name: polyglot-ci
description: >-
  Use when generating GitHub Actions CI/CD, release.yml, workflow matrix,
  win/mac/lin/BSD, x64, arm64, macos-14, ubuntu-24.04-arm, windows-11-arm,
  cosmocc, APE, binary-tailor, polyglot pack, GitHub Intel Mac runners,
  action versions (@v4 / @v5 bumps), Node 20 deprecation warning, dependabot.yml,
  upload-artifact, retention-days, or artifact storage.
---

# Polyglot CI matrix

House release matrix for owned apps and CLIs. Expand **named patterns** from skill `release-targets` (`patterns.sdl`) — default **`common`** / GUI **`desktop`**. Detail: [workflow.yml](workflow.yml), [matrix.md](matrix.md), [dependabot.yml](dependabot.yml). Artifact policy: `general/ci-artifact-retention.md`. Docs: https://docs.devcentr.org/general-knowledge/latest/how-to/polyglot-ci.html · https://docs.devcentr.org/general-knowledge/latest/explanation/architecture/release-target-patterns.html

## Do this

1. Resolve the release-target pattern (`common`, `desktop`, `lab`, dated `common/2026`, …) via skill `release-targets`.
2. Copy [workflow.yml](workflow.yml) to `.github/workflows/release.yml` (or merge the `matrix.include` into an existing workflow) so it matches that pattern’s triplets. Trigger release packaging on `v*` tags and `workflow_dispatch` only — not on routine `push` / `pull_request`. Keep a separate artifact-free `ci.yml` (lint, typecheck, unit tests, encoding guard) on pushes and PRs, with `concurrency` / `cancel-in-progress: true`.
3. Replace the `Build` step with the compiler of the project's own language (from the org design docs; never assume pnpm/TypeScript for a library, runtime, framework or CLI) (`dub build`, `cargo build --release`, `pnpm build`, …). Stamp version from the git tag.
4. Upload **per-triplet** artifacts named `app-${{ matrix.triplet }}` with **`retention-days: 1`** (release handoff). Never omit `retention-days`.
5. On tags, a `pack` job runs `binary-tailor pack` and attaches **one** `app.bin` to the GitHub Release.
6. Optional job: `cosmocc` APE **in addition to** native slices — never instead of native GUI/GPU builds.
7. **Action versions:** every `uses:` is the latest major on the current runner Node runtime (`node24` in 2026), verified with `gh api` against the release and `action.yml` at that tag, never from memory. Reference table, verify commands and breaking changes: `general/github-actions-versions.md`.
8. **Dependabot:** copy [dependabot.yml](dependabot.yml) to `.github/dependabot.yml` (ecosystem `github-actions`, one group `patterns: ["*"]`, `interval: "monthly"`, prefix `ci`). Merge into an existing file without dropping its ecosystems.
9. After the first push, open the run and confirm there is no "Node.js 20 is deprecated" annotation.
10. **pnpm:** put `pnpm/action-setup` before `actions/setup-node`. Omit `with.version` whenever `package.json` has `packageManager: "pnpm@…"`. Prefer reading `packageManager` only; a hard-coded `version` that disagrees fails the job. Pass `package_json_file` only when package.json is not at the repo root.
11. **Org-level secrets (GitHub Free caveat):** on GitHub Free org plans, org-level secrets (`WINGET_TOKEN`, etc.) only work in **public** repos (`gh api repos/<owner>/<repo> --jq .private == false`). Never assume an org secret is readable in a private repo — configure a **repository-level secret** for private repos and guard optional publish steps with `if: ${{ env.TOKEN != '' }}` + a clear `::warning::`.

## Matrix (hosted) — pattern `desktop` / `common` (2026)

| Triplet | `runs-on` | In `common` | In `desktop` |
| --- | --- | --- | --- |
| `windows-x64` | `windows-latest` | yes | yes |
| `windows-arm64` | `windows-11-arm` (omit job only if the org cannot use it; still document the triplet) | yes | yes |
| `linux-x64` | `ubuntu-latest` | yes | yes |
| `linux-arm64` | `ubuntu-24.04-arm` | yes | yes |
| `macos-arm64` | `macos-14` (or `macos-15`) | no | yes |

**Never** add `macos-13` / Intel Mac GitHub-hosted runners. They are not a supported path. macOS = arm64 only.

**BSD / lab ISAs:** no GitHub-hosted images for FreeBSD, ppc64le, riscv64, s390x. Add Cirrus or self-hosted; or cross-compile **and** document that the slice is untested on that kernel. See pattern `lab` / `omnibus` in `patterns.sdl`.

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
- Assume an org-level GitHub Actions secret is available inside a **private** repo on GitHub Free (org secrets are public-only on Free plans; use a repo-level secret for private repos)
