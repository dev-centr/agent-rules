# Deprecation database

Managed cache of **retired / deprecated platform labels** (and similar agent-facing tokens) with **official press / changelog links**, house replacements, and retirement dates.

Agents must **not** invent replacements from memory. Read this catalog (and any layer overlay) before writing or repairing CI matrices, runner labels, or other tokens listed here.

## Layers

| Layer | Path | Role |
| --- | --- | --- |
| Shared (canonical) | `$AGENT_RULES_PATH/catalogs/deprecations/` | Cross-org facts (GitHub Actions runners, Node runtime, …) |
| Org overlay | `$CODE_ROOT/<host>/<org>/agent-rules/catalogs/deprecations/` | Org-only entries or stricter replacements |
| Personal overlay | personal `agent-rules` fork `catalogs/deprecations/` | Personal-only pins (rare) |

**Merge:** start with shared, then apply org, then personal. A more specific layer may add entries or override `replacement` / `status` for the same `id`. Do not delete shared history entries from overlays — set `status` / `replacement` only.

## Files

| File | Contents |
| --- | --- |
| [`github-actions-runners.sdl`](github-actions-runners.sdl) | Hosted `runs-on` labels (macOS/Windows/Ubuntu image retirements) |
| (future) `*.sdl` | Other domains (action majors, language runtimes, …) when they need press-linked retirement tracking |

Skill: `deprecation-db`. Detail: `general/deprecation-db.md`. CI consumers: skills `polyglot-ci`, `release-targets`.
