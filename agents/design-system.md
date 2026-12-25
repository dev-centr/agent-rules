# DevCentr Design System (org rule)

- **Canonical specs:** `dev-centr/devcentr-ui/design.md` and `dev-centr/devcentr-ui/design.cmk`.
- **Web marketing sites:** `devcentr.org` keeps its web token contract in `src/styles/design-system.css`, prose spec in `DESIGN.md`, and machine export in `public/.well-known/design-system.kdl`; load skill `web-design-system` for website work.
- **Load before UI work:** On any DevCentr app UI task, read `design.md` (and `design.cmk` when checking parity) using skill `devcentr-design-system`.
- **Strict pairing:** Every edit to `design.md` updates `design.cmk` in the same change, and vice versa.
- **CentrMark syntax freshness:** Whenever reading or editing any `.cmk` file, compare `dev-centr/centrmark` `spec/` last-change date against the file's `centrmark-spec-date` (and last-edit date). Run `skills/devcentr-design-system/check-cmk-freshness.ps1`; if stale, inspect `spec/` changes since that date, update syntax, and re-stamp `centrmark-spec-date` + `centrmark-spec-sha`.
- **Layering:** Keep general primitives in `dlang-supplemental/dui`; keep DevCentr-specific theming, frame-synced theme bus, shared chrome, preload broker, and launch overlay in `dev-centr/devcentr-ui` (do not fork DUI).
