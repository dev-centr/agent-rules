---
name: push-code
description: >-
  Use when pushing code, git push, push changes, push to remote, push my
  commits, on pushing code, or when the user asks to push or deploy; when
  the repo is always-push, an owned agent-rules clone, an owned .issues /
  ISSUES_REPO checkout, .agent-push-policy.json5, or end-of-run /
  session-start finds agent-rules dirty or ahead of origin.
  Also after github-repo-access routes branch_pr or fork_pr following an
  authorized push request.
---

# Push code

**Owned `agent-rules` repos, owned `.issues` (`$ISSUES_REPO`) repos whenever used, and any other always-push repo** (skill `always-push-repos`: marker `.agent-push-policy.json5`, catalog `$CODE_ROOT/always-push-repos.json5`, or an owned clone named `agent-rules` or `.issues`), are committed and pushed in the same run. Do not ask for approval. Run skill `rules-supply-chain-guard` before applying a remote update. A dirty tree or unpushed commits found at session start or end of run get the same close-out. The only exceptions are an explicit "don't push" for this run, or work that is visibly half-finished or broken.

Push when the user **explicitly asked** to push or deploy, **or** when the repo is always-push as above. End-of-run close-out for every other repo is **commit-only** (`general/end-of-run.md`): if they did not ask to push and the repo is not always-push, use skill `git-commit` and stop before push. Do not add a background auto-push timer.

**When asked why** agents commit at the end of a chat but do not push ordinary repos: cite `general/end-of-run.md` § Why — local tests and stacked branches stay on the machine until you ask to publish; a daily unpushed-commits check (not a 24-hour auto-push) surfaces forgotten work; PRs are for shared repos, forks, or isolated review. **Exception:** owned `agent-rules` (and other always-push repos) *are* pushed in the same run, so every machine stays in sync.

**Exception:** owned `.issues` (`$ISSUES_REPO`) is always-push whenever used (skill `always-push-repos` and skill `issues-repo-record`) — every edit or record ends with commit and push (including media backup under `images/`, and image-only pushes before embed on the raw-URL fallback).

## Parallel workers (deferred push)

In **multitask / multi-subagent / harness swarm** waves (`general/parallel-git-closeout.md`):

| Who | Action |
| --- | --- |
| **Worker** (`GIT_CLOSEOUT=commit-only` or `coordinator-batch`) | Skill `git-commit` only — **do not** run this skill’s push step unless push is required *now* to validate (CI the worker owns, preview URL, forge attach needing remote). |
| **Coordinator / parent** (after workers finish) | Finish remaining logical commits (`git-commit`). **Do not push** unless the user asked to push or deploy. |

Parents launching Cursor Task (or peers): put `GIT_CLOSEOUT=commit-only` in the worker prompt and **omit** standing “push before final reply” text from that brief. Do not assume copied always-on rules will self-suppress.

## Safety

Same as skill `git-commit`, plus:

- NEVER force-push to `main`/`master`; warn if they request it
- NEVER push secrets (`.env`, credentials, real keys)
- NEVER update git config
- NEVER skip hooks unless the user explicitly asked
- Do not push if the branch is behind its upstream without pull/rebase first (unless they explicitly want force — then warn)
- Never `git` commands with `-i`

## Goal

Before push, the working tree should be **zero dirty files**, split into **logical commits** — one coherent change per commit, easy to review and revert.

## Sequence

### 0. GitHub access (before push)

Load skill **`github-repo-access`**. Read cached route in `$CODE_ROOT/machine.md` if checked within **24h**; else probe with `gh repo view --json viewerPermission,isFork,defaultBranchRef` and record.

| Route | Then |
| --- | --- |
| `direct_push` | Continue below (commit + push) |
| `branch_pr` | Commit on feature branch, push branch, then **`draft-pr`** — do not push to protected default |
| `fork_pr` | Push to fork remote, then **`draft-pr`** to parent |
| `blocked` | Commit locally if end-of-run needs it; **do not push**; explain per `general/github-push-routing.md` |

If the user said **push** but route ≠ `direct_push`, refuse direct upstream push and explain (offer screenshot/text for whoever assigned the task).

### 1. Survey (parallel)

- `git status`
- `git diff` (staged and unstaged)
- `git log` (recent messages — match this repo’s style)
- `git status -sb` (ahead/behind upstream)

If there is nothing to commit and the branch is ahead: skip to push (step 4).

### 2. Plan logical commits

Read the full diff. Partition changes into **units** — each unit becomes one commit.

**Good boundaries:**

- One feature, fix, or refactor per commit
- Changelog/docs-only when they stand alone from the code change
- Backend vs frontend only when they are independently shippable
- Generated artifacts with the script/source that produces them
- Config/env **names** with the code that uses them (never secret values)

**Avoid:**

- “WIP” grab-bags mixing unrelated files
- Half a feature split across commits with broken intermediate states (reorder or combine so each commit builds)
- Committing secrets

**Order:** foundational first (schema, shared types, then callers; lib changes before app wiring).

Briefly tell the user the planned commit list (titles only) before staging. If the tree is trivial (one obvious unit), skip the narration.

### 3. Commit each unit

For **each** planned unit, in order:

1. Stage only that unit’s files (`git add` paths — not `-A` unless the whole tree is one unit).
2. Re-check `git diff --staged` matches the intended unit.
3. Commit with a 1–2 sentence message on **why**, matching repo style (`add` / `update` / `fix`). Use a here-string (PowerShell `@""@`, bash `<<'EOF'`).
4. `git status` — confirm remaining changes match the next unit.

Follow skill `git-commit` for message quality and hook failure handling (new commit after hook reject; do not amend pushed commits).

Do not push until all units are committed and the working tree is clean.

### 4. Push

Re-check route from step 0 if the remote or branch changed.

1. `git fetch` and `git status -sb` — if **behind** upstream, pull/rebase (or ask) before pushing.
2. Push. Set upstream when missing:

```powershell
git push -u origin HEAD
```

3. `git status -sb` — confirm clean and synced.

4. **Dependent docs hubs (when `docs/**` changed in a content-source repo):** prefer GitHub Actions `repository_dispatch` (`notify-docs-hub.yml` + org dispatch secret per skill `subscribe-docs-hub-rebuild`) so GitHub handles redeploys automatically. If CI auto-notify is missing or its dispatch secret is unset, quietly dispatch `docs-source-updated` to dependent hub(s) via `gh api repos/{org}/docs/dispatches` and suggest wiring GitHub CI auto-notify instead of relying on agents.

Return the remote branch state (ahead/behind gone, push succeeded).

## When commits already exist

If everything is already committed and only push was requested: run step 1 survey + step 4 push. Do not rewrite history or add empty commits.

## Related skills

- Single commit, no push → `git-commit`
- Push then open PR → this skill, then `draft-pr`
- Permission probe before push → `github-repo-access`
- Monitor CI after push → `github-ci-monitoring`
