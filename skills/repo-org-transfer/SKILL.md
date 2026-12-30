---
name: repo-org-transfer
description: >-
  Use when transferring or moving a repository from one org or owner to another,
  merging standalone docs/changelogs into the destination org's Antora docs
  site, updating satellites.yml, removing source-org playbook/catalog entries,
  re-homing local checkouts under CODE_ROOT, or rewiring package URLs and dependers.
---

# Repository Org Transfer & Docs Integration

Canonical procedure when moving a repository between organizations or migrating a standalone repo into an org that operates an Antora docs hub. Detail: `general/repo-org-transfer.md`.

## Steps

1. **Transfer repo + relocate local checkout**
   - `gh api repos/<src>/<repo>/transfer -f new_owner=<dst>`
   - Relocate `$CODE_ROOT/github.com/<src>/<repo>` → `$CODE_ROOT/github.com/<dst>/<repo>` (respect `.forks/` if `.fork == true`), run `git remote set-url origin` if needed.

2. **Re-home docs & changelog (load `owned-changelog`)**
   - **Wired Antora component:** Migrate root `CHANGELOG.md` / `CHANGELOG.adoc` + standalone `.md`/`.adoc` guides into `docs/modules/<mod>/pages/` (including `changelog.adoc` and `nav.adoc`), remove old root `CHANGELOG.md` / `changelog-details/`, leave a short canonical root `CHANGELOG.adoc` stub, and add the repo to `<dst>/docs/antora-playbook*.yml`.
   - **Satellite repo (no dedicated Antora component):** Keep full root `CHANGELOG.adoc`, prepend a cross-link line pointing to `https://docs.<dst>/home/changelog/` (and its docs portal section if present), and register it in `<dst>/docs/docs/satellites.yml`.

3. **De-wire source org & catalogs**
   - Remove the moved repo from `<src>/docs` playbooks (`antora-playbook*.yml`), `<src>/docs/docs/satellites.yml`, portal lists, and marketing/app catalogs (`devcentr.org`, org `README.adoc` profiles).

4. **Update package metadata & downstream dependers**
   - Update `repository`/`homepage`/`bugs` URLs, DUB/npm/Cargo metadata, CI release workflows, Homebrew tap/WinGet links, and grep sibling orgs for old `<src>/<repo>` references.

5. **Rebuild & notify docs hubs**
   - Verify Antora build in `<dst>/docs` (and `<src>/docs` if modified), push all commits/tags, and run `gh api repos/<org>/docs/dispatches -f event_type=docs-source-updated` on affected hubs lacking CI auto-notify.
