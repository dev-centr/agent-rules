# Documentation (optional layer)

Read this file when you **author, structure, or publish** project documentation for repositories the user owns. Skip it for pure code tasks with no doc impact.

Suggested default when an org has not chosen another template: [`docs-default.md`](../templates/docs-default.md) (https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md). The org records that pointer in its committed agent-rules overlay. This file is the long gate that template applies. It is not personal always-on law. When you apply the template, or when someone asks what the org's docs rules are, link the template file.

## Audience role / point of view (required gate)

**Published docs are for the reader on the page — not for the person in this chat.**

The chat user commissioned the page. They already know the session context, house jargon, and why the change exists. The published audience does **not**: new org members, naive adopters, forge visitors, and search arrivals. Write for *them*.

**Run this gate twice:** once before drafting (name the reader role), and **again after drafting** before commit. Session context (dialectic maps, Cool URI, nickname collisions, AGENTS maps) outcompetes the stranger unless you re-check. Worked example: docs hub `agent-rules` → `case-study-agent-voice-vs-reader-voice.adoc`.

### Encode as page attributes (required)

**Primary:** put metadata in the **document header** as `page-*` attributes. **Facto** registers `@antora-supplemental/page-context`, which formats lead + footer (and HTML meta) from those attrs. Do **not** hard-code the full catalog into the body when the extension is active.

AsciiDoc house schema (minimal required attrs):

```asciidoc
= Page title
:description: Short SEO blurb (optional; Antora — not owned by page-context).
:page-audience: New Dev-Centr members and anyone adopting agent-rules on a fresh machine
:page-usage-context: Full teaching page on the docs hub (not a sidebar snippet or agent playbook)
:page-orig-author: Ryan Johnson
:page-last-author: name=Ryan Johnson; harness=Cursor; model=grok-4.7
:page-last-edited: 2026-08-25
```

Optional but encouraged when known: `page-doc-type` / `page-diataxis`, `page-status`, `page-keywords`, `page-license`, `page-lang`, `page-prerequisites`, dates (`page-created` / `page-published`), identifiers (`page-doi`, `page-url`), reviewers, etc. Full catalog + aliases: https://github.com/antora-supplemental/page-context#full-attribute-catalog

| Attribute | Required | Rendered by extension as |
| --- | --- | --- |
| `page-audience` | yes (for teaching pages) | **Audience role** (**lead** table) — **not shown** on component home surfaces |
| `page-usage-context` | when not obvious | Usage context (**lead**) — **not shown** on component home surfaces |
| `page-orig-author` | yes | Original author (**footer**; set once) |
| `page-last-author` | yes | Latest contributor — teaching **byline** (`Last updated … by …`); also footer on component homes. Set `name`, `harness`, and `model` as separate keys. The byline links to the page's commit history. |
| `page-last-edited` | yes (when you know it) | Teaching **byline** date; omitted from footer when shown in byline |
| `page-keywords` / `page-tags` | encouraged | Footer **Keywords** / **Tags** — each value links to `{page-context-keyword-base}/{slug}/` (default `/home/keywords/{slug}/`); register `@antora-supplemental/page-context/antora` so listings exist |
| `page-context-surface` | optional | `component-home` (or `home`) forces home chrome when Antora attrs are missing |

**Display vs source for agent-assisted credits:** write `name`, `harness`, and `model` as separate keys. page-context 0.8 shows `Ryan Johnson, harness Cursor, agent grok-4.7` and links that byline to the page's commit history. It does not link a profile or show an avatar. A legacy `Cursor agent on behalf of Ryan Johnson` still displays as `Ryan Johnson via Cursor` and is not labeled a harness.

### Audience role (`page-audience`) — permissions, access, expectations

Lead-table label: **Audience role** (attr remains `page-audience` for Dublin Core / compatibility). Value = the **necessary role** whose **permissions, access, and usage expectations** the page assumes. Developer ≠ User; Administrator ≠ User; GitHub Admin ≠ Member. Select the capability set — do not describe the task.

| Field | Job | Shape |
| --- | --- | --- |
| `page-audience` → **Audience role** | Role whose **permissions / access / usage expectations** match the page | Short selectable role label |
| `page-usage-context` | Surface / channel / when you are reading | Hub how-to vs sidebar reference vs start-here path |
| Opening lede | Task / situation orientation | Prose — not stuffed into Audience role |

