# View conformance

Web views meet the human layout rules in HCI Nerdz **View conformance** (`$CODE_ROOT/github.com/HCI-Nerdz/docs/docs/modules/ROOT/pages/view-conformance.adoc`). The checker is **`dev-centr/ui-check`** (binary `ui-check` / `ui-check.exe`; local checkout may still be `$CODE_ROOT/github.com/dev-centr/view-check` until the GitHub rename lands). Load skill **`view-conformance`** before building or reviewing page layout, header/nav, forms, or touch targets, and before claiming a web UI is done. Every designed page is checked and refined until the checker passes.

## Design parameters

| Parameter | Rule |
| --- | --- |
| Text edge inset | 16px from the view edge on desktop web and phone web, 20px on iPad web. Applies to every page class; a full-bleed band still insets its text. |
| Hidden text | Screen-reader-only, hidden, and sideways-scroller text is not measured. The checker notes the count. |
| Intentional exceptions | `data-ui-check-ignore="rule,rule"` plus `data-ui-check-reason="..."` on the element (optional `data-ui-check-hint`), or a per-view suppressions/exclusions (exception) file entry with a reason, passed with repeatable `--exceptions <file.kdl>`. Older `data-view-check-*` names still work in the Playwright adapter. Never a silent skip. |
| Page class | `data-ui-check-page` on the page container (older `data-view-check-page` still works): `marketing` (`landing`), `document` (`article`), `form` (`auth`), `workspace` (`app`), `directory` (`feed`). |
| Container | `marketing` and `workspace` are free. `document` is a centred column inside the header edges. `form` is a centred column with one shared width for fields, buttons, and dividers. `directory` fills the header width or is a centred column inside it. Same class + same view width share one content width. |
| Target size | WCAG 2.2 SC 2.5.8 (AA): hit area (element + padding, not font size) at least 24x24px, or a 24px circle on its centre clears other targets; inline prose links exempt. 44pt (Apple HIG) / 48dp (Material) are comfort targets for primary touch controls, not the failure line. |
| Width | No box or page wider than the view; nothing starts left of 0. A control past the edge when the page cannot scroll, or clipped by an ancestor, is unreachable and fails. |
| Header | Every header control fits the view. Narrow headers wrap to a second row or move links into a visible menu button; never hide nav links with no menu. |
| Phone inputs | `input`, `select`, `textarea` at 16px or larger on touch/phone widths (iOS zooms below 16px). |
| Truncation | Placeholders fit their field; tabs and labels do not clip their own text. Wrap or shorten. |
| Muted controls | Keep the muted look, use `aria-disabled="true"` (not `disabled`) so it stays focusable and clickable, show a short tooltip on hover/focus, and on click/tap show the same one-line reason beside the control for a few seconds and announce it (`role="status"`). No paragraph of explanation in the form. A native `title` alone does not count on touch. |
| Names and headings | Every page has an `<h1>` (screen-reader-only is fine). Every link/button keeps an accessible name when visible text hides (logo links get `aria-label`). |
| Media | No `<img>` with `naturalWidth === 0` and no failed image requests; do not request pictures the page knows do not exist. |
| Card rows | Cards in one grid row match height within 4px and share text alignment. Mark a group with `data-ui-check-card-group` when needed. |

## Verify

Every designed page is checked with **`dev-centr/ui-check`** and refined until the checker passes. Snapshot web views with `ui-check/examples/playwright/snapshot.js` (360, 390, and 1280px; light and dark), then run `ui-check --profile mobile-web --snapshot-dir <dir>/mobile` and `ui-check --profile web --snapshot-dir <dir>/desktop`. For Dew/DUI desktop apps and design systems, export snapshots via `dui.conformance` (`exportUiCheckSnapshotJson` / `exportThemeTokensSnapshotJson`) in light and dark modes (for example, gating snapshot output on `UI_CHECK_OUT_DIR` in `dub test`) and run `ui-check --profile dui --snapshot-dir <dir>`. The `dui` profile enforces `child-overflow`, `sibling-overlap`, `text-overflow-bottom`, `zero-sized-visible`, `control-spacing` (`min="4px"`), `stretched-control` (`max="160px"`), `tight-padding`, `text-edge-inset` (`12px`), `token-pair-drift`, and contrast/focus checks. Exit 0 means no errors; read warnings and notes too, and keep refining until the run is clean. `link-not-distinct` and `near-identical-colors` are `quality` tier and fail only with `--strict`. Use `--advisory` (alias `--include-advisory`) to report advisory findings; they never fail. Optional: `--fail-on-stale`, `--format text|json`, `--json <path>`. The JSON report schema is `ui-check/report@1`.

Do not skip the checker when the user explicitly requests a design they know breaks standard contrast or style guidelines, such as a novelty or intentionally non-standard theme. Keep running the checker, and record those waivers in a suppressions or exclusions file with a reason. For `ui-check`, that is the per-view exception file passed with `--exceptions` (and/or `data-ui-check-ignore` plus `data-ui-check-reason` on the element; older `data-view-check-*` still accepted in the Playwright adapter). For Antora UI or theme contrast audits, that is the `suppress` list in `contrast-check.config.json` (or a linked `--suppress` file) used by `@antora-supplemental/contrast-check`. Never a silent skip.

## Advisory UX defaults (not checked)

Tabbed Sign in / Join forms, single-row phone headers with a hamburger menu, and footer nav links without a resting underline are product defaults, and `advisory`-tier `ui-check` rules (`auth-tabbed-switcher`, `phone-header-single-row`, `footer-nav-hierarchy`). They appear only with `--advisory` and never fail. Light and dark modes, live system-theme tracking, and the header theme toggle are required product rules in [`general/ux-defaults.md`](./ux-defaults.md); `color-scheme-dual` and `theme-toggle` are `standard` `ui-check` ledger rules and fail CI. Snapshots still run in light and dark. Load skill **`ux-defaults`**. A second-row phone header still satisfies the blocking checks when every control stays in view.
