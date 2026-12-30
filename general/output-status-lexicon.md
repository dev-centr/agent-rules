# Emoji output status lexicon

Dense bullet lists of build results, test output, checks, caveats, and open questions are slow to scan when every bullet starts the same way. Lead each status-bearing bullet in detailed agent output with **one canonical emoji** from the lexicon below so readers can spot successes, bugs, errors, warnings, notes, and questions at a glance.

This is a **visual scannability and output-formatting contract**, not a prose-voice checklist. It stays active across all harnesses and models, including models where copywriting or prose style checklists are suspended.

## Canonical lexicon

One canonical emoji per slot (`general/one-canonical-form.md`). Do not substitute visually similar alternates.

| Emoji | Meaning | When to use | Avoid alternates |
| --- | --- | --- | --- |
| `✅` | **Succeeded / Done / Verified** | Passed build/test, completed step, confirmed clean result | `✔️`, `☑️`, `👍` |
| `❌` | **Failed / Error** | Hard failure, crash, malformed command, rejected call, broken run | `✖️`, `🚫`, `❗` |
| `🐛` | **Bug / Verification failed** | Failing test assertion, lint/type error, regression, pre-existing bug found | `🐞`, `💥` |
| `⚠️` | **Warning / Caveat** | Non-fatal issue, partial result, edge-case caveat, deprecation, risk | `⚡`, `🔶` |
| `ℹ️` | **Info / Note** | Contextual note, neutral fact, background detail, environment observation | `📝`, `💡` |
| `❓` | **Question / Needs clarification** | Open question requiring user input or disambiguation before proceeding | `❔`, `🤔` |
| `🛑` | **Blocked / Needs approval** | Hard blocker (missing creds, permissions, lock) or gated action awaiting sign-off | `⛔`, `🚧`, `✋` |
| `🪫` | **Quota / Rate limited** | Model or API quota/usage limit hit; paused or needs rerouting | `💸`, `📉` |
| `⏳` | **In progress / Waiting** | Running background task, waiting on CI, external service, or timer | `⌛`, `🔄`, `🕒` |
| `👀` | **Needs review / Follow-up** | Ready for user inspection, PR review, or next-step follow-up | `🔍`, `👉` |
| `⏭️` | **Skipped / Deferred / Left untouched** | Intentionally skipped step, deferred item, or unrelated files preserved untouched | `➡️`, `➖`, `⏸️` |

## Rules

1. **One marker, leading position:** Put one canonical emoji at the start of the bullet (`- ✅ \`dub build\`: succeeded`). Do not stack multiple emojis on one bullet or sprinkle decorative emojis mid-sentence.
2. **Use where status matters:** Apply to verification lists, test/build summaries, diagnostic bullets, status reports, close-out checklists, and mixed-outcome notes. Plain structural lists (file indexes, tables of contents, neutral reference lists with no pass/fail/note semantics) do not need forced emojis.
3. **Keep prose and data clean:** Never put status emojis in code identifiers, machine-parsed JSON/KDL/SDL keys, config values, or git commit subjects (unless a repository explicitly adopts emoji commits).
4. **Distinguish bugs from hard errors:** Use `🐛` for failing tests, assertions, lint/type checks, or regressions (including pre-existing bugs discovered during verification). Reserve `❌` for crashes, malformed commands, missing files/binaries, or aborted execution.
5. **Pair with structured harness statuses:** When reporting or returning a status inside an actor harness (for example, `HARNESS_STATUS` in `dev-centr/harness`), the canonical machine token (`completed`, `verification_failed`, `failed`, `quota_limited`, `blocked`, `needs_approval`, `needs_clarification`, `needs_review`, `needs_followup`, `in_progress`, `waiting_external`, `deferred`, `handoff`) stays ASCII `snake_case`; use this emoji lexicon only in human-facing output bullets.

## Example

```markdown
- ✅ `dub build`: succeeded cleanly.
- 🐛 `tests/skillrouter_test.d(265)`: pre-existing assertion failure on `already_in_shared_agents`.
- ❌ `POST /api/status`: malformed JSON returned HTTP 400 as expected in negative test.
- 🪫 `gemini-4-neon`: quota hit; rerouted follow-up step until reset.
- ⚠️ Windows PowerShell 5.1 strips inner quotes in native args unless escaped.
- ℹ️ Concurrent session files were left untouched in the working tree.
- ❓ Should `deferred` threads appear in the default Linear view filter?
- ⏭️ Remote push skipped (local-first repo).
```

## Related

- Skill: `output-status-lexicon`
- `general/one-canonical-form.md`
- `general/channel-communication-norms.md`
