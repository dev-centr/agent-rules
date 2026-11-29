# Parallel git close-out (commit-only workers)

<!---
When many workers run at once, each inherited close-out must stay local.
Workers commit; the coordinator also commits only, and pushes solely when the user asked.
Detail for user.md / end-of-run / push-code / DevCentr harness GIT_CLOSEOUT.
--->

## Problem

Cursor (and similar harnesses) often **copy parent always-on rules into subagents**. If those briefs still contain push authorization, **every** worker may `git push`. In a high-volatility session (many parallel Task / multitask / actor nodes touching remotes), that means:

- Repeated `git push` while siblings are still editing
- Remote CI rebuild storms, Actions storage growth, and long wait queues
- Racey PR branch tips across workers

House policy is already **local-first** (`general/end-of-run.md`): no standing push at end of run. Close-out must still be **role-scoped** and **brief-scoped**, because copied briefs can re-introduce push language.

## Rule

| Role | Close-out |
| --- | --- |
| **Worker** (Task tool, multitask worker, harness `task` node, parallel child) | **Commit locally** only — skill `git-commit`. **Do not push** unless push is required *now* to validate something the user asked for (CI check the worker owns, Pages preview the user asked for, forge attach that needs a remote URL) or skill `issues-repo-record` requires it. |
| **Coordinator / parent** (after all workers in the wave finish) | Logical commits if still dirty. **Do not push** unless the user asked to push or deploy, **or** a repo is always-push (skill `always-push-repos`). Report branches and hashes. |

Standing end-of-run authorization (`general/end-of-run.md`) is **commit-only** for the session and for every parallel leaf.

## High volatility

Treat the session as **high volatility** when any of:

- Multitask / multi-subagent mode with **2+** concurrent workers that may touch git remotes
- Harness actor graph with **2+** non-terminal `task` nodes under the same coordinator wave
- The parent explicitly marks the wave as parallel / swarm

In high volatility: default workers to **commit-only**; coordinator finishes remaining commits after terminal status (or after the parent collects all worker results) and still does not push unless asked.

## Parent briefing obligation (Cursor and peers)

When spawning a worker, the parent **must**:

1. Put an explicit close-out line in the worker prompt, e.g. `GIT_CLOSEOUT=commit-only — commit locally; do not push.`
2. **Strategically omit** any “push before final reply” language from the worker brief (do not paste push authorization into Task prompts).
3. Tell the worker what *does* justify an early push (only if that worker’s job needs remote validation the user asked for).

Do not rely on the worker “noticing” a soft preference in a sea of always-on rules.

## DevCentr harness

Reference runtime (`dev-centr/harness`) stores `gitCloseout` on each node and injects a **system addendum** on spawn / provider session so inherited always-on text cannot silently win.

| Value | Meaning |
| --- | --- |
| `commit-only` | Worker: commit OK; no push |
| `coordinator-batch` | Same as commit-only on the leaf; coordinator owns remaining commits after the wave and still does not push unless asked |
| `per-node` | Single-agent: commit locally on that node’s close-out; push only if the user asked |
| `off` | No automatic close-out for this node |

Harness variable (optional in `$CODE_ROOT/harness.md`):

```text
GIT_CLOSEOUT = coordinator-batch | per-node | off
```

Default when `ACTOR_AGENTIC_UI=graph-grid` (or when spawning parallel `task` nodes): **`coordinator-batch`**. Single-node / serialized sessions may use `per-node` (still local-first: commit, no automatic push).

## Exceptions (worker may push)

- User explicitly told **that** worker to push
- Validation **requires** a remote (CI the worker is diagnosing, deploy preview URL, `issues-repo-record` raw-URL fallback, forge media that must exist on `origin`)
- Skill `issues-repo-record` on `ISSUES_REPO` (always push that repo’s record)

## Related

- `general/end-of-run.md` — local-first commit; no standing push
- `general/ci-artifact-retention.md` — why extra CI runs are expensive
- Skill `push-code` / `git-commit`
- `agents/demos-and-push.md` — still **commit** demo work at close-out; push only when asked
- Docs: *End-of-run commit (local-first)*; *Actor-model agentic UI*; *Agent harness*
