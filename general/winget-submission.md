# Package managers, Winget, and Homebrew

Desktop apps and public CLIs should take useful distribution mechanisms and OS package managers into account automatically when released, unless explicitly standalone-only, hosted web, or internal-only.

- **Libraries (nuanced):** ship primarily on their language registry (DUB, crates.io, npm, PyPI, NuGet, Go modules). Still evaluate Linux distro (`.deb`/`.rpm`/AUR), macOS (`Homebrew`), and BSD packages when a library ships native C/ABI binaries, headers, system SDKs, or companion CLI tools — do not treat all libraries as exempt from OS package managers.
- **Mutual Winget <-> Homebrew pairing:** whenever package manager releases or Winget are requested/configured for a cross-platform app or CLI, automatically include **Homebrew** (tap formula generation/push in CI, or `homebrew-core` PR if asked). Whenever **Homebrew** is requested or configured on a Windows-supported app or CLI, automatically configure **Winget** CI and initial Winget submission too.
- **Standalone / local manifest boundary:** a manifest, formula, or PKGBUILD in the product repository is the source the pull request copies — never the submission itself. Do not say a package was submitted, published, or listed unless its PR or merged package has a URL fetched in this run.

## Winget (auto-CI + initial PR)

When releasing or configuring package manager distribution for a shippable desktop app or CLI:

1. **Always configure WinGet CI** (`vedantmgoyal9/winget-releaser@v2`, `token: ${{ secrets.WINGET_TOKEN }}`, `fork-user: AMDphreak`) in `.github/workflows/release.yml` (on public repos where org `WINGET_TOKEN` is readable). Notice that `winget-releaser` only updates packages **already** accepted into `microsoft/winget-pkgs`; it does not create the first PR.
2. **Submit the initial PR automatically** via `gh` once the public release assets exist — do not wait for or ask the user to run `wingetcreate` prompts:
   1. Verify release installer asset is public and `winget validate --manifest` succeeds (and run `winget install --manifest` where supported).
   2. Use the schema version named in `microsoft/winget-pkgs` `.github/PULL_REQUEST_TEMPLATE.md` (1.28 as of 2026-12-01).
   3. Fork/sync the user's fork of `microsoft/winget-pkgs` (`AMDphreak/winget-pkgs`) with `gh`, put the manifests at `manifests/<letter>/<Publisher>/<App>/<version>/`, and open a ready (`draft: false`) PR via `gh pr create`.
   4. Return the pull request URL.
3. Do not create a repo-level `WINGET_TOKEN` or mint a personal token; if `gh` cannot authenticate, say authentication failed and stop rather than claiming the PR exists.

## Homebrew and other registries

- **Org/project Homebrew tap (`{org}/homebrew-tap`):** automatically wire formula updates (`Formula/<app>.rb`) into release CI from `SHA256SUMS` whenever Winget or package manager distribution is configured (and vice versa).
- **Upstream curated registries (`homebrew-core`, AUR, `nixpkgs`):** open PRs/submissions when package manager distribution or initial release asks for them, then return the fetched URL.

See also: `general/org-package-publishing.md` and `skills/org-package-publishing/SKILL.md` for multi-org tap hygiene and `pkgpublish` tracking.
