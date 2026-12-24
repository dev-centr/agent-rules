---
name: ux-defaults
description: >-
  Use when designing or reviewing sign-in, login, join, sign-up, or auth
  pages; a tabbed Sign in / Join or Log in / Sign up switcher; burying a
  Join now footer link; mobile or phone headers; hamburger menus versus
  dual-row or two-row headers; header slot priority by page role
  (marketing, directory, document, workspace); footer navigation links;
  resting underlines; footer link hover or focus-visible styles; inline
  prose links stay underlined; Cloudflare-style footer hierarchy;
  sentence-case or muted footer category headers; light and dark modes;
  prefers-color-scheme or system theme detection; a light/dark header
  theme toggle or iconified theme button; OS theme change resets a
  manual override; stable modal height; stable dialog height; tabbed modal;
  dialog resizing on tab switch; tab bar jumping; modal option switcher;
  min-height clamp; ghost scrollbar in modal; or advisory UX defaults that are
  not blocking ui-check rules.
---

# UX defaults

Apply [`general/ux-defaults.md`](../../general/ux-defaults.md). The human write-up for the advisory defaults is HCI Nerdz `ux-defaults.adoc`.

**Light and dark themes** and **Stable dialog height across option switches** are required. The auth, phone-header, and footer patterns below are **advisory product defaults**, not blocking `ui-check` rules. They are `advisory` ledger rules (`auth-tabbed-switcher`, `phone-header-single-row`, `footer-nav-hierarchy`), shown only with `--advisory` (alias `--include-advisory`), and they never fail. A product may set those advisory defaults aside when it has a reason. Do not fail a `ui-check` run for missing them. Hard layout checks stay in skill **`view-conformance`**.

## Light and dark themes (required)

1. Every web or UI design includes both a light mode and a dark mode.
2. Detect the system theme with `prefers-color-scheme` and update the UI live when the OS theme changes.
3. Provide a UI control to switch themes. Prefer an iconified light/dark state-change button in the top-right of the header, not a dropdown, when a button will do.
4. Do not add an explicit "System" setting. When the OS theme changes, clear any manual override so the UI follows the new system theme.
5. After designing a page, load skill **`view-conformance`** and run `dev-centr/ui-check` until it passes (see that skill for the intentional-exception carve-out and the suppressions file).

## Stable dialog height across option switches (required)

1. Hold the dialog's outer minimum height at `min(max_i H_dialog(i), H_max)` across mutually exclusive option switches (tabs, segmented controls, mode switchers, filter toggles) so the switcher never shifts under the pointer.
2. When the tallest option exceeds `H_max` and scrolls inside the body, keep shorter options at the exact clamped outer height `H_max` with no ghost scrollbar — keep only the active option in scroll flow.
3. Explicitly clamp `min-height: min(<target>, <max-height>)` because CSS `min-height` overrides `max-height`.
4. Stabilize variable chrome above the switcher (such as per-tab description text) so its tallest variant reserves space and the switcher's Y coordinate never moves.
5. Allow decision flows that insert new sections (multi-step builders, dynamic rows, confirmation boxes, async status banners) to expand past the baseline minimum up to `H_max` and scroll; revert cleanly without ratcheting when the inserted section is dismissed.
6. Measure each option at the dialog's live width via zero-height clipped out-of-flow `inert` wrappers (`position: absolute; inset-inline: 0; top: 0; height: 0; overflow: hidden; visibility: hidden; aria-hidden="true"`), read pre-transform `offsetHeight` + vertical margins of each panel's `flow-root` inner box, compute `H_dialog(k) = H_current_natural + sum_r (h_{r,k} - h_{r,active})` across coupled vertical regions using an unstretched auto-height inner body wrapper, clamp to `H_max`, and recompute via `ResizeObserver` on width, viewport, zoom, or content changes.

## Auth pages

1. Put a tabbed switcher at the top of the auth card: **Sign in** / **Join**, or **Log in** / **Sign up**.
2. Preselect **Sign in** (or **Log in**) for returning users.
3. Do not bury account creation in a subtle footer link such as "Join now".
4. **Sign in** is slightly warmer and pairs well with **Join** or **Create account**. **Log in** is shorter and pairs well with **Sign up** or **Join**. If the second tab is **Join**, either first label is fine; **Log in** wins a little width.
5. Password reset on a password sign-in surface is a separate required rule (`general/login-reset.md`), not an advisory default.

## Phone headers

1. Prefer a single-row phone header about 48px to 56px tall, with a hamburger menu, over a two-row bar.
2. On phones 480px and below, keep at most three or four items in the top bar: Brand, one or two role-priority items, and Menu. Everything else goes in the drawer.
3. Choose the visible slots by page class:
   - **marketing / landing:** one primary CTA (`Sign in` *or* `Join`, not both) + Menu.
   - **directory / search:** search trigger + primary utility + Menu.
   - **document / reading:** optional search icon + Menu.
   - **workspace / app:** current or primary action + account/notifications + Menu (or a bottom tab bar for the three to five core destinations).
4. Overflow, clipped controls, and desktop links hidden with no menu trigger remain hard `view-conformance` failures. A second-row header still passes those checks when every control stays in view.
## Footer nav links

1. Do not show a resting underline on footer navigation links (`text-decoration: none` at rest).
2. Make the links themselves prominent: about 16px, at normal body contrast.
3. Show an underline, a color shift, or both on `:hover` and `:focus-visible`.
4. Group the links in clear footer columns so they are obviously clickable by context.
5. Make category headers smaller than the links, in sentence case (no all-caps or small-caps), and at a lower, muted contrast so the links stay louder. This is the preferred Cloudflare-style hierarchy.
6. Keep inline prose links underlined. Those are not footer nav links.
