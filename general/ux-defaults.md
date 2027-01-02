# UX defaults

Load skill **`ux-defaults`** when designing or reviewing a web or UI surface, including color themes, auth pages, phone headers, or footers.

**Light and dark themes** and **Stable dialog height across option switches** (below) are required. The auth, phone-header, and footer patterns that follow are **advisory product defaults**, not hard layout rules. They are `advisory`-tier `ui-check` checks (shown only with `--advisory`; they never fail). A product may set those advisory defaults aside when it has a reason. The automated view rules stay in [`general/view-conformance.md`](./view-conformance.md) and HCI Nerdz **View conformance**; the human write-up for the advisory defaults is HCI Nerdz **UX defaults** (`$CODE_ROOT/github.com/HCI-Nerdz/docs/docs/modules/ROOT/pages/ux-defaults.adoc`).

Those patterns are already `advisory` rules in `dev-centr/ui-check` (`auth-tabbed-switcher`, `phone-header-single-row`, `footer-nav-hierarchy`). A missing tabbed auth switcher, a two-row phone header, or a resting underline on footer nav links is not a checker failure.

## Light and dark themes (required)

Every web or UI design includes both a light mode and a dark mode.

- Detect the system theme with `prefers-color-scheme` and update the UI live when the OS theme changes.
- Provide a UI control to switch themes. Prefer an iconified light/dark state-change button in the top-right of the header, not a dropdown, when a button will do.
- Do not add an explicit "System" setting. When the OS theme changes, clear any manual override so the UI follows the new system theme.
- Label that control with an icon, never with the words Light or Dark.
- A short-lived notice, such as the file-manager CLI launch window, follows the system theme and has no theme control. See `general/cli-file-manager-launch.md`.
- Helper windows and helper processes that are not independent apps follow the parent window theme live. Pass a parent theme handle or mapping into those windows.

## No version in window chrome (required)

Do not put the current app version in a window top bar, title bar, header, or toolbar chip. A version string in primary chrome is clutter.

Put the current version in **Settings → Updates & Diagnostics**, About, and `--version`. Version switching, if the product has it, lives with that Settings surface.

This rule overrides the impulse to surface `vX.Y.Z` from skill `gui-updates-and-diagnostics`. That skill still requires the version on the Settings Updates card, in logs, and in debug info.

After designing a page, load skill **`view-conformance`** and run `dev-centr/ui-check` in light and dark until it passes. See that rule for the intentional-exception carve-out and the suppressions file.

## Stable dialog height across option switches (required)

A modal or pop-up dialog containing mutually exclusive option views (tabs, segmented controls, mode switchers, filter toggles) must hold its outer minimum height at the clamped height of its fullest option: `min(max_i H_dialog(i), H_max)`.

- **No jumping controls or jolting frames:** switching between options must not move the tab bar or switcher under the pointer, and must not shrink or grow the modal frame.
- **Clamping without ghost scrollbars:** when the tallest option exceeds the dialog's maximum height `H_max` and scrolls inside the body, shorter options stay at the exact clamped outer height `H_max` without showing a scrollbar. Only the active option remains in scroll flow. Because CSS `min-height` overrides `max-height`, emit explicit clamping: `min-height: min(<target>, <max-height>)` (and cap against the container's computed `max-height`).
- **Stabilize variable chrome above the switcher:** any dynamic text or chrome placed above the option switcher (such as per-tab description text) must reserve the height of its tallest variant (e.g., stacking variants in a single grid cell with inactive ones `visibility: hidden`) so the switcher's vertical position stays fixed.
- **Decision-flow exception:** progressive disclosure or decision flows that insert new sections (multi-step builders, dynamic row lists, confirmation boxes, async status banners) may expand the dialog past its baseline minimum up to `H_max` and scroll. While that inserted section stays active, switching sibling options still holds the current clamped maximum rather than collapsing; when the inserted section is dismissed, the minimum reverts cleanly without ratcheting.
- **General calculation method:** let the host layout engine measure every option at the dialog's live width instead of hardcoding pixel heights or manually summing descendant paddings. Keep inactive option panels mounted once inside zero-height clipped out-of-flow `inert` wrappers (`position: absolute; inset-inline: 0; top: 0; height: 0; overflow: hidden; visibility: hidden; aria-hidden="true"`), and read the pre-transform `offsetHeight` plus vertical margins of each panel's `flow-root` inner box (so open zoom/scale animations never skew the reading). Wrap the scrollable body in an unstretched auto-height inner container so `min-height` never ratchets, compute `H_dialog(k) = H_current_natural + sum_r (h_{r,k} - h_{r,active})` across coupled vertical regions `r` in each scope (ignoring horizontal-only grid cells until they stack), take `max_k`, clamp to `H_max` on the outer dialog container, and recompute via `ResizeObserver` on width, viewport, zoom, or content changes.

## Auth pages use a tabbed switcher

Do not bury account creation in a subtle footer link such as "Join now". That looks clean at first, then fails in use: people cannot find how to create an account.

