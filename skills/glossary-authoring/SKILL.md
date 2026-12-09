---
name: glossary-authoring
description: >-
  Use when creating, editing, reviewing, or pruning a glossary, glossary term,
  glossary.adoc, glossary/*.adoc, nomenclature page, term definition,
  antora-glossary, or deciding whether a word belongs in a glossary; when
  removing superfluous definitions of commonplace words or rewriting
  AI-sounding glossary prose; when structuring short lead definitions vs
  extended details or wiring glossary nav.adoc.
---

# Glossary authoring

Canonical rule: [`general/documentation.md`](../../general/documentation.md#glossary).

## Inclusion test

Include a term only when **at least one** holds:

1. It names a domain abstraction or internal primitive whose boundaries a reader cannot infer from ordinary English (`entity`, `facto-stack`).
2. It uses an everyday word in a narrower, binding technical sense inside this org or product.
3. Its definition prevents ambiguity across multiple systems or specs.

Exclude commonplace English and general software terms (`user`, `account`, `workspace`, `organization`, `project`, `folder`, `settings`) when they retain their ordinary meaning — even when another glossary definition references them or a nomenclature guide forbids them as UI labels.

## Scope & tone

- **What it is, not how to use it:** define the concept itself. Keep workflows, naming bans, UI copy mandates, and screen usage rules in nomenclature guides, how-to guides, or product specs.
- **Self-contained context:** a reader often lands directly from an in-article highlight or link. Do not assume knowledge of an unstated screen, product dialog, or prior chat message.
- **Neutral dictionary tone:** state definitions directly without AI-isms, chat-window framing, conversational padding, or meta-commentary ("in our docs…", "note that you should follow…").

## Structure (lead + detail)

- **Paragraph 1 (short definition):** one concise, self-contained sentence stating what the term is. `@antora-supplemental/glossary` extracts this as the section summary, hover tooltip, and `glossary.json` description.
- **Paragraphs 2+ (extended detail):** boundaries, multiplicity, relationships, or examples. **Do not repeat Paragraph 1** — inline expansion and direct term pages display Paragraph 1 immediately above Paragraphs 2+.
- Link naturally to other glossary terms (with inline prose or `xref:glossary/<stem>.adoc[]`) where helpful; avoid circular links to commonplace excluded terms.

## Antora glossary wiring (`@antora-supplemental/glossary`)

- Store term sources under `modules/<module>/pages/glossary/<stem>.adoc`.
- Set `:hide-page:` (and `:description:` / `:navtitle:` matching H1) on every term page.
- Seat **only** `xref:glossary.adoc[Glossary]` in `nav.adoc` — never list individual `glossary/*.adoc` pages in `nav.adoc` (the extension injects active section links and handles transient term reveal).
- Do not hand-author `glossary.adoc` or `glossary/letters/*.adoc`; `@antora-supplemental/glossary` generates them.

## Checklist

- [ ] Term passes the inclusion test (no commonplace words defined just because another definition mentions them)
- [ ] Definition explains *what it is*, not UI rules or how to operate a screen
- [ ] Tone is neutral dictionary prose with no AI-isms or unstated context
- [ ] Paragraph 1 is one crisp self-contained sentence; Paragraphs 2+ extend without repeating Paragraph 1
- [ ] Term file has `:hide-page:` and is not listed individually in `nav.adoc`
