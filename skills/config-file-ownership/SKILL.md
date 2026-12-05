---
name: config-file-ownership
description: >-
  Use when creating or changing a config file, config key, settings file,
  .devcentr/file-ownership.sdl, file ownership, who owns this file, which app
  a file belongs to, file-roles.sdl, filename role, Explorer icon for a
  project file, file type association, Switchyard icon, registering a config
  an app manages, modifying an existing config, an unmarked config file,
  or AI-LOCAL-LIBRARY-DOCS.local.json5.
---

# Config file ownership

Detail: `general/config-file-ownership.md`. Shared filename glyphs: `catalogs/file-roles.sdl`. Per repo: `.devcentr/file-ownership.sdl`. Both stay SDL until their reader accepts KDL (`general/creator.md`).

Switchyard (`dev-centr/switchyard`) is the only program that applies Explorer icons and Windows associations from those files. UniConfig keeps the edit schema. OpenShell config-lifecycle keeps key status. Point at those books. Do not copy them, and do not start a third list.

## When

Load this when you **create or change** any of these:

- a config file an app, skill, or tool writes or is responsible for
- keys inside a shared config file, including a file this change does not own outright
- a filename convention that should show its own Explorer icon

A later edit counts the same as the first add. If the file was already on disk and nobody had claimed it, claim it in this change.

## Same change

When the config edit is finished, `.devcentr/file-ownership.sdl` in that repo is true:

- New file or new keys: add them on that owner's `file` block.
- Renamed, removed, or no longer this owner's keys: update or delete that claim.
- Unmarked file you just changed: add the claim. Do not leave it for a later pass.
- Owner, paths, keys, and the role sentence are already right: stop. Do not add a second block.

Convention names already listed in `catalogs/file-roles.sdl` (`README`, `LICENSE`, `CONTRIBUTING`, `contributing.*`, `AGENTS.md`, and the rest) are not ownership claims. Editing their contents does not add one. Add a role only when the filename pattern is new.

Do not claim `harness.md`, `machine.md`, `plan-stack.kdl`, or a machine-local catalog index.

## What to write

Follow the SDL shape in `general/config-file-ownership.md`.

- `scope sole` when this owner is the only writer.
- `scope keys` plus `keys` when the file is shared. Name only the keys this owner writes.
- `role` is one sentence a person can read.
- `uniconfig-profile` only if a UniConfig profile id already exists. Do not paste the schema here.
- `lifecycle-index` only as a path. Do not paste deprecated or expired status here.
- `icon` (repo-relative image) or `glyph` (an id from `file-roles.sdl`) so Explorer can show the owning app instead of a generic type icon.

Do not edit the Windows registry. `DefaultIcon` is per extension and cannot tell `README.md` from other Markdown. Switchyard registers one thumbnail handler that draws a matching file and forwards every other file to the handler it replaced.

`switchyard thumb settings` lists each extension. `switchyard thumb revert .md` puts one extension back. `switchyard thumb revert --all` restores every extension and leaves the handler registered. `switchyard thumb uninstall` restores every extension and removes the handler. `switchyard thumb install .md` turns one extension back on.