**Prefer:** `Developers` · `End users` · `Administrators` · `GitHub org admins` · `GitHub members` · `Maintainers` · `New Dev-Centr members`

When a product has several roles, pick the one whose access model the steps assume. Do not blur Admin and Member into “people using the product.”

**Fail:** `Developers performing a specific connectome-fs task` (task padding — the role was enough; the filler is not) · “readers of this page” · stuffing the how-to *job* into Audience role · stuffing surface/channel into Audience role (`How-to on the docs hub` → Usage context)

Audience role selects **which role’s permissions and expectations apply**; the lede orients **what you are doing in that role**.

### Lede orientation (chrome is not enough)

Humans often **skip** the Audience role / Usage context lead table. Setting `page-audience` does **not** finish orientation for the body.

**Title + first paragraph must orient without the metadata table.** Echo the role in the prose when it helps (“Developers pass…”, “Administrators configure…”) *or* name the situation (“When you list files under a context bar selection…”). Lead READMEs, summaries, and concept pages with a **concrete, accessible description** of what the software visibly does for a user, blended with precise technical terms defined on first use — avoid abstract buzzword openings that obscure the actual tool. Pure imperative step-zero (“Pass context dimensions when listing…”) fails when the table is the only place the role appears — readers who skip chrome never adopt the permissions/expectations the page assumes.

Metadata and lede are **both** required: attrs for agents / Facto chrome / skimmers who read the table; lede for everyone else. Re-run `agents/editorial/titles.md` on the opening after draft — title doctrine ≠ body doctrine.

Extension: **`@antora-supplemental/page-context`** (part of **Facto**). Repo: https://github.com/antora-supplemental/page-context

### Lead / footer map (0.6+)

| Zone | Typical fields |
| --- | --- |
| Byline (teaching) | Last updated {date} by {avatar}{name} |
| Lead table | Audience role, Usage context, status / level / prerequisites, …; optional **Source** row from page-edit (`View \| Edit`) |
| Footer | Original author, classification (doc-type, Diátaxis, keywords), dates not in byline, license / DOI / locale |

### Keyword link convention

- Slug: lowercased; non-alnum → `-`
- URL: `{page-context-keyword-base}/{slug}/` (no trailing slash on the base attribute)
- Default base: `/home/keywords` (match Facto / hub `home` component)
- Listings: Antora helper `@antora-supplemental/page-context/antora` generates filtered article trees grouped by component
- Styling stays in page-context (muted underline links — not accent blue)

### Component home / portal start pages

**Never show** Audience role or Usage context on an org Antora **component home** (ROOT start page / hub portal), even when the attrs are set for agents and HTML meta. **Author / contributor metadata must be at the end** of that document (footer aside), not in the lead.

Detection (extension `0.5+`): `:page-context-surface: component-home`, or Antora `page-module=ROOT` + `page-relative-src-path=index.adoc`. Section landings (`tutorials/index.adoc`, …) keep normal lead chrome.

Fallback when page-context is missing (component home only — **footer authors, no audience lead**):

```asciidoc
ifndef::page-context-active[]
[.page-context.page-context-footer]
****
Original author:: {page-orig-author}
Latest contributor:: {page-last-author}
Last updated:: {page-last-edited}
****
endif::[]
```

### Fallback when page-context is missing

Always keep a **body fallback** for the fields readers most need — wrapped so Facto / playbooks that set `page-context-active` hide it. Teaching pages use lead orientation + authorship; **component homes** use the footer-only pattern above.

Teaching-page fallback:

```asciidoc
ifndef::page-context-active[]
[.page-context.page-context-lead]
****
Audience role:: {page-audience}
Original author:: {page-orig-author}
Latest contributor:: {page-last-author}
Last updated:: {page-last-edited}
****
endif::[]
```

| Situation | What to emit |
| --- | --- |
| Facto / playbook has `page-context` + `page-context-active` | Header `page-*` attrs **and** the `ifndef` fallback block (hidden at build) |
| Playbook has extension but forgot `page-context-active` | Prefer fix the playbook; avoid unwrapped hard-coded lists (extension would duplicate) |
| No Antora / no extension (plain AsciiDoc, Markdown) | Attrs if the format supports them; otherwise hard-code the three fields in the lead/footer |

