# Deprecation database

**Managed cache** of retired, disabled, broken, and deprecated labels (CI `runs-on` / runner images per platform, runtimes, …) with **official press / changelog / incident URLs**, house replacements, and dates.

Canonical tree: `catalogs/deprecations/` in `$AGENT_RULES_PATH`. Skill: `deprecation-db`.

## Why

Agent memory and stale CI templates keep scheduling dead, disabled, broken, or deprecated runners (for example `macos-13` and `macos-14` on GitHub Actions). Official announcements live on each CI platform’s changelog or issue tracker (such as [GitHub Changelog](https://github.blog/changelog/) and [actions/runner-images](https://github.com/actions/runner-images/issues)). This catalog stores those links once per CI platform (`<platform>-runners.kdl`) so every skill and overlay can cite the same managed cache instead of re-searching or guessing.

## When to load

- Writing or editing CI workflows (`.github/workflows/*`, `.gitlab-ci.yml`, `.cirrus.yml`, …)
- CI jobs that never start, queue forever, or cancel with zero steps on a matrix OS
- User mentions retired, disabled, broken, or deprecated runners, brownouts, or “runners are broken”
- Expanding `release-targets` / `polyglot-ci` matrices
- Adding a new retirement, disablement, or outage the team just learned about (update the platform’s catalog in the same change)

## Layering

| Layer | Location |
| --- | --- |
| Shared | `$AGENT_RULES_PATH/catalogs/deprecations/` |
| Org | `$CODE_ROOT/<host>/<org>/agent-rules/catalogs/deprecations/` |
| Personal | personal `agent-rules` fork `catalogs/deprecations/` |

Merge shared → org → personal. Overlays add or override; they do not erase shared history.

## How to use

1. Read `catalogs/deprecations/README.md` and the target CI platform’s catalog file (`<platform>-runners.kdl`, e.g., `github-actions-runners.kdl`, future `gitlab-ci-runners.kdl`, `cirrus-runners.kdl`), plus any other relevant `*.kdl` and org/personal overlays.
2. Match each workflow runner / matrix `os` label against `labels` in entries for that CI platform. **Prohibit** scheduling any label whose `status` is `retired`, `disabled`, `broken`, or `deprecated` (or past `retired_on`). **Do not preemptively ban** healthy, working runners (`current` or `current_until` with a future retirement date, such as `macos-15-intel` while still functional).
3. Replace prohibited labels with `replacement_arm64` / `replacement_x64` / `replacement` as appropriate. Prefer **pinned** current labels (`macos-15`) over moving aliases (`macos-latest`) unless the project already tracks tip.
4. When a whole arch dies (Intel Mac after `macos-15-intel` retirement), **drop the matrix row** and document why — do not invent a successor label.
5. Cite the `press` (or `tracker` / `press_pending`) URL in the changelog or PR body when migrating repos.
6. When a CI platform announces a new retirement, disablement, outage/broken image, or deprecation, **add or update an entry** in `<platform>-runners.kdl` (with the official press or tracker URL) in the same effort as updating `polyglot-ci` / `patterns.kdl` templates.

## Status values

| Status | Meaning |
| --- | --- |
| `retired` | Do not schedule. Permanently removed; jobs fail or never get a runner. |
| `disabled` | Do not schedule. Disabled by the host platform or org policy. |
| `broken` | Do not schedule. Known broken runner/image on that CI platform (link incident/tracker URL; restore to `current` once resolved). |
| `deprecated` | Do not schedule in new or updated workflows; migrate existing workflows now (brownouts/imminent retirement). |
| `current` | Working today; allowed. |
| `current_until` | Working today until `retired_on`; allowed until retirement/brownout (do **not** preemptively ban working runners). |

## Related

- Skill `polyglot-ci` — workflow templates must not list retired labels
- Skill `release-targets` — `patterns.kdl` `github_runs_on` must stay inside current entries
- `general/github-actions-versions.md` — action major / Node runtime pins (cross-linked from the `node-20-actions-runtime` entry)
