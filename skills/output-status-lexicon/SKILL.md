---
name: output-status-lexicon
description: >-
  Use when formatting detailed agent output, bullet lists, verification
  summaries, diagnostics, status reports, or test results across harnesses;
  emoji status lexicon for success, failure, bug, warning, info note,
  question, blocked, quota limit, waiting, review, and skipped lines;
  scannable bullet markers.
---

# Output status lexicon

Lead status-bearing bullets in detailed output with **one canonical emoji** so readers can scan successes, bugs, errors, warnings, notes, and open questions immediately instead of reading walls of identical bullets. Full policy: `general/output-status-lexicon.md`.

This formatting contract stays active across all harnesses and models, even when prose/copywriting checklists are suspended.

## Canonical markers

| Emoji | Meaning | Use for |
| --- | --- | --- |
| `✅` | Succeeded / Done / Verified | Passed build/test, completed step, confirmed clean result |
| `❌` | Failed / Error | Hard failure, crash, malformed command, rejected call |
| `🐛` | Bug / Verification failed | Failing test assertion, lint/type error, regression, pre-existing bug |
| `⚠️` | Warning / Caveat | Non-fatal issue, partial result, deprecation, edge-case risk |
| `ℹ️` | Info / Note | Contextual note, neutral fact, environment observation |
| `❓` | Question / Needs clarification | Open question needing user input or disambiguation |
| `🛑` | Blocked / Needs approval | Hard blocker (creds, lock, perms) or gated sign-off |
| `🪫` | Quota / Rate limited | Model or API quota/usage limit hit |
| `⏳` | In progress / Waiting | Running background job, CI, external service, or timer |
| `👀` | Needs review / Follow-up | Ready for human inspection, PR review, or next turn |
| `⏭️` | Skipped / Deferred / Left untouched | Intentionally skipped step, deferred item, untouched unrelated files |

## Do

- Put **one** canonical emoji at the **start** of each status-bearing bullet (`- ✅ ...`).
- Keep `🐛` (verification/test bug) distinct from `❌` (crash/malformed command/hard error).
- Keep neutral structural lists (TOCs, plain file indexes) emoji-free.

## Do not

- Substitute alternates (`✔️`, `☑️`, `✖️`, `📝`, `💡`, `❔`, `🐞`, `⛔`).
- Stack multiple emojis on one bullet or scatter decorative emojis mid-sentence.
- Put emojis in code identifiers, machine-parsed JSON/KDL/SDL keys, or git commit subjects (unless repo convention uses them).
