# Creator rules

<!---
OWNED PROJECTS RULES MANIFEST — for projects created or owned by the developer.
Do not apply these rules to third-party open-source contributions unless explicitly requested.
--->

## Organization and GitHub

- Use `gh api` to perform repo transfers when you own the orgs.
- **Agent rules per org (house workflow, not every GitHub org):** when initializing an org this hive owns, create `{org}/agent-rules` as a pointer README + thin org `AGENTS.md` — **no submodule** of `dev-centr/agent-rules`; clone/fetch the canonical repo. Point `{org}/.github/AGENT-RULES.md` at the wrapper — do **not** submodule rules into `.github`. Script: `scripts/setup-org-agent-rules-wrapper.ps1`. Skill `bootstrap-org` phase 3a.
- **Issues:** file for bugs, blockers, and external coordination — not routine owned-repo work. When filing: skills **`issue-reports`** + **`issues-repo-record`** (when `ISSUES_REPO` set; always push; prefer `gh --attach` for media, keep `images/` backup); never chat-only.
- **Partner org chrome:** one entry point per org in footers / related strips — homepage preferred; do not stack docs + GitHub beside it. Detail: `general/partner-org-entrypoints.md`.

## Architecture and data

- Formally endorse **KDL (`.kdl`)** for node documents we author: rules, contracts, catalogs, and settings whose reader we control. DUB package `kdl` (`dlang-supplemental/kdl-d`).
- **SDL (`.sdl`)** is the fallback in two cases only. The reader accepts SDL and not KDL, including `dub.sdl`, prohelp `help.sdl`, bootstrap profiles, `.devcentr/file-ownership.sdl`, and `.devcentr/fonts.sdl`. Or the document needs a value KDL does not have and we actually use it: a date, a duration, a binary blob, or an anonymous node.
- When a reader gains a KDL loader, move that reader's maintained documents. Do not convert a file whose reader still speaks only SDL.
- JSON5 (`.json5`) when the consumer is in the JSON family. Do **not** adopt Extended SDL/XDL (`newsdlang`).

## Changelogs

- Every **owned** project records **functional** changes. Match an existing changelog’s style when one exists.
- How to create, backfill, and wire: skill **`owned-changelog`** (`skills/owned-changelog/`).
