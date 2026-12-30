---
name: write-a-skill
description: >-
  Use when authoring/editing SKILL.md, YAML description triggers, or skills
  under agent-rules/skills.
---

# Write an agent skill

Harness-neutral skill bodies live under `$AGENT_RULES_PATH/skills/<name>/`. Install/discovery is recorded in `$CODE_ROOT/harness.md` — not in forkable templates.

Some harnesses ship layout scaffolds (e.g. Cursor `create-skill`). **This file wins on `description` and on auto-invocation.**

## The description is a matcher, not a blurb

Agents see `name` + `description` in the available-skills list and decide whether to **read the body**. If `description` is a lay description of what the skill does, matching fails.

| Field | Job |
| --- | --- |
| `name` | Identity (lowercase, hyphens, max 64 chars) |
| `description` | **Trigger words** — phrases, filenames, and tasks that should load this skill |
| Body | How to do the job |

## How to write `description`

- Third person. **Target 120–200 chars; hard max 256 chars.** (Keeps ~100 skills under ~20 KB total so harnesses never truncate them.)
- Lead with **when**: one crisp phrase per distinct concept plus non-obvious literal tokens (filenames like `SKILL.md`, CLI names, env vars, error codes, slash commands).
- **No semantically redundant phrases:** models already recognize similarity. Do not stack near-duplicates (`"start the server", "run the dev server", "check running servers"` → `dev/test server, rundock`).
- **No policy rules or capability blurbs** in `description` (`do not…`, workflow steps, or README summaries). Those belong in the body.

More before/after pairs: [examples.md](examples.md).

## House install

Canonical: `$AGENT_RULES_PATH/skills/<name>/`.

Install into `$SKILLS_DISCOVERY_ROOT` per `$CODE_ROOT/harness.md` (`SKILLS_INSTALL`). When discovery is `none`, agents read the canonical path directly.

Inventory: `skills/CATALOG.md`. Thin pointer only in `AGENTS.md` / `user.md`.

## Checklist

- [ ] `description` is trigger words only — no lay summary, no policy rules
- [ ] **120–200 chars target, 256 chars hard max**; no semantically redundant synonyms
- [ ] Third person; one job per skill
- [ ] Canonical under `skills/<name>/`; install per `$harness.md`
- [ ] Catalog row + optional one-line pointer; body not pasted into always-on rules
- [ ] No machine paths or harness-specific install baked into the skill policy body
