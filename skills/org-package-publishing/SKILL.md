---
name: org-package-publishing
description: >-
  Use when publishing packages across owned GitHub orgs, setting up or updating
  {org}/homebrew-tap, sweeping or validating microsoft/winget-pkgs PRs, checking
  GitHub Free org-secret visibility on private repos, closing duplicate WinGet
  PRs, or tracking release/publishing steps with pkgpublish.
---

# Organization package publishing

Canonical protocol: `general/org-package-publishing.md`.

## Workflow

1. **Inventory live public releases** across each org (`gh repo list <org> --visibility public --source --no-archived --json name,latestRelease`) and inspect actual attached release assets.
2. **Ensure `{org}/homebrew-tap` exists** and update `Formula/*.rb` (or `Casks/*.rb`) only from real published `SHA256SUMS` or SHA-256 hashes computed directly from live release archives. Skip Windows-only apps that lack macOS/Linux archives and note why.
3. **Sync the `microsoft/winget-pkgs` fork** (`AMDphreak/winget-pkgs`) with `upstream/master`.
4. **Clean up duplicates & stale PRs**: close superseded duplicate PRs via `gh pr close`; update stale open PRs to the newest live release using schema `1.28.0`.
5. **Validate and open ready PRs**: run `winget validate --manifest <dir>` on every manifest directory, push to the fork, and open ready (`draft: false`) PRs paced a few seconds apart. Record every fetched PR URL.
6. **Verify org secrets**: check `.private` before relying on org-level `WINGET_TOKEN` or `HOMEBREW_TAP_TOKEN` (GitHub Free exposes org secrets only to public repos).
7. **Update `pkgpublish`**: record step transitions via `pkgpublish step --app <id> --step <step-id> --state <pending|done|blocked> --note "<url-or-reason>"`.

Cross-links: `skills/package-formats/SKILL.md`, `general/winget-submission.md`.
