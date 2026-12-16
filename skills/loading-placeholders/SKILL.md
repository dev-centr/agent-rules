---
name: loading-placeholders
description: >-
  Use when adding or reviewing skeleton screens, loading placeholders,
  shimmer animations, gradient light-sheen placeholders, Suspense fallbacks,
  table row skeletons, board card skeletons, loading spinners, loading bars,
  "Loading..." text stubs, microservice slow-load states, or standalone
  placeholder preview pages.
---

# Content-slot loading placeholders

Apply [`general/loading-placeholders.md`](../../general/loading-placeholders.md). Reference docs: [HCI Nerdz Content-slot loading placeholders](https://hci-nerdz.github.io/docs/hci-nerdz/loading-placeholders/) and [JobTangent `/demo/skeletons`](https://jobtangent.com/demo/skeletons).

## Checklist

1. **Keep all static structure real.** Render `<h1>`, lede copy, navigation tabs, filter chips, card kickers, metric labels, buttons, empty composer frames, and `<table><thead>` headers immediately as real DOM elements.
2. **Put placeholders strictly in dynamic data slots.**
   - Card grids: keep card headers/kickers real; shimmer avatars, titles, summaries, and counts inside.
   - Metric grids: keep label strings (`Ghosting rate`, etc.) real; shimmer values beneath them.
   - Search & notifications: keep tabs, filter chips, and bulk actions real; shimmer list rows below.
   - Spreadsheets & Kanban boards: keep `<thead>` and column headers real; shimmer `<tbody>` rows or column cards inside.
3. **Never replace an entire route with a single spinner, loading bar, or whole-page wireframe.** Do not mask route chrome behind a root-level `<Suspense fallback={<GenericPageSkeleton />}>` when individual views stream inside static chrome.
4. **Surface-relative monochromatic palette + light sheen:**
   ```css
   :root {
     --skel-base: color-mix(in srgb, var(--fg) 8%, var(--surface));
     --skel-base-strong: color-mix(in srgb, var(--fg) 14%, var(--surface));
     --skel-sheen: color-mix(in srgb, var(--bg) 52%, transparent);
   }
   ```
   Animate only `transform: translateX(...)` on `::after` (`100deg` diagonal sheen) and pause under `@media (prefers-reduced-motion: reduce)` and any `.skel-static` preview inspect toggle.
5. **Ship reviewable preview routes when building a placeholder suite.** Keep the exact static chrome around the placeholder slots on dedicated `/demo/skeletons/[view]` previews with a freeze-sheen toggle for visual inspection in light and dark themes.
6. **Desktop / native app non-blocking initialization:** Render static chrome and headers immediately on the UI thread; offload OS, Registry, `PATH`, CLI, and filesystem probes to background threads, filling only dynamic slots with placeholder shapes/animations + informative waiting messages (e.g., `AsyncStatusSlot` / `PlaceholderCard`) until ready. Never block UI rebuilds or page switches waiting on synchronous checks.
