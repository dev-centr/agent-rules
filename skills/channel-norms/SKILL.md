---
name: channel-norms
description: >-
  Use when shaping agent output for a communication channel, response layers,
  response-layers.schema.json, channel-profiles.kdl, Activity Log expander,
  ending boilerplate checklist, UrGent Messages, urgent CLI, Agent-bus Manager,
  topic-scoped threads, source conversation bucket, persona card, mail-piece
  card, topic merge, topic reference compose, or Typst PDF report export.
---

# Channel Communication Norms

Policy: `general/channel-communication-norms.md`.
Catalog: `catalogs/channel-profiles.kdl`.
Schema: `schemas/response-layers.schema.json`.

## Inspecting profiles and injecting a brief

```shell
agent-bus channels list --json
agent-bus channels profiles --json
agent-bus channels brief --channel gent-mail --with-schema
agent-bus channels brief --channel urgent-messages --with-schema
```

Pass `--channel <id>` to `agent-bus submit` to prepend the channel's lay-text communication-norm brief ahead of the task prompt.

## Routing a layered message

```shell
agent-bus channels send --channel gent-mail --layers-file response.json --dry-run
agent-bus channels send --channel urgent-messages --layers-file ping.json --dry-run
```

## 3-layer placement rule

1. Put preparation steps, short-wait in-progress updates (not multi-hour/day waits), and applied tribal-knowledge rules in `layers.activityLog`. Render collapsed as **Activity Log** at the end of the email/message, **before** `layers.endingBoilerplate`.
2. Write `layers.body` naturally for the destination channel's social norm (greeting + high-level prose + casual initiative note + signature for `gent-mail`; 1–2 direct lines for `urgent-messages`).
3. Put post-run verification checks in `layers.endingBoilerplate` as a collapsible checklist.
4. Put file/diff summaries in `fileChips[]` (`md`, `json`, `code`, `config`, `doc`, `other` with `added`/`removed`).
