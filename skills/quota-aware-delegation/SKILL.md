---
name: quota-aware-delegation
description: >-
  Use when quota-aware delegation, model routing, available quota, lowest
  cost, consult a superior agent, stronger model for testing or evaluation,
  defer to Gemini, repeatedly failed bug, prior fix still bugged, headless
  Cursor CLI, agent --list-models, agent models, agent -p --model, CURSOR_CLI,
  cursor-agent.ps1, Mixr versus manual model choice, or let the stronger
  headless model implement and report back, usage limit, quota exceeded,
  spend limit, BYOK, bring your own key, fallback harness, agy, Gemini CLI.
---

# Quota-aware delegation

Detail: `general/quota-aware-delegation.md`.

Route **implementation** to the agent or model with the most available quota or the lowest cost. Consult a **stronger** model for diagnosis of hard or repeatedly failed problems, and again for testing and evaluation before calling the work done. Let the stronger model implement only when its explanation cannot be handed off. The user prefers delegating implementation to a stronger headless model that reports back, so when the user asks for that, let it implement.

This is not Mixr. Mixr is the optional automatic router in `dev-centr/harness` (`MIXR_*` in `$CODE_ROOT/harness.md`). This skill is the decision pattern for any agent, including a Grok session that drives the Cursor CLI. When Mixr already picked a model for a `dev-centr/harness` spawn, do not fight that pick for routine work. Still consult a stronger model for hard diagnosis and for evaluation when Mixr's pick is the cheaper implementer.

This is not skill `catchup-takeover`. That protocol is for after a quota outage, downtime, or handoff. This skill is day-to-day routing.

## Choose the roles

- **Implementer:** the option with more remaining quota, or the lower-cost option that can do the work. Conserve a scarce, expensive, or stronger model for diagnosis and evaluation. If remaining quota is unknown, prefer lower cost among capable options. Do not exhaust the model you still need for evaluation.
- **Diagnoser and evaluator:** a stronger model than the implementer. Use one when the problem is hard, when earlier fixes failed or were doubted, or when implementation is about to be called done. The same stronger model should evaluate even if it also implemented.
- **Escalate implementation** to that stronger model only when the diagnosis cannot be explained clearly enough for the cheaper implementer to apply, or when a hand-off would likely repeat a failed fix, or when the user asks for it (see Preference).

Do not hard-code model ids. Names such as Gemini 4 Neon or a fast Grok model are examples. List the slugs this session can actually run (below), then pick from that list.

Style the chosen slug with skill `model-style-profiles`. Sign the Cursor CLI in first with skill `cursor-session-sync` when that CLI is the door.

## List models

Print the slugs the Cursor CLI accepts on this account. Either form is valid:

```powershell
# $node and $index come from CURSOR_CLI / CURSOR_CLI_INDEX, or from discovery below.
& $node $index --list-models
& $node $index models
```

Use one of those slugs. Do not invent one, and do not paste a remembered list into a rule or a prompt as if it were current.

## Cursor CLI path on Windows

1. Read `CURSOR_CLI` and optional `CURSOR_CLI_INDEX` from `$CODE_ROOT/harness.md`. `CURSOR_CLI` is the CLI build's `node.exe`. `CURSOR_CLI_INDEX` is the matching `index.js`. When the index key is missing, use `index.js` next to `node.exe`.
2. If those keys are missing, take the newest directory under `%LOCALAPPDATA%\cursor-agent\versions` that contains both `node.exe` and `index.js`, then record the paths in `harness.md`. Do not commit `harness.md`.
3. Call that `node.exe` with that `index.js`. Do not send a multi-line prompt through the `agent` or `cursor-agent` shims: those pass through `cmd.exe`, which cuts the argument at the first line break.

Prefer the house driver, which already resolves that path and prepends the prose brief:

```powershell
powershell -NoProfile -File $AGENT_RULES_PATH/skills/model-style-profiles/cursor-agent.ps1 `
  -Model <slug> `
  -Workspace <repo> `
  -Prompt "<task>"
```

Drop `-DryRun` to run. The script adds `--trust` so the CLI does not wait on a prompt. Leave `--force` off unless you passed `-Force`. Skill `model-style-profiles` documents `-Subagent`, `-PrintBrief`, `-NoTrust`, `-PromptFile`, and `-Mode`.

A headless run is `-p` / `--print` plus `--trust`, `--workspace`, and `--model`. Pass a long or multi-line task with `-PromptFile <file>`. Add `-Mode ask` (or `plan`) for a read-only run. Whether a default-mode run can write depends on `~/.cursor/cli-config.json`, which does not follow the desktop app: skill `headless-harness-sync`. Do not pass `--api-key` in a command you will log or paste. Do not use `agent ls` or `agent --resume` to read IDE chats (skill `cursor-session-sync`).

## Preference

The user prefers delegating implementation to a stronger headless model (for example Gemini 4 Neon through the Cursor CLI) and having it report back. That is fine and often preferred. Its tokens bill to that harness's plan.

- Implementation: default mode, prompt file, local branch, logical commits, no push, no tags.
- Review, diagnosis, evaluation: read-only (`-Mode ask`). `ask` has no Shell, so put the diff in the prompt file.
- Afterward, build, test, and read the diff yourself. The model's report is not the evidence.
- Push, publish, release, and secret handling stay with you and the user's go-ahead.

## Before declaring a model unavailable

A usage-limit error closes one door, not the model. Run the quota-fallback probe in `general/quota-aware-delegation.md` first:

1. BYOK key in the harness settings: presence only, read from a copy of the app database in `quarantine-secrets\`, never the live file, never the value.
2. Can the headless twin use it? (Cursor CLI: no. Its only provider BYOK is `agent bedrock`; `--api-key` is a Cursor key.)
3. Usage-based overage or spend limit: a user web-console task. List it; do not set it.
4. Sibling harnesses with the same model on their own quota. For Gemini 4 Neon: `agy --model gemini-4-neon --effort xhigh` under the user's Google sign-in. Probe with a one-line prompt first.
5. Only then report it unavailable, with what each route needs. No switch to a different model without the user's OK.

Running through `agy` headlessly on Windows: pipe the prompt file on stdin (`type prompt.md | agy --model gemini-4-neon --effort xhigh --mode auto --dangerously-skip-permissions --add-dir <scratch> --output-format stream-json --print-timeout 0s`) from `cmd.exe` in the repo folder. Passing a long prompt to `-p` from PowerShell 5.1 splits it at quoted paths. Use `Harness: agy` in provenance trailers for that run.
## After implementation

Brief the stronger model to reproduce, test, and evaluate the result. Give it the diff, the intended behavior, and the test output. It reports whether the work is done. It does not take over further edits unless the evaluation shows the fix is still wrong and a hand-off explanation is still not enough.

## Related

- Skill `model-style-profiles` — briefs and the Windows CLI driver
- Skill `cursor-session-sync` — CLI sign-in
- Skill `catchup-takeover` — routing after an outage or handoff
- Skill `agent-bus` — doors into another harness
- Skill `headless-harness-sync` — desktop versus headless config, modes, and the sync procedure
