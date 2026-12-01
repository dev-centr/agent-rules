---
name: view-conformance
description: >-
  Use when building, reviewing, or fixing web page layout, mobile header or
  nav, page width, edge inset, tap targets, touch target size, WCAG 2.2 target
  size, disabled or aria-disabled buttons, OAuth buttons that are not enabled,
  tooltips or click hints, phone input font size or iOS zoom, clipped or
  truncated text, card grids, page classes (marketing, document, form,
  workspace, directory), data-ui-check-page, data-ui-check-ignore,
  data-ui-check-reason, data-ui-check-hint, data-ui-check-card-group, ui-check,
  data-view-check-page, data-view-check-ignore, view-check, refine until passing,
  styles compliance checker, contrast-check
  suppressions, exclusions or exception file, novelty theme, intentionally
  non-standard theme, or HCI Nerdz view conformance.
---

# View conformance

Apply [`general/view-conformance.md`](../../general/view-conformance.md). The human rules live in HCI Nerdz `view-conformance.adoc`; the checker is `dev-centr/ui-check` (binary `ui-check` / `ui-check.exe`).

## Workflow

1. **Classify each page** with `data-ui-check-page` (`marketing`, `document`, `form`, `workspace`, `directory`). Older `data-view-check-page` still works in the Playwright adapter. Marketing and workspace pages may break container rules; edge inset still applies.
2. **Build to the parameters** in the general rule: 16px text inset (20px iPad), WCAG 2.2 AA 24px targets with the spacing and inline-link exemptions, 16px phone inputs, header that wraps or uses a visible menu, no clipped controls.
3. **Muted controls explain themselves:** `aria-disabled="true"`, tooltip on hover/focus, short transient reason beside the control on click/tap with `role="status"`. Do not add explanatory prose to the form.
4. **Mark intentional exceptions** in markup with `data-ui-check-ignore` and `data-ui-check-reason` (optional `data-ui-check-hint`), or in the per-view suppressions/exclusions (exception) file passed with `--exceptions`. Older `data-view-check-*` names still work in the Playwright adapter. Screen-reader-only text needs no marking. Never skip the checker silently.
5. **Verify until it passes:** snapshot with `ui-check/examples/playwright/snapshot.js` at 360, 390, and 1280px in light and dark, then run `ui-check` with `mobile-web` for phone snapshots and `web` for desktop snapshots. Fix errors and re-run until exit 0. Report warnings and the excluded-node notes too. `link-not-distinct` and `near-identical-colors` are `quality` tier and fail only with `--strict`. Use `--advisory` (alias `--include-advisory`) to report advisory findings; they never fail.
6. **Intentional guideline-breaking designs:** when the user explicitly requests a design they know breaks standard contrast or style guidelines (for example a novelty or intentionally non-standard theme), do not skip the checker. Record the waivers in a suppressions or exclusions file with a reason — the same pattern as Antora `contrast-check` `suppress` entries, or ui-check's per-view exception file (`--exceptions`). Then keep running the checker until the remaining findings pass.
7. **Leftovers:** anything a rule cannot measure (copy, taste, motion) goes in the report as a manual item.
8. **Color theme and advisory UX defaults:** light and dark modes and the header theme toggle are required (`ux-defaults`); `color-scheme-dual` and `theme-toggle` are `standard` `ui-check` rules and fail CI. Do not treat a missing tabbed auth switcher, a two-row phone header, or a resting underline on footer nav links as a blocking `ui-check` failure (those are `advisory` rules, shown only with `--advisory`). Prefer those advisory patterns unless the product has a reason to differ; load skill **`ux-defaults`**.
