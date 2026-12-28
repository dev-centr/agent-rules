# In-app changelog standard (What's new)

Every end-user application (desktop GUI, mobile app, or signed-in web app; adapted for TUIs; N/A for pure libraries, headless services, or static brochure/marketing sites) ships a **revisitable in-app changelog ("What's new")** inside the app — never solely a transient toast, banner, or modal that vanishes once dismissed.

Canonical skill: `in-app-changelog` (with element-by-element authoring prompts in `skills/in-app-changelog/prompts.md`). Product architecture standard: `general-knowledge` (`explanation/architecture/in-app-changelog.adoc`, published at https://docs.devcentr.org/general-knowledge/explanation/architecture/in-app-changelog/).

## Placement: baseline suggestion and creative freedom

- **Baseline suggestion:** Mount a dedicated **What's new** section or tab inside **Settings** (adjacent to **Updates & Diagnostics** on GUI apps, and optionally reachable from **Help -> What's new** or **About**). Open it **automatically once on the next launch after updating** to a newer version, persisting `lastSeenChangelogVersion` so it does not repeat on every launch, and offer a user toggle (for example, *Show What's new after an update*) to disable automatic pop-open while keeping the Settings page permanently revisitable.
- **Standalone popup requirements:** When presenting What's new in a standalone popup or decoupled window:
  - Include an **Open in Settings** button or link that closes the popup and navigates directly to the app's **Settings -> What's new** page.
  - Inherit the parent app's active theme (light/dark mode, preset, and chroma tint) automatically via the toolkit's active-theme introspection/registry, while still accepting an explicit theme-token override when needed.
  - Support **mouse middle-click autoscroll** (enabling `middleClickScroll` on the scrollable body and forwarding `WM_MBUTTONDOWN`/`WM_MBUTTONUP` plus frame-pacer ticks on Win32 popup hosts).
- **Skip fresh installs:** When `lastSeenChangelogVersion` is unset on a brand-new install, record the current version silently so What's new does not interrupt first-run onboarding.
- **Creative freedom:** Teams and agents are free to implement nicer, richer, app-native presentations (for example, interactive previews, illustrated feature cards, slide-over sheets, or a release-history selector) as long as the surface stays **revisitable**, **scannable**, **plain-spoken**, keeps real setting deep links where relevant, and links to the full release notes.
- **Browse past releases:** Where practical, let users view earlier versions in addition to the current one.

## Reference layout (`rustyfiles` pattern)

Use the `rustyfiles` release view (credited to `gelenmedya/rustyfiles` v1.3.3) as the baseline anatomy:

1. **Hero banner card** — subtly accent-tinted surface containing:
   - Eyebrow: small accent icon + `<app> <version>` (derived from the single version source, skill `version-source`).
   - Heading: bold `What's new in <version>`.
   - Summary lede: one concise plain-language sentence naming the 3–4 standout user-visible changes.
2. **Curated highlight cards** — vertical stack of **3–7** user-visible changes (internal refactors, CI tweaks, dependency bumps, and minor fixes stay in the full linked release notes):
   - **Icon badge:** single crisp monochrome/accent semantic icon inside a softly accent-tinted rounded square.
   - **Card title:** short (2–8 words), sentence-case, concrete user-facing name (no `Added:` / `New:` prefixes, no emojis, no trailing periods).
   - **Card body:** 1–3 short plain sentences (~15–45 words total), concrete and calm, honest about beta/rough edges, zero marketing hype.
   - **Contextual action button (`Open this setting`):** subtle secondary button that opens Settings directly to the exact control mentioned and focuses/highlights it. **Omit** the button when a change has no dedicated setting — never render a dead or generic fallback button.
3. **Full release notes footer link** — external-link icon + accent link `Read the full release notes on <Host>` (for example, `GitHub`, `GitLab`, `Codeberg`, or the app's docs changelog page) pointing directly to the matching version's full release notes.

## Content, style, and structured data rules

- **Length and simplicity:** Aim for 3–7 cards per release, 1 short hero summary sentence, 2–8 word titles, and 1–3 short body sentences per card. Translate implementation jargon into what the user sees, presses, or adjusts.
- **Verbal style:** Calm, observational, present tense, everyday vocabulary. State rough edges or beta status plainly without apologies or hype adjectives (*"exciting"*, *"massive"*, *"game-changing"*), and avoid exclamation marks.
- **Structured data over hardcoded copy:** Store release highlights as structured data (for example, KDL or JSON bundled with the app and optionally referenced from update metadata) with explicit `settingTarget` IDs so `Open this setting` routes are verified rather than brittle.
- **Theme parity:** Keep hero washes, icon badges, cards, buttons, and footer links legible in both light and dark themes (`ux-defaults`, `view-conformance`).
- **Separation of concerns:** Full chronological repo/docs-hub history still lives in the repository changelog (skill `owned-changelog`). The in-app **What's new** surface is a curated, end-user view of each release.
- **Authoring prompts:** Use `skills/in-app-changelog/prompts.md` to draft each element accurately from observed user-visible changes.
