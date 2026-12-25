---
name: deprecation-db
description: >-
  Use when deprecation database, deprec db, catalogs/deprecations, retired,
  disabled, broken, or deprecated CI runners per platform, GitHub Actions
  runners, macos-13, macos-14, macos-15-intel retirement, runner brownout,
  press release cache, official changelog link for a retired label, remove
  deprecated runners from CI, or when CI jobs never start / cancel with zero
  steps on a matrix OS.
---

# Deprecation database

Managed per-CI-platform cache of `retired`, `disabled`, `broken`, and `deprecated` labels + **official press/tracker links** (`catalogs/deprecations/<platform>-runners.kdl`, starting with `github-actions-runners.kdl`). Detail: [`general/deprecation-db.md`](../../general/deprecation-db.md). Data: [`catalogs/deprecations/`](../../catalogs/deprecations/).

## Do this

1. Read shared `catalogs/deprecations/<platform>-runners.kdl` for the target CI platform (e.g., `github-actions-runners.kdl`; future `gitlab-ci-runners.kdl`, `cirrus-runners.kdl`), then org and personal overlays under `{agent-rules}/catalogs/deprecations/` when those layers exist.
2. Before writing or repairing workflows / runner matrices, **reject** any label whose entry is `retired`, `disabled`, `broken`, or `deprecated` (or past `retired_on`). Prefer the catalog `replacement_*` fields over memory. Do **not** preemptively ban healthy, working runners (`current` / `current_until`).
3. When fixing repos: replace prohibited labels, drop arches with no successor, cite the `press` (or incident/tracker) URL in the changelog/PR, and update templates (`polyglot-ci` workflow / `release-targets` `patterns.kdl`) if they still list the prohibited label.
4. When a new official retirement, disablement, outage/broken image, or deprecation ships on a platform: add/update that platform's catalog entry (press or tracker URL required) in the same change as template/docs updates. Restore `broken` entries to `current` once resolved. Org-only facts go in that org’s `agent-rules` overlay catalog, not only in chat.

## Do not

- Schedule any runner marked `retired`, `disabled`, `broken`, or `deprecated` for its CI platform (e.g., `macos-13`, `macos-14` on GitHub Actions)
- Preemptively ban healthy, working runners (`current` or `current_until`) whose retirement date has not arrived
- Invent replacement labels or retirement dates from model memory
- Leave shared templates pointing at a label the catalog marks prohibited
- Store secret or machine-local paths in the catalog

## Related

- Skill `polyglot-ci` — must consult this catalog when generating matrices
- Skill `release-targets` — `github_runs_on` must stay current
- `general/github-actions-versions.md` — Node/action runtime deprecations