Do **not** hard-code the extended catalog (keywords, DOI, license, …) into the body — attrs only for those. Markdown / README: short lead naming who/when + author footer line.

Markdown / README (no Antora): a short lead that names **who** and **when**; credit authors in a footer line. Prefer AsciiDoc + Facto on hub docs.

| Doc kind | Typical `page-audience` (role / access) | Typical `page-usage-context` (surface) |
| --- | --- | --- |
| Component home / hub portal | Still set (agents / meta) — **do not render** | Still set — **do not render**; authors in footer |
| Tutorial / how-to / onboarding | Role whose permissions the steps need (Developer, Admin, Member, …) — not task padding | Full-page guide; start-here path; after Tutorial |
| Explanation | Role expected to hold the model (e.g. Developers, Maintainers) | Hub article; may link out from README |
| Reference | Practitioner role looking up a fact | May be **sidebar**, in-app help, or deep link — say so |
| Changelog index | Maintainers (and readers tracking ships) | Timeline; detail pages may inherit |
| Changelog detail | Same as index unless scoped narrower | Subordinate to the index |
| Public README / profile | Forge visitor / downstream user | Repo face — not agent briefing |
| News / blog | Channel readers (see skills) | Outward record vs inward essay |

Different pages **may** target different audiences. That is expected (e.g. admin setup vs member usage). The role must match the **permissions and expectations** the page assumes — do not default every page to “new org member.”

If you cannot name the **necessary role** (permissions / access / usage expectations) **and** set `page-audience`, you are not ready to draft. If the lede still needs the lead table to make sense, you are not done drafting.

### Who “you” is

| Surface | “You” means | Must not mean |
| --- | --- | --- |
| Antora / site docs, public README, profile README | The **published reader** named in `page-audience` | The chat commissioner, the agent, “this session” |
| News body | Prefer no second person (skill `writing-news`) | Chat-only asides |
| Blog body | The essay’s reader when clarity needs it | The commissioning chat partner by name/deixis |
| `AGENTS.md`, skills, always-on rules | The **agent** | Visitors |

Do **not** mix agent-obligation copy into visitor pages. Agent playbooks stay in skills / `AGENTS.md` / `general/*`. Human setup guides may *describe* what an agent will do, but they teach the human first.

### Channel split (published vs agent)

| Channel | What belongs there |
| --- | --- |
| Published docs / blog / news | Concrete hooks, implication-dense titles when earned, casual explanation, umbrella placement for humans |
| `AGENTS.md`, skills, changelogs | Slug history, nicknames, “do not confuse with…”, Cool-URI absorb decisions, session maps, dialectic face tables for agents |

**Title doctrine ≠ body doctrine.** Fixing the H1 does not fix a briefing-memo opening. Re-run Audience role / POV + `agents/editorial/titles.md` on the lede after you draft.

### Anti-patterns (fail the gate)

- Omitting `page-audience` / author attrs
- Showing Audience role / Usage context chrome on a **component home** (attrs stay; chrome does not)
- Putting author/contributor chrome in the **lead** of a component home (footer only)
- Hard-coding extended metadata into the body when Facto/`page-context` is available (attrs + `ifndef` fallback only for audience / authors / last updated)
- Unwrapped hard-coded lists **and** the extension (duplicate chrome) — use `ifndef::page-context-active[]` or attrs-only
- Crediting only an agent, with no person in `name`
- Writing as a **chat continuation** (“as we discussed”, “per your setup”, assuming filled constants the stranger never set)
- **Insider deixis** without teaching (“this user’s machine”, “your agent probes…”) when the stranger has no “this user” yet
- Leading with **house variable soup** (`$AGENT_RULES_PATH`, `$CODE_ROOT`, …) before saying who the page is for
- Dumping **maintainer / agent notes** onto a public page (first-person “I decided…”, “start here for me”, session TODOs)
- Dumping **structural chat residue** onto a public page: slug absorb notes, “internal nickname”, “do not confuse with page X”, Cool-URI / xref migration asides, “this page remains the Y face.” Those belong in `AGENTS.md` / changelog — not the reader’s opening
- Writing the lede as **in-group poetry** (“people already chase the *thing*”) when a concrete hook exists (*URL*, *broken link*)
- Assuming the reader already joined the org, cloned the hive, or ran `harness-setup`
- Using a generic “developers” audience when the real required role is admin, member, end user, or changelog scanner
- Treating `page-audience` as done when the body lede never adopts that role (imperative step-zero that only works if the reader read the table)
- Tautological Audience role filler (“…performing a specific … task”, “readers of this page”) instead of the role that carries permissions / access / expectations
- Blurring contrastive roles (Developer vs User, Admin vs Member) into one vague audience
- Putting surface/channel or task description in Audience role instead of Usage context / lede

