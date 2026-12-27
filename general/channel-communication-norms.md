# Channel communication norms and 3-layer agent responses

Humans expect different urgency, length, tone, and etiquette from an email, an urgent ping, a Slack thread, and an SMS. Dumping one long serialized wall of agent output—or a burst of chat bubbles—into every channel breaks those social norms and causes cognitive overload.

This document defines the portable **3-layer response schema**, **static channel profiles**, and **multi-topic thread model** shared by `gent-mail`, `UrGent Messages`, `agent-bus`, and `Agent-bus Manager`.

## 1. The 3-layer response schema

Canonical JSON Schema: `schemas/response-layers.schema.json`.

Every layered response separates three distinct jobs into database columns instead of one monolithic markdown blob:

1. **`layers.activityLog` (Layer 1 — Activity Log):** Preparation, short-wait in-progress updates (never multi-hour or multi-day human waits), step boilerplate, tool durations (e.g., `[Worked for 4s]`), and applied tribal-knowledge rules. Rendered inside a collapsible **Activity Log** expander positioned **at the end of the email/message, before Ending Boilerplate**.
2. **`layers.body` (Layer 2 — Main Message Body):** Written to fit the destination channel's social norms. For email (`gent-mail`), this includes a natural greeting, high-level prose (assuming thread context without recapping earlier turns), casual initiative phrasing (e.g., *"I had to..."*), and a short persona signature.
3. **`layers.endingBoilerplate` (Layer 3 — Ending Boilerplate):** Post-run hygiene and verification checks (e.g., encoding guard, test suite pass), rendered as a collapsible checklist right below the Activity Log.

Rich inline metadata sits alongside the layers:

- **`fileChips[]`:** Client-rendered chips matching modern IDE UX — `M↓` for Markdown, `{}` for JSON/JSON5, `<>` for code, config badges, and `+N` / `-M` diff pills.
- **`report`:** Pointer to an attached standalone shadcn/ui HTML report and optional **Typst PDF** export.

## 2. Static channel profiles

Canonical catalog: `catalogs/channel-profiles.kdl` (no dynamic cross-channel re-allocation yet).

| Channel ID | Display Name | Medium | Urgency | Detail Level | Target Length |
| --- | --- | --- | --- | --- | --- |
| `gent-mail` | Gent Mail | email | async | high-level with report | ~1400 chars |
| `urgent-messages` | UrGent Messages | chat | urgent | brief actionable | ~320 chars |
| `slack` | Slack | team-chat | near-realtime | scannable bullets | ~600 chars |
| `sms` | SMS / Text | sms | immediate | minimal plain-text | ≤160 chars |
| `ide-chat` | IDE Chat | ide | interactive | technical layered | ~2400 chars |

Each profile includes a lay-text `prose` instruction block that `agent-bus channels brief --channel <id>` injects into model context.

## 3. Source conversations, topic threads, and personas

When an agent works on multiple topics in one session, splitting them into separate single-topic email threads preserves clarity while grouping them inside one **source conversation bucket** preserves relatedness:

- **Source conversation bucket:** Holds a customizable character **persona** (name, archetype, icon, accent color, tagline, tone prompt — randomly assigned or recycled, editable by the user).
- **Mail-piece topic cards:** Each topic thread inside a source conversation renders as a simulated mail-piece card showing either a generated/attached image or, when unavailable, **title first with a randomized icon underneath**.
- **Topic-aware replies & drift splitting:** Replies file back to their topic thread; when a reply spins off an unrelated subject, the client offers (or spawns) a new topic thread inside the same source conversation.
- **Drag-and-drop composition:**
  - Drag one topic card onto another to **merge** split topics into one thread.
  - Drag topic cards into the top reference bar of a **New Email** composer to reference multiple existing topics together.

## 4. Presentation companions

- **Gent Mail (`gent-mail`):** Async email threads, mail-piece topic cards, persona customization, structured 3-layer reader, **context-locked live report viewer** (`/viewer/live`), and **Typst PDF** export.
- **UrGent Messages (`urgent`):** Shorter, high-signal companion chat app (slug `urgent` avoids colliding with `gent-mail`; title `"UrGent Messages"` matches `Messages` searches) with one-click escalation into Gent Mail when detail grows.
- **Agent-bus Manager (`agent-bus-manager`):** GUI for reviewing static channel profiles, inspecting harness doors, and registering/testing communication mediums with `agent-bus`.

Skill: `channel-norms`.
