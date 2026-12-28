---
name: in-app-changelog
description: >-
  Use when creating, designing, updating, or populating an in-app changelog,
  What's new screen, What's new tab, What's new page, post-update release
  highlights, revisitable changelog in Settings, rustyfiles-style release cards,
  Open this setting buttons, release card icons or summaries, Read the full
  release notes footer link, show changelog on next launch after update,
  lastSeenChangelogVersion, or cutting an app release with user-facing changes.
---

# In-App Changelog (What's new)

Canonical detail: [general/in-app-changelog.md](../../general/in-app-changelog.md).
Element-by-element authoring prompts & schema examples: [prompts.md](prompts.md).
Public standard: `https://docs.devcentr.org/general-knowledge/explanation/architecture/in-app-changelog/`.

Every end-user application (desktop GUI, mobile app, signed-in web app; adapted for TUIs; N/A for pure libraries, headless services, or static brochure/marketing sites) ships a **revisitable in-app changelog ("What's new")** — never only a dismissible one-time popup that disappears forever.

## Baseline placement and freedom to improve

- **Baseline suggestion:** Add a **What's new** section/tab inside **Settings** (adjacent to **Updates & Diagnostics** on GUI apps, and optionally linked from **Help -> What's new** or **About**). Auto-open it **once on the next launch after updating** to a newer version, with a user toggle to disable auto-open after update while keeping Settings permanently revisitable.
- **Freedom to craft nicer experiences:** You may design a richer, app-native surface (illustrated cards, interactive feature previews, release drawer/sheet, version picker) as long as it remains **revisitable**, **scannable**, **plain-spoken**, links directly to mentioned settings, and links out to the full release notes.

## Implementation checklist

1. **Model release highlights as structured data:**
   - Store curated releases in structured data (KDL or JSON) separate from UI layout code: `version`, `summary`, `fullNotesHost`, `fullNotesUrl`, and `items[]` (`icon`, `title`, `body`, optional `settingTarget`, optional `actionLabel`).
   - Derive the displayed version from the single version source of truth (skill `version-source`).
2. **Render the What's new surface (baseline `rustyfiles` anatomy):**
   - **Hero banner card:** subtle accent tint, small icon + `<app> <version>` eyebrow, bold `What's new in <version>` heading, and one concise plain-language summary sentence.
   - **Curated highlight cards (3–7 items):** soft accent-tinted rounded-square icon badge + sentence-case title + 1–3 short plain sentences + conditional **`Open this setting`** button.
   - **Footer link:** external-link icon + `Read the full release notes on <Host>` opening the matching version's full release notes URL.
   - Support browsing earlier releases when multiple entries are bundled, and keep contrast legible in both light and dark modes (`ux-defaults`, `view-conformance`).
3. **Wire post-update launch behavior:**
   - Persist `lastSeenChangelogVersion` (and optional `showWhatsNewAfterUpdate`, default `true`) in app config.
   - **Fresh install:** when `lastSeenChangelogVersion` is unset, initialize it to the current version silently so onboarding is never interrupted.
   - **Upgrade:** when the running version is newer than `lastSeenChangelogVersion` and auto-show is enabled, display **What's new** once on launch and update `lastSeenChangelogVersion` (on view or dismiss).
   - **Never lose access:** closing or dismissing only closes that prompt; the full changelog remains accessible anytime in Settings (or the app's revisitable surface).
   - **Standalone popup dialogs:** include an **`Open in Settings`** button/link that closes the popup and jumps to **Settings -> What's new**, **inherit the parent app's active theme** (mode, preset, and chroma tint) automatically via DUI's active-theme registry (or accept an explicit `ThemeTokens` override), and enable **mouse middle-click autoscroll** (`middleClickScroll(true)` plus `WM_MBUTTONDOWN`/`WM_MBUTTONUP` forwarding and frame-pacer ticking on standalone window hosts).
4. **Wire contextual setting deep links:**
   - Every `Open this setting` button navigates directly to the exact Settings section and scrolls/focuses the control discussed in that card.
   - Omit the button completely on cards with no dedicated setting (fixed shortcuts, always-on visual polish). Never render disabled, dead, or generic Settings-root buttons.
5. **Populate fields using element prompts:**
   - Read [prompts.md](prompts.md) and draft each field (header, summary, curation, card title, card body, icon, setting button, footer link) from observed user-visible changes.
   - Pair with skill `owned-changelog` for the full repository/docs-hub changelog linked by the footer URL.
6. **Verify before shipping:**
   - Confirm every `settingTarget` ID resolves to a real control in the app.
   - Confirm the footer release notes URL matches the release host and version.
   - Confirm fresh-install suppression, upgrade one-shot trigger, revisitability after dismissal, and light/dark readability.
   - For standalone popups, verify **Open in Settings**, parent theme/tint inheritance, and mouse middle-click autoscroll.
