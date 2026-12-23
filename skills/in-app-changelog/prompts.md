# In-app changelog element prompts

Copy-ready prompts for populating every element of a `rustyfiles`-style **What's new** surface (`general/in-app-changelog.md`). Replace angle-bracket placeholders before running.

## Global style rules (apply to every element)

- **Length:** 1 hero summary sentence; 3–7 curated cards per release; 2–8 word card titles; 1–3 short plain sentences per card (~15–45 words total).
- **Simplicity:** Everyday language about what a person sees, presses, or adjusts. Translate implementation details into physical, observable behavior.
- **Verbal style:** Calm, matter-of-fact, present tense. Honest about beta or rough edges. No hype adjectives (*exciting*, *massive*, *powerful*, *seamless*, *game-changing*), no exclamation marks, no `"We're thrilled to announce…"`, and no emojis in titles or prose.

---

## 1. Release header eyebrow & title

**Reference shape:** `<app> 1.3.3` eyebrow above `What's new in 1.3.3`.

```text
Write the header eyebrow and title for an in-app What's new page.
Inputs: app display name = <APP_NAME>, version = <VERSION> (from the single version source of truth).
Output exactly two lines:
1. Eyebrow: "<APP_NAME> <VERSION>" (no leading "v" unless the product consistently displays one).
2. Heading: "What's new in <VERSION>".
Do not add taglines, release codenames, dates, or exclamation marks.
```

---

## 2. Hero summary lede

**Reference shape:** *"Snow on the desktop, a softer selection, a Dock that can touch the screen edge, and right-to-left languages."*

```text
Write the single-sentence summary lede under "What's new in <VERSION>" using these release highlights: <HIGHLIGHTS_LIST>.
Rules:
- Exactly ONE sentence, roughly 12–22 words.
- Name the 3–4 most visible user-facing changes as a comma-separated list (no filler lead-in like "This release introduces").
- Use concrete, everyday words; no hype adjectives, no exclamation marks, no version number repeat.
- If the list has 5+ items, summarize the top 3–4 and leave the rest to the cards below.
```

---

## 3. Card curation & ordering (selecting highlights)

```text
Given the git log and changelog entries since <PREVIOUS_VERSION>, select 3–7 user-visible highlights for the in-app What's new view.
Include:
- New features, visible behavior changes, notable settings, important shortcuts, and meaningful fixes users would actually notice.
Exclude (leave these to the linked full release notes):
- Internal refactors, CI/build tweaks, dependency bumps, test additions, and minor edge-case patches.
Grouping & order:
- Merge closely related micro-changes into one clear card.
- Order from most immediately visible or broadly useful to power-user or shortcut additions.
- For each selected item, output: working summary, whether a dedicated app setting exists (and its exact settingTarget ID), and source commit/PR reference.
```

---

## 4. Card title

**Reference shapes:**
- `Snow on the desktop`
- `The Dock can touch the screen edge`
- `A rounded selection on the desktop`
- `Update channels`
- `Right-to-left layout`
- `Ctrl+Enter shows a file in DirectLook`

```text
Write a card title for this single user-visible change: <CHANGE_SUMMARY>.
Rules:
- 2–8 words in sentence case.
- Name the concrete capability, visual change, or exact keyboard shortcut (e.g., "Ctrl+Enter shows a file in <Feature>").
- Do NOT start with prefixes like "Added:", "New:", "Improved:", "Fixed:", or "Feature:".
- Do NOT use emojis, marketing superlatives, or a trailing period.
```

---

## 5. Card body copy

**Reference shapes:**
- *"In season, snow falls over the wallpaper of rustyfiles' desktop, behind the icons. Sliders set how many flakes, how big, how fast and how far they sway."*
- *"A new setting chooses how far the Dock floats from its edge. At Flush it stands against the screen edge, so a pointer thrown to the very edge lands on it."*
- *"Dragging a selection on the desktop draws a rounded rectangle in your accent colour, and it fades out when you let go."*
- *"Choose Stable, Canary or Nightly in Settings. Stable takes published releases only and Canary also takes the betas before a release. Nightly is for daily builds from main, which can break; until those are published it takes what Canary takes."*
- *"Arabic, Hebrew and Persian (marked beta in the language list) now lay the windows out from the right. The layout is new, so some places may still read left to right."*
- *"With the cursor on a file, Ctrl+Enter shows it in DirectLook, whatever program Enter would open it with."*

```text
Write the body copy for an in-app changelog card.
Title: <CARD_TITLE>
Observed behavior & settings: <CHANGE_FACTS>
Rules:
- Length: 1–3 short sentences (~15–45 words total). Use 1 sentence for simple changes; 2–3 only to clarify options, defaults, or honest caveats.
- Simplicity: Describe what the user sees, presses, or adjusts in everyday words. Replace jargon with tangible behavior (e.g., say "so a pointer thrown to the very edge lands on it" instead of "applies Fitts's law edge clamping").
- Verbal style: Calm, plain, present tense, observational. Be frank about beta status or rough edges ("marked beta", "which can break", "some places may still read left to right").
- Do NOT include internal class names, function names, commit hashes, hype adjectives, exclamation marks, or copy-pasted PR boilerplate.
- Never repeat the card title verbatim as the opening sentence.
```

