---
name: bootstrap-org
description: >-
  Use when the user asks to bootstrap an org or project, initialize an org,
  create a GitHub organization, start a company or nonprofit, scaffold a
  CLI/library/Tauri/desktop/web app, password login, password reset,
  populate org data, set up .github,
  github.io, an Antora docs hub, pick a bootstrap profile, paste a profile { }
  block, docs template, which docs template, DOCS_TEMPLATE,
  templates/docs-default.md, or create an org agent-rules overlay. Imported homepage, existing
  Netlify site, Cloudflare Pages, or another host already publishing the
  site: do not create github.io. Static site only when no homepage is
  imported. Repo About homepage, GitHub About URL, docs hub component URL.
  Named KDL profiles: oss-collective,
  product-org, nonprofit, web-app, library, cli, desktop, docs-hub, forks-org.
  Also when initting org secrets for a D org, DUB_REGISTRY_USER,
  DUB_REGISTRY_PASSWORD, or organization-level Actions secrets for DUB.
  Also when the user says org-umbrella, owned orgs list, or orgs this hive owns.
---

# Bootstrap a new organization

## Org-umbrella

**Org-umbrella** is the set of GitHub organizations this hive owns, not the personal overlay `AMDphreak/agent-rules`. The roster lives in `general/org-umbrella.md`. Use that list when a task is scoped to the org-umbrella.

**Fast path** for GitHub (or peer forge) **identity + public surface**. It is not a substitute for Business Bootstrap literature (email, vault, chat, funding, IaC). Hand those areas off when this session reaches them.

Do **not** invent a banner, legal entity, or domain. **Load a profile first** (named, attached, or pasted KDL). Poll only what the profile and prompt still leave open.

Deep commands, skip-unless table, KDL schema, and pitfalls: [reference.md](reference.md). Profiles: [profiles/catalog.kdl](profiles/catalog.kdl).

## Load a profile

Before Intake, resolve **one** profile. Overlay: catalog `defaults` → named/pasted profile → explicit prompt overrides (prompt wins).

1. **Named in the prompt** (any `profile "…"` name in `profiles/catalog.kdl`) → read `profiles/<name>.kdl`. Public list: https://devcentr.org/skills/?cat=bootstrap
2. **Attached / `@`-mentioned `.kdl` file** → read that file. If it has no `profile "…"` wrapper, treat the body as overlays on `defaults`.
3. **Inline KDL** in the prompt (`profile "…" { … }` or a `defaults { }` + tags) → parse and overlay; do not require saving it unless they ask.
4. **Implied** (“new CLI”, “Tauri app”, “D library”, “SolidStart site”) → pick the matching catalog name, announce it, continue unless they contradict.
5. **None of the above** → AskQuestion (or list) the catalog names, grouped org vs project. Do not start scaffolding until they pick one **or** say “defaults only” (catalog `defaults`; org fallback `oss-collective`, project fallback `web-app`).

House stack for **sites, docs and web apps only** unless the profile overrides: **SolidStart** on **SolidJS v2.0+ (`solid-js >=2.0.0 <3`, `@solidjs/web >=2.0.0 <3` — required for `@ui-sdk/solid` / WebMCP compatibility; do not scaffold Solid 1.x)** (`ssr` false, `preset` `"static"`) + **solid-ui** + Tailwind + mandatory **WebMCP** (`agent-operable-web-ui`), **pnpm**, **dprint**, allow-list gitignore, **Antora + Valentus v2**, GitHub Pages, Cloudflare **dns-only** in front of github.io. Do not re-poll the framework after a profile loaded.

**Language:** libraries, runtimes, frameworks and CLIs use the org's primary language from its design docs (for example D for FreeCLI and dlang-supplemental). If the design docs do not settle it, ask the human. Never default to TypeScript.

Why: FreeCLI/shell-framework was scaffolded in TypeScript on 2026-09-27 against a D design, because this web stack was read as a default for every repo; it was rewritten in D for 0.1.0.

Announce the loaded profile name, `kind`, and the skip/session_scope tags in one short line, then continue.

## Intake (poll first)

