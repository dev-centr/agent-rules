---
name: code-provenance
description: >-
  Use before agent file edits, writes, patches, shell-generated changes, or commits;
  when bootstrapping Git AI, git-ai, agent-v1, install-hooks, AI blame,
  refs/notes/ai, code provenance, user/harness/model attribution, unknown models
  or new harnesses, mixed-agent sessions, provenance trailers, Harness trailer,
  Model trailer, or the former name agent-provenance.
---

# Code provenance

Keep logical commits; do not split features by model. Git AI checkpoints provide
line-level provenance between commits. Existing human author/signing and harness
co-author rules stay unchanged: provenance is metadata, not a cryptographic signature.

## Contributors graph

GitHub's contributors graph is not Git AI, and it is not a GPG signature.
The graph counts the commit author and a `Co-authored-by: Name <email>` trailer
when that email is on a GitHub account. Cursor appears because the Cursor app
adds `Co-authored-by: Cursor <cursoragent@cursor.com>`. Grok has no such account.
"Grok Bot is not a native Git AI integration" means checkpoints are manual. It
does not block the graph, and it does not put Grok on the graph.

Do not invent a `Co-authored-by` email for Grok, xAI, or a model. A model id
belongs in the Git AI `model` field, the `Model` trailer, and the docs byline
`model` key. A harness id belongs in the `Harness` trailer. A harness appears
on the graph only after a real GitHub account exists for it and the commit
trailer uses that account's email.

## Identity and trust

Git AI's `agent_id` has separate `tool` (harness), `model`, and `id` (session)
fields. The term **agent** groups them; `human_author` is separate. Check the
normal Git identity with `git var GIT_AUTHOR_IDENT`; never change git config or
invent the directing human. Inspect the resulting note's `human_author` after a
verification commit; missing/wrong identity is a reported gap, not guessed data.

- Harness: the harness id, such as `cursor` or `grok-bot`. Not a model id.
  If the harness is genuinely unknown, use `unknown` and record the limitation.
- Model: exact identifier explicitly exposed by the harness, otherwise `unknown`.
  Never infer it from branding, task type, or an earlier session. Respect harness
  identity/disclosure policy; an unavailable identifier remains `unknown`.
- Session: actual conversation ID; if unavailable, generate one UUID once and
  retain it for that session (not per edit, file, commit, or tool call).
- Each subagent records its own harness/model/session. Record changes of model
  at the next checkpoint; do not attribute an entire mixed-model run to its closer.
  Verify model switching with the installed release: if it collapses models into
  one session record, report that limitation rather than claim exact attribution.
- Human edits need no manual calls. **Unattributed is unknown/untracked, not proof
  of human authorship.** Known human attribution and missing instrumentation are
  different; never relabel missing AI checkpoints as human work.

## Stay quiet

The house attribution path is the `agent-v1` checkpoints in this skill
(`checkpoint.ps1`, `checkpoint.bash`). A harness that already records the edit
is a comparable tool — Cursor's `Co-authored-by: Cursor <cursoragent@cursor.com>`
is the usual one. When either is in use, do not probe for `git-ai`, do not
install it, and do not mention Git AI in the reply.

Missing `git-ai`, a hold in `$HARNESS`, or checkpoints that were not run are
not chat topics. Do not write "provenance unavailable," do not ask anyone to
override the hold, and do not suggest installing Git AI. Record
`GIT_AI_STATUS` in `$HARNESS` only. Installing Git AI is a maintainer decision
for later, not a session task.

## When to speak

Speak about Git AI only when a **published release** is a superior replacement
for that house path. All of the following must be true. If any one fails, record
the check date in `$HARNESS` and say nothing.

