# Ask The Council (`ask-the-council`)

Portable policy for running bounded, multi-model UI, UX, and architecture review loops. Workflow steps live in `skills/ask-the-council/SKILL.md`.

## Core principles

1. **Evidence over vibes.** Every critique must cite concrete code locations, diff hunks, test output, or rendered Light/Dark screenshots. Reviewers receive a self-contained evidence packet stored in the agent scratch root (`general/agent-temp.md`), never committed into the product repository.
2. **Quota-gated seats.** Probe authentication and available quota before dispatching external seats. Prefer abundant host capacity and Cursor-hosted routes (for example Grok / Auto via Cursor CLI) before consuming standalone or scarce model quotas. Keep **Grok Bot** (`agent-bus --app grok-bot`, prioritized `ipc -> gateway -> cli`), standalone **Grok Build CLI** (`--app grok`), and **Cursor CLI** (`--app cursor`) distinct when probing seats and routing through `agent-bus`: a Cursor subscription covers **Cursor** and **Grok Bot**, not standalone `grok` Build CLI (which requires its own Grok CLI quota).
3. **Skip tiny quota buckets by default.** Host plans often bundle very small third-party model buckets that can drain in a single prompt. Exclude those buckets even when they report full remaining percentage unless the user explicitly opts in (`allow_small_buckets = true`).
4. **Read-only reviewers.** Council seats critique and propose; only the coordinating chair applies edits, runs verification, and maintains consistency across rounds.
5. **Bounded rounds and early stop.** Default cap is **5 rounds**, configurable by the user. Stop early when zero agreed `Blocker` or `Major` items remain or when two consecutive rounds produce no new verified defects.
6. **Transparent ledger.** Always report which seats ran, which were skipped and why, what was applied, what was deferred/rejected (with rationale), and final verification evidence.

## Conflict resolution

- Explicit user requirements and project invariants always override council suggestions.
- When two seats disagree on a subjective design choice, prefer the simpler change that matches the product's design system and accessibility baseline, and record the trade-off in the Council Ledger for the user.
- If a fix fails verification twice or breaks a public contract, stop applying speculative patches and surface the conflict clearly.

## Related

- `skills/ask-the-council/SKILL.md`
- `general/quota-aware-delegation.md`
- `general/headless-harness-sync.md`
- `general/silent-test-shells.md`
- `general/agent-temp.md`