Batch remaining questions (AskQuestion when available). Skip items the profile already set.

**Must know** (not in KDL profiles)

- One-line purpose; what is **in** vs **out** of this banner/repo
- If `kind` is **org**: login / slug (or candidates), display name, empty org already in the UI or still deciding
- If `kind` is **project**: owner (user vs org), repo name (or candidates)

**Ask when missing and not skipped by the profile**

- Custom domain bought / verified? (else github.io)
- Sibling / partner orgs to cross-link (do not absorb; footers: one homepage entry point per org — `general/partner-org-entrypoints.md`)
- Repos to transfer vs leave (org)
- Auth/login this session? (`web-app` then Netlify overlay). A password, passphrase, or PIN needs a reset on the sign-in surface before that login is done. Same rule for a CLI, app, or service. Detail: `general/login-reset.md`.
- Registry / language (`library`)
- Legal entity needed *this session*? Profile default is no
- Docs template, when `kind` is **org** (ask once): suggested default is `templates/docs-default.md` in `dev-centr/agent-rules` (https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md). Accepting the suggestion records that URL. A different template records the path or URL they name. Write `## Docs template` into `{org}/agent-rules/AGENTS.md` and the same URL into `{org}/.github/AGENT-RULES.md`. For `dev-centr`, record it in `dev-centr/agent-rules/AGENTS.md`. If `DOCS_TEMPLATE` is already in the org overlay, do not ask again. Do not paste the template body into the org file.

When the profile or session includes a **publishable library** (or a consumer that would path-depend on an owned/unpublished library), load skill **`library-registry-choice`** before locking package/dependency metadata: check published status if consuming, ask publish vs local disk, encourage publish, suggest the registry.

Forge and stacks come from the profile. Session scope comes from the profile unless they widen/narrow it.

## Gate — should this be a new org?

Run this gate only when `kind` is **org** (or they asked for a new org alongside a project).

A new org pays off when there is a **name that belongs on a landing page**, roughly **3–5 projects** they would ship under that banner, and a reason outsiders follow the **org** not the person.

Otherwise keep work on the personal account (topics, lists). Do not fold a sharp sibling org into a vague umbrella. Aligned peers: **cross-link, do not absorb**.

If the gate fails, stop after saying so. If it passes, proceed. For `kind` **project**, skip the gate and use the project checklist.

## Stance

- User often **creates the empty org in the GitHub UI**. Populate; do not block on automating org creation (`gh` cannot fully replace that UI).
- Copy is for **visitors**, not the maintainer or the agent. Philosophy and “division of labor” live on the **site/docs**, not as agent notes on the profile. Full gate: **Audience / point of view** in `general/documentation.md` (chat commissioner ≠ published reader).
- **Minimal profile.** Settings + website already hold name, URL, and notable repos. Do not restack those on `profile/README.md`.
- **Allow-list gitignore** (`*` then `!path`). Update it when adding files. Never allow-list `machine.md`.
- Changelogs, About descriptions, and README hub links belong on new repos.
- **Do not commit or push unless asked.**
- UI-bound: org creation, avatar upload, enabling Pages the first time, buying/verifying a domain, Cloudflare dashboard clicks.

## Phases

Copy the checklist and tick as you go. **Skip** phases the session scope and [reference.md](reference.md) skip-unless table exclude.

```
Org bootstrap (kind org):
- [ ] 0 Profile + intake + gate
- [ ] 1 Org identity (About / website / location)
- [ ] 2 Logo + 256px avatar asset
- [ ] 3 Public .github profile
- [ ] 3a Agent-rules overlay (house workflow - pointer repo, not a submodule)
- [ ] 3b Org CI secrets (D orgs: `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD`; docs hubs: `DOCS_DISPATCH_TOKEN` org-level for public repos, repo-level for private repos on GitHub Free — skill `subscribe-docs-hub-rebuild`)
- [ ] 4 Public website
- [ ] 5 Docs hub (one per org)
- [ ] 6 News vs blog (split)
- [ ] 7 Partners, transfers, personal-hub update
- [ ] 8 Domain / email / infra (hand off - optional)

Project bootstrap (kind project):
- [ ] 0 Profile + intake
- [ ] 1 Repo identity (About / homepage / license)
- [ ] 2 Scaffold per profile (library / cli / desktop / web-app)
- [ ] 2a Repo essentials: encoding-guard caller workflow + `.github/dependabot.yml` (github-actions, grouped, monthly) + `.github/workflows/notify-docs-hub.yml` (when repo has `docs/` or `public/.well-known/design-system.kdl`, calling `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main`)
- [ ] 3 SolidStart static marketing site only if this project has no homepage on any host
- [ ] 4 Docs contribute to the org hub (no second public docs site)
- [ ] 5 Product Essentials Band A for that artifact type
```

