---
name: view-conformance
description: >-
  Use when building, reviewing, or fixing web page layout, mobile header or
  nav, page width, edge inset, tap targets, touch target size, WCAG 2.2 target
  size, disabled or aria-disabled buttons, OAuth buttons that are not enabled,
  tooltips or click hints, phone input font size or iOS zoom, clipped or
  truncated text, card grids, page classes (marketing, document, form,
  workspace, directory), data-view-check-page, data-view-check-ignore,
  view-check, or HCI Nerdz view conformance.
---

# View conformance

Apply [`general/view-conformance.md`](../../general/view-conformance.md). The human rules live in HCI Nerdz `view-conformance.adoc`; the checker is `dev-centr/view-check`.

## Workflow

1. **Classify each page** with `data-view-check-page` (`marketing`, `document`, `form`, `workspace`, `directory`). Marketing and workspace pages may break container rules; edge inset still applies.
2. **Build to the parameters** in the general rule: 16px text inset (20px iPad), WCAG 2.2 AA 24px targets with the spacing and inline-link exemptions, 16px phone inputs, header that wraps or uses a visible menu, no clipped controls.
3. **Muted controls explain themselves:** `aria-disabled="true"`, tooltip on hover/focus, short transient reason beside the control on click/tap with `role="status"`. Do not add explanatory prose to the form.
4. **Mark intentional exceptions** in markup with `data-view-check-ignore` and `data-view-check-reason`, or in the per-view exception file. Screen-reader-only text needs no marking.
5. **Verify:** snapshot with `view-check/examples/playwright/snapshot.js` at 360, 390, and 1280px in light and dark, then run `view-check` with `mobile-web` for phone snapshots and `web` for desktop snapshots. Report errors, warnings, and the excluded-node notes.
6. **Leftovers:** anything a rule cannot measure (copy, taste, motion) goes in the report as a manual item.
7. **Advisory UX defaults:** do not treat a missing tabbed auth switcher, a two-row phone header, or a resting underline on footer nav links as a `view-check` failure. Prefer those patterns unless the product has a reason to differ; load skill **`ux-defaults`**.
