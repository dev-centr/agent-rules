# Always-push repos

<!---
Exception to local-first close-out: some repos must be pushed at end of run so every machine stays in sync.
Repo marker: .agent-push-policy.json5. Machine catalog: $CODE_ROOT/always-push-repos.json5.
Skill: always-push-repos.
--->

## Precedence

Default close-out is **local-first** (`general/end-of-run.md`): commit locally and push only when the user asks.

**Exception:** if the repo has an always-push marker, or is listed in the machine-local catalog, the agent **commits and pushes** at end of run (skill `push-code`, including `github-repo-access` routing). Guest-repo, fork, and protected-branch gates still apply — always-push is not permission to force-push or to push a third-party upstream.

## Repo marker (committed, canonical name)

At the **repository root** (never under `.github/`):

`.agent-push-policy.json5`

This is the only filename. Do not invent aliases. Schema: `schemas/agent-push-policy/agent-push-policy.schema.json` (`schema: "agent-push-policy/1"`).

```json5
{
  schema: "agent-push-policy/1",
  policy: "always-push",
  reason: "Shared agent-rules must stay in sync across machines.",
}
```

`reason` is required and should say why this repo cannot stay local-only (usually: every machine must see the same HEAD).

## Machine-local catalog

Path: **`$CODE_ROOT/always-push-repos.json5`** (next to `machine.md` and `hive-watch.status.json` — hive inventory belongs under `$CODE_ROOT`, not the agent workspace temp tree). Schema: `schemas/agent-push-policy/always-push-repos.schema.json` (`schema: "always-push-repos/1"`). This file is machine-local and must not be committed.

Agents **inspect and update** the catalog:

1. At end of a run that touched a git repo, and when first opening a repo in a session, look for `.agent-push-policy.json5` at the repo root (including the current worktree).
2. If the marker is present with `policy: "always-push"`, upsert that owner/repo into the catalog (`source: "marker"`, `markerPresent: true`). `path` is the main clone, relative to `$CODE_ROOT`, with forward slashes.
3. If a catalogued repo no longer has the marker, and the name-heuristic below does not still apply, remove the entry (or update it) and record the change.
4. After changing the catalog, write `updated` and the entry’s `updated` timestamp.

## Name heuristic (agent-rules)

Owned clones whose directory is named **`agent-rules`** under `$CODE_ROOT/<host>/<owner>/agent-rules` (not `.forks`, not `.worktrees`, not `.clones`) must stay in sync across machines even before the marker is added. Register them with `source: "name-heuristic"` and `markerPresent: false` until the marker exists. Do not treat a third-party or guest clone as always-push just because of its name.

When adding a new owned `agent-rules` overlay or the canonical `dev-centr/agent-rules` repo, also add the marker in that repo (separate change if this run is not already editing it).

## End-of-run behavior

If the repo is always-push (marker or catalog, including the name heuristic):

1. Commit locally as usual (`git-commit` / `push-code` commit steps). If the working tree is dirty, commit those edits even when this run did not create them. Do not leave the tree uncommitted.
2. **Push** unless the user said not to push, the tree has secrets, or `github-repo-access` routes around a direct push (then follow that route: feature branch + PR, or fork PR). Report the remote result. Do not leave the branch unpushed.
3. In a parallel wave, workers still commit only; the **coordinator** pushes always-push repos after the wave (`general/parallel-git-closeout.md`).

## Related

- Skill `always-push-repos`
- `general/end-of-run.md` — local-first default
- Skill `push-code` / `github-repo-access`
- `general/harness-boundary.md` — catalog is machine-local; marker is project source