| Avoid | Prefer |
| --- | --- |
| *"We're excited to introduce our blazing-fast, Fitts's-law-compliant dock edge-clamping option!"* | *"A new setting chooses how far the Dock floats from its edge. At Flush it stands against the screen edge, so a pointer thrown to the very edge lands on it."* |
| *"Added full RTL i18n framework support across layout containers."* | *"Arabic, Hebrew and Persian (marked beta in the language list) now lay the windows out from the right. The layout is new, so some places may still read left to right."* |

---

## 6. Card icon selection

**Reference shapes:** snowflake (`Snow on the desktop`), vertical double arrow (`Dock edge`), pointer cursor (`rounded selection`), refresh cycle (`Update channels`), translation/script glyph (`Right-to-left layout`), keyboard (`Ctrl+Enter` shortcut).

```text
Pick ONE icon glyph from the app's existing icon set (<ICON_SET_NAME>) for this What's new card.
Title: <CARD_TITLE>
Body: <CARD_BODY>
Rules:
- Match the concrete subject (e.g., snowflake for seasonal snow, arrows for spacing/edge distance, cursor for selection, refresh arrows for update channels, language glyph for RTL, keyboard for shortcuts).
- Use a single monochrome/accent line or solid glyph matching the app's stroke weight inside a softly accent-tinted rounded square.
- Avoid reusing generic sparkle, star, or megaphone icons across cards.
- Output the exact icon identifier from <ICON_SET_NAME> and a one-line reason why it fits.
```

---

## 7. Contextual setting button (`Open this setting`)

**Reference shape:** subtle secondary button labeled `Open this setting` below the body on cards backed by a setting — and **omitted** on cards with no setting (e.g. `A rounded selection on the desktop`, `Ctrl+Enter shows a file in DirectLook`).

```text
Decide whether this What's new card should include an action button and specify its target.
Card: <CARD_TITLE> — <CARD_BODY>
Available verified setting target IDs: <SETTING_TARGETS_LIST>
Rules:
- Include a button ONLY if the card introduces or changes a real, navigable setting or dedicated screen listed in <SETTING_TARGETS_LIST>.
- If no matching setting exists (always-on polish, fixed shortcut, behind-the-scenes behavior), output "omit". Never link to a generic Settings root or render a disabled button.
- Default label: "Open this setting". Use a specific short alternative (e.g., "Open Update settings", "View shortcuts") only when "Open this setting" would be ambiguous.
- Output: `{ include: true|false, label: "...", settingTarget: "<verified-id>" }`.
```

---

## 8. Full release notes footer link

**Reference shape:** external-link icon + `Read the full release notes on GitHub`.

```text
Write the footer link for the in-app What's new view.
Inputs: version = <VERSION>, host display name = <HOST_NAME> (e.g., "GitHub", "GitLab", "Codeberg", or "<App> docs"), release notes URL = <FULL_NOTES_URL>.
Rules:
- Label: "Read the full release notes on <HOST_NAME>" paired with an external-link icon.
- URL must point directly to the matching version's full release notes (never a generic repo root or unversioned homepage).
- Confirm the URL matches the repo's visibility (public tag URL for public apps; private docs/release URL for internal apps).
```

---

## 9. Structured release data examples

### KDL (preferred where reader accepts KDL)

```kdl
release version="1.3.3" {
  summary "Snow on the desktop, a softer selection, a Dock that can touch the screen edge, and right-to-left languages."
  full-notes-host "GitHub"
  full-notes-url "https://github.com/example/example-app/releases/tag/v1.3.3"

  item icon="snowflake" {
    title "Snow on the desktop"
    body "In season, snow falls over the wallpaper of the desktop, behind the icons. Sliders set how many flakes, how big, how fast and how far they sway."
    setting-target "appearance.desktop-snow"
    action-label "Open this setting"
  }

  item icon="keyboard" {
    title "Ctrl+Enter shows a file in DirectLook"
    body "With the cursor on a file, Ctrl+Enter shows it in DirectLook, whatever program Enter would open it with."
  }
}
```

### JSON

```json
{
  "version": "1.3.3",
  "summary": "Snow on the desktop, a softer selection, a Dock that can touch the screen edge, and right-to-left languages.",
  "fullNotesHost": "GitHub",
  "fullNotesUrl": "https://github.com/example/example-app/releases/tag/v1.3.3",
  "items": [
    {
      "icon": "snowflake",
      "title": "Snow on the desktop",
      "body": "In season, snow falls over the wallpaper of the desktop, behind the icons. Sliders set how many flakes, how big, how fast and how far they sway.",
      "settingTarget": "appearance.desktop-snow",
      "actionLabel": "Open this setting"
    },
    {
      "icon": "keyboard",
      "title": "Ctrl+Enter shows a file in DirectLook",
      "body": "With the cursor on a file, Ctrl+Enter shows it in DirectLook, whatever program Enter would open it with."
    }
  ]
}
```
