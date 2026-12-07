# Deprecation database

**Managed cache** of retired and deprecated labels (GitHub Actions `runs-on`, runtimes, …) with **official press / changelog URLs**, house replacements, and dates.

Canonical tree: `catalogs/deprecations/` in `$AGENT_RULES_PATH`. Skill: `deprecation-db`.

## Why

Agent memory and stale CI templates keep scheduling dead runners (`macos-13`, `macos-14`, …). Official retirement posts live on [GitHub Changelog](https://github.blog/changelog/) and [actions/runner-images](https://github.com/actions/runner-images/issues) announcements. This catalog stores those links once so every skill and overlay can cite the same managed cache instead of re-searching or guessing.

## When to load

- Writing or editing `.github/workflows/*`
- CI jobs that never start, queue forever, or cancel with zero steps on a matrix OS
- User mentions deprecated / retired runners, brownouts, or “macos runners are broken”
- Expanding `release-targets` / `polyglot-ci` matrices
- Adding a new retirement the team just learned about (update the catalog in the same change)

## Layering

| Layer | Location |
| --- | --- |
| Shared | `$AGENT_RULES_PATH/catalogs/deprecations/` |
| Org | `$CODE_ROOT/<host>/<org>/agent-rules/catalogs/deprecations/` |
| Personal | personal `agent-rules` fork `catalogs/deprecations/` |

Merge shared → org → personal. Overlays add or override; they do not erase shared history.

## How to use

1. Read `catalogs/deprecations/README.md` and every `*.sdl` in the shared folder, then the org/personal overlays if present.
2. For each workflow `runs-on` / matrix `os` value, match against `labels` in entries with `status` of `retired`, `deprecated`, or past `retired_on`.
3. Replace with `replacement_arm64` / `replacement_x64` / `replacement` as appropriate. Prefer **pinned** current labels (`macos-15`) over moving aliases (`macos-latest`) unless the project already tracks tip.
4. When a whole arch dies (Intel Mac after `macos-15-intel` retirement), **drop the matrix row** and document why — do not invent a successor label.
5. Cite the `press` (or `tracker` / `press_pending`) URL in the changelog or PR body when migrating repos.
6. When GitHub publishes a new retirement, **add or update an entry** here (with the press URL) in the same effort as updating `polyglot-ci` / `patterns.sdl` templates.

## Status values

| Status | Meaning |
| --- | --- |
| `retired` | Do not schedule. Jobs will fail or never get a runner. |
| `deprecated` | Still may run; migrate now; brownouts possible. |
| `current` | House-ok today. |
| `current_until` | House-ok until `retired_on`; plan removal. |

## Related

- Skill `polyglot-ci` — workflow templates must not list retired labels
- Skill `release-targets` — `patterns.sdl` `github_runs_on` must stay inside current entries
- `general/github-actions-versions.md` — action major / Node runtime pins (cross-linked from the `node-20-actions-runtime` entry)
