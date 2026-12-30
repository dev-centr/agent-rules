---
name: ask-the-council
description: >-
  Use when the user invokes /AskTheCouncil, AskTheCouncil, ask the council,
  multi-model review, council critique, iterative UI/UX/architecture review,
  poll Grok or Cursor Auto for opinions, multi-round critique-and-fix loop,
  quota-gated model council, consensus review rounds with subagents,
  redteam, red team, red-team, or redteaming.
---

# Ask The Council (`/AskTheCouncil`)

Run an iterative, quota-gated critique-and-fix loop where independent reviewers ("council seats") evaluate UI, UX, or architecture changes from concrete evidence, agree on changes, apply them, re-verify, and repeat up to a bounded round limit.

Portable policy and quota rules: `general/ask-the-council.md`.

## Parameters

- **`rounds`** (default: `5`): Maximum critique-and-fix rounds. Override when the user specifies a count (for example, "run 3 rounds"). Stop early on convergence.
- **`scope`**: `ui | ux | architecture | mixed` (inferred from the request and changed files when omitted).
- **`allow_small_buckets`** (default: `false`): Never spend tiny third-party or constrained quota buckets unless the user explicitly enables this for the run.

## 1. Assemble the Seat Status Table (Quota-Gated)

Before Round 1, probe every candidate seat with a lightweight, non-interactive, bounded-timeout check (never hang waiting for login prompts):

1. **Local host subagents (default core):** Spawn fresh read-only review subagents using the host's abundant default model, split by distinct lens:
   - **UI Visual & Surface Critic** (inspects rendered screenshots in Light and Dark mode, alignment, contrast, hierarchy, glass/chrome seams)
   - **UX Motion & Ergonomics Critic** (transitions, click stability, hit targets, reduced-motion, keyboard/focus flows, discoverability)
   - **Architecture & Performance Critic** (layering, coupling, frame-time/allocation hot paths, fallbacks, failure modes, test coverage)
2. **External CLI / `agent-bus` seats (optional, quota-gated):** Resolve commands via skill `agent-bus` (`dev-centr/agent-bus`) rather than hand-building flags. Keep **Grok Bot** (`--app grok-bot`, prioritized `ipc -> gateway -> cli`, probe with `agent-bus grok-bot-probe`), standalone **Grok Build CLI** (`--app grok`), and **Cursor CLI** (`--app cursor`) distinct. Note that a Cursor subscription covers **Cursor** and **Grok Bot**, *not* standalone `grok` Build CLI (which requires separate Grok CLI quota/login). Route **Cursor-hosted Grok / Auto** first when Cursor CLI is authenticated and has quota, preserving Grok Bot and any standalone Grok pools; probe `--app grok-bot`, `--app grok`, or other configured CLIs (`codex` / `claude`) only after checking auth and quota.
3. **Small-bucket exclusion:** Skip tiny third-party quota buckets inside a host subscription (even if they report `100%` remaining) unless `allow_small_buckets = true`.

Record a **Seat Status Table** with columns: `Seat | Door | Status (active/skipped) | Reason`. Never silently drop a requested seat.

## 2. Build the Evidence Packet (Per Round)

Write a self-contained evidence packet to the agent scratch directory (skill `agent-temp`), never inside the repository:

- Scope, round number (`r<N>` of `<max>`), and key goals / constraints
- Exact changed files and a concise diff summary (plus full diffs or targeted line excerpts for critical paths)
- Paths to freshly rendered Light and Dark screenshots (when `scope` includes `ui` or `ux`)
- Current build/test/self-test status and known caveats
- Previous round's Council Ledger (from Round 2 onward) so seats verify fixes and do not repeat resolved issues

Pass long prompts to external CLIs via prompt files (skill `headless-harness-sync`), never inline shell strings that truncate at newlines.

## 3. Run Parallel Read-Only Critiques

For each active seat, request a strictly **read-only** critique returning structured findings:

- `ID` (e.g. `R1-01`)
- `Severity`: `Blocker | Major | Minor | Nit`
- `Category`: `ui | ux | architecture | perf | a11y | correctness`
- `Evidence`: file path + line range, screenshot name + visual region, or test output
- `Suggestion`: concrete, minimal change
- `Risk`: potential regression or trade-off

Enforce a bounded timeout per external seat (e.g., 60 seconds). If a seat times out, errors on auth/quota, or requests interactive input, terminate the process cleanly, mark it `skipped` with the reason, and continue with the remaining active seats.

## 4. Chair Consensus Synthesis

As chair (the coordinating agent), deduplicate and evaluate every finding:

- **Agreed (apply this round):** Raised by 2+ seats, OR a verified `Blocker`/`Major` backed by concrete code/screenshot evidence that aligns with project invariants and user requirements.
- **Deferred (explain why):** Contradicts explicit user instructions, requires out-of-scope churn, breaks public API invariants, or introduces speculative complexity without evidence.
- **Rejected (record briefly):** Factually incorrect (cite exact code/screenshot proof) or duplicate.

## 5. Apply, Verify, and Re-Capture

1. Apply all **Agreed** changes for the round in minimal, cohesive edits.
2. Run build, unit tests, and self-tests headlessly (skill `silent-test-shells`).
3. Re-capture fresh Light and Dark screenshots when UI/UX changed, and inspect them directly before starting the next round.
4. Append the round summary to the **Council Ledger** (seats active/skipped, agreed fixes applied, deferred/rejected items with rationale, verification results).

## 6. Convergence Check & Stop Conditions

Stop early before `<max>` rounds when **either**:

- Zero agreed `Blocker` or `Major` findings remain (only `Nit`s or none), OR
- Two consecutive rounds produce no new verified defects.

Always stop when `<max>` rounds complete. Present the final **Council Ledger**, the updated Seat Status Table, and any deferred items that need a human decision.

## Related

- `general/ask-the-council.md`
- Skill `agent-bus` — cataloged headless CLI doors for external seats
- Skill `quota-aware-delegation` — model routing and fallback probing
- Skill `headless-harness-sync` — prompt files and read-only CLI modes
- Skill `silent-test-shells` — silent verification and single-instance GUI capture
- Skill `agent-temp` — scratch directory for evidence packets and screenshots
