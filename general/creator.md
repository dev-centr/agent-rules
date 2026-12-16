# Creator rules

<!---
OWNED PROJECTS RULES MANIFEST — for projects created or owned by the developer.
Do not apply these rules to third-party open-source contributions unless explicitly requested.
--->

## Organization and GitHub

- Use `gh api` to perform repo transfers when you own the orgs.
- **Agent rules per org (house workflow, not every GitHub org):** when initializing an org this hive owns, create `{org}/agent-rules` as a pointer README + thin org `AGENTS.md` — **no submodule** of `dev-centr/agent-rules`; clone/fetch the canonical repo. Point `{org}/.github/AGENT-RULES.md` at the wrapper — do **not** submodule rules into `.github`. Script: `scripts/setup-org-agent-rules-wrapper.ps1`. Skill `bootstrap-org` phase 3a.
- **Org-umbrella:** the term **org-umbrella** means the set of GitHub orgs this hive owns. It is not the personal overlay repo `AMDphreak/agent-rules`. Roster and sources: `general/org-umbrella.md`. Skill `bootstrap-org`.
- **Issues:** file for bugs, blockers, and external coordination — not routine owned-repo work. When filing: skills **`issue-reports`** + **`issues-repo-record`** (when `ISSUES_REPO` set; always push; prefer `gh --attach` for media, keep `images/` backup); never chat-only.
- **Partner org chrome:** one entry point per org in footers / related strips — homepage preferred; do not stack docs + GitHub beside it. Detail: `general/partner-org-entrypoints.md`.

## Architecture and data

House format default. Apply it only when the current repository belongs to an org this hive initialized (`{org}/agent-rules` overlay) and that org's `AGENTS.md` adopts this section. Someone using this repository as their own rules template does not inherit it. A third-party repository does not inherit it. There is no separate house layer in the schema yet; this section is the conditional. Do not copy it into portable `user.md`.

- When this section applies, author node documents in **KDL** (`.kdl`): rules, contracts, catalogs, and settings whose reader accepts KDL. DUB package `kdl` (`dlang-supplemental/kdl-d`).
- **SDL (`.sdl`)** stays when the reader cannot accept KDL, including `dub.sdl`, prohelp `help.sdl`, bootstrap profiles, `.devcentr/file-ownership.sdl`, and `.devcentr/fonts.sdl`. A date, a duration, or a binary value is a string. A type annotation such as `(date)` or `(base64)` can mark that string. Give an anonymous node a name. Do not keep a document in SDL for those, and do not add bare date or binary syntax to KDL.
- When a reader gains a KDL loader, that org may move that reader's documents. Do not convert a file whose reader still speaks only SDL.
- JSON5 (`.json5`) when the consumer is in the JSON family. Do **not** adopt Extended SDL/XDL (`newsdlang`).
- **Ibex installers (org-umbrella only, NOT a general rule):** when this section applies, applications inside the owned **org-umbrella** (`general/org-umbrella.md`) build their installers with [**Ibex**](https://github.com/dev-centr/ibex-install-builder) (`installer.kdl` + `ibex build`), rather than hand-authoring standalone `.iss`/`.nsi` scripts from scratch. Do **not** put this requirement in portable `user.md` for general developers.

## Changelogs

- Every **owned** project records **functional** changes. Match an existing changelog’s style when one exists.
- How to create, backfill, and wire: skill **`owned-changelog`** (`skills/owned-changelog/`).
