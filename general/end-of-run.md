# End of agent run — local-first commit

<!---
Standing authorization for agents: close out dirty trees with local commits before finishing a turn that changed owned code. Always-push repos (especially owned agent-rules) are also pushed in the same run, without asking. Every other repo is pushed only when the user asked to push or deploy.
Detail for user.md one-liner + skills `git-commit` / `push-code`.
--->

## Rule

When an agent run **changes files** in one or more git repos, **or** finds a dirty or unpushed **always-push** repo (including at session start, and including edits this run did not create), close it out **before ending the run** (final user-facing reply):

1. In each affected repo, run local tests/builds that fit the change, then split the dirty tree into **logical commits** (skill `git-commit` / `push-code` commit steps).
2. **Always-push repos** (owned `agent-rules`, owned `.issues` / `$ISSUES_REPO` whenever used, marker `.agent-push-policy.json5`, or catalog `$CODE_ROOT/always-push-repos.json5`; skill `always-push-repos`): commit **and** push in the same run so every machine stays in sync. Run skill `rules-supply-chain-guard` before applying a remote update. Do not ask for approval. The only exceptions are an explicit "don't push" for this run, or work that is visibly half-finished or broken — then report what is missing and leave it unpushed.
3. **Every other repo:** stop without pushing unless the user explicitly asked to push, deploy, open a PR, or otherwise publish the work.
4. In the final reply, report the repo, branch, and commit hash (and any worktree path). For always-push repos, also report the remote SHA.

This is **standing user authorization to commit locally**, and for always-push repos it is also standing authorization to push. Do not wait for a separate “commit” or “push” message for those repos. Do not leave an always-push working tree dirty or ahead of origin.

## Session start and end of run — agent-rules check

At **session start**, and again at **end of run**, inspect each owned `agent-rules` checkout (`$CODE_ROOT/<host>/<owner>/agent-rules`, excluding `.forks`, `.worktrees`, and `.clones`): `git fetch`, then `git status -sb`. If incoming commits exist, run skill `rules-supply-chain-guard` before rebasing or applying them. If the tree is dirty or the branch is ahead of origin, close it out now under the always-push rule above. Do not ask.

## Do not auto-push on a timer

Do **not** install or rely on a background auto-push timer (for example a silent 24-hour delayed push). A timer will eventually push half-finished experiments, collide with another agent's edits, or fire while a machine is asleep.

For work the user forgot to come back and push, use a **gentle daily unpushed-commits check** instead: list local repos under `$CODE_ROOT` that have unpushed commits or leftover dirty trees, and wait for the user to decide what to push. Never push as part of that reminder. Hive-watch ahead/behind status and skill `routine-ledger` can drive the reminder; they must not push.

## Branch stacking

In **solo owned repos**, stack follow-up work on the **same local feature branch** (or check out / pull an already-open PR branch and build on top of it) until the user has tested the stack and asks to push. Do not open a new PR for every agent turn, and do not wait for a previous PR to merge before continuing.

Reserve **separate PRs** for shared repos, forks of upstream projects, or changes that actually need isolated review.

## Why (when asked)

Local-first close-out keeps iteration on the machine: tests and heavy builds run locally, feature work can stack, and routine pushes do not fire GitHub Actions packaging or fill Actions artifact storage.

**Git is still the system of record** — uncommitted work must not live only in chat memory. The daily unpushed-commits check (not an auto-push) is how forgotten branches get surfaced.

**Two machines:** when you want the other machine to continue, ask to push (or pick items from the daily list). Do not pay a standing auto-push just in case.

**Review:** when a PR is the right gate (shared repos, forks, risky isolated changes), push then and keep the PR current. Until then, stack locally.

Published explanation: docs hub page *End-of-run commit (local-first)* (`docs/modules/agent-rules/pages/end-of-run-commit-push.adoc`; docs.devcentr.org).

## Parallel / multi-subagent waves

When the session is **multitask**, **multi-subagent**, or a harness swarm with concurrent workers:

1. **Workers** commit locally only (`git-commit`). **Do not push** unless that worker needs the remote *now* to validate something the user asked for, or skill `issues-repo-record` requires it.
2. **Coordinator / parent** finishes any remaining logical commits after the wave. **Do not push** the batch unless the user asked to push or deploy, or the repo is always-push (then push that repo).

Detail: `general/parallel-git-closeout.md`. Parents must still omit push authorization from worker briefs and set `GIT_CLOSEOUT=commit-only` (or harness `coordinator-batch`).

## Exceptions

- User said **not** to commit (e.g. “leave uncommitted”). Honor that.
- User **explicitly asked to push or deploy**, or the repo is **always-push** (skill `always-push-repos`) — then skill `push-code` (including `github-repo-access` routing). Guest-repo / fork / protected-branch gates still apply.
- Secrets / credentials present — stop and warn; never commit them.
- Detached HEAD, no branch, or a commit hook failure — stop and report; do not `--no-verify`.
- Read-only / ask mode where the harness forbids writes — skip.
- **No direct push on upstream** when a push *was* requested — skill `github-repo-access` routes to **branch+PR** or **fork PR**; explain. Detail: `general/github-push-routing.md`.
- Owned `.issues` (`$ISSUES_REPO`) is an always-push repo whenever used (skill `always-push-repos`, in addition to skill `issues-repo-record` media backup) — commit **and** push on every use.
- **Parallel worker leaf** with `GIT_CLOSEOUT=commit-only` / `coordinator-batch` — commit locally; do not push (`general/parallel-git-closeout.md`).

## Scope

- Owned repos under the user’s hive (including org repos they control).
- Forks/clones: commit only when the run’s work was meant for that remote (do not commit accidental edits on upstream clones; never push those unless the user asked and the route is a fork PR).

## Related

- Skill `git-commit` — local commit path (default close-out)
- Skill `push-code` — logical commit units, then push **only when asked**
- Skill `draft-pr` — after an authorized push when opening a PR
- Skill `github-repo-access` — permission probe + cache before push
- Skill `always-push-repos` / `general/always-push-repos.md` — exception for repos that must stay in sync across machines
- Skill `routine-ledger` — daily unpushed-commits reminder (no auto-push)
- `general/ci-artifact-retention.md` — why routine pushes should not upload heavy CI artifacts
- `general/parallel-git-closeout.md` — commit-only workers in swarms
- `general/github-push-routing.md` — direct push vs PR policy
- `general/global.md` — sync with remote **before** multi-file work