### 1. Identity

`gh api user` then `gh api orgs/{org}`. PATCH name, description, `blog` (public **site** URL — not docs, not github.com), company, location.

After repos exist: per-repo About description + homepage (`gh repo edit`). Website field on the **org** is the public site.

**Repo About homepage** (`--homepage`) when creating or bootstrapping a project — pick in this order:

| Repo kind | Homepage |
| --- | --- |
| **Product** with its own public domain or dedicated subdomain (e.g. `https://app.example.com`, `https://myproduct.dev`) | That product/site URL |
| **Main** / marketing site repo (`{org}.github.io`, Pages site root, or the designated org landing repo) | Org public site URL (same as org `blog`) — not the docs hub |
| **Everything else** that has (or will have) docs on the org hub — libraries, CLIs, tools, satellites | Org docs hub **component** URL (e.g. `https://docs.devcentr.org/<component>/`) |
| No docs yet and no product/site URL | Leave empty until docs or a product URL exists; do not invent a dead link |

Do **not** point satellite repos at a per-repo Antora Pages URL. Detail: [reference.md](reference.md); hub wiring: skill `antora-org-site`.

### 2. Brand

SVG mark in `.github` **`profile/assets/`** (and later site/docs). Export a **256×256 PNG** for Settings → General avatar (user uploads). Harbor revisions under `profile/assets/brand/`; copy into site favicon/docs UI. Skill **`github-profile-assets`** for layout and export.

If a logo already exists, copy all variants — do not redesign unless asked.

A new product app (GUI, CLI with an exe, installer, web app) also needs its own app icon from the first scaffold: skill `app-icon` (`general/app-icon.md`).

### 3. Public `.github` profile

Create **`{org}/.github` as a public repo**. GitHub renders only `profile/README.md` (Markdown). Repo-root `README.md` is for maintainers.

Settled profile recipe:

1. Centered logo
2. Horizontal rule
3. 1–3 centered pitch lines (**no** H1 restating the org name)
4. Optional short affiliation / sibling line
5. Nothing that duplicates Settings or the website nav (no “Start here”, no notable-repo lists, no second copy of site/news/docs URLs unless the site does not exist yet)

`.github-private` only when **member-only text actually differs**. Same copy → do not keep a private profile.

Optional in `.github`: `workflow-templates/` only if they will publish org starters; changelog on bootstrap.

### 3a. Agent-rules overlay (house workflow)

This step is **this hive's org init**, not a GitHub or industry default. Skip for orgs the user does not own, third-party banners, or when they say they do not want house agent-rules.

Do **not** `git submodule` `dev-centr/agent-rules`. A submodule pins a SHA; wrapper clones go stale. Shared rules and agent skills live in one canonical clone (`$CODE_ROOT/github.com/dev-centr/agent-rules`). Install skills per `$CODE_ROOT/harness.md`.

After `{org}/.github` exists, run:

```powershell
pwsh $CODE_ROOT/github.com/dev-centr/agent-rules/scripts/setup-org-agent-rules-wrapper.ps1 -Org {org}
```

