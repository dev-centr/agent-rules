# UX defaults

Load skill **`ux-defaults`** when designing or reviewing a web or UI surface, including color themes, auth pages, phone headers, or footers.

**Light and dark themes** (below) are required. The auth, phone-header, and footer patterns that follow are **advisory product defaults**, not hard layout rules. They are `advisory`-tier `ui-check` checks (shown only with `--advisory`; they never fail). A product may set those advisory defaults aside when it has a reason. The automated view rules stay in [`general/view-conformance.md`](./view-conformance.md) and HCI Nerdz **View conformance**; the human write-up for the advisory defaults is HCI Nerdz **UX defaults** (`$CODE_ROOT/github.com/HCI-Nerdz/docs/docs/modules/ROOT/pages/ux-defaults.adoc`).

Those patterns are already `advisory` rules in `dev-centr/ui-check` (`auth-tabbed-switcher`, `phone-header-single-row`, `footer-nav-hierarchy`). A missing tabbed auth switcher, a two-row phone header, or a resting underline on footer nav links is not a checker failure.

## Light and dark themes (required)

Every web or UI design includes both a light mode and a dark mode.

- Detect the system theme with `prefers-color-scheme` and update the UI live when the OS theme changes.
- Provide a UI control to switch themes. Prefer an iconified light/dark state-change button in the top-right of the header, not a dropdown, when a button will do.
- Do not add an explicit "System" setting. When the OS theme changes, clear any manual override so the UI follows the new system theme.

After designing a page, load skill **`view-conformance`** and run `dev-centr/ui-check` in light and dark until it passes. See that rule for the intentional-exception carve-out and the suppressions file.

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
