# View conformance

Web views meet the human layout rules in HCI Nerdz **View conformance** (`$CODE_ROOT/github.com/HCI-Nerdz/docs/docs/modules/ROOT/pages/view-conformance.adoc`). The checker is **`dev-centr/view-check`** (`$CODE_ROOT/github.com/dev-centr/view-check`). Load skill **`view-conformance`** before building or reviewing page layout, header/nav, forms, or touch targets, and before claiming a web UI is done. Every designed page is checked and refined until the checker passes.

## Design parameters

| Parameter | Rule |
| --- | --- |
| Text edge inset | 16px from the view edge on desktop web and phone web, 20px on iPad web. Applies to every page class; a full-bleed band still insets its text. |
| Hidden text | Screen-reader-only, hidden, and sideways-scroller text is not measured. The checker notes the count. |
| Intentional exceptions | `data-view-check-ignore="rule,rule"` plus `data-view-check-reason="..."` on the element, or a per-view suppressions/exclusions (exception) file entry with a reason. Never a silent skip. |
| Page class | `data-view-check-page` on the page container: `marketing` (`landing`), `document` (`article`), `form` (`auth`), `workspace` (`app`), `directory` (`feed`). |
| Container | `marketing` and `workspace` are free. `document` is a centred column inside the header edges. `form` is a centred column with one shared width for fields, buttons, and dividers. `directory` fills the header width or is a centred column inside it. Same class + same view width share one content width. |
| Target size | WCAG 2.2 SC 2.5.8 (AA): hit area (element + padding, not font size) at least 24x24px, or a 24px circle on its centre clears other targets; inline prose links exempt. 44pt (Apple HIG) / 48dp (Material) are comfort targets for primary touch controls, not the failure line. |
| Width | No box or page wider than the view; nothing starts left of 0. A control past the edge when the page cannot scroll, or clipped by an ancestor, is unreachable and fails. |
| Header | Every header control fits the view. Narrow headers wrap to a second row or move links into a visible menu button; never hide nav links with no menu. |
| Phone inputs | `input`, `select`, `textarea` at 16px or larger on touch/phone widths (iOS zooms below 16px). |
| Truncation | Placeholders fit their field; tabs and labels do not clip their own text. Wrap or shorten. |
| Muted controls | Keep the muted look, use `aria-disabled="true"` (not `disabled`) so it stays focusable and clickable, show a short tooltip on hover/focus, and on click/tap show the same one-line reason beside the control for a few seconds and announce it (`role="status"`). No paragraph of explanation in the form. A native `title` alone does not count on touch. |
| Names and headings | Every page has an `<h1>` (screen-reader-only is fine). Every link/button keeps an accessible name when visible text hides (logo links get `aria-label`). |
| Media | No `<img>` with `naturalWidth === 0` and no failed image requests; do not request pictures the page knows do not exist. |
| Card rows | Cards in one grid row match height within 4px and share text alignment. |

## Verify

Every designed page is checked with **`dev-centr/view-check`** and refined until the checker passes. Snapshot the view with `view-check/examples/playwright/` (360, 390, and 1280px; light and dark), then run `view-check --profile mobile-web --snapshot-dir <dir>/mobile` and `view-check --profile web --snapshot-dir <dir>/desktop`. Exit 0 means no errors; read warnings and notes too, and keep refining until the run is clean.

Do not skip the checker when the user explicitly requests a design they know breaks standard contrast or style guidelines, such as a novelty or intentionally non-standard theme. Keep running the checker, and record those waivers in a suppressions or exclusions file with a reason. For `view-check`, that is the per-view exception file passed with `--exceptions` (and/or `data-view-check-ignore` plus `data-view-check-reason` on the element). For Antora UI or theme contrast audits, that is the `suppress` list in `contrast-check.config.json` (or a linked `--suppress` file) used by `@antora-supplemental/contrast-check`. Never a silent skip.

## Advisory UX defaults (not checked)

Tabbed Sign in / Join forms, single-row phone headers with a hamburger menu, and footer nav links without a resting underline are product defaults, not `view-check` rules. Light and dark modes, live system-theme tracking, and the header theme toggle are required product rules in [`general/ux-defaults.md`](./ux-defaults.md); they are not themselves `view-check` ledger rules, but snapshots still run in light and dark. Load skill **`ux-defaults`**. A second-row phone header still satisfies the checker when every control stays in view.
