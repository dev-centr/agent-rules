# Deprecation database

Managed cache of **retired, disabled, broken, and deprecated platform labels** (and similar agent-facing tokens) with **official press / changelog / incident links**, house replacements, and retirement dates.

Applied **per CI platform** via `<platform>-runners.kdl` (starting with `github-actions-runners.kdl`; extensible to future `gitlab-ci-runners.kdl`, `cirrus-runners.kdl`, etc.). Prohibit scheduling only labels marked `retired`, `disabled`, `broken`, or `deprecated` (or past `retired_on`); keep healthy, working runners (`current` / `current_until`) allowed.

Agents must **not** invent replacements from memory. Read this catalog (and any layer overlay) before writing or repairing CI matrices, runner labels, or other tokens listed here.

## Layers

| Layer | Path | Role |
| --- | --- | --- |
| Shared (canonical) | `$AGENT_RULES_PATH/catalogs/deprecations/` | Cross-org facts (per-platform CI runners, Node runtime, …) |
| Org overlay | `$CODE_ROOT/<host>/<org>/agent-rules/catalogs/deprecations/` | Org-only entries or stricter replacements |
| Personal overlay | personal `agent-rules` fork `catalogs/deprecations/` | Personal-only pins (rare) |

**Merge:** start with shared, then apply org, then personal. A more specific layer may add entries or override `replacement` / `status` for the same `id`. Do not delete shared history entries from overlays — set `status` / `replacement` only.

## Files

| File | Contents |
| --- | --- |
| `<platform>-runners.kdl` | Per-CI-platform runner image catalog (`retired`, `disabled`, `broken`, `deprecated`, `current`, `current_until`) |
| [`github-actions-runners.kdl`](github-actions-runners.kdl) | GitHub Actions hosted `runs-on` labels (macOS/Windows/Ubuntu images & Node runtime) |
| (future) `gitlab-ci-runners.kdl`, `cirrus-runners.kdl`, `*.kdl` | Additional CI platforms and domains when they need press/tracker-linked status tracking |

Skill: `deprecation-db`. Detail: `general/deprecation-db.md`. CI consumers: skills `polyglot-ci`, `release-targets`.
