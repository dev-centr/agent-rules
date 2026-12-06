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

## Probe quota fallbacks before declaring a model unavailable

A usage-limit error from one door (for example Cursor's "You've hit your usage limit ... set a Spend Limit to continue with Gemini") means that door is closed, not that the model is. Before telling the user the model is unavailable, or switching to a different model, check every route to the same model, in this order:

1. **Bring-your-own-key in the harness.** Look for a provider key in the app's settings without reading its value. For a VS Code-family app (Cursor), keys live in encrypted SecretStorage inside `state.vscdb`: copy the database to the dated scratch `quarantine-secrets\` folder, open the copy read-only, and report only whether a key such as `secret://cursorAuth/googleKey` is present. Check `settings.json` and the CLI config for key fields too. Report presence and which setting holds it; never print a value.
2. **Whether the headless twin can use that key.** The desktop app's BYOK key does not carry over to its CLI unless the CLI documents a provider-key option. Read the CLI's `--help` for it.
3. **Usage-based overage or a spend limit.** Note whether the door offers one, and whether it needs a web-console action. A spend limit or billing change is the user's decision and usually a web-console step: list it as a `human-task-list` item, do not set it.
4. **Sibling harnesses that serve the same model** on their own quota: the desktop app versus its CLI, the model vendor's own agent CLI, and anything else installed. Check each is installed, signed in, and accepts the model, with a one-line probe (`Reply with exactly: OK`) before handing it real work.
5. **Only then** report the model unavailable, with what each route needs from the user. Do not switch to a different model without the user's OK.

A route qualifies only when it needs no new secret on disk and no web-console action from the agent. A tool's own existing sign-in (an OAuth token the user created by signing in) is fine to use; do not copy, print, or move it. A provider API key, when needed, reaches the process through the environment via skill `secret-pipe`, never a file or a command line.

### Observed on the reference desktop (2026-12-06)

- Cursor desktop app: a Google BYOK key is present in SecretStorage (`secret://cursorAuth/googleKey`); `useOpenAIKey` is false. Per Cursor's docs (https://cursor.com/help/models-and-usage/api-keys) a Google key covers Gemini chat models through the Google AI API in the app and does not draw included usage on individual plans. Which Gemini ids that key unlocks in the app picker was not verified.
- Cursor CLI 2026.12.04: `--api-key` / `CURSOR_API_KEY` is a Cursor account key, not a provider key. The only provider BYOK path is `agent bedrock` (AWS Bedrock). There is no Google key option, so the CLI cannot use the app's Google key. Its overage route is a Spend Limit set in the Cursor web dashboard (a user task).
- Antigravity `agy` 1.5.25, signed in with the user's Google account: `--model gemini-4-neon --effort xhigh` runs Gemini 4 Neon on Google's quota, independent of Cursor. This is the working fallback for Gemini 4 Neon when Cursor's Gemini usage is exhausted.
- Gemini CLI 0.11.0 is installed with `oauth-personal` auth. Old build; not probed for current Gemini 4 models.
## Not Mixr, not catchup

Mixr is the optional automatic router in `dev-centr/harness` (`MIXR_*` in `$CODE_ROOT/harness.md`). This rule is the decision pattern for any agent, including a Grok session that drives the Cursor CLI. When Mixr already picked a model for a harness spawn, do not fight that pick for routine work. Still consult a stronger model for hard diagnosis and for evaluation when Mixr's pick is the cheaper implementer.

Skill `catchup-takeover` is for after a quota outage, downtime, or handoff. This rule is day-to-day routing.

## Cursor CLI

Look up `CURSOR_CLI` and optional `CURSOR_CLI_INDEX` in `$CODE_ROOT/harness.md`. Those keys point at the CLI build's `node.exe` and `index.js`. If they are missing, discover the newest `%LOCALAPPDATA%\cursor-agent\versions` build that has both files, and record the paths in `harness.md` (do not commit that file). Call that pair directly. The `agent` and `cursor-agent` shims pass through `cmd.exe` and cut a multi-line prompt at the first line break.

The house driver is `skills/model-style-profiles/cursor-agent.ps1`. Sign in with skill `cursor-session-sync` when needed. Style the chosen slug with skill `model-style-profiles`. Whether a headless run may write depends on `cli-config.json`, which does not follow the desktop app (skill `headless-harness-sync`).