Motivating failure mode: architecture pages that read like an agent briefing for the commissioner instead of an onboarding guide for a naive joiner (e.g. early drafts of harness-neutral architecture). Second failure mode: how-tos with a filled Audience role row and an opening that still assumes the role (“Pass X when listing…”) because the agent treated chrome as orientation.

Worked example (titles + openings + Cool URI + chat residue): docs hub `agent-rules` → `case-study-agent-voice-vs-reader-voice.adoc`.

### Pass checks (before commit — after drafting)

1. Are `page-audience`, `page-orig-author`, `page-last-author` (and `page-last-edited` when known) set in the header?
2. Is the `ifndef::page-context-active[]` fallback present (teaching: audience role / authors / last updated; **component home: footer authors only, no audience lead**)?
3. Agent-assisted credits set `name`, `harness`, and `model` separately?
4. Facto / hub playbook registers `page-context` and sets `page-context-active` when using Antora?
5. Component home: no visible Audience role / Usage context; authorship at document end?
6. Could a smart stranger who never opened this chat follow the page?
7. Does every `$PLACEHOLDER` / jargon term get a plain gloss on first use, or a link to a prior onboarding page?
8. Would removing chat context still leave a coherent document?
9. Is agent-facing procedure elsewhere (skill / `AGENTS.md`), with the docs page teaching the human outcome?
10. Does the opening hook with **their** words (URL, broken link, rename) rather than house metaphors (“chase the *thing*”)?
11. Does paragraph one **orient without the Audience role table** (role and/or situation in the prose — not chrome-only)?
12. Is `page-audience` the **necessary role** (permissions / access / usage expectations), not task filler? Is surface/channel in `page-usage-context`?
13. Are slug / nickname / “do not confuse with…” / Cool-URI notes **absent** from the body (they live in `AGENTS.md` / changelog)?
14. Does the **page slug / filename match the public H1** (unless you can name who still needs the old URL)?
15. Did you re-check this list **after** drafting — not only before?

Skills that ship visitor copy must re-check this gate: `antora-org-site`, `public-readme`, `bootstrap-org` (profile/site), `owned-changelog` (reader-facing summaries), `writing-news`, `writing-blog`.

## Author credits

| Field | Attribute | Lifecycle |
| --- | --- | --- |
| **Original author** | `page-orig-author` | Set once; never overwrite on later edits |
| **Latest contributor** | `page-last-author` (+ optional `page-last-edited`) | Update on meaningful content changes |

### Attribution strings

Use separate fields. A model id is not too long, and it is not a secret. The old one-slot string put whatever the agent typed into a single credit, and the byline treated that whole string as the product. `Grok 4.7` in that slot is the model written where a harness name was expected.

| Field | What to write |
| --- | --- |
| Person | `name=Ryan Johnson` |
| Harness | `harness=Cursor` — the product that ran the session (`Cursor`, `Claude Code`, `grok-bot`) |
| Agent | `model=grok-4.7` — the id the harness exposed, version included when that id has one |

```asciidoc
:page-last-author: name=Ryan Johnson; harness=Cursor; model=grok-4.7
```

- Human only: `name=Ryan Johnson` (or a plain `Ryan Johnson` when no agent was involved).
- Do **not** list only the agent. Do **not** invent a model id. If the harness does not expose one, omit `model`.
- Do **not** put the model in `harness`, and do **not** put the harness in `model`.
- A legacy `Grok 4.7 on behalf of Ryan Johnson` line is one unlabeled credit. Leave old pages as they are unless you know the harness and the model for that edit. Do not guess a split.
- Backfill from git when the human name is missing: first commit adding the file → original; latest substantive → latest. If unsure the edit was agent-assisted, credit the human alone.

