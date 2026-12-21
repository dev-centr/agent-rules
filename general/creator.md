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

- When this section applies, author node documents in **KDL** (`.kdl`): rules, contracts, catalogs, manifests, help files, profiles, and settings. DUB package `kdl` (`dlang-supplemental/kdl-d`).
- **SDL (`.sdl`)** stays **only** for `dub.sdl` (where DUB requires `.sdl` alongside `dub.json`). A date, a duration, or a binary value is a string in KDL. A type annotation such as `(date)` or `(base64)` can mark that string. Give an anonymous node a name. Do not keep or author non-`dub.sdl` documents in SDL, and do not add bare date or binary syntax to KDL.
- JSON5 (`.json5`) when the consumer is in the JSON family. Do **not** adopt Extended SDL/XDL (`newsdlang`).
- **Ibex installers (org-umbrella only, NOT a general rule):** when this section applies, applications inside the owned **org-umbrella** (`general/org-umbrella.md`) build their installers with [**Ibex**](https://github.com/dev-centr/ibex-install-builder) (`installer.kdl` + `ibex build`), rather than hand-authoring standalone `.iss`/`.nsi` scripts from scratch. Do **not** put this requirement in portable `user.md` for general developers.

## Changelogs

- Every **owned** project records **functional** changes. Match an existing changelog’s style when one exists.
- How to create, backfill, and wire: skill **`owned-changelog`** (`skills/owned-changelog/`).

## Docs, Wiki, and Design System (org-umbrella)

- **Signalled docs hub rebuilds:** every content-source repo in an owned org ships `.github/workflows/notify-docs-hub.yml` calling `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main` (`DOCS_DISPATCH_TOKEN` org-level for public repos, repo-level for private repos on GitHub Free). Every org docs hub (`{org}/docs`, `{org}/team-docs`) subscribes to `repository_dispatch` (`docs-source-updated`, `extension-updated`, `link-cache-invalidate`) and allows deploy on `repository_dispatch`. Skill **`subscribe-docs-hub-rebuild`**.
- **Hybrid living wiki:** offload fast-moving reference tables, templates, and collaborative notes outside the Antora compile pipeline onto the shared multi-tenant `antora-wiki` service (`@antora-supplemental/wiki-bridge`, public and private tenants, Domain Connect for subdomain onboarding). Skill **`org-wiki-hybrid`**.
- **Decoupled design-system sync:** keep docs CI separate from marketing CI; publish machine-readable `public/.well-known/design-system.kdl` beside `/.well-known/identity.json` and consume it automatically via `@antora-supplemental/design-system` (Antora) and `antora-wiki` tenants. Watch `public/.well-known/design-system.kdl` in the marketing site's `notify-docs-hub.yml`.
- **Origin namespace:** prefer depth-1 audience origins (`<domain>/docs`, `<domain>/wiki`, `team.<domain>/docs`, `team.<domain>/wiki`) over depth-2 `team.docs.<domain>` / `wiki.docs.<domain>` for new orgs and migrations (`general-knowledge` `explanation/infrastructure/org-web-surface-architecture.adoc`).