Default: a tabbed switcher at the top of the auth card, with **Sign in** (or **Log in**) preselected so returning users are not slowed down. The **Join** (or **Sign up**) tab is as visible as Sign in.

The first tab label is a close call:

| Label | Tradeoff |
| --- | --- |
| **Sign in** | Slightly warmer. Pairs cleanly with **Join** or **Create account**. Used by Apple, Microsoft, Google, and LinkedIn. |
| **Log in** | Shorter, which helps a tight header. Pairs cleanly with **Sign up** or **Join**. Used by Reddit, X, and Slack. |

If the second tab is **Join**, either first-tab label is fine. **Log in** simply wins a little width.

Password reset on a password sign-in surface is a separate, required rule: [`general/login-reset.md`](./login-reset.md).

## Phone headers stay on one row

A two-row phone header can work on a left-aligned bar when you refuse to shrink the type. A hamburger menu has generally outmoded that pattern. Prefer one compact row, about 48px to 56px tall.

On phones 480px and below, the top bar holds at most three or four items. The usual set is Brand, one primary action or search, an optional second utility, and a menu button. Everything else goes in the drawer.

Never clip a control off the screen, and never hide a desktop link without a visible menu trigger. Those two remain hard `ui-check` rules. A second-row phone header still **passes** those checks when every control stays in view. This default prefers the menu instead.

### What earns a visible slot

Use the same page classes as [`general/view-conformance.md`](./view-conformance.md) (`data-ui-check-page`) to decide which one or two items sit next to Brand and Menu.

| Page class | Visible slots besides Brand and Menu |
| --- | --- |
| `marketing` / `landing` | One primary call to action (`Sign in` or `Join`, not both). Secondary items such as public posts, jobs, get-the-app, and the other auth action go in the menu. |
| `directory` / `feed` (search, commerce) | A search trigger and one primary utility, such as cart or filter. Auth goes in the menu. |
| `document` / `article` (reading) | An optional search icon, so chrome does not eat reading space. |
| `workspace` / `app` | The current section or primary action, and account or notifications. A bottom tab bar may hold the three to five core destinations instead. |
## Footer nav links skip the resting underline

A resting underline on a column of footer links looks dated. Most footer designs leave the underline off at rest and let grouping, typography, and hover or focus make the links obvious.

Default: `text-decoration: none` on footer navigation links. Make the links themselves prominent: about 16px, at normal body contrast. Show an underline, a color shift, or both on `:hover` and `:focus-visible`. Keep the links in clearly grouped footer columns so they read as clickable by context.

Make the category headers smaller than the links, in sentence case, with no all-caps or small-caps. Set them at a lower, muted contrast so the links stay the louder element. This is the preferred Cloudflare-style hierarchy: headers recede, links come forward.

Leave inline prose links underlined. Those are in running text, not a nav column, and the underline is how readers tell them apart from the words around them.

## Singleton design, exact-version scoping, foreground & pulse glow (required)

1. **Decide single-instance vs. multi-instance during initial design:** Whenever designing or scaffolding a desktop app, explicitly decide whether it should be a singleton (single-instance) or allow multiple instances.
2. **Version-scoped singletons (required):** Every singleton app MUST scope its single-instance identity (Win32 named mutex, window class / window-lookup key, POSIX lockfile, Tauri single-instance identifier) to its **exact version string** (e.g., `Local\DevCentr.<App>.v<sanitizedExactVersion>` and `<WindowClass>_v<sanitizedExactVersion>`). Different versions (including distinct prerelease/build metadata) must be able to open side by side for comparison, while re-launching the *same exact version* restores, focuses, and plays the accent pulse glow on the existing window.

When a user launches an already-running instance of the same exact version (for example, from the Start Menu, desktop shortcut, taskbar, or another launcher), the running window must:

1. **Restore without un-maximizing** — call `SW_RESTORE` only when minimized (`IsIconic`), otherwise `SW_SHOW` if hidden so maximized windows stay maximized.
2. **Recover off-screen windows** — if the window is no longer on any connected monitor, move it onto the primary work area.
3. **Reliably come to the foreground** — pass foreground rights from the launching second instance (`AllowSetForegroundWindow` + synchronous `SendMessageTimeoutW` when targeting an `HWND`), and handle Windows' foreground lock cleanly on the receiving window (`BringWindowToTop` / `SetForegroundWindow`, falling back to temporary `AttachThreadInput` + brief `HWND_TOPMOST`/`HWND_NOTOPMOST` bounce when needed).
4. **Play a brief (~750ms) accent pulse glow** — pulse the window border and a click-through hollow layered halo (`WS_EX_LAYERED | WS_EX_TRANSPARENT | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE`; outer halo when normal, inset perimeter glow when maximized) in the app's accent color, with reduced-motion fallback to a calm steady highlight.

Shared version-scoping and activation helpers live in `dui.window.single_instance` (D/DUI), `app_essentials.single_instance` / `app_essentials_d.single_instance` (standalone D), and `app_essentials::single_instance` (Rust/Tauri).