The byline links to that page's commit history. It does not link a person's profile. Contributor profile links belong on the forge history page.

### Contributors graph

GitHub's contributors graph counts the commit author and a `Co-authored-by: Name <email>` trailer when that email belongs to a GitHub account. A GPG signature does not add a contributor. Git notes do not either.

Cursor shows up because the Cursor app adds `Co-authored-by: Cursor <cursoragent@cursor.com>`, and that mailbox is the `cursoragent` account. Grok has no such account. Writing `Grok 4.7` into a byline or a `Model` trailer does not create a graph entry. A harness appears on the graph only when a real GitHub account exists for it and the commit trailer uses that account's email. Do not invent an email for Grok, xAI, or a model.

Changelog **detail** pages may inherit from the index when thin stubs; otherwise set their own attrs.

### Pass checks (authors)

1. Both original and latest attrs are present.
2. Agent-assisted edits set `name`, `harness`, and `model` on separate keys. A model id is not written into `harness`.
3. Original was not overwritten by a later edit.

## Illustrations and figures (default)

When you **add or substantially update** visitor-facing docs (explanations, how-tos, curated lists, architecture, onboarding), ship **at least one orientation visual** unless the page is pure tabular reference or a thin changelog stub.

Prefer, in order:

1. **Local diagram** — Mermaid / PlantUML (Kroki) and/or a hand SVG under `modules/.../images/` (Antora `_images/`)
2. **Screenshot or mockup** — real UI, not decorative noise; crop to the one idea
3. **Source thumbnail / still** — e.g. YouTube `hqdefault` / `maxresdefault` saved locally when hotlinking is brittle

For every new, exported, or substantially edited diagram, load skill **`diagram-svg-output`**. Fixed renderer colors are not sufficient: preserve the editable source and ship a standalone SVG with semantic tokens, bundled light/dark presets, concrete fallbacks, accessibility metadata, and verified unclipped rendering. Use fixed or paired outputs for consumers that cannot resolve CSS.

Rules of thumb:

* Wall-of-text concept pages without a figure are incomplete — add the figure before calling the doc done.
* Quote AsciiDoc alts that contain commas: `image::file.svg[alt="A, B, C",width=720]` (unquoted commas break attribute lists).
* Prefer **committed** images over remote-only CDN links for Antora hubs; Markdown profile pages may hotlink thumbnails.
* One job per figure; caption or nearby sentence must say what to notice.
* PRs that change UI: skill **`draft-pr`** still wants screenshots in the PR body.

### Pass checks (figures)

1. Does a stranger get a spatial or visual orientation within one screen of the lead?
2. Is the figure local (or an intentional durable hotlink)?
3. Are alts descriptive and comma-safe in AsciiDoc?

## Structure

- **Diátaxis** (tutorials, how-to, explanation, reference).
- Help manuals (CLI help, local man pages, guides): skill **`conceptual-order-help`** — simpler concepts with fewer dependencies first, unless the help system is more advanced than a commonplace linear manual.
- Public README face: skill **`public-readme`**. Blanks: `dev-centr/readme-template`. Hand-edit per repo.
- Antora sites / hubs: skill **`antora-org-site`** (Valentus is a suggestion — confirm; lean theme + **Facto** compose pack — Valentus + Lunr + STEM + Kroki + **page-context** — `agents/engineering/antora.md`). **Stack/extension mock content:** `demo-data` baseline + supplements via git `content.sources` — skill **`antora-org-site`** → `demo-data.md`; catalog https://docs.antora-supplemental.org/docs/ROOT/proposals/demo-data-catalog.html. Encoding: skill **`fix-docs-encoding`**. Page metadata: `page-*` attrs + `ifndef::page-context-active[]` fallback (`general/documentation.md`).
- Changelogs: skill **`owned-changelog`**. Shippable apps: skill **`ship-app`**. PRs: skill **`draft-pr`**.

## Antora page title = nav label (one name)

**One canonical title per page.** The document H1 (`= Title`), any `:navtitle:`, and the link text in `nav.adoc` must be the **same string**. Do not invent a shorter “nav name” that means something different from the article title.

Why: mismatched names break search memory, changelogs, xrefs, and agent/human recall (“I swear the page was called X”).

### Slug = public title

