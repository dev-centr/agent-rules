---
name: publish-to-dub
description: >-
  Use when the user says "publish to dub", "publish to dlang", "publish
  dlang", register a D package, DUB categories, code.dlang.org categories,
  dubx categories, dub-publish, README.md for code.dlang.org, DUB readme,
  or asks to publish to the DUB registry.
  Also when setting GitHub Actions DUB credentials, DUB_REGISTRY_USER,
  DUB_REGISTRY_PASSWORD, init org secrets, organization-level Actions
  secrets for DUB publishing, or gh secret set --org for those names.
  Official dub has no publish command.
---
# Publish to DUB (code.dlang.org)

Official `dub` has **no** `publish` / `submit` command (`dlang/dub#3139` is the upstream proposal). Do **not** run `dub publish`.

| Tool | Role |
| --- | --- |
| **dubx** | Front door. Registry verbs → `dub-publish`; builds → redub (fallback `dub`). |
| **dub-publish** | Owner CLI: login, register, update, logo, docs URL, categories, hooks. |

Prefer `dubx <verb>` when `dubx` is on `PATH`. Same verbs work as `dub-publish <verb>` or `dubx publish <verb>`.

`dubx publish --ignore-fork` is **wrong** (forwards flags with no command). Use `dubx register --ignore-fork` or `dubx publish register --ignore-fork`.

## Checklist

```
- [ ] Package root (dub.sdl / dub.json) + origin URL
- [ ] Root `README.md` (registry reads this path only; AsciiDoc is not rendered)
- [ ] dubx and/or dub-publish on PATH
- [ ] Credentials saved (never -p)
- [ ] Org Actions secrets `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD` present (init if missing; per-repo only when org secrets are impossible)
- [ ] Dry-run register
- [ ] Register (idempotent)
- [ ] status -n <pkg>
- [ ] Categories (required): pick 1–4 ids, POST, verify JSON
- [ ] Other extras: docs-url, logo, hooks
- [ ] SemVer tags pushed; update to refresh
```

**Categories are not optional.** Register (or any later publish/audit) is incomplete until the package has 1–4 taxonomy ids on the registry. Infer them, `dubx categories` immediately, then verify. Do not leave the slot empty for the user to fill in the web UI.

**Root `README.md` is not optional.** The registry reads `/README.md` at the tagged commit and renders it as Markdown. `README.adoc` is not shown. If the package only has AsciiDoc, add a root `README.md` with the same install and use text before tagging. GitHub shows `README.md` when both files exist, so the Markdown file has to be a real listing. Do not rename or delete it to restore the AsciiDoc face. A new readme is invisible on code.dlang.org until the next SemVer tag.

## 1. Tools

