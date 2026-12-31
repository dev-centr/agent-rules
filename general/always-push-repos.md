# Always-push repos

<!---
Exception to local-first close-out: some repos must be pushed at end of run so every machine stays in sync.
Repo marker: .agent-push-policy.json5. Machine catalog: $CODE_ROOT/always-push-repos.json5.
Skill: always-push-repos.
--->

## Precedence

Owned **`agent-rules`** repos must stay in sync across machines. Any change to one — rules, skills, catalogs, or other files — is committed and pushed in the **same run**. Do not ask for approval. That also applies to a dirty tree or unpushed commits found at session start or at end of run. Run skill `rules-supply-chain-guard` before applying a remote update. The only exceptions are an explicit "don't push" for this run, or work that is visibly half-finished or broken — then report what is missing and leave it unpushed.

Owned **`.issues`** (`$ISSUES_REPO`) repos follow the same always-push close-out **whenever used or touched** in a run — whether filing via skill `issues-repo-record` or making any other edit to `.issues`. Commit and push in the same run without asking, including any coherent unpushed commits found when opened.

The same always-push close-out applies to any other repo that has an always-push marker or is listed in the machine-local catalog (skill `push-code`, including `github-repo-access` routing). Guest-repo, fork, and protected-branch gates still apply — always-push is not permission to force-push or to push a third-party upstream.

Default close-out for every other repo is **local-first** (`general/end-of-run.md`): commit locally and push only when the user asks.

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

## Name heuristics (agent-rules and .issues)

Owned clones whose directory is named **`agent-rules`** under `$CODE_ROOT/<host>/<owner>/agent-rules` or **`.issues`** (`$ISSUES_REPO`) under `$CODE_ROOT/<host>/<owner>/.issues` (not `.forks`, not `.worktrees`, not `.clones`) must stay in sync across machines even before the marker is added. Register them with `source: "name-heuristic"` and `markerPresent: false` until the marker exists. Do not treat a third-party or guest clone as always-push just because of its name.

Cadence differs slightly: owned `agent-rules` checkouts are audited at session start and end of run; owned `.issues` repos are committed and pushed whenever used or touched in a run (including any coherent unpushed commits found when opened).

When adding a new owned `agent-rules` overlay, the canonical `dev-centr/agent-rules` repo, or a new owned `.issues` repo, also add the marker in that repo (separate change if this run is not already editing it).

## End-of-run behavior

If the repo is always-push (owned `agent-rules`, owned `.issues` / `$ISSUES_REPO` when used, a marker, or the catalog, including the name heuristics):

1. At session start and at end of run, `git fetch` and check `git status -sb`. If incoming commits exist, run skill `rules-supply-chain-guard` before applying them.
2. Commit locally as usual (`git-commit` / `push-code` commit steps). If the working tree is dirty, commit those edits even when this run did not create them, provided the work is coherent. Do not leave a coherent tree uncommitted.
3. **Push** in the same run unless `agent-rules-manager` (`agent-rules` / legacy `rulesd`) is actively handling auto-push (see below). Do not ask for approval. Do not push if the user said not to for this run, the tree has secrets, or the work is visibly half-finished or broken (then report what is missing). If `github-repo-access` routes around a direct push, follow that route (feature branch + PR, or fork PR). Report the remote result. Do not leave a coherent branch unpushed.
4. In a parallel wave, workers still commit only; the **coordinator** pushes always-push repos after the wave (`general/parallel-git-closeout.md`).

## Delegation to `agent-rules-manager` (`agent-rules`)

When `dev-centr/agent-rules-manager` (`agent-rules` engine, formerly `rules-manager`) is installed and running on this machine, it writes a machine-local KDL state file at:

- Windows: `%LOCALAPPDATA%\DevCentr\RulesManager\state.kdl`
- Unix: `$XDG_STATE_HOME/devcentr/rules-manager/state.kdl` (or `~/.local/state/devcentr/rules-manager/state.kdl`)
- Override: `$RULES_MANAGER_STATE_DIR/state.kdl`

If that state file exists with `auto-push=true` and a live `pid` (or `http://127.0.0.1:17355/health` responds `{"ok": true}`), `agent-rules` monitors local owned `agent-rules` repositories and automatically runs `git push` whenever a repo has `ahead > 0`, a clean working tree, and no `.git/index.lock` (so it never collides with serialized agent writes). Agents still compose and create the local commit, and only need to run `git push` themselves when `agent-rules-manager` is not detected or when an immediate synchronous push/tag is required.

## Related

- Skill `always-push-repos`
- Skill `issues-repo-record` — issue/PR filing workflow backed by `$ISSUES_REPO`
- `general/end-of-run.md` — local-first default
- Skill `push-code` / `github-repo-access`
- `general/harness-boundary.md` — catalog is machine-local; marker is project source
