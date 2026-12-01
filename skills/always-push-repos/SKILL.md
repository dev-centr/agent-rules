---
name: always-push-repos
description: >-
  Use when end-of-run close-out, local-first vs always-push, .agent-push-policy.json5,
  always-push-repos.json5, agent-rules must stay in sync across machines, register
  always-push repos, push policy marker, inspect a repo named agent-rules, or
  bootstrap the machine-local always-push catalog.
---

# Always-push repos

Load this skill when deciding whether end-of-run close-out may stay local, or must push so every machine stays in sync. Portable rule: `general/always-push-repos.md`.

## Precedence

1. Default is **local-first** (`general/end-of-run.md`): commit locally; push only when the user asks.
2. If the repo has `.agent-push-policy.json5` with `policy: "always-push"`, **or** is in `$CODE_ROOT/always-push-repos.json5`, **or** is an owned clone named `agent-rules` (name heuristic below), **commit and push** at end of run.
3. Push still goes through skill `push-code` and `github-repo-access`. Guest-repo, fork, and protected-branch gates still apply. Never force-push to `main`/`master`. Honor “don’t push” if the user said that for this run.

## Marker (one canonical filename)

Repo root only: **`.agent-push-policy.json5`**. Never under `.github/`. Never an alias name. Schema: `schemas/agent-push-policy/agent-push-policy.schema.json`. Example: `schemas/agent-push-policy/examples/agent-push-policy.json5`.

Validate `schema: "agent-push-policy/1"`, `policy: "always-push"`, and a non-empty `reason`.

Creating or changing `.agent-push-policy.json5` loads skill `config-file-ownership` and updates that repo's `.devcentr/file-ownership.sdl` in the same change. The schema in this repo is already claimed. The machine catalog `$CODE_ROOT/always-push-repos.json5` is not a project claim.

## Machine-local catalog

**`$CODE_ROOT/always-push-repos.json5`** — hive inventory on this machine (same place as `machine.md` and `hive-watch.status.json`). Schema: `schemas/agent-push-policy/always-push-repos.schema.json`. Do not commit this file. Paths in the catalog are relative to `$CODE_ROOT` with forward slashes.

### Inspect and register

On first touch of a repo in the session, and again at end-of-run before the push decision:

1. Read `.agent-push-policy.json5` from the current checkout or worktree root.
2. If the marker is valid, upsert `{ id, path, policy, reason, source: "marker", markerPresent: true, registered, updated }` where `id` is `owner/repo` from `origin` and `path` is the **main clone** (not the worktree) relative to `$CODE_ROOT`.
3. If the marker was removed and the name heuristic does not apply, delete the catalog entry and set the catalog `updated` timestamp.
4. Write JSON5 with UTF-8 (no BOM). On Windows PowerShell 5.1 use `[IO.File]::WriteAllText($path, $content, [Text.UTF8Encoding]::new($false))`.

### Name heuristic

Owned clones at `$CODE_ROOT/<host>/<owner>/agent-rules` (exclude `.forks`, `.worktrees`, `.clones`) are always-push even without the marker — org overlays and the canonical `dev-centr/agent-rules` must stay in sync across machines. Register with `source: "name-heuristic"` and `markerPresent: false` until the marker exists. Do not apply the heuristic to guest or third-party clones.

### Bootstrap

If the catalog is missing, scan `$CODE_ROOT/<host>/*/agent-rules` as above, inspect each for the marker, and write the catalog. Then continue the close-out.

## End-of-run

For an always-push repo: logical commits, then skill `push-code` (route-aware). Commit a dirty working tree even when this run did not create the edits, then push. Do not leave the repo uncommitted or unpushed. Report the remote branch and hash. In a parallel wave, workers commit only; the coordinator pushes always-push repos after the wave (`general/parallel-git-closeout.md`).

## Related

- `general/always-push-repos.md`
- `general/end-of-run.md`
- Skill `push-code` / `git-commit` / `github-repo-access`
