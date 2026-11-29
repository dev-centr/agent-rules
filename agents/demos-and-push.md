# Demos + push (owned orgs)

**Scope:** owned orgs only - DevCentr, HCI-Nerdz, OpenShellOrg, and related owned orgs. This is **not** a default for every AI user; it is house workflow for these orgs.

Skill body: **`demo-site-wiring`**. End-of-run close-out: skill **`git-commit`** / `general/end-of-run.md` (push only when asked — skill **`push-code`**).

## UI concepts ship with demos

When inventing or shipping a **new UI concept / idea** (interactive explainer, layout mode, chrome idea, spatial or windowing concept, product-idea desk, and similar), **auto-apply** skill `demo-site-wiring`:

1. Stand up or update interactive demos as part of the invent/ship work - demos are **not** an optional afterthought.
2. Wire into the parent org site and that org's demos index/browser (create the browser if missing).
3. Keep the skill's grandfather clause: do **not** mass-retrofit untouched historical demos.

Agents should load `demo-site-wiring` on these triggers without waiting for an explicit "make a demo" ask.

## Do not skip local commits for demo prototyping

Prototyping often wants local iteration before a PR. That is fine — house policy is already local-first — but it is **not** a reason to leave demo work uncommitted in chat memory.

- Keep standing end-of-run **local commits** (`git-commit`) and stack on the same branch.
- Local preview is encouraged. **Push and open or update a PR only when asked.**
- Iterate by subsequent local commits until the user wants the work published.
- Goal: keep demo work in git; publish when asked, not on a timer.

**Parallel waves:** workers and the coordinator stay commit-only (`general/parallel-git-closeout.md`) unless the user asked to push. That is the same local-first rule, not a special demo exception.

## Suite / variant anchoring visuals

Skill `demo-site-wiring` owns the full order. Short rule:

- **Single-variant** desks: **exactly one** suite-level hero screenshot / contextual mockup (memory-hook). Not a gallery; not competing heroes.
- **Multi-variant** desks: **one mockup per variant**. Default: selector hub with tiles → separate pages. In-page exception: variant selector + static PNG mock + desk (`shell-context-demo`). Grandfather CSS/SVG hub tiles on untouched demos.
- **Harness vs facsimile:** explainer controls outside a labeled harness strip / bezel; product simulation inside facsimile with its own palette (structure beats contrasting the whole org site).

Grandfather: do not retrofit every old demo unless substantively editing; apply on create / substantive intro edit.

## Trust and conflict handling

- Trust the team to make changes; trust AI to **intercept conflicts**.
- When concurrent edits or competing design philosophies collide on demos/docs: **resolve** when the fix is clear; otherwise **surface the clash clearly** to the user - do not silently pick one philosophy and hide the tension.

