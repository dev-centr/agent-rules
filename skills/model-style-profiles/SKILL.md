---
name: model-style-profiles
description: >-
  Use when a model style, prose layer, style mode, model profile,
  model-style-profiles.sdl, Gemini 4 Neon prohibition, Grok summary voice,
  replace host writing-style guidelines, stock Cursor prose, spawn a subagent
  on a model, cursor-agent --model, agent -p, drive the Cursor CLI, or a
  harness spawn should carry a per-model writing style.
---

# Model style profiles

Detail: `general/model-style-profiles.md`. Catalog: `catalogs/model-style-profiles.sdl`.

The catalog does not choose the model. Existing routing rules choose the slug. This skill styles that slug.

## Layers

1. Safety and tool policy stay.
2. Harness rendering stays (the markdown, backticks, diagrams, and file links this client parses).
3. Prose is one paragraph from the catalog. That paragraph replaces the host stock writing-style guidelines. It is not appended under them.

Polarity `positive` (default, including Grok 4.7): state the behavior to use. A prohibition is a weak signal, so rewrite a constraint as the behavior to perform.

Polarity `negative-ok` (Gemini 4 Neon only): a prohibition is a real constraint. The Neon paragraph says the host stock writing-style guidelines do not apply.

Grok 4.7 is the live family (`grok-4.7` plus an effort suffix). Prompt files named `grok4` and `grok4p1` are template revisions, not model ids.

## Render a brief

From the agent-rules checkout:

```powershell
powershell -NoProfile -File skills/model-style-profiles/cursor-agent.ps1 -Model grok-4.7-high -PrintBrief
```

`-Style grok-summary` forces a mode. The profile polarity stays.

Match rule: lower-case the id; a token matches the start of the id or the start of the segment after the last `/`. The longest token wins. `*` is the fallback.

## Cursor desktop

Copy `cursor.mdc` from this skill into `$LOCAL_RULES_DIR` as `model-style-profiles.mdc` with `alwaysApply: true`. That file is a projection of the catalog. After a catalog edit, refresh the projection.

When launching a Task subagent, set its `model` to a slug the harness lists, and begin its brief with the rendered block for that slug. Pass the child its own block.

## Cursor CLI, for a Grok session to drive

`agent --list-models` prints slugs the CLI accepts. Use one of those slugs. Do not invent one.

Print the composed prompt:

```powershell
powershell -NoProfile -File skills/model-style-profiles/cursor-agent.ps1 `
  -Model grok-4.7-high `
  -Workspace . `
  -Prompt "Summarize the open tasks." `
  -Subagent "gemini-4-neon-high::Write the launch post in natural prose." `
  -DryRun
```

Run it by dropping `-DryRun`. The script adds `--trust` so the CLI does not wait on a prompt. `--force` stays off unless `-Force` is set. Each `-Subagent` value is `slug::task`. The composed prompt tells the parent to launch those Task subagents with that slug and that child's brief.

`-NoTrust` omits `--trust`.

## dev-centr/harness

`harness spawn` and session `spawn` take `model` and `styleMode`. The node stores `styleProfile`, `styleMode`, and `stylePolarity`. The child transcript gets the brief as a system line, after the git close-out line. Mixr may pick the model first. An explicit `model` replaces that pick and is the id the catalog matches.

Lookup order for the catalog file: `AGENT_RULES_PATH`, then `CODE_ROOT` or `code` plus `github.com/dev-centr/agent-rules`. The binary embeds a fallback copy. The agent-rules file wins when it is present. Keep the fallback copy in step with the catalog; the harness unit test compares them.
