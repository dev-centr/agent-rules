---
name: writing-news
description: >-
  Use when drafting or revising Dev-Centr news items, ship notes, org
  announcements, release narratives, or status posts; fixing news titles,
  ledes, or slug/title mismatch.
---
# Writing news (Dev-Centr)

**Channel:** outward — what entered the shared record (shipped, added, partnered).

Read `body.md` in this folder for the full checklist. Titles + ledes: **`agents/editorial/titles.md`**. Audience role gate (post-draft): **`general/documentation.md`**. Ignore fat per-site `STYLE.adoc` rulebooks; pointers only.

## Quick stance

- Inverted pyramid; lead with why it matters to readers (published audience — not the chat commissioner)
- Neutral attribution; no editorializing or first-person (`I`, `we` unless quoting)
- One framing beat per item; shipping minutiae → changelog, not news body
- Scene + summary (Nieman); not telegraphic bullet-essays
- Cold-reader + enthymeme titles; **slug = title** unless a named absorb exception applies
- No structural chat residue in the lead (slug notes, nicknames, agent asides)

## Verify (after drafting)

News vs blog on the same topic: no `you` / first person; no thesis-as-conversation; reads as shared record not inward essay.
Re-run Audience role / POV pass checks in `general/documentation.md` **after** draft.
Filename / URL slug matches the public title.

## Published page

When the item is placed on a public route, that page is Schema.org `NewsArticle` in the raw HTML. The JSON-LD headline and publisher match the visible article. Skill `web-crawlability`.
