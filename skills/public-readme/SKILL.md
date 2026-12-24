---
name: public-readme
description: >-
  Use when creating or revising a public README, README.md, or README.adoc;
  GitHub-facing repo face; GitLab README; Best-README; Explore the docs;
  shields.io badges; Built With; contrib.rocks; for-the-badge chrome;
  visitor-facing README; naive reader repo face; README entry point;
  README stands alone; reader has not opened the docs; AsciiDoc TOC;
  table of contents above the header; toc::[]; :toc: macro;
  details summary Table of Contents; toc-title.
---

# Public README

Repo **face** layout for owned / org repositories. Not product docs (those stay in `docs/`). Blanks: [dev-centr/readme-template](https://github.com/dev-centr/readme-template). Hand-edit per repo — do not batch-script rewrites.

**Audience:** the forge visitor / downstream user — never the chat commissioner. Apply **Audience / point of view** in `general/documentation.md` before drafting. Lead with who the README is for. Wrong voice = maintainer notes, session TODOs, or agent briefing paste.

**Entry point.** The README is the entry point. Readers often never see the docs site first. Write it so it stands alone: what this is, who it is for, and the first action. A usage or getting-started section follows conceptual order (skill `conceptual-order-help`): simpler first commands before dependent ones.

When the real entry is a longer doc, the top of the README says so in one or two sentences and links both:

- the in-repo source of that doc (a path or AsciiDoc xref that survives a published URL move)
- the published page URL when one exists

Do not write the README as a sequel to a page the reader has not opened. Do not put task-write-up or docs-build pipeline asides in the README ("the task write-up is…", "published on the next docs build").

**GitHub is the default adapter** (known to work). Other forges: same sections and chrome; swap metric URLs; do not copy GitHub-only AsciiDoc `ifdef::env-github[]` unless that host needs it.

Full templates and trapped-badge notes: [reference.md](reference.md).

## Portable job

- Centered header: badges + title + one-liner + quick links in **one** block
- Linked metric badges (destination = the thing represented, never the shield image URL)
- Org repos with a docs hub: **Explore the docs »** text link → hub component URL, not a second per-repo Antora Pages site. No extra Docs/CI shield that fights the established chrome
- Align GitHub **About homepage** with that same hub component URL for ordinary project repos (exceptions: org main/marketing site, or a product with its own domain/subdomain — skill `bootstrap-org`)
- TOC when more than three sections, under the centered header. Markdown: `<details><summary>Table of Contents</summary>` after the header `</div>`. AsciiDoc: `:toc: macro`, an empty `:toc-title:`, and one `toc::[]` between passthroughs that open and close that same `<details>` block, after the header. On GitHub, bare `:toc:` places the TOC above that header, and `:toc: preamble` emits no TOC, because this header is not an AsciiDoc document title
- **Built With** grouped by role (runtime / UI / docs / packaging), not a sticker row
- Section back-to-top; Contact from real profile fields; omit empty Roadmap/Acknowledgments
- Do not add a Docs/CI chip to the header unless that repo already uses one
- Schema.org JSON-LD belongs on the public HTML page (docs hub or product site), not in the README. A library's public page type is `SoftwareSourceCode`. Skill `web-crawlability`

## Repo root hygiene

The root is the repo face: README, LICENSE, contributor guides (`CONTRIBUTING`, `STYLE.adoc`, `SECURITY`), build/manifest files, and at most a changelog. Saved prompts, generated reports, analyses, and migration notes never sit loose in the root - file them in `changelog-details/history/` (root in repos without a docs site; `docs/modules/<module>/pages/changelog-details/history/` in Antora repos) (skill `owned-changelog`, *History artifacts*). Throwaway verification files stay in agent scratch (skill `agent-temp`). In Antora repos a root `CHANGELOG` is only a stub linking the published Antora changelog.

## Host adapters

| Host | Metric badges / links | Markup notes |
| --- | --- | --- |
| **GitHub (default)** | `shields.io/github/…`; dest `github.com/OWNER/REPO/{graphs/contributors,network/members,stargazers,issues,blob/BRANCH/LICENSE}` | HTML `<a href><img>` **inside** `<div align="center">` — GFM does not resolve Markdown links there. `contrib.rocks` optional on full tier. AsciiDoc face: HTML passthrough header; keep `link=` on local `image:` macros. |
| **GitLab / others** | Equivalent host badge APIs and forge paths (`/-/issues`, forks, stars). shields.io has GitLab metrics. | `<div align="center">` usually works. Native AsciiDoc is often fine without `env-github`. Skip contrib.rocks unless that host is supported. |

**Registry listing copy** (npm, crates.io, code.dlang.org): keep or add a root `README.md` even if deep docs are AsciiDoc. Do not delete or rename that file. code.dlang.org reads `/README.md` only and renders it as Markdown. `README.adoc` is not the registry page. GitHub shows `README.md` when both exist, so the Markdown listing has to carry install and use, not a one-line pointer.

**Fork of upstream:** retain upstream’s face format.

## Tiers

| Audience | Layout |
| --- | --- |
| User-facing / downstream | Full chrome |
| Internal / non-downstream | Simplified shields + About + install/usage + License/Contact |
| Skip | School, org `.github` profiles, archived, tap/registry-instruction-only, empty repos |

## Internationalized READMEs (`README.<locale>.<ext>`)

Keep root `README.<ext>` as the forge default. Place translations in `readme/README.<locale>.<ext>` (recommended for 3+ locales, following `Ray-lea/Argus`) or root `README.<locale>.<ext>` (for 1–2 locales), using canonical BCP 47 tags with valid ISO 639 primary subtags (so `README.dev.md` or `README.old.md` are never misclassified). Optionally declare the root default's language with `<!-- readme-locale: <tag> -->` (Markdown/CentrMark) or `:lang: <tag>` (AsciiDoc). Wrap any GitHub hand-linked language switcher in `<!-- readme-i18n:start -->` / `<!-- readme-i18n:end -->` so conforming viewers (DevCentr Projects, DevCentr Home, PackageHub) strip the duplicate bar when rendering their native switcher. Full spec: https://docs.devcentr.org/general-knowledge/reference/readme-internationalization/.
