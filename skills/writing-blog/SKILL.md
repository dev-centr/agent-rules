---
name: writing-blog
description: >-
  Write Dev-Centr blog body copy — inward thesis, conversational authority,
  anti-slop hygiene, scene-based narrative. Use when drafting a blog post,
  essay, philosophy piece, craft tutorial narrative, or thinking-in-public
  article. Also when fixing ledes, chat residue, or slug/title mismatch on essays.
---
# Writing blog (Dev-Centr)

**Channel:** inward — ideas, ideals, philosophy, craft, working theories.

Read `body.md` in this folder for the full checklist. Titles + ledes: **`agents/editorial/titles.md`**. Half scene, half explanation: **`general/story-and-explanation.md`**. Audience role gate (post-draft): **`general/documentation.md`**. Case study: docs hub `case-study-agent-voice-vs-reader-voice.adoc`. Ignore fat per-site `STYLE.adoc` rulebooks; pointers only.

## Quick stance

- Thesis early; conversational authority allowed (`you`, first person when appropriate) — **`you` = the essay’s published reader**, not the chat partner who commissioned the draft
- Thinking in public — not a press release
- Scene + summary (Nieman); not telegraphic bullet-essays or generic AI slop
- One big idea per post; shipping minutiae → changelog
- Title + first paragraph orient a cold reader via **concrete shared knowledge** (`agents/editorial/titles.md`)
- Prefer **enthymemic / implication-dense** titles when earned; do not “fix” them into fully scoped thesis titles unless asked
- For new ideas: assume the reader has already rejected the claim — title reopens that assumption
- **Slug = title** (kebab-case) unless you can name who still needs the old URL
- **No structural chat residue** in the opening (slug notes, nicknames, “do not confuse with…”, Cool-URI asides) — that goes in `AGENTS.md` / changelog

## Verify (after drafting)

- Blog vs news on the same topic: thesis and voice present; not neutral outward report
- Cold-reader: stranger can name the topic from title + lede alone
- Lede stays in the same concrete register as the title (especially symptom faces)
- Audience role / POV pass checks in `general/documentation.md` re-run **after** draft, not only before
- Filename / URL slug matches the public title

## Published page

When the essay is placed on a public route, that page is Schema.org `BlogPosting` in the raw HTML. The JSON-LD headline and publisher match the visible essay. Skill `web-crawlability`.