That creates `{org}/agent-rules` (pointer README + overlay `AGENTS.md` only) and writes `{org}/.github/AGENT-RULES.md`. Org-only text stays in the wrapper - including org settings such as `PROJECT_MANAGEMENT` + `PROJECT_MANAGEMENT_URL` (team-task tool; ask during intake, default `github-projects`; skill `human-task-list`) and `DOCS_TEMPLATE` (the docs template chosen at intake; suggested default `https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md`). Pass `-DocsTemplateUrl` when they chose a different template. The script never overwrites an existing wrapper `README.md`, overlay `AGENTS.md`, or `.github/AGENT-RULES.md`: it creates missing files and only appends missing sections (e.g. `## Org settings`, `## Docs template`), printing what it skipped. Shared changes: PR `dev-centr/agent-rules`. Details: [reference.md](reference.md).

### 3b. Org CI secrets (D orgs)

When the org's primary language is D, or this session includes publishing to code.dlang.org, init the GitHub organization Actions secrets `DUB_REGISTRY_USER` and `DUB_REGISTRY_PASSWORD` once (skill `publish-to-dub`, § Init org secrets; pipe rules in skill `secret-pipe`).

Check `gh secret list --org {org}` first and create a name only when it is missing. Do not add these secrets per repo when the org can store org secrets. Workflows keep `${{ secrets.DUB_REGISTRY_USER }}` / `${{ secrets.DUB_REGISTRY_PASSWORD }}`.

### 4. Public website

Generate a new static site only when this init is **not** importing a homepage.

An imported homepage is a public site that already exists for the org or the project being brought in, on any host: Netlify, Cloudflare Pages, Vercel, an existing custom domain, or another Pages site. A transfer, a rename, or a URL the user names in the same session counts.

| Situation | Do |
| --- | --- |
| A homepage is being imported | Do not create `{org}.github.io` or a second static marketing site. Do not leave a stub. Org `blog` and the About homepage are the imported URL. |
| No homepage is imported, and there is no custom domain | Create `{org}.github.io` (SolidStart static, unless the profile overrode the stack) |
| No homepage is imported, and the domain is bought and TXT-verified | Create that Pages site, then CNAME. DNS stays **grey-cloud** (not proxied) in front of github.io |
| A product hostname and an org homepage are both real | Keep them separate. If the imported site is the one they treat as the public homepage, it is the homepage. Do not add github.io beside it. |

Use the loaded profile’s `site { }` for stack and host **when** a site is generated. `generate "only-if-no-imported-homepage"` on `defaults` is that gate. Wire prominent **Explore the docs »** once a docs hub exists. After org birth, update the **personal** hub/org list if they have one.

### 5. Docs hub

**One public docs site per org.** Product repos contribute `docs/`; they do not each publish a second public docs site.

Use the loaded profile’s `docs { }`. House default is one Antora hub (`{org}/docs`) with Valentus **v2** (not a stray `2.0.0` tag). Playbook start paths must exist on each source’s default branch.

- **Rebuild triggers (required):** the hub workflow must subscribe to `repository_dispatch` (`docs-source-updated`, `extension-updated`, `link-cache-invalidate`) and allow deploy on `repository_dispatch`. Every content-source repo gets `.github/workflows/notify-docs-hub.yml` calling `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main` (skill `subscribe-docs-hub-rebuild`).
- **Decoupled design system:** publish `public/.well-known/design-system.kdl` on the org marketing site (watching it in `notify-docs-hub.yml`) and consume it from the Antora hub via `@antora-supplemental/design-system` instead of coupling docs builds to the marketing build.
- **Living wiki companion (optional):** offload fast-moving reference tables and collaborative catalogs to the shared multi-tenant `antora-wiki` service via skill `org-wiki-hybrid` (depth-1 `<domain>/wiki` or `wiki.<domain>`, plus `team.<domain>/wiki` for private collaborative wikis).

Private sources cannot be cloned with `GITHUB_TOKEN` from another repo — need a PAT / org token.

### 6. News vs blog

Do not mix.

| Lane | Use |
| --- | --- |
| **News** | Dated org chronicle, hello-world, ship notes |
| **Blog / essays** | Stance, philosophy, inward writing |

First news item may be a hello-world. Philosophy is **not** a news article and **not** the GitHub profile. Skip an empty news section.

When drafting those bodies, use skills `writing-news` / `writing-blog` if installed.

### 7. Partners and transfers

