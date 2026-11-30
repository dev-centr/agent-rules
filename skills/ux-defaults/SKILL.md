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
  sentence-case or muted footer category headers; or advisory UX
  defaults that are not view-check rules.
---

# UX defaults

Apply [`general/ux-defaults.md`](../../general/ux-defaults.md). The human write-up is HCI Nerdz `ux-defaults.adoc`.

These are **advisory product defaults**, not automated `view-check` rules. A product may set them aside when it has a reason. Do not fail a `view-check` run for missing them, and do not add them to `dev-centr/view-check`. Hard layout checks stay in skill **`view-conformance`**.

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