**Default:** the on-disk page id (filename without `.adoc`) and the published path segment **match** the public H1 (kebab-case). Same rule for blog/demo slugs on org sites.

- Prefer: H1 *An alternative to URLs* → `an-alternative-to-urls.adoc`
- Fail: leave an opaque Cool-URI absorb slug (`navigating-by-content`) when the title has moved and **nobody** depends on the old URL

**Keep an absorb redirect** only when you can **name who still hits the old path** (external inbound, worth-preserving indexes). Record that decision in `AGENTS.md` / changelog — never as reader-facing opening copy. Titles module: `agents/editorial/titles.md`.

### How to author

1. Write a **short H1** that also fits the sidebar (cold-reader gate still applies — see `agents/editorial/titles.md`).
2. Prefer **no** `:navtitle:` — Antora falls back to the document title when `nav.adoc` omits link text (`xref:page.adoc[]`) or when link text matches the H1.
3. If `nav.adoc` uses explicit link text, it **must equal** the H1 exactly.
4. Do not keep a divergent `:navtitle:` “just in case.”
5. Name the file / slug after the H1 unless an absorb exception (above) applies.

### Section landings — linked parents (not Overview)

Capability / Diátaxis area landings stay on disk as `…/index.adoc` with H1 = the area name (`= Email`, `= Org infra`, `= How-to Guides`). With playbook `urls.html_extension_style: indexify`, Antora publishes the folder path (`…/email/`, `…/how-to/`) — that is the public/canonical face.

In `nav.adoc`, use a **linked parent** whose link text **equals the H1**. Nested pages hang under it with `**` (and deeper). Do **not** use a dotted section header plus an Overview child:

```asciidoc
* xref:email/index.adoc[Email]
** xref:email/how-to/….adoc[…]
```

Not:

```asciidoc
.Email
* xref:email/index.adoc[Overview]
```

Do **not** invent `overview.adoc`. Do **not** advertise `index.html` (or `overview.html`) in prose, hard-coded hub links, or changelogs; prefer trailing-slash folder URLs or xrefs.

Component / module **start pages** stay `ROOT/pages/index.adoc` (Antora default `start_page`) unless `antora.yml` sets a different `start_page`.

### Hub aggregator component (`home`)

Org **hub** playbooks (`{org}/docs`) use a dedicated component:

| Piece | Rule |
| --- | --- |
| `antora.yml` | `name: home`, `title: Home` |
| Playbook | `site.start_page: home::index.adoc`; sources use `start_path: docs` (repo folder, not component id) |
| Hub index | Portal-branded H1; `:navtitle: Overview`; first nav item `* xref:index.adoc[Overview]` |
| Avoid | Component named `docs` when `site.url` already ends with `/docs` (`/docs/docs/` URLs) |

Product components keep normal title rules below. Detail: skill `hub-home-overview`; Dev-Centr hub page `publishing/hub-home-component.adoc`.

**With `@antora-supplemental/site-nav-tree`:** the component root already links to the start page. Do **not** also put `* xref:index.adoc[Component Title]` as the first nav item — that creates Component > Component. Linked parents are for **section** landings inside the component (`Email`, `How-to Guides`), not for repeating the component title. The extension also unwraps that duplicate when present.

### Antora nav: never mix `.Title` with sibling linked parents

In Antora `nav.adoc`, a dotted line (`.Tutorials`, `.How-to`) starts a **titled list**. That titled block **owns every following `*` item** until the next `.Title`. Mixing a dotted header with sibling `* xref:…` linked parents silently nests those siblings as children of the titled list — How-to / Reference / Explanation disappear from the top level even though the AsciiDoc still looks like peers.

**Do not** mix `.Title` / dotted nav headers with sibling `* xref:…` linked parents in the same list.

| Bucket | Pattern |
| --- | --- |
| Diátaxis (or other) bucket **without** a landing page | Unlinked parent `* Label` + `**` children — **not** `.Label` |
| Bucket **with** `index.adoc` | Linked parent `* xref:…/index.adoc[Label]` + `**` children |

Wrong (`.🎓 Tutorials` absorbs the next `* xref:` How-to as a nested child):

```asciidoc
.🎓 Tutorials
* xref:tutorials/foo.adoc[…]
* xref:how-to/index.adoc[How-to Guides]
** xref:how-to/bar.adoc[…]
```

