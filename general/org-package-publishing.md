# Organization package publishing (WinGet & Homebrew)

Every owned GitHub organization shipping public desktop apps or CLIs maintains a consistent WinGet + Homebrew publishing pipeline.

## Required components per org

1. **Homebrew tap (`{org}/homebrew-tap`)**
   - Public repository under the organization.
   - Formulas live under `Formula/<app>.rb` (and `Casks/<app>.rb` when shipping macOS `.dmg`/`.pkg` bundles).
   - Always generate checksums from real published GitHub Release `SHA256SUMS` or computed SHA-256 of the live release archive. Never fabricate checksums.
   - Windows-only apps without macOS/Linux archives are skipped in Homebrew until cross-platform archives exist (note the gap in the tap README or `pkgpublish`).

2. **WinGet (`microsoft/winget-pkgs` via `AMDphreak/winget-pkgs`)**
   - Use the schema version referenced in `microsoft/winget-pkgs` `.github/PULL_REQUEST_TEMPLATE.md` (`1.28.0` as of December 2026).
   - Always validate locally with `winget validate --manifest <dir>` before opening or updating a PR.
   - Never open draft PRs (`draft: false`).
   - Close superseded/duplicate open PRs immediately when cutting a newer version or replacing a broken submission.
   - Wire `vedantmgoyal9/winget-releaser@v2` in `.github/workflows/release.yml` for ongoing updates after initial acceptance.

3. **GitHub Free org-secret caveat**
   - On GitHub Free plans, org-level Actions secrets (`WINGET_TOKEN`, `HOMEBREW_TAP_TOKEN`, `DOCS_DISPATCH_TOKEN`) are **only** exposed to **public** repositories.
   - Verify `.private == false` via `gh api repos/<owner>/<repo> --jq .private` before assuming an org secret works; private repos require a repo-level secret.

4. **Status tracking & guided human steps (`dev-centr/pkgpublish`)**
   - Use `pkgpublish` (GUI + `--json` CLI) to track release tags, `WINGET_TOKEN`, Microsoft CLA acceptance, WinGet PR validation, Homebrew tap updates, and local install verification across all orgs.
   - CLI automation example:
     ```powershell
     pkgpublish status --json
     pkgpublish step --app devcentr-vibrato --step winget-pr --state done --note "https://github.com/microsoft/winget-pkgs/pull/..."
     ```

See also: `general/winget-submission.md` and `skills/package-formats/SKILL.md`.
