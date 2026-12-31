# Ban corrupting patterns (learn & harden)

**Rule:** whenever an agent encounters or diagnoses a command, code pattern, tool invocation, or assumption that corrupts files, data, encoding, or state, do **not** stop at repairing the victim — explicitly **ban** the root-cause pattern, document a ranked **safe alternative**, patch any owned script/CLI/skill at the source, and push the updated rule in the same run.

## When this triggers

Trigger this rule on real corruption, data-loss, or state-mangling hazards:

- Silent truncation (e.g., `PATH` overflow dropping entries)
- Encoding corruption (e.g., double-encoded UTF-8 mojibake or unexpected BOMs)
- Destructive string/regex splicing (e.g., active `$` tokens in replacement strings)
- Non-idempotent duplication (e.g., appending duplicate blocks or inventing scoped marker variants)
- Wrong-scope or destructive overwrites (e.g., replacing user customizations outside managed markers)

Do **not** bloat rules for one-off typos, pure style preferences, or ordinary compile/test failures that do not corrupt state.

## Required 5-step workflow (Fix → Ban → Replace → Harden → Sync)

1. **Pinpoint the exact mechanism.** Identify *why* the pattern corrupted state — not just the visible symptom.
2. **Repair the victim cleanly.** Restore/sanitize with zero data loss and verify invariants afterward (counts, hashes, parser checks, idempotency on a second run).
3. **Record the ban + concrete safe alternative.** Write both in the narrowest owning rule or skill (`general/<topic>.md`, `skills/<name>/SKILL.md`, and a one-line pointer in `user.md` when cross-cutting). **Never record a ban without naming a safe replacement.**
4. **Patch the behavior at the source when possible.** Fix owned scripts, CLIs, templates, or hooks so safety does not depend solely on model memory (e.g., add deterministic idempotent CLI subcommands, callback evaluators, or pre-commit/CI guards).
5. **Persist & sync.** Commit and push `agent-rules` in the same run (skill `always-push-repos`), sync the active harness's always-on rule mirror, and stamp `AGENT_RULES_SYNCED_SHA` in `$HARNESS`.

## Recorded bans (index)

| Banned pattern | Why it corrupts | Safe alternative | Canonical doc |
| --- | --- | --- | --- |
| Shell regex in-place file rewrites (`[regex]::Replace` string replacements, PowerShell `-replace \| Set-Content`, `sed -i`, `perl -pi`) | Active `$` / escape tokens (`$_`, `$&`, `$1`–`$9`) splice entire files or mangle content | Dedicated idempotent CLI, harness file-edit tool with unique anchor, or UTF-8 script with literal `.Replace()` / callback (`() => literal`, `lambda _: literal`, `MatchEvaluator`) | `general/text-encoding.md` |
| Unencoded Windows PowerShell 5.1 text rewrites (`Get-Content` / `Set-Content` / `Out-File` / `>`) | Guesses ANSI/OEM or writes UTF-16LE / BOM, producing mojibake and broken JSON/YAML | Harness file-edit tool, `pwsh` 7, or .NET `UTF8Encoding($false)` | `general/text-encoding.md` |
| Non-idempotent scoped `<!-- github-access:<topic>:begin -->` blocks or unanchored duplicate appends in `machine.md` | Creates competing caches and multiplies duplicate rows across edits | Single canonical `<!-- github-access:begin/end -->` block upserted via `agent-rules machine record-access` (repair via `agent-rules machine sanitize`) | `skills/github-repo-access/SKILL.md` |

## Guardrails

- Keep rules scoped to the failure class; update existing docs instead of scattering duplicate copies.
- Never write machine paths, usernames, or harness names into forkable templates (`general/harness-boundary.md`).
- Never leave a broken script in an owned repo just because a rule now bans calling it manually — harden the script too.