Transfer with `gh api` (see [reference.md](reference.md)). Hive paths: `$CODE_ROOT/<host>/<owner>/<repo>`; forks → `.forks/`; clones → `.clones/`. Update remotes, About homepages, personal hub, sibling docs. Delete leftover **personal-account stubs** (`user/{org}`, `user/{org}-private`) that belonged on the org.

Partner / related footers and homepage partner rows: **one entry point per org** (homepage preferred; not homepage + docs + GitHub). Detail: `general/partner-org-entrypoints.md`.

### Agent provenance prerequisite

Before the first scaffold edit, use `harness-setup` + `code-provenance` to detect
Git AI. An authorized new-machine bootstrap installs/verifies it once; supported
harnesses use native hooks, while new/unsupported harnesses use `agent-v1` with
separate harness, model and session identities. Ordinary project bootstrap on an
existing workstation reports missing tooling instead of silently installing it.
Keep workstation records in `harness.md` / `machine.md`, not the new repository.
Check owned-versus-upstream notes-sharing policy before any publication.

### Project 2a. Repo essentials (every new repo with workflows)

- `.github/workflows/encoding-guard.yml` thin caller (`general/text-encoding.md`).
- `.github/dependabot.yml` from `skills/polyglot-ci/dependabot.yml`: ecosystem `github-actions`, `directory: "/"`, `interval: "monthly"`, one group with `patterns: ["*"]`, `commit-message.prefix: "ci"`, `open-pull-requests-limit`. Monthly is the house default (weekly is noise).
- Any other workflow uses current action majors verified per `general/github-actions-versions.md` (never from memory).
- Org `.github` repo and org site / docs repos get the same essentials once they have workflows.

### 8. Domain, email, infra (hand off)

Stop fast-path identity work here unless the user asked for mail/DNS/IaC **in this session**.

Keep **human** vs **product** vs **marketing** mail on separate vendors/hosts. Inbound routing ≠ human SMTP ≠ app transactional API. Apex must not mix reputations.

Do not restate those procedures here. Point at Business Bootstrap (email tutorial, stage defaults, org `infra` pattern) and implement only what they confirmed.

When the org owns domains, each apex gets `support@`, `postmaster@`, and `abuse@`. Do not invent a `mail.` hostname, and do not enable a catch-all. `mailer-daemon@`, where that address exists, is hard-whitelisted and is not a user. Detail: `general/org-mail-addresses.md` (skill `org-mail-addresses`).

When inbound mail for a local user claims to be from an address we control, and the sending IP or DKIM signature is not ours, or a platform IP has no matching bounce id or VERP token, treat it as a spoof. Warn that person in the web UI and with a new message in their mailbox, in the same thread as the spoofed message. Do not send anything to the forged envelope sender. The operator incident still goes to the detector that reads the Feedback Loop (FBL) address `fbl@`. `abuse@` stays the public human contact. Same detail page. Draft specification: https://team.docs.userdata.cloud/home/reference/email-protocol-addendum/

## Done when

**Org.** About filled; avatar asset exists (uploaded or waiting); public `.github` + `profile/README.md` render (`?view_as=public`); house `{org}/agent-rules` overlay exists **or** was skipped as out of workflow; `DOCS_TEMPLATE` is recorded in that overlay and in `{org}/.github/AGENT-RULES.md` when the overlay was created; the public site is the imported homepage **or** a generated static site, never both; for a D org, `DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD` exist as org secrets or were flagged as impossible (skill `publish-to-dub`); session-scoped docs exist or were skipped; news/blog not conflated; deeper ops linked, not silently skipped.

**Project.** Repo About filled; scaffold matches the loaded profile; repo essentials (encoding-guard caller, monthly grouped `dependabot.yml` for github-actions) committed; Product Essentials Band A for that type is started (not deferred as polish); docs contribute to the org hub **or** were skipped; optional marketing site uses SolidStart static + solid-ui unless the profile overrode it.

## Registry readiness

Any Antora extension, theme, or paint touched here must also pass skill `antora-registry-ready` (topics, metadata, previews, scheme declarations, homepage, Antora compatibility) before it is called done.
