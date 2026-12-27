---
name: gent-mail
description: >-
  Use when a chat has a follow-up for the next day, emailing the user about
  pending questions, clearing or deleting invalidated follow-up emails,
  gent-mail, agent mail, HTML report, --report-md, shadcn/ui report,
  per-harness email address, deliver-email, agent-bus email envelope,
  Cloudflare Email Routing harness rules, or Gent Mail DNS setup wizard.
---

# Gent Mail

Follow-up policy: `general/agent-followup-mail.md`. CLI: `gent-mail` (repo `dev-centr/gent-mail`).

## When to send a follow-up

Whenever a conversation finishes with an open question, human decision, approval, or next-day work item:

```shell
gent-mail send \
  --harness <agy|cursor|claude|codex|grok|grok-bot|harness|hermes> \
  --conversation <conversation-id> \
  --topic-title "<focused topic title>" \
  --deeplink <chat-url-or-uri> \
  --subject "<short subject>" \
  --summary "<concise summary>" \
  --layers-json <optional-layers.json> \
  --report-md <optional-report.md> \
  --typst-pdf \
  --needs-followup
```

Manage topic threads inside a source conversation bucket:

```shell
gent-mail topics list --conversation <conversation-id> --json
gent-mail topics merge --from <topic-a> --into <topic-b>
gent-mail topics persona --conversation <conversation-id> --randomize
gent-mail compose --conversation <conversation-id> --subject "<new topic>" --body "<prose>" --ref-topic <topic-id>
```

Keep each message scoped to one topic. Use `--layers-json` (schema: `schemas/response-layers.schema.json`) so **Activity Log** sits collapsed before **Ending Boilerplate** and file/diff chips render cleanly. Put extensive tables, plans, diffs, and logs into `--report-md` (compiled into a standalone shadcn/ui HTML5 report viewable in the context-locked `/viewer/live` pane, with optional `--typst-pdf` export). For short urgent pings, use `urgent` (`UrGent Messages`) via `channel-norms`.

## When a later turn resolves or cancels a follow-up

Immediately invalidate the prior follow-up and clean up its mirrored email:

```shell
gent-mail invalidate --conversation <conversation-id> --reason "Resolved in chat" --delete-email
```

## Delivering email replies through `agent-bus`

To route an email reply back into a harness with explicit email-format disclosure:

```shell
agent-bus deliver-email --email-file <reply.eml> --dry-run
agent-bus deliver-email --email-file <reply.eml> --run
```

## DNS setup & personal addresses

- Run `gent-mail dns plan --json` to generate MX, SPF, DMARC, and explicit non-catch-all literal forwarding rules.
- Never hardcode personal domains, personal emails, or secrets in repos or shared rules. Live Cloudflare actions read `CLOUDFLARE_API_TOKEN` from the environment only.
