---
name: web-design-system
description: >-
  Use when designing or redesigning a website or marketing pages from scratch,
  generating a design system before marketing pages, choosing a design-system
  complexity level (`minimal`, `editorial`, `expressive`, `system`), generating
  color or gradient inspiration swatches, codifying CSS design tokens with
  `DESIGN.md` or `/.well-known/design-system.kdl`, `src/styles/design-system.css`,
  preventing cross-page visual drift across prompts or agents, or promoting and
  evolving an existing website's palette and token roles.
---

# Web design system

Lock a right-sized, code-enforced design system before fanning out marketing pages so every later page and agent stays consistent without falling into generic SaaS boilerplate.

Canonical policy: `general/web-design-system.md`. Docs: `general-knowledge` `how-to/bootstrap-a-web-design-system-with-ai.adoc` and `reference/ai-site-design-contract.adoc`.

## Complexity tiers

| Tier | Neutral ramp | Accent budget | Gradient / surface budget | Best fit |
| --- | --- | --- | --- | --- |
| `minimal` | 3-step (`primary`, `muted`, `elevated`) + 2 ink + 2 border | 1 primary interactive signal accent | 0 decorative gradients (flat surfaces + optional subtle grid) | Developer tools, CLIs, libraries, engineering-first hubs, technical docs |
| `editorial` | 3-step + subtle structural texture | 1 primary interactive accent + 1 restrained secondary/warm landmark accent | 0–1 subtle ambient tint/wash; no loud gradient backgrounds | Multi-product developer ecosystems, B2B SaaS, craft/publishing marketing sites |
| `expressive` | Layered neutrals / tinted surfaces | 2–3 coordinated accents with explicit roles | 1–2 deliberate directional/mesh gradient or material swatches (never generic purple/blue glass) | Consumer brands, creative tools, media/games, event or launch pages |
| `system` | Multi-surface / multi-theme token matrix | Suite-wide semantic + per-product accents | Controlled per surface; machine-readable export (`design-system.kdl`) | Multi-app ecosystems spanning marketing site, docs hub, wiki, and desktop/web apps |

## Five-step workflow

### 1. Evaluate the problem domain & confirm complexity tier (gate)

Inspect the product's domain, audience, content density, existing brand marks/logos, page count, and whether downstream docs/apps will inherit tokens. Present:

- Recommended tier (`minimal`, `editorial`, `expressive`, or `system`)
- 2–3 line domain rationale
- Exact neutral, accent, and gradient swatch budget
- Alternate tier option if trade-offs exist

**Wait for the user to confirm or select an alternate tier** before generating swatches or writing marketing pages. (Skip this gate only when the repository already has a locked `DESIGN.md` + CSS token file and the user asked to build within it.)

### 2. Generate bounded light & dark swatches

- Stay strictly within the confirmed tier's swatch and gradient budget, anchored to any existing brand mark.
- Pair **every** swatch with both light-mode and dark-mode counterparts immediately.
- Verify WCAG AA contrast on `--surface-primary`, `--surface-muted`, and `--surface-elevated` in both modes (`ux-defaults`, `view-conformance`).
- Pair with self-hosted typography (`typeface-selection`, `font-project-lock`, `self-host-fonts`) and check curated references (`web-ui-design-references`) when inspiration is needed.

### 3. Stress-test on one anchor slice

- Write the initial framework-agnostic CSS token file (e.g. `src/styles/design-system.css`) and minimal primitives (container, band cadence, buttons, nav/footer frame).
- Build **one anchor slice**: a live specimen/styleguide view or the homepage hero + 2–3 contrasting bands with real copy and product-shaped UI replicas (never uniform empty card grids).
- Inspect light and dark modes at narrow (mobile) and wide (desktop) viewports for competing hues, lost contrast, or card-grid monotony.

### 4. Infer roles & codify into CSS + prose (+ optional KDL)

- Prune any swatch that did not earn its place on the anchor slice.
- Document explicit **allowed** and **disallowed** roles for every color, gradient, surface, and radius.
- Keep three coordinated files in sync:
  - **`src/styles/design-system.css`** — pure CSS custom properties, base rules, focus rings, motion, reduced-motion clamp, and diagram bindings. Imported first by the app stylesheet.
  - **`DESIGN.md`** — complexity tier, direction, full light/dark tables, role rules, type scale & letter-case rules, radii/spacing/elevation, band cadence, anti-patterns, and evolution steps.
  - **`public/.well-known/design-system.kdl`** *(when downstream Antora hubs, wikis, or apps consume tokens)* — machine-readable export synced to CSS and `DESIGN.md`.
- In Tailwind CSS v4, keep semantic classes like `.eyebrow` inside `@layer components` (not `@layer utilities`) so utility color overrides work cleanly.

### 5. Fan out & evolve deliberately

- For every subsequent page, read `DESIGN.md` and `src/styles/design-system.css` first; import tokens and shared primitives only.
- Refuse raw utility palette classes (`bg-slate-800`, `text-gray-500`, arbitrary hex colors) in new markup.
- Run `ui-check` in light and dark modes (`view-conformance`) and refine until passing.
- When promoting a tier or adding a new accent role later (e.g. `minimal` → `editorial`), update CSS tokens, `DESIGN.md`, and `public/.well-known/design-system.kdl` in the **same change**.
