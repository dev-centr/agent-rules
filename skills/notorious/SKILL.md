---
name: notorious
description: >-
  Use when creating, reading, searching, updating, pinning, organizing, or
  deleting local notes, scratchpads, sticky notes, or interactive checklists in
  Notorious via CLI (`notorious`, `note`, `noto`).
---

# Notorious CLI

Drive Notorious directly via its FreeCLI `--json` interface (`notorious`, `note`, or `noto` — no MCP server needed).

## Commands

```powershell
# List notes (optionally filter by folder, tag, or pinned)
notorious list --json
notorious list --folder Inbox --pinned --json

# Read one note by ID, ID prefix, or exact/case-insensitive title
notorious get "<id-or-title>" --json

# Search titles, note bodies, checklist items, and canvas text
notorious search "<query>" --json

# Create a note or checklist (use --body - to read stdin)
notorious create --title "Release checklist" --folder Work --checklist --json
notorious create --title "Scratch" --body "Quick thought" --pin --json

# Update note metadata or body
notorious update "<id-or-title>" --append "`n- Follow up" --pin --json

# Checklist operations and bidirectional note <-> checklist conversion
notorious checklist "<id-or-title>" to-checklist --json
notorious checklist "<id-or-title>" add "Verify installer" --json
notorious checklist "<id-or-title>" toggle 1 --json
notorious checklist "<id-or-title>" to-note --json

# Folders, delete, and open a floating sticky window
notorious folders --json
notorious delete "<id-or-title>" --json
notorious open "<id-or-title>"
```

## Notes

- Prefer `--json` for structured reads and mutations (`id`, `title`, `folder`, `pinned`, `isChecklist`, `checklist`, `bodyText`, `updatedIso`).
- Use `create --body -` or `update <id> --body -` to pipe multi-line Markdown without shell quoting issues.
