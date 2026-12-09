# Content-slot loading placeholders

Load skill **`loading-placeholders`** when adding loading states, skeletons, `<Suspense>` fallbacks, or placeholder previews to a page or workspace view.

Human write-up: [Content-slot loading placeholders](https://hci-nerdz.github.io/docs/hci-nerdz/loading-placeholders/) and interactive previews on [JobTangent `/demo/skeletons`](https://jobtangent.com/demo/skeletons).

## Core contract

1. **Static CDN-cacheable structure renders immediately as real UI.** Headings (`<h1>`, section titles), page ledes, tabs, filter chips, toolbars, card kickers, metric labels, and table column headers (`<thead>`) never turn into blank boxes, full-page spinners, or single-line progress bars.
2. **Placeholders fill ONLY the dynamic database or microservice slots inside that static structure.** If a card has a static kicker (`My Careers`) and dynamic thumbnails/summaries inside it, keep the real kicker and put placeholder shapes only where the fetched items go.
3. **Represent data geometry in the abstract.** Match the shape, line count, circle size, pill proportions, or table-cell structure of the content that will load (avatars as circles, titles/prose as rounded lines, status tags as pills, logos/icons as rounded squares). Avoid single generic horizontal progress bars or bare `"Loading…"` text cells inside real tables.
4. **Monochromatic, surface-relative contrast.** Derive fill and sheen tokens relative to the host background/surface in both light and dark themes (e.g. `color-mix(in srgb, var(--fg) 10%, var(--surface))` base, `color-mix(in srgb, var(--fg) 16%, var(--surface))` strong accent lines/avatars, and a subtle surface-relative sheen highlight) rather than hardcoded grays that break in dark mode or fight the page palette.
5. **Angled GPU-composited light-sheen sweep.** Animate a pseudo-element sheen (`linear-gradient(100deg, transparent, var(--skel-sheen), transparent)`) across the abstract surfaces using `transform: translateX(-100%)` to `translateX(100%)` with `will-change: transform`, and stop the animation under `@media (prefers-reduced-motion: reduce)` or a preview pause toggle (`.skel-static`).
6. **Outer router `<Suspense>` must not erase static chrome.** When routes manage local `<Suspense>` / resource boundaries inside their own layout, do not wrap the entire app router outlet in a full-page generic skeleton that masks static headings during client navigation.