Refresh PATH, then:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
dubx which
# or: Get-Command dubx, dub-publish
```

Install dirs: `%LOCALAPPDATA%\Programs\dlang-supplemental\dubx` and `...\dub-publish`. Releases: [dubx](https://github.com/dlang-supplemental/dubx/releases), [dub-publish](https://github.com/dlang-supplemental/dub-publish/releases). Run `install.ps1` from the zip, then refresh PATH.

If only `dub-publish` is installed, use it directly.

## 2. Auth (no passwords on argv)

Never `-p` / `--password` (shell history + process list). Never commit `credentials.v1`, `password.incoming`, `cookies.txt`, or `hooks/*.secret`.

Config dir: `%LOCALAPPDATA%\dlang-supplemental\dub-publish\` (Unix: `~/.dlang-supplemental/dub-publish/`).

If `credentials.v1` is missing, **stop** and have the user drop the registry password:

```powershell
$dir = Join-Path $env:LOCALAPPDATA "dlang-supplemental\dub-publish"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Set-Content -Path (Join-Path $dir "password.incoming") -Value "<password>"
dubx login --user <name> --save-credentials
```

`--save-credentials` verifies, writes DPAPI `credentials.v1`, **deletes** `password.incoming`. Later commands reuse the store (no password flags). CI uses `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD` Actions secrets — not the local store. Init those as **organization-level** secrets (§ Init org secrets below). Skill `secret-pipe` covers the pipe and no-echo rules.

If the user pasted a password in chat, write the drop file; do not put it on the command line.

### Init org secrets

`DUB_REGISTRY_USER` and `DUB_REGISTRY_PASSWORD` are GitHub **organization-level** Actions secrets, sourced from Bitwarden. Do **not** create per-repo copies when the package lives in a GitHub organization that can store org secrets — including when the org has only one DUB package.

code.dlang.org does not currently offer org-scoped tokens or credentials, so using a maintainer's registry credentials at the organization level is reasonable for now; it also makes swapping to a dedicated org publisher account (or future DUB org credentials) a single-place update.

1. Identify the GitHub org that owns the package repo(s).
2. Check whether the org already has both names (this lists names and dates only, never values):

   ```powershell
   gh secret list --org <org>
   ```

   Create a secret only when that name is **missing**. Do not overwrite an existing org secret unless the user asked to rotate it.
3. If a name is missing, refresh the unlocked vault (`bw sync`) and pipe the value straight into `gh secret set`. Never echo, log, or write the value to a file. Use the vault item that already holds the code.dlang.org publisher login (`bw get username` / `bw get password`, or a named custom field). `gh` reads stdin:

   ```powershell
   bw get username <item> | gh secret set DUB_REGISTRY_USER --org <org> --visibility all
   bw get password <item> | gh secret set DUB_REGISTRY_PASSWORD --org <org> --visibility all
   ```

   Prefer `--visibility all`. If selected visibility is required, use `--visibility selected --repos repo1,repo2` instead.
4. Workflows keep `${{ secrets.DUB_REGISTRY_USER }}` and `${{ secrets.DUB_REGISTRY_PASSWORD }}`. Org secrets resolve under those names automatically. Do not add a repo-level copy "to make the workflow work."
5. Per-repo secrets (`gh secret set NAME -R owner/repo`) only when org secrets are **impossible**: the repo is on a personal account, or the org plan blocks it (GitHub Free: private repos cannot read organization secrets). Flag that case in the report. A missing `admin:org` grant on the current `gh` token is **not** that case — stop and get org-secret access; do not fall back to a per-repo secret.
6. Migration: if a repo already has repo-level `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD` (`gh secret list -R owner/repo`) and the org now has the same names, the repo secrets **shadow** the org ones. Offer to delete the repo-level copies (`gh secret delete NAME -R owner/repo`) after confirming the org secrets exist. Do not delete them unprompted.

## 3. Register

From the package repo (default URL = `git remote get-url origin`; name from recipe):

```powershell
dubx register --dry-run
dubx register
# fork checkout or registry rejects a fork:
dubx register --ignore-fork
dubx status -n <pkg>
```

Register **links the Git repo**. It is idempotent: already registered → treat as success and refresh. It does **not** upload a tarball or create a version.

Then go straight to **§5 Categories** — do not stop at `status`.

## 4. Versions

The DUB registry versions a package from **SemVer tags** (`v1.2.3`), not from a `version` field in `dub.json` / `dub.sdl`. The product version still follows skill `version-source`: keep a root `VERSION` file as the source of truth, have D code string-import it, and make the release tag match it. Do not hard-code the version in D source.

New versions appear when those tags are pushed. The registry polls ~twice an hour. Queue an immediate refresh:

```powershell
dubx update -n <pkg>
# or with webhook secret:
dubx update -n <pkg> --secret <secret>
```

Do not invent tags. If the user asked only to register, skip tagging unless they also asked to ship a version. Still set categories.

## 5. Categories (required — always POST)

Do this on **every** register, republish, or category audit. The web form is not a substitute.

1. Read current (empty array if unset):

   ```powershell
   (Invoke-RestMethod "https://code.dlang.org/packages/<pkg>.json").categories
   ```

2. Choose **1–4** most specific dotted ids from [reference.md](reference.md) using `targetType`, description, and README. Do **not** also list ancestors (search matches prefixes). Ask the user only when two siblings are equally plausible.

3. **Push** to the registry (this is the owner POST — not a git push, not `dubx update`):

   ```powershell
   dubx categories -n <pkg> --category library.development --category application.desktop.development
   ```

   Repeat `--category` for each id. The CLI requires at least one; empty means you skipped the job.

4. Verify the JSON from step 1 matches what you sent. If it does not, fix and POST again.

If the live set is already correct, skip the POST and say so. If it is empty, stale, or wrong (e.g. `library.gui` on a TUI, `library.std_aspirant` on a binding), overwrite.

Typical picks: CLI/tooling → `library.development` + `application.desktop.development` (or a more specific child). Binding → `library.binding`. TUI → `library.tui` (never `library.gui`). GUI → `library.gui`. BetterC → `library.betterc`.

## 6. Other owner settings

Ask when unclear; do not rotate secrets unprompted.

```powershell
dubx docs-url -n <pkg> --docs-url https://...
dubx logo -n <pkg> --logo-file path/to/logo.png
dubx hooks -n <pkg>              # status only — safe
dubx hooks get -n <pkg>          # enable if unset; reuse local secret; print URLs
```

- `hooks get` does **not** rotate an existing secret. `hooks regenerate --yes` invalidates forge URLs — only when the user asks.
- `remove --yes` is owner delete — only when the user asks.

## 7. Report

- Package: `https://code.dlang.org/packages/<name>`
- Categories that landed (ids, not only “set”)
- What else ran (register vs tag vs docs/logo/hooks)
- CI secrets: org (`--org <org>`) vs flagged per-repo fallback; whether a shadowing repo secret was offered for deletion
- If versions are empty: waiting on SemVer tags + poll/`update`

## Do not

- `dub publish` / `dub submit`
- `-p` / `--password` / `--prompt-password` in agent terminals
- Echo, log, or write Bitwarden or Actions secret values
- Create per-repo `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD` when the repo's organization can store org secrets
- Skip categories, or tell the user to pick them on code.dlang.org
- `hooks regenerate` or `remove` unless explicitly requested
- A second public Antora site on GitHub Pages for docs URL — use the **org docs hub**

Command map and category ids: [reference.md](reference.md).
