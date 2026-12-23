---
name: logo-svg-marks
description: >-
  Use when creating a product logo, SVG mark, app icon, favicon, brand glyph,
  or icon set on first scaffold or first brand pass — new app, scaffold app,
  new project, installer, ship-app icon, assets/icons, *-glyph.svg, *-mark.svg, *-glyph-mono.svg,
  app tile SVG, mono badge, currentColor icon; also when redrawing, "redo the
  logo", "SVG looks bad", or "hideous icon"; when an org logo must also be
  copied into `{org}/.github` `profile/assets`. Default path is first try, not
  only after rejection. A new app always needs this first; wiring the result
  into exe, window, installer and favicon is skill app-icon.
---

# Logo SVG marks (first-pass design-subagent)

Portable craft for **product SVG marks**. **Default is the first logo pass** — do not wait for the user to reject a coding-agent doodle.

Born from Thumbelina: main-session SVG hacks looked cheap; a dedicated design model with a tight brief and render feedback worked on the successful pass. That successful path is now the **initial** path.

## Standing rule

When a product needs an SVG logo / app glyph / favicon mark family:

1. **Load this skill immediately** (scaffold, rebrand, or “add an icon”).
2. **Launch the design subagent on the first try** — do not invent the final mark in the parent coding agent “as a placeholder.”
3. Parent wires paths, README, and commits; subagent owns the SVG craft.

Redo / “hideous icon” cases use the same pipeline (add a rejection list to the brief).

## New apps always need a mark

When an agent scaffolds a new app (GUI, CLI with an exe, installer, web app), this skill runs in the same run, before the first build. After the SVGs exist, load skill `app-icon` to turn them into the `.ico`, the exe resource, the window and taskbar icon, the shortcut, the installer icon and the favicon. The `ship-app` checklist fails without that. Rule: `general/app-icon.md`.

## When to load (auto)

- New app / CLI / GUI / library **branding** or `assets/icons/`
- `ship-app` / bootstrap / public README that needs a mark
- Org or product **rebrand**
- User asks for logo, icon, favicon, glyph, mark, or mono badge
- User rejects an existing SVG (then include what failed)

Pair with **`github-profile-assets`** when the mark also lands on an org `.github` profile.

## Org logos live in `.github`, not only the website

When an org's logo or brand mark changes (new, redrawn, recolored), the same edit must also be copied into that org's `{org}/.github` repo under `profile/assets/`, in the `github-profile-assets` schema:

- the live mark SVGs (`logo-mark.svg`, `logo-mark-on-dark.svg`, `logo-mark-plate.svg`, `logo.svg`, `logo-wordmark.svg`) that `profile/README.md` references;
- the avatar PNG (`logo-mark-256.png`), the 500 px PNG, and the ICO;
- a dated archive folder `brand/<date>-<name>/` with `SOURCE.txt`, plus the `brand/README.md` revision table (the new revision is Live, older ones Archive).

The website, docs hub, and product repos are copies that sync from `.github`; they are never the only place the new art lives.

A logo task is **not done** until `{org}/.github` has the new files committed and pushed and every file `profile/README.md` references is the new art (check the `raw.githubusercontent.com` URLs after the push). Finish the website and docs copies too, including favicons.

GitHub does not read the org avatar from the repo. After the push, tell the user to re-upload `logo-mark-256.png` under Settings, Organization profile, Avatar.

## Model / routing

1. Launch a **design subagent** with a strong craft model (house default: **Claude Opus thinking high** / `claude-opus-5-thinking-high`, or the session’s current Opus thinking slug).
2. Subagent deliverable = the three SVGs (+ short design notes). Parent does not hand-author competing marks in parallel.
3. Parent spot-checks, syncs to demos/site/profile if needed, commits/pushes.

## Brief the subagent must receive

| Include | Why |
| --- | --- |
| Product one-liner + motif | Silhouette matches the product |
| Palette (hex) | Avoid accidental neon candy |
| Size rule | Must read at **32px**; intentional at 128px |
| File paths | Exact repo paths to write |
| Aesthetic target | Premium, iconic — not Material blobs, not skeuomorphism chaos |
| Rejection list | **Required on redo**; optional on first pass (known anti-patterns OK) |

First-pass anti-patterns to name even without prior failure: busy scenes, characters, unreadably tiny detail, wrong-object silhouette (e.g. vertical “perfume bottle” when the product is a horizontal USB drive).

## Deliverable family (default)

Write **three** files that share geometry:

| File pattern | Role |
| --- | --- |
| `*-glyph.svg` | **Isolated** mark — transparent, **no** rounded app tile, tight `viewBox` |
| `*-mark.svg` | Same glyph on a restrained rounded-square tile (optional thin rim) |
| `*-glyph-mono.svg` | Minimal / `evenodd` path, `fill="currentColor"` for badges |

Prefer product-repo paths like `assets/icons/` unless the org standard says `profile/assets/brand/` (`github-profile-assets`).

## Craft checks (subagent)

- Render candidates (Inkscape, ImageMagick, or browser) at 32 / 48 / 128 before declaring done.
- If a silhouette reads as the wrong object at small size, **change orientation/proportions** — don’t polish gradients on a bad read.
- Prefer real product proportions over decorative detail.
- Soft bevel via shared-edge gradients OK; avoid heavy SVG filters that disappear in some renderers.
- No wordmark inside the glyph unless the user asked for a lockup.

## Parent agent checklist

- [ ] Design subagent ran **before** shipping a parent-authored “temporary” SVG as the product mark
- [ ] Brief includes product, palette, paths (+ rejections if any)
- [ ] Three SVGs written (glyph / mark / mono)
- [ ] Spot-check render at 32px
- [ ] Sync to site/demos/profile assets when those surfaces exist
- [ ] An org mark is also written into `{org}/.github/profile/assets/` (live files plus `brand/<revision>/` and `SOURCE.txt`), committed and pushed, and the raw GitHub files were checked. The website is not the only copy; the task is not done until this is. Skill `github-profile-assets`.
- [ ] The user was told to re-upload the org avatar (`logo-mark-256.png`) in GitHub org settings
- [ ] For a new app, skill `app-icon` ran next and `check-app-icon.mjs` passes
- [ ] Commit + push per end-of-run

## Anti-patterns

- Parent coding agent drawing the “real” logo on first pass “to save a round-trip”
- Waiting for the user to say “redo” before using this skill
- Crowding the mark with characters, scenes, or unreadably tiny details
- Shipping only a tiled mark with no isolated glyph
