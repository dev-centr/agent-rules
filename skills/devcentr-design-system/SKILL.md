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

## Mandatory Workflow

1. **Read the design spec before UI work:** Load `design.md` (and `design.cmk` when checking CentrMark parity) from the `dev-centr/devcentr-ui` repository before designing, editing, or reviewing any DevCentr GUI.
2. **Strict `design.md` ↔ `design.cmk` pairing:** Whenever you edit `design.md`, update `design.cmk` in the **exact same change** (and vice versa). Always bump `last-edited` in `design.cmk`'s SDL frontmatter and in `design.md`.
3. **CentrMark spec freshness check (first/second pass on any `.cmk` file):**
   - Check the CentrMark spec's latest commit date (`git -C <centrmark> log -1 --format="%ad %h" --date=short -- spec/`).
   - Compare against the `.cmk` file's `centrmark-spec-date` (and `last-edited` / git log date).
   - Run `check-cmk-freshness.ps1` (alongside this skill) when available.
   - If `centrmark/spec/` changed after the `.cmk` file's `centrmark-spec-date`, inspect the diff in `centrmark/spec/informal.adoc` and `formal_grammar.ebnf`, update any changed `.cmk` syntax, and stamp the new `centrmark-spec-date` and `centrmark-spec-sha`.

## Core UX Contracts (Summary — full text in `design.md`)

- **No fork of DUI:** General controls, pointer cursors, zero-jitter `NavRow`, and Luma+Chroma math live in `dlang-supplemental/dui`. DevCentr-specific theming, chrome, sync, preload, and overlay live in `dev-centr/devcentr-ui`.
- **Nested mental model & noun titles:** One canonical launcher per app (e.g. one `Projects` app), concise nouns (`Install`, not `Install via script`).
- **Sidebar / Settings / UniConfig:** Fixed-height zero-jitter `NavRow` with pointer cursor; **Settings** pinned bottom-left only (never top-right); **never** put `UniConfig` in a main sidebar — keep **Open in UniConfig…** inside Settings.
- **Frame-synced theme:** Default to System Light/Dark; use icon+label `ThemeSelector`; hide palette grids behind per-app override in sibling apps while keeping Light/Dark frame-synced via `ThemeSyncClient` (`Local\DevCentr.ThemeSync.v1` + QPC + `DwmFlush`).
- **Luma + Chroma:** Apply app brand chroma (e.g. Gent Mail Magenta) onto targeted monochrome luma slots via `applyChromaToLuma`.
- **D `foreach` closure rule:** Always extract `makeXxxClick(...)` factory helpers outside `foreach` loops.
- **Launch UX:** Ship `assets/loading/splash.kdl`, call `signalAppReadyFromArgs(args)` after first paint, and display `LaunchOverlayWidget` when launching sibling apps.
