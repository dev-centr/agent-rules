# UX defaults

These are **advisory product defaults**, not hard layout rules and not `view-check` checks. A product may set them aside when it has a reason. The automated view rules stay in [`general/view-conformance.md`](./view-conformance.md) and HCI Nerdz **View conformance**; the human write-up for these defaults is HCI Nerdz **UX defaults** (`$CODE_ROOT/github.com/HCI-Nerdz/docs/docs/modules/ROOT/pages/ux-defaults.adoc`). Load skill **`ux-defaults`** when designing or reviewing auth pages or phone headers.

Do not add these patterns to `dev-centr/view-check`. Absence of a tabbed auth switcher or a single-row phone header is not a checker failure.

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

Never clip a control off the screen, and never hide a desktop link without a visible menu trigger. Those two remain hard `view-check` rules. A second-row phone header still **passes** those checks when every control stays in view. This default prefers the menu instead.

### What earns a visible slot

Use the same page classes as [`general/view-conformance.md`](./view-conformance.md) (`data-view-check-page`) to decide which one or two items sit next to Brand and Menu.

| Page class | Visible slots besides Brand and Menu |
| --- | --- |
| `marketing` / `landing` | One primary call to action (`Sign in` or `Join`, not both). Secondary items such as public posts, jobs, get-the-app, and the other auth action go in the menu. |
| `directory` / `feed` (search, commerce) | A search trigger and one primary utility, such as cart or filter. Auth goes in the menu. |
| `document` / `article` (reading) | An optional search icon, so chrome does not eat reading space. |
| `workspace` / `app` | The current section or primary action, and account or notifications. A bottom tab bar may hold the three to five core destinations instead. |
