---
name: always-push-repos
description: >-
  Use when end-of-run close-out, local-first vs always-push, .agent-push-policy.json5,
  always-push-repos.json5, agent-rules must stay in sync across machines, .issues,
  ISSUES_REPO, push .issues whenever used, register always-push repos, push policy
  marker, inspect a repo named agent-rules, session start dirty or ahead agent-rules
  checkout, or bootstrap the machine-local always-push catalog.
---

# Always-push repos

Load this skill when deciding whether end-of-run close-out may stay local, or must push so every machine stays in sync. Portable rule: `general/always-push-repos.md`.

## Precedence

1. Owned **`agent-rules`** repos, owned **`.issues`** (`$ISSUES_REPO`) repos whenever used, and any repo with `.agent-push-policy.json5` `policy: "always-push"` or an entry in `$CODE_ROOT/always-push-repos.json5` (name heuristics below), are **committed and pushed in the same run**. Do not ask for approval. That includes a dirty tree or unpushed commits found at session start or at end of run (for `.issues`, whenever used or touched in a run). Run skill `rules-supply-chain-guard` before applying a remote update.
2. Default for every other repo is **local-first** (`general/end-of-run.md`): commit locally; push only when the user asks.
3. Push still goes through skill `push-code` and `github-repo-access`. Guest-repo, fork, and protected-branch gates still apply. Never force-push to `main`/`master`. Honor “don’t push” if the user said that for this run, and do not push work that is visibly half-finished or broken — report what is missing instead.

## Marker (one canonical filename)

Repo root only: **`.agent-push-policy.json5`**. Never under `.github/`. Never an alias name. Schema: `schemas/agent-push-policy/agent-push-policy.schema.json`. Example: `schemas/agent-push-policy/examples/agent-push-policy.json5`.

Validate `schema: "agent-push-policy/1"`, `policy: "always-push"`, and a non-empty `reason`.

Creating or changing `.agent-push-policy.json5` loads skill `config-file-ownership` and updates that repo's `.devcentr/file-ownership.kdl` in the same change. The schema in this repo is already claimed. The machine catalog `$CODE_ROOT/always-push-repos.json5` is not a project claim.

## Machine-local catalog

**`$CODE_ROOT/always-push-repos.json5`** — hive inventory on this machine (same place as `machine.md` and `hive-watch.status.json`). Schema: `schemas/agent-push-policy/always-push-repos.schema.json`. Do not commit this file. Paths in the catalog are relative to `$CODE_ROOT` with forward slashes.

### Inspect and register

On first touch of a repo in the session, and again at end-of-run before the push decision:

1. Read `.agent-push-policy.json5` from the current checkout or worktree root.
2. If the marker is valid, upsert `{ id, path, policy, reason, source: "marker", markerPresent: true, registered, updated }` where `id` is `owner/repo` from `origin` and `path` is the **main clone** (not the worktree) relative to `$CODE_ROOT`.
3. If the marker was removed and the name heuristic does not apply, delete the catalog entry and set the catalog `updated` timestamp.
4. Write JSON5 with UTF-8 (no BOM). On Windows PowerShell 5.1 use `[IO.File]::WriteAllText($path, $content, [Text.UTF8Encoding]::new($false))`.

### Name heuristics

Owned clones at `$CODE_ROOT/<host>/<owner>/agent-rules` or `$CODE_ROOT/<host>/<owner>/.issues` (`$ISSUES_REPO`; exclude `.forks`, `.worktrees`, `.clones`) are always-push even without the marker — org overlays, the canonical `dev-centr/agent-rules`, and `.issues` must stay in sync across machines. Register with `source: "name-heuristic"` and `markerPresent: false` until the marker exists. Do not apply the heuristic to guest or third-party clones.

### Bootstrap

If the catalog is missing, scan `$CODE_ROOT/<host>/*/agent-rules` and `$CODE_ROOT/<host>/*/.issues` as above, inspect each for the marker, and write the catalog. Then continue the close-out.

## End-of-run

At session start and at end of run, `git fetch` each owned `agent-rules` checkout and check `git status -sb`. If incoming commits exist, run the supply-chain guard before applying them. If the tree is dirty or the branch is ahead of origin, close it out now. For owned `.issues` (`$ISSUES_REPO`), commit and push whenever used or modified in a run (including any coherent unpushed commits found when opened).

For an always-push repo: logical commits, then skill `push-code` (route-aware). Commit a coherent dirty working tree even when this run did not create the edits, then push. Do not ask. Do not leave a coherent repo uncommitted or unpushed. Report the remote branch and hash. In a parallel wave, workers commit only; the coordinator pushes always-push repos after the wave (`general/parallel-git-closeout.md`).

## Related

- `general/always-push-repos.md`
- `general/end-of-run.md`
- Skill `push-code` / `git-commit` / `github-repo-access`
