# Winget and maintainer registries

winget-pkgs, the AUR, homebrew-core, and nixpkgs take a pull request. Open that pull request when the person asks. Do not open it when they did not ask.

A manifest, formula, or PKGBUILD in the product repository is the source the pull request copies. It is not the submission. Do not say the package was submitted, published, or listed unless the pull request, or the merged package, has a URL fetched in this run.

## Winget

When they ask:

1. The release asset is already public. `winget validate --manifest` succeeded. `winget install --manifest` is the install test. Enabling local manifests may need one admin approval.
2. Use the schema version named in `microsoft/winget-pkgs` `.github/PULL_REQUEST_TEMPLATE.md` (1.28 as of 2026-12-01).
3. Open the pull request from the person's fork of `microsoft/winget-pkgs` with `gh`. Create the fork if it is missing. Sync that fork to upstream before the branch.
4. Put the files at `manifests/<letter>/<Publisher>/<App>/<version>/`.
5. Return the pull request URL.

Dev-Centr stores `WINGET_TOKEN` as an organization Actions secret with visibility all. A public repository reads it as `secrets.WINGET_TOKEN`. Do not create a repository secret, and do not mint a personal token. On GitHub Free, a private repository cannot read that organization secret.

The release workflow submits with `vedantmgoyal9/winget-releaser@v2`, `token: ${{ secrets.WINGET_TOKEN }}`, and `fork-user: AMDphreak`. That action updates a package that is already in winget-pkgs. It does not replace the first pull request.

A missing token does not mean the person has to open the first pull request. `gh` on the `AMDphreak` fork is enough for that first pull request.

Do not tell the person to run `wingetcreate` prompts, or to file the pull request, when `gh` can do it.

If `gh` cannot authenticate, say that authentication failed and stop. Do not claim the pull request exists.

The AUR, homebrew-core, and nixpkgs follow the same shape: wait until asked, open the pull request, then give the URL.
