# Agent follow-up mail and HTML report stratification

Whenever an agent conversation ends with an open question, pending decision, approval request, or next-day work item, keep chat concise and send a follow-up via **Gent Mail** (`gent-mail`).

## Stratification of responsibility

1. **Short follow-up (tweet-like, ≤280 chars) + deeplink:** sent into Gent Mail and optionally mirrored to the user's email inbox so the next day starts clear without re-reading long transcripts.
2. **Extensive details in standalone HTML reports:** audits, plans, comparison tables, and long notes go into a self-contained **shadcn/ui / solid-ui** HTML5 report (`gent-mail report create` or `gent-mail send --report-md`), served locally beside the inbox.
3. **Invalidation clears stale mail:** when a subsequent chat turn answers, resolves, cancels, or supersedes an earlier follow-up, immediately run `gent-mail invalidate --conversation <id> --delete-email` so the mirrored email is trashed and the inbox reflects only active work.

## Per-harness addresses

Each harness uses its own address on the user's configured domain (`<harness>@<domain>`, or managed `<harness>@<slug>.users.devcentr.org`). Never hardcode personal domains or addresses in shared rules or templates; store them only in machine-local Gent Mail config (`config.kdl`).

## Email-format replies via `agent-bus`

When a human replies from email or Gent Mail, the message is routed through `agent-bus deliver-email`, which prepends an explicit `[Gent Mail — Email Envelope Delivered via agent-bus]` disclosure block so the receiving agent knows the turn arrived as an email.

Skill: `gent-mail`.
