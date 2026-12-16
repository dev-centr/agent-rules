---
name: vibrato
description: >-
  Use when inspecting or driving DevCentr Vibrato from an agent: querying repos,
  detected developer tools, helpersd status/verification, managing the DevCentr
  Tasks list (`tasks.sdl` / dropin), or opening a repository in Vibrato GUI.
---

# DevCentr Vibrato CLI

Drive DevCentr Vibrato via its CLI (`vibrato` / `Vibrato.exe`) and sibling helpers (`helpersd`, `dropin` — no MCP server needed).

## Commands

```powershell
# Summary status (version, CODE_ROOT, tasks path, helpersd status)
vibrato status --json

# List repositories discovered under CODE_ROOT
vibrato repos --filter dev-centr --json

# Drive Vibrato's live Tasks panel (writes sessions/devcentr/tasks.sdl atomically)
vibrato tasks path --json
vibrato tasks list --json
vibrato tasks add --id task-1 --title "Verify release" --status open --owner agent --detail "Run installer smoke check" --json
vibrato tasks set --id task-1 --status done --json
vibrato tasks clear --json

# Query cached/detected CLI tool inventory or helpersd diagnostics
vibrato tools --json
vibrato helpers status --json
vibrato helpers check --json

# Open a repository in the Vibrato desktop UI
vibrato open Z:\code\github.com\dev-centr\vibrato
```

## Notes

- Prefer `vibrato --json` commands over running an interactive GUI or bespoke local MCP wrapper.
- When updating the DevCentr Tasks list from scripts, `vibrato tasks ...` uses the exact same `sessions/devcentr/tasks.sdl` location that `TasksPanel` hot-reloads on modification.
