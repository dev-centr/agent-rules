---
name: chat-atlas
description: >-
  Use when searching past agent conversations, harness chat history, Gemini
  exports, Cursor transcripts, Antigravity logs, Codex or Claude chats, semantic
  or keyword chat search, chat-atlas, chat-atlas.exe, index agent chats, or
  list chat connectors.
---

# Chat Atlas CLI

Drive DevCentr Chat Atlas directly through its CLI and `--json` output (no MCP server needed).

## Commands

```powershell
# Hybrid keyword + FTS5 + chained vector + recency search
chat-atlas search "<query>" --limit 10 --json

# Restrict to semantic or keyword mode, specific harness, or time window
chat-atlas search "<query>" --mode=semantic --harness=gemini --since=14d --limit=8 --json

# Read full messages and source citation for a matched session
chat-atlas show "<session_id>" --json

# Incrementally harvest new/updated chats before searching recent work
chat-atlas index --json

# Inspect catalog stats or detected harness connectors
chat-atlas status --json
chat-atlas connectors --json
```

## Notes

- Prefer `--json` when parsing hits in code or scripts; each hit includes `session_id`, `harness`, `title`, `snippet`, `score`, `why_matched`, `updated_at`, and `source_path`.
- Only pass `--full` to `index` if the index appears stale after schema upgrades.
- Desktop UI launches with `chat-atlas gui`; background Named Pipe IPC runs with `chat-atlas serve`.