Right — no landing:

```asciidoc
* 🎓 Tutorials
** xref:tutorials/foo.adoc[…]
* xref:how-to/index.adoc[How-to Guides]
** xref:how-to/bar.adoc[…]
```

Right — with landing:

```asciidoc
* xref:tutorials/index.adoc[Tutorials]
** xref:tutorials/foo.adoc[…]
* xref:how-to/index.adoc[How-to Guides]
** xref:how-to/bar.adoc[…]
```

### Pass checks (titles / nav)

1. H1 equals `nav.adoc` link text (or nav uses empty `xref:…[]` / omits text so the title wins).
2. No `:navtitle:` unless it is identical to the H1 (prefer deleting it).
3. Area landings: linked parent = H1; children under `**`; file remains `index.adoc`; no `.Section` + Overview pattern.
4. No `.Title` dotted headers mixed with sibling `* xref:…` linked parents in the same nav list; buckets without a landing use unlinked `* Label` + `**`, not `.Label`.
5. Hub playbooks use `urls.html_extension_style: indexify` so public URLs are folders; outbound absolute links use trailing-slash paths, not `…/index.html`.

## Glossary

Glossaries define domain-specific vocabulary — they are not dumping grounds for ordinary English or product UI instructions. Detail: skill `glossary-authoring`.

- **Inclusion bar:** define only terms with a specific, non-obvious meaning in this org, architecture, or product (domain abstractions such as `entity`, internal primitives, specialized jargon, or overloaded words used in a narrower technical sense). Exclude commonplace English and general software terms (`user`, `account`, `workspace`, `organization`, `project`, `folder`, `settings`) when they keep their ordinary meaning — even if another term definition or naming guide references or contrasts them.
- **What it is, not how to use it:** glossary entries explain *what a thing is*, not UI copy directives, rejected labels, workflows, or rules for operating a screen. Keep naming policy and UI label mandates in nomenclature guides or product specifications. Write self-contained prose in neutral dictionary tone — no AI-isms, chat-window framing, or unstated screen context that a reader arriving from a direct link cannot see.
- **Lead-plus-detail structure:** **Paragraph 1** is one crisp, self-contained short definition sentence (used as the section summary, hover tooltip, and `glossary.json` description). **Paragraphs 2+** add boundaries, structure, or examples **without repeating Paragraph 1**, because inline term expansion and direct term pages display Paragraph 1 immediately above Paragraphs 2+.
- **Antora glossary hygiene (`@antora-supplemental/glossary`):** never list individual `glossary/<term>.adoc` files in `nav.adoc` (seat only `xref:glossary.adoc[Glossary]`); mark term pages `:hide-page:`; do not hand-author `glossary.adoc` or `glossary/letters/*.adoc`.

## Titles for news, blogs, and essays

**Cold reader + enthymeme:** title and first paragraph must orient a stranger out of thin air — load **`agents/editorial/titles.md`** (implication-dense titles, agent self-test, new-idea rejected-assumption check). Teaching page: docs hub `agent-rules` → `editorial-titles.adoc`. No shape checklists.

Channel stance (bodies, not title formulas):

- **News** faces **outward** — what entered the shared record → skill `writing-news`
- **Blog / essay** faces **inward** — ideas, craft, thinking in public → skill `writing-blog`
- **Changelog** is neither — shipping minutiae stay in Antora / `/changelog`

If announcing that a thing exists → news. If thinking through a claim or how to see → blog.

Site `STYLE.adoc` = thin pointer only if present. Project facts → `AGENTS.md`. Workstation → `$CODE_ROOT/machine.md`. Harness → `$CODE_ROOT/harness.md`.

## News and blog body copy (anti-terse)

Do **not** ship telegraphic bullet-essay posts on the News/blog channel.

**Resource (required reading before drafting):** Laurie Hertzel, [Six Writing Tips for Crafting Scenes](https://niemanstoryboard.org/2005/03/24/six-tips-for-crafting-scenes/).

1. Write with a camera angle
2. Use both scene and summary
3. Telling details and metaphor
4. Vary pace
5. Move forward/backward in time with clear cues
6. End scenes with pull-forward completion

For **news body** use skill `writing-news`; for **blog body** use `writing-blog`. See [`skills/CATALOG.md`](../skills/CATALOG.md).
