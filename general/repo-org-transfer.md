# Repository organization transfer

When moving an owned repository between GitHub organizations (or from a personal account into an owned org), keep code, docs hubs, changelogs, registries, and package taps aligned in one sweep.

Skill: `skills/repo-org-transfer/SKILL.md`.

## Checklist

1. **Transfer the remote and move the local clone.**
   - Transfer via `gh api repos/<src>/<repo>/transfer -f new_owner=<dst>`.
   - Move the local checkout cleanly from `$CODE_ROOT/github.com/<src>/<repo>` to `$CODE_ROOT/github.com/<dst>/<repo>` and update `origin` if needed (check `.fork` per `general/folder-schema.md`).
2. **Integrate documentation and changelog into destination org hub.**
   - If the destination org has an Antora docs hub (`<dst>/docs`) and the repo should have an Antora component: add `docs/antora.yml` + `docs/modules/<repo>/nav.adoc` (if missing), migrate standalone `CHANGELOG.md` / `CHANGELOG.adoc` and docs into Antora, replace root with a short canonical `CHANGELOG.adoc` stub, wire it into `<dst>/docs/antora-playbook*.yml`, and add any portal/nav entry.
   - If the destination org has a docs hub and the repo does **not** warrant its own Antora component: keep the full changelog in root `CHANGELOG.adoc` with a cross-link header pointing to `<dst>`'s combined changelog and docs portal section, and register the repo in `<dst>/docs/docs/satellites.yml`.
3. **Clean up source org references.**
   - Remove the repo from `<src>/docs/antora-playbook*.yml`, `<src>/docs/docs/satellites.yml`, portal stubs, and `<src>` site/app catalogs (e.g. `devcentr.org`). Add `:page-aliases:` or redirect notices if public URLs moved.
4. **Update package manifests, CI, and dependers.**
   - Update `package.json`, `dub.json` / `dub.sdl`, `Cargo.toml`, `README.*`, GitHub Actions CI/release workflows, Homebrew tap references, and WinGet publisher/slug metadata to `<dst>/<repo>`.
   - Scan sibling repos for old `<src>/<repo>` URLs or pins and update dependers.
5. **Dispatch docs hub rebuilds.**
   - Trigger `docs-source-updated` (`gh api repos/<dst>/docs/dispatches -f event_type=docs-source-updated` and for `<src>/docs` if edited) when CI auto-notify is missing or unset.
