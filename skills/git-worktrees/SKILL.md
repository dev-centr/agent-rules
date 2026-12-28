---
name: git-worktrees
description: >-
  Use when creating, placing, moving, removing, deleting, or merging a git
  worktree; git worktree add, git worktree remove, .worktrees path, migrate
  worktrees, move a worktree, delete worktree, remove worktree, merge worktree,
  retire worktree, prune worktree, clean up rundock runs, orphaned rundock
  cards, linked worktree under owner, CODE_ROOT .worktrees, forbid
  $CODE_ROOT/.worktrees or $CODE_ROOT/worktrees, repo-purpose-slug worktree
  naming, agent/<purpose> branch checkout path, or parallel checkout layout.
---

# Git worktrees (hive placement)

Enforce org-scoped linked worktrees from `general/folder-schema.md`. **Path policy first**; branch names are secondary.

## Path

`$CODE_ROOT/<host>/<owner>/.worktrees/<repo>-<purpose-slug>`

| Piece | Rule |
| --- | --- |
| Owner scope | Same `<owner>` as the main clone (org or user folder under `<host>/`) |
| Directory | Hidden **`.worktrees`** (not `worktrees`) |
| Leaf name | `<repo>-<purpose-slug>` — kebab-case purpose |
| Branch (common) | `agent/<purpose>` — optional convention, not a path substitute |

## Not this skill

| Job | Use |
| --- | --- |
| Clone / fork / `.clones` placement, dedupe | `hive-layout` |
| Scheduled fetch / ahead-behind | `hive-watch` |
| Skills/rules install drift | `sync-agent-rules` |

## Add a worktree

1. Resolve the **main clone** path (owned / `.forks` / `.clones` per `hive-layout`).
2. Build the destination: `$CODE_ROOT/<host>/<owner>/.worktrees/<repo>-<purpose-slug>`.
3. Ensure the `.worktrees` directory exists under that owner.
4. Linked add only:

```bash
git -C <main-clone> worktree add <path> [-b <branch>] <start-point>
```

Example:

```bash
git -C "$CODE_ROOT/github.com/dev-centr/agent-rules" worktree add \
  "$CODE_ROOT/github.com/dev-centr/.worktrees/agent-rules-docs-pass" \
  -b agent/docs-pass main
```

## Forbidden (new worktrees)

- Full-clone into `.worktrees` (`git clone …/.worktrees/...`)
- `$CODE_ROOT/.worktrees/<…>`
- `$CODE_ROOT/worktrees/<…>`
- Non-hidden `…/<owner>/worktrees/<…>` when creating new ones (prefer `.worktrees`)

## Move / migrate an existing worktree

1. Before moving, stop any live Rundock cards whose `cwd` or `worktree.path` is inside `<old>` (`rundock stop "<id>"`; skill `service-manager`).
2. Prefer `git -C <main-clone> worktree move <old> <new>` when Git supports it and both paths are on the same volume.
3. Else: `git worktree remove` / manual relocate only with a clear plan — do not leave detached `.git` files pointing at dead paths.
4. After move, `git worktree list` from the main clone; fix `gitdir` / prune stale entries if needed. Clean up stale `<old>`-path Rundock cards (`rundock destroy "<id>" --yes`) or re-dock under `<new>` with `rundock ensure`.
5. Do **not** delete unique commits or dirty state to force a move — stop and report.

## Remove or merge a worktree (clean up Rundock runs)

Whenever you delete a linked worktree (`git worktree remove`) or merge a worktree branch and retire that worktree, stop and clean up every Rundock card (`server`, `folder-server`, `gui`, `cli-run`) tied to that path (`general/service-manager.md`, skill `service-manager`):

1. **Discover matching cards (including stopped and archived):** read `<stateDir>/registry.json` (read-only) or run `rundock status --all -json`. Match strictly by normalized `cwd` or `worktree.path` equal to or inside the target worktree path (normalize `/` and `\`, case-insensitive on Windows). Never match by project or branch name alone.
2. **Stop live cards before removing the checkout:** run `rundock stop "<id>"` for every matching `running` or `frozen` card so child process trees release file and directory locks (especially on Windows).
3. **Remove or merge the worktree:** perform the merge and/or `git -C <main-clone> worktree remove <path>` (then `git worktree prune` if needed).
4. **Clean up the cards:**
   - **If the worktree was deleted (including merge + delete):** run `rundock destroy "<id>" --yes` for every matching card (active, stopped, or archived). In a shell-less MCP host where `destroy` is unavailable, call `stop` then `archive` and report the remaining card ids.
   - **If the branch was merged and the checkout is kept temporarily:** run `rundock unsubscribe "<id>" --as <harness>:<chatId>` and check `subscribers[]`. If another chat is actively connected (`status == "connected"`), leave the card running and note it; otherwise run `rundock stop "<id>"` and `rundock archive "<id>"` (destroy once the worktree is removed).
5. **Guardrails:** never destroy cards belonging to the main clone (`worktree.linked == false`) or any other active/unmerged worktree, and never edit `registry.json` by hand.

## Anti-patterns

- Global hive-root worktree buckets (`$CODE_ROOT/.worktrees`, `$CODE_ROOT/worktrees`)
- Treating a second full clone as a "worktree"
- Putting worktrees under the repo directory itself when an owner-scoped `.worktrees` slot exists
- Naming the leaf with only the purpose (omit `<repo>-` prefix) or only the repo name
- Deleting or merging a worktree without stopping and cleaning up its Rundock cards (causes Windows file-lock failures and leaves dead cards in Rundock)

## Related

- `general/folder-schema.md` (schema)
- `general/service-manager.md` (Rundock card lifecycle and worktree cleanup)
- Skill `service-manager` (stop, archive, and destroy Rundock runs)
- Skill `hive-layout` (main clone / fork / `.clones` paths)
- Dev-Centr docs: [Org-scoped Git worktrees](https://docs.devcentr.org/general-knowledge/how-to/org-scoped-git-worktrees.html) (today)
- Dev-Centr docs: [Git worktrees long-range](https://docs.devcentr.org/general-knowledge/explanation/infrastructure/git-worktrees-long-range.html) (ideal)
