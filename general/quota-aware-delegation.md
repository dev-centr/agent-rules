# Quota-aware delegation

Skill: `skills/quota-aware-delegation/SKILL.md`.

Route implementation to the agent or model with the most available quota or the lowest cost. Consult a stronger model for diagnosis of hard or repeatedly failed problems, and again for testing and evaluation before calling the work done. Let the stronger model implement only when its explanation cannot be handed off. The user prefers delegating implementation to a stronger headless model that reports back, so when the user asks for that, let it implement.

## Roles

- **Implementer** — the option with more remaining quota, or the lower-cost option that can do the work. Conserve a scarce, expensive, or stronger model for diagnosis and evaluation. If remaining quota is unknown, prefer lower cost among capable options. Do not exhaust the model you still need for evaluation.
- **Diagnoser and evaluator** — a stronger model than the implementer. Use one for a hard problem, a problem whose earlier fixes failed or were doubted, and for the evaluation that happens before the work is called done. Evaluate even when that stronger model also implemented.
- **Escalated implementer** — the stronger model implements only when it cannot explain the fix clearly enough for the cheaper option to apply, or when a hand-off would likely repeat a failed fix, or when the user asks for it (see Preference).

Do not hard-code model ids. A name such as Gemini 4 Neon or a fast Grok model is an example, not a standing assignment. List the slugs the chosen door accepts now, then pick from that list. Skill `quota-aware-delegation` documents how to list Cursor CLI models and how to invoke them headlessly on Windows.

## Preference

The user prefers that implementation is delegated to a stronger headless model (for example Gemini 4 Neon through the Cursor CLI), which then reports back. That is fine and often preferred. Its tokens bill to that harness's plan, not the delegating agent's. It is not a quota decision for the delegating agent to override.

When a stronger model implements:

- Run it in the default (write) mode with a prompt file, on a local branch, with logical commits, no push, and no tags. A review or diagnosis run stays read-only (`--mode ask`). Mode choice and the config that makes a headless run able to write are in `general/headless-harness-sync.md`.
- The delegating agent then builds and tests the result itself and reads the diff. The model's report is not the evidence.
- Push, publish, release, and secret handling stay with the delegating agent and the user's go-ahead.

## Not Mixr, not catchup

Mixr is the optional automatic router in `dev-centr/harness` (`MIXR_*` in `$CODE_ROOT/harness.md`). This rule is the decision pattern for any agent, including a Grok session that drives the Cursor CLI. When Mixr already picked a model for a harness spawn, do not fight that pick for routine work. Still consult a stronger model for hard diagnosis and for evaluation when Mixr's pick is the cheaper implementer.

Skill `catchup-takeover` is for after a quota outage, downtime, or handoff. This rule is day-to-day routing.

## Cursor CLI

Look up `CURSOR_CLI` and optional `CURSOR_CLI_INDEX` in `$CODE_ROOT/harness.md`. Those keys point at the CLI build's `node.exe` and `index.js`. If they are missing, discover the newest `%LOCALAPPDATA%\cursor-agent\versions` build that has both files, and record the paths in `harness.md` (do not commit that file). Call that pair directly. The `agent` and `cursor-agent` shims pass through `cmd.exe` and cut a multi-line prompt at the first line break.

The house driver is `skills/model-style-profiles/cursor-agent.ps1`. Sign in with skill `cursor-session-sync` when needed. Style the chosen slug with skill `model-style-profiles`. Whether a headless run may write depends on `cli-config.json`, which does not follow the desktop app (skill `headless-harness-sync`).
