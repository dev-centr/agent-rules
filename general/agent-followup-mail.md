# Agent follow-up mail and HTML report stratification

Whenever an agent conversation ends with an open question, pending decision, approval request, or next-day work item, keep chat concise and send a follow-up via **Gent Mail** (`gent-mail`).

## Stratification of responsibility

1. **Topic-scoped email with 3 structured layers:** keep each email thread scoped to one topic inside its **source conversation bucket** (with a customizable character persona). Format the main body like a real email (greeting, high-level prose, casual initiative phrasing, signature), tuck preparation/short-wait steps/tribal rules into the collapsible **Activity Log** at the end before **Ending Boilerplate**, and surface file/diff chips alongside it. See `general/channel-communication-norms.md` and `schemas/response-layers.schema.json`.
2. **Extensive details in standalone HTML reports & Typst PDF:** audits, plans, comparison tables, diagrams, and long notes go into a self-contained **shadcn/ui / solid-ui** HTML5 report (`gent-mail report create` or `gent-mail send --report-md`), viewable in the context-locked live viewer (`/viewer/live`) and exportable via `--typst-pdf`.
3. **Invalidation clears stale mail:** when a subsequent chat turn answers, resolves, cancels, or supersedes an earlier follow-up, immediately run `gent-mail invalidate --conversation <id> --delete-email` so the mirrored email is trashed and the inbox reflects only active work.
4. **Short urgent pings go to UrGent Messages:** when a message needs fast attention rather than email prose, route it to `urgent-messages` (`urgent send` / `agent-bus channels send --channel urgent-messages`) and escalate to Gent Mail only if detail grows.

## Per-harness addresses

Each harness uses its own address on the user's configured domain (`<harness>@<domain>`, or managed `<harness>@<slug>.users.devcentr.org`). Never hardcode personal domains or addresses in shared rules or templates; store them only in machine-local Gent Mail config (`config.kdl`).

## Email-format replies via `agent-bus`

When a human replies from email or Gent Mail, the message is routed through `agent-bus deliver-email`, which prepends an explicit `[Gent Mail — Email Envelope Delivered via agent-bus]` disclosure block so the receiving agent knows the turn arrived as an email.

Skill: `gent-mail`.
