# Model style profiles

A host harness often injects one writing-style prompt for every model. That blob mixes three jobs. Split them, and let the prose job change with the model.

## Layers

| Layer | When it applies | Owner |
| --- | --- | --- |
| Safety and tool policy | Every call | The host. A style mode never replaces it. |
| Harness rendering | Every call on that client | The client. Bold, backticks, diagrams, and file links describe what the UI parses. Cursor and Antigravity differ here. LaTeX rules belong in this layer only when that client renders LaTeX. |
| Prose | One active mode | This catalog. The active paragraph replaces the host's stock writing-style guidelines. It is not stacked under them. |

Stock banned-phrase lists are a prose rule from an older model generation. Keep a line only when the profile still needs it, and write it as the behavior to use unless the profile polarity is `negative-ok`.

## Polarity

Most models ignore a prohibition. Their profiles use polarity `positive`: name the behavior to perform.

Gemini 4 Neon follows a prohibition. That profile uses polarity `negative-ok`. Use a prohibition only for a real constraint. The Neon paragraph tells the model the host stock writing-style guidelines do not apply.

Polarity is a property of the profile. An explicit style mode changes the paragraph. It does not change the profile polarity.

## Resolution

1. An explicit style mode wins when it names a mode in the catalog.
2. Otherwise use the mode on the winning profile.

Match the model id in lower case. A token matches when the id starts with it, or the segment after the last `/` starts with it. The longest matching token wins. `*` is the fallback and loses to any real token.

Grok 4.7 is the live model family (`grok-4.7`, including effort suffixes such as `grok-4.7-high`). Files named `grok4` and `grok4p1` in the public xAI prompt repository are template revisions, not model ids. Older Grok ids still use the summary voice through the `grok` prefix.

This catalog does not choose the model. Skill `quota-aware-delegation` (or Mixr, when that harness is on) chooses the slug. The catalog styles the slug that was chosen.

## Where each layer is applied

| Place | Role |
| --- | --- |
| `catalogs/model-style-profiles.sdl` | The paragraphs and the match table. |
| Skill `model-style-profiles` | How a caller renders a brief, launches a Cursor CLI run, and briefs a subagent. |
| Cursor desktop | An always-apply rule projected from the catalog, installed into `$LOCAL_RULES_DIR`. |
| Cursor CLI | `skills/model-style-profiles/cursor-agent.ps1` prepends the brief. A Grok session uses that script to drive `agent`. |
| `dev-centr/harness` | After Mixr, or after an explicit model, spawn stores the profile on the node and writes the brief into the child transcript. |
| `dev-centr/agent-bus` | `submit --model --style` sets the model on another harness (ACP `session/set_model`, or the profile's `model_args` on a CLI door) and puts the brief ahead of the prompt. |

A parent passes the child its own brief. The child does not inherit the parent's prose.

Antigravity already keeps harness rendering in a short shared communication section and asks each model to supply its own section when the default is wrong. Do not add a banned-phrase essay there. Point that per-model section at this catalog.
