---
name: devcentr-design-system
description: >-
  Use when designing, building, auditing, or refactoring any DevCentr app UI,
  reading or editing `design.md` or `design.cmk`, using `devcentr-ui`, choosing
  sidebar/Settings/UniConfig placement, configuring frame-synced ecosystem
  themes or Luma+Chroma accents, checking CentrMark `.cmk` syntax freshness
  against `centrmark/spec/`, or designing cross-app launch overlays and
  preloading.
---

# DevCentr Design System

Canonical specs live in `dev-centr/devcentr-ui`:

- `design.md` (Markdown)
- `design.cmk` (CentrMark)

> **Scope:** This skill covers DevCentr **desktop / GUI apps**. For DevCentr **websites and marketing pages** (e.g. `devcentr.org`), read `devcentr.org/DESIGN.md`, `src/styles/design-system.css`, and `public/.well-known/design-system.kdl`, and use skill **`web-design-system`**.

## Mandatory Workflow

1. **Read the design spec before UI work:** Load `design.md` (and `design.cmk` when checking CentrMark parity) from the `dev-centr/devcentr-ui` repository before designing, editing, or reviewing any DevCentr GUI.
2. **Strict `design.md` ↔ `design.cmk` pairing:** Whenever you edit `design.md`, update `design.cmk` in the **exact same change** (and vice versa). Always bump `last-edited` in `design.cmk`'s SDL frontmatter and in `design.md`.
3. **CentrMark spec freshness check (first/second pass on any `.cmk` file):**
   - Check the CentrMark spec's latest commit date (`git -C <centrmark> log -1 --format="%ad %h" --date=short -- spec/`).
   - Compare against the `.cmk` file's `centrmark-spec-date` (and `last-edited` / git log date).
   - Run `check-cmk-freshness.ps1` (alongside this skill) when available.
   - If `centrmark/spec/` changed after the `.cmk` file's `centrmark-spec-date`, inspect the diff in `centrmark/spec/informal.adoc` and `formal_grammar.ebnf`, update any changed `.cmk` syntax, and stamp the new `centrmark-spec-date` and `centrmark-spec-sha`.

## Core UX Contracts (Summary — full text in `design.md`)

- **No fork of DUI:** General controls, pointer cursors, zero-jitter `NavRow`, `:focus-visible`, `Overflow.auto_`, CSS margin collapsing, wrapping per-corner `CompoundModeToggle` (`ButtonGroupCorners.roundedEnds` / `square`), `AccentColorSelector` + color wheel, `IconBrandPicker`, `SettingsShell`, `SectionHeader`, `BusyOverlay`, `Win32FramePacer`, and Luma+Chroma math live in `dlang-supplemental/dui`. DevCentr-specific theming, chrome, sync, preload, and overlay live in `dev-centr/devcentr-ui`.
- **Nested mental model & noun titles:** One canonical launcher per app (e.g. one `Projects` app), concise nouns (`Install`, not `Install via script`).
- **Sidebar / Settings / UniConfig / Light-Dark:** Fixed-height zero-jitter `NavRow` with pointer cursor; **Settings** pinned bottom-left only (never top-right); **never** put `UniConfig` in a main sidebar or a Light/Dark toggle in main top-right chrome. Every Settings surface uses the left-category-panel **`SettingsShell`** template with **`Ctrl+F`** (global search) and **`Ctrl+Shift+F`** (in-page search).
- **Dock ↔ Detach Settings:** Same-process second Win32 window. Docked embeds under the Breadcrumb (which holds **Detach**, **Light/Dark toggle**, and **Open in UniConfig**) and disables conflicting host search bars/hotkeys; Detached shows **Dock**, **Light/Dark toggle**, and **Open in UniConfig** in its title bar.
- **Section headers & button groups:** Always use `SectionHeader` (`minHeight 32`, `title3` `16px` crisp vs softer `settingLabel`). Button groups (`CompoundModeToggle`) wrap internally with fixed button sizes and preserve corner geometry on selection (never rounding selected cells into pills; optional `ButtonGroupCorners.square` variant).
- **Themes & Icons:** Section titled **`Themes`** (no `"Frame-synced"` badge or redundant explanatory blurb), System default, wrapping 3-way compound toggle, **`AccentColorSelector`** with square swatches + custom color wheel, checkbox **`"Set a custom theme"`**, and live **`IconBrandPicker`** updating `WM_SETICON` + Start Menu `.lnk` shortcuts.
- **Luma + Chroma:** Apply app brand chroma (e.g. DevHome Teal, Gent Mail Magenta) onto targeted monochrome luma slots via `applyChromaToLuma`.
- **D `foreach` closure rule:** Always extract `makeXxxClick(...)` factory helpers outside `foreach` loops.
- **Launch UX:** Ship `assets/loading/splash.kdl`, call `signalAppReadyFromArgs(args)` after first paint, and display `LaunchOverlayWidget` when launching sibling apps.
