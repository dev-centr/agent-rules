---
name: deprecation-db
description: >-
  Use when deprecation database, deprec db, catalogs/deprecations, retired
  GitHub Actions runners, deprecated runners, macos-13, macos-14,
  macos-15-intel retirement, runner brownout, press release cache, official
  changelog link for a retired label, remove deprecated runners from CI, or
  when CI macOS jobs never start / cancel with zero steps on a matrix OS.
---

# Deprecation database

Managed cache of retired/deprecated labels + **official press links**. Detail: [`general/deprecation-db.md`](../../general/deprecation-db.md). Data: [`catalogs/deprecations/`](../../catalogs/deprecations/).

## Do this

1. Read shared `catalogs/deprecations/*.sdl`, then org and personal overlays under `{agent-rules}/catalogs/deprecations/` when those layers exist.
2. Before writing or repairing workflows / `runs-on` matrices, reject any label whose entry is `retired` or past `retired_on`. Prefer the catalog `replacement_*` fields over memory.
3. When fixing repos: replace retired labels, drop arches with no successor, cite the `press` URL in the changelog/PR, and update templates (`polyglot-ci` workflow / `release-targets` `patterns.sdl`) if they still list the dead label.
4. When a new official retirement ships: add/update the catalog entry (press URL required) in the same change as template/docs updates. Org-only facts go in that org’s `agent-rules` overlay catalog, not only in chat.

## Do not

- Schedule `macos-13`, `macos-14`, or any other `retired` label
- Invent replacement labels or retirement dates from model memory
- Leave shared templates pointing at a label the catalog marks retired
- Store secret or machine-local paths in the catalog

## Related

- Skill `polyglot-ci` — must consult this catalog when generating matrices
- Skill `release-targets` — `github_runs_on` must stay current
- `general/github-actions-versions.md` — Node/action runtime deprecations