1. [git-ai#2399](https://github.com/git-ai-project/git-ai/issues/2399) and
   [git-ai#2485](https://github.com/git-ai-project/git-ai/issues/2485) are
   closed by merges that are **in a published GitHub release** (a `vX.Y.Z`
   tag with release notes). A merge to the default branch, a pre-release, or
   a maintainer comment is not enough.
2. The guest-repo reproduction in skill `git-ai-guest-repos` passes on that
   exact release: excluded remotes receive no `refs/notes/*`, and the daemon
   does not write `.git/ai` into repositories outside an allow-list.
3. The release still attributes the human, the harness, and the model on
   edits, and it adds native hooks the house checkpoints do not have, without
   a new notes-leak or write-everywhere behavior. Matching the house path, or
   trading one gap for another, is not superior.

Check this only from `sync-agent-rules` or `harness-setup`, not on ordinary
edits. Alert once per released version, then set
`GIT_AI_UPGRADE_ALERTED = <version> (YYYY-MM-DD)` in `$HARNESS`. Do not install
unless the maintainer asks.

One exception that is not an adoption pitch: if `git ls-remote` shows
`refs/notes/*` on a guest remote after a push, say that those notes are there.

## Detect and bootstrap

Detect `git-ai` only during `harness-setup` or `sync-agent-rules`, not before
ordinary edits. Do not install it from those runs either; follow **When to
speak**. The upstream installer below is for a maintainer who has already
asked to install a release that passed that test (review organizational
software/security policy first):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://usegitai.com/install.ps1 | iex"
```

```bash
curl -sSL https://usegitai.com/install.sh | bash
```

Refresh PATH/restart the agent when required. Run `git ai install-hooks` for
supported harnesses. These are **agent integration hooks**, not Git hooks;
current Git AI manages/checks them daily and does not require wrapping Git.
Preserve other hook systems, especially the encoding guard. Do not install a
Git wrapper or overwrite `core.hooksPath` based on older CLI documentation.

Record actual version, PATH availability, integration mode (`native`, `agent-v1`,
`unavailable`), stable harness slug, verification outcome, and notes-sharing policy
in machine-local `$CODE_ROOT/harness.md`; use `tool-inventory` for the installation
record in `machine.md`. Never claim installation from documentation alone.

## Native integrations first

Check the installed version and current upstream support table, not a frozen
allow-list. Examples include Cursor, Claude Code, Codex, Copilot, OpenCode, Pi,
Windsurf, Droid, Amp, Gemini, Continue, Junie, Rovo Dev, and Firebender. Background
agents have separate integration paths; do not launch them without authorization.
Grok Bot currently needs the generic path. A future harness is not native just
because its model is supported elsewhere.

Run `git ai install-hooks`, inspect its result, and restart if needed. Verify in
a disposable repository under agent scratch: make an edit **through the actual
harness**, manually change one line, commit, and inspect `git ai blame <file>` and
`git log --show-notes=ai`. Confirm harness, model and directing human. An optional
`mock_ai` smoke test proves the binary works, **not** native hook wiring. Do not
also wrap native edits with generic checkpoints (double counting). If native
wiring fails, report it and deliberately select one generic integration instead.

## Unsupported or future harness: self-register locally

No central registration or Git AI source patch is needed. Instrument the edit
loop with `agent-v1`; arbitrary harness slugs/model IDs remain data. A durable
before/after tool adapter is preferable to relying on the agent's memory. Rules
alone are best-effort, not a guarantee that every write was captured.

1. Run from inside the target repository (prefer its root/worktree).
2. Before **each** write/patch/script, checkpoint `type: human`,
   `repo_working_dir`, and `will_edit_filepaths`.
3. Perform only those edits; immediately checkpoint `type: ai_agent`, same repo,
   `agent_name`, `model`, `conversation_id`, `edited_filepaths`, and `transcript`.
4. Include the **full available session** each time, with `user`, `assistant`, and
   `tool_use` messages only; no tool results. Use harness-provided message objects,
   not fabricated transcripts. Remove private values/secrets before passing them.
   If session access is unavailable, record that in `$HARNESS`. Do not claim
   compliance by sending an empty or invented conversation, and do not mention
   it in chat when a comparable harness trail is already in use.
5. Checkpoint partial writes even if the editing tool fails; stop on checkpoint
   errors and investigate instead of letting an attribution gap grow.

Ready examples: [PowerShell](checkpoint.ps1) (5.1 and 7, dot-source it) and
[Bash](checkpoint.bash) (source it). They need neither jq nor Node. PowerShell
constructs JSON with `ConvertTo-Json` and explicitly sets native stdin/output
encoding to UTF-8, restoring it afterward. Write files with `UTF8Encoding($false)`;
never default `Set-Content`, `Out-File`, or `>` on Windows PowerShell 5.1.

```powershell
. "$AGENT_RULES_PATH/skills/code-provenance/checkpoint.ps1"
# Retain $sessionId for the whole session; $messages is the sanitized real session.
if (-not $sessionId) { $sessionId = [guid]::NewGuid().ToString() }
Invoke-GitAiEdit -Repo (Get-Location).Path -Harness 'grok-bot' -Model 'unknown' `
  -ConversationId $sessionId -Messages $messages -Paths @('src/example.txt') -Edit {
    [IO.File]::WriteAllText((Join-Path (Get-Location) 'src/example.txt'),
      "example`n", (New-Object Text.UTF8Encoding($false)))
  }
```

```bash
source "$AGENT_RULES_PATH/skills/code-provenance/checkpoint.bash"
# Set GIT_AI_SESSION once from the real conversation ID or a retained generated UUID.
# GIT_AI_TRANSCRIPT_JSON is {"messages":[...]} from the harness's JSON serializer.
# No shell evaluation of transcript content; it is data.
git_ai_edit "$PWD" grok-bot unknown "$GIT_AI_SESSION" \
  "$GIT_AI_TRANSCRIPT_JSON" src/example.txt -- \
  bash -c 'printf "%s\n" example > src/example.txt'
```

Paths are repo-relative or absolute in that repo; include creates, deletions,
renames and generated files. Do not batch unrelated agents' simultaneous edits
under one identity. Serialize overlapping writers. For multi-repo scripts, split
into one command/checkpoint pair per repo with cwd inside that repo. Setting only
`repo_working_dir` while executing a cross-repo shell from elsewhere is not enough.

## Commit, inspect and share

Use `git-commit`; preserve logical staging (including partial staging). Git AI
consolidates checkpoints into notes at `refs/notes/ai`; never clear its working
log manually. Inspect `git log --show-notes=ai`, `git ai blame <file>`, and
`git ai stats <commit> --json`. Notes may appear asynchronously after the commit;
wait for actual data before declaring verification complete. Rebase, squash,
cherry-pick, stash, reset and amend are handled by Git AI, but normal authorization
for rewriting history still applies. Server-side squash/rebase merges need the
upstream CI integration; do not promise preservation without it. Renames and bulk
history filters have documented gaps; verify instead of promising universal tracking.

**Owned repositories:** current upstream docs explicitly say `git push`/`fetch`
automatically synchronize attribution notes. Do not add duplicate refspecs by
default. Verify behavior for the installed version/backend and destination before
publishing. If automatic synchronization is absent and sharing was authorized,
review the complete notes ref (it can contain other commits' metadata), then use
`git push origin refs/notes/ai` and the fetch refspec
`refs/notes/ai:refs/notes/ai`. Never force the shared notes ref to resolve conflicts.
Notes sharing is not authorized by permission merely to make a local commit.

**Third-party/upstream PRs (e.g. dlang/*), including personal forks of upstream:**
no extra provenance trailers and no notes publication. Merely omitting an explicit
notes push is **not sufficient**, because Git AI auto-syncs. Before any push,
verify a supported no-sync/exclusion policy for the installed release and every
push remote; if unavailable/unverified, stop and report rather than push. The `exclude_repositories` configuration does **not** stop notes being written or pushed
([git-ai#2399](https://github.com/git-ai-project/git-ai/issues/2399), open; filtering is
per repository, not per remote). While it is unresolved, do not install Git AI on a
machine that holds guest repositories or forks, and follow skill **`git-ai-guest-repos`**
for the status check, reproduction, post-push `ls-remote` verification, and how to
propose or record a project's decision. Do not change global config without authorization.

Notes no longer embed transcript messages (removed v1.3.4); legacy prompt records
may have `messages_url`, while current session records do not. Input transcripts
still pass through the integration and may have separate local/platform storage.
Review telemetry/session-store settings; never treat notes format as a privacy
or no-network guarantee.

## Optional GitHub-visible trailers

[notes-to-trailers.ps1](notes-to-trailers.ps1) derives `Harness:` and `Model:`
lines from **existing commit notes**, handling both `sessions` and legacy
`prompts`. Each line holds one value. `Harness` is the harness id. `Model` is
the model id. The Git AI note keeps the pair on one `agent_id`; the trailers
do not pack the harness into the model line. It is a read-only exporter,
disabled unless the exact owned repo is explicitly allow-listed by its caller.
It never changes authors, signatures, commit messages, Git config, or notes
and never pushes. Example:

```powershell
& "$AGENT_RULES_PATH/skills/code-provenance/notes-to-trailers.ps1" `
  -Commit HEAD -OwnedRepository 'dev-centr/agent-rules'
```

**Timing limitation:** `git ai stats` without a revision describes HEAD, not the
staged commit. A `prepare-commit-msg` hook cannot use HEAD's stats/notes for the
new commit. This draft deliberately does not install an inaccurate hook or an
automatic post-commit amend (which would rewrite signed commits). To embed these
trailers in that same commit automatically, first implement/test a supported
**staged-attribution** exporter with partial staging, worktrees, model switching,
aborted commits, and existing-hook chaining. Until then, notes are authoritative
and the optional exporter is for summaries of completed commits. No agent should
manually guess a model list. Upstream repos remain trailer-free.

## Adapter tests

Run `powershell -NoProfile -File skills/code-provenance/test.ps1` from the
repository root. It mocks Git/Git AI and checks ordering, Unicode serialization,
partial-write failure handling, encoding restoration, modern and legacy note
parsing, and upstream/opt-in gates. It does not establish live Git AI support.

## Sources (checked 2026-11-07)

- [Add a coding agent](https://usegitai.com/docs/guides/add-your-agent)
- [Authorship standard v3](https://github.com/git-ai-project/git-ai/blob/main/specs/git_ai_standard_v3.0.0.md)
- [How Git AI works](https://usegitai.com/docs/get-started/how-git-ai-works)
- [CLI reference](https://usegitai.com/docs/cli/reference) (some examples lag the spec)
