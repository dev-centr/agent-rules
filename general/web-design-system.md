# Web design system bootstrap and codification

Before designing or fanning out multiple marketing pages for a website, load skill **`web-design-system`** and lock a visual contract using the domain-driven complexity and swatch-inference loop.

## Why

- Building pages straight from open prompts causes drift in colors, spacing, radii, typography, and shadows across pages and agent turns.
- Designing a large abstract design system in a vacuum causes the opposite failure: generic SaaS boilerplate and uniform dashboard-card grids.
- Locking a right-sized contract into **executable CSS custom properties** plus a short prose `DESIGN.md` (+ optional machine-readable `public/.well-known/design-system.kdl`) lets later pages and agents import the rules mechanically instead of relying on memory.

## Complexity tiers (one canonical set)

| Tier | Neutral ramp | Accent budget | Gradient / surface budget | Best fit |
| --- | --- | --- | --- | --- |
| `minimal` | 3-step (`primary`, `muted`, `elevated`) + 2 ink + 2 border | 1 primary interactive signal accent | 0 decorative gradients (flat surfaces + optional subtle grid) | Developer tools, CLIs, libraries, engineering-first hubs, technical docs |
| `editorial` | 3-step + subtle structural texture | 1 primary interactive accent + 1 restrained secondary/warm landmark accent | 0–1 subtle ambient tint/wash; no loud gradient backgrounds | Multi-product developer ecosystems, B2B SaaS, craft/publishing marketing sites |
| `expressive` | Layered neutrals / tinted surfaces | 2–3 coordinated accents with explicit roles | 1–2 deliberate directional/mesh gradient or material swatches (never generic purple/blue glass) | Consumer brands, creative tools, media/games, event or launch pages |
| `system` | Multi-surface / multi-theme token matrix | Suite-wide semantic + per-product accents | Controlled per surface; machine-readable export (`design-system.kdl`) | Multi-app ecosystems spanning marketing site, docs hub, wiki, and desktop/web apps |

## Five-step algorithm

1. **Evaluate the problem domain and propose a complexity tier (user confirmation gate):** Inspect audience, content density, existing brand marks/assets, and multi-page scope. Recommend one tier with a 2–3 line rationale and explicit swatch/gradient budget. **Wait for the user to confirm or choose an alternate tier** before generating swatches or building pages.
2. **Generate bounded light and dark inspiration swatches:** Generate only the swatch count allowed by the confirmed tier, anchored to any existing brand mark. Pair every swatch with both light-mode and dark-mode counterparts immediately and verify WCAG AA contrast against intended surfaces (`general/ux-defaults.md`, `general/view-conformance.md`).
3. **Stress-test on one anchor slice:** Build the initial CSS token file and core primitives, then validate them on one anchor slice (a live specimen/styleguide view or the homepage hero + 2–3 contrasting bands with real copy and product-shaped UI, never empty card grids) across narrow and wide viewports in both themes.
4. **Infer utility roles and codify:** From how the swatches performed on the anchor slice, prune unused swatches and write down explicit allowed and disallowed roles for every remaining color, gradient, radius, and surface. Lock the result into:
   - **CSS token contract** (e.g., `src/styles/design-system.css` — pure, framework-agnostic CSS imported first by the app stylesheet)
   - **Prose design system** (`DESIGN.md` — direction, tier, light/dark token tables, role rules, type scale, spacing/radius/elevation, band cadence, anti-patterns, evolution checklist)
   - **Machine-readable export** (`public/.well-known/design-system.kdl`, optional — when docs hubs, wikis, or sibling apps consume tokens automatically)
5. **Fan out and evolve deliberately:** Future pages and agents read `DESIGN.md` and the CSS token file first, strictly import tokens and shared primitives, refuse raw utility palette sprawl (`bg-slate-800`, etc.), and run `ui-check` in light and dark. When a genuine visual need emerges later (for example promoting `minimal` → `editorial`), update CSS, `DESIGN.md`, and `design-system.kdl` in the **same change**.

## Canonical docs & related rules

- How-to: `general-knowledge` `docs/modules/ROOT/pages/how-to/bootstrap-a-web-design-system-with-ai.adoc`
- Reference: `general-knowledge` `docs/modules/ROOT/pages/reference/ai-site-design-contract.adoc`
- Explanation: `general-knowledge` `docs/modules/ROOT/pages/explanation/constrained-ai-web-design.adoc`
- Related: `general/web-ui-design-references.md`, `general/ux-defaults.md`, `general/view-conformance.md`, `general/self-host-fonts.md`, `general/type-foundries-and-font-quality.md`, `general/font-project-lock.md`, `general/agent-operable-web-ui.md`, `general/web-crawlability.md`.
