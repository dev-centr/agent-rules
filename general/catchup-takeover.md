# Catchup and takeover

Skill: `skills/catchup-takeover/SKILL.md`.

When this harness is asked to catch up after a quota outage, downtime, user absence, or a handoff, follow this protocol. The user may be away or asleep. Sibling agents, other harnesses, and note apps may all hold unfinished work.

## Boundaries

- If an overlay overnight-sleep (or similar absence) rule is loaded, honor it.
- Close out with local-first commit and push rules. Push only when asked, or when the repo is always-push (skill `always-push-repos`; `general/end-of-run.md`).
- Do not publish, create repositories, send external messages, or delete user work without approval. Always-push is not permission for those acts.
- Collect every such item on a **held-for-user** list, and keep that list through the run.

## 1. Refresh rules first

Onboard this harness's rules (skill `onboard-agent-rules`). Record this chat's loaded SHA.

`git fetch` first. Before any pull or apply of `$AGENT_RULES_PATH` or an `agent-rules` overlay, run skill `rules-supply-chain-guard`.

Sync skills (skill `sync-agent-rules`). Hash-diff canonical files against the catalog this harness maintains; keep UTF-8 exactly (do not ASCII-ize punctuation). Note catalog and box copy locations in the inventory.

Each harness normally updates only its own discovery and stamp (`general/rules-skills-sync.md`). If the user asked to refresh other reachable catalogs (a shared bot library, or another harness they named), hash-diff and install there too, and still do not mutate a private discovery root they did not authorize. Record any catalog you could not update so that harness can self-sync later.

## 2. Find the gap window

Establish when the gap started: the last quota reset, outage, or failed-routine timestamp (skill `routine-ledger`), and the last recorded activity. Inventory and transcript review cover that window, not all history.

## 3. Inventory local state (read-only)

Write the inventory under the agent scratch path for today (skill `agent-temp`). Do not commit it.

- Repos and worktrees under `$CODE_ROOT`: dirty trees, ahead/behind, no remote, and unmerged pushed branches. Inspect always-push repos first.
- Other harness histories, as discovered and recorded in the machine harness registry. Examples, not a closed list: Cursor `workspaceStorage` / `globalStorage` `state.vscdb` composer data and `~/.cursor/projects/*/agent-transcripts`; Antigravity `~/.gemini/antigravity` brain files (`task.md`, `implementation_plan.md`, `walkthrough.md`). Record new locations in the registry. Do not write into those stores.
- Note-app autosaves (for example Windows 11 Notepad `TabState` `*.bin`, often UTF-16LE). Read them for project ideas that still need implementing. Use whatever note apps this machine actually has.

## 4. Attribute commits

Before treating recent commits as orphaned work, attribute them to the sibling agent or harness that produced them (messages, trailers, notes, matching transcripts). Unattributed is unknown, not proof the work is abandoned.

## 5. Sibling agents

Read each sibling agent's recent transcript in the gap window. Classify the work as finished, interrupted, waiting-on-user, or idle.

**Verify against repo state before re-dispatching.** A transcript can look interrupted after the work already landed (a later push, a renamed repo, a clean tree). Check `git log`, `git status`, remotes, and current repo names and paths.

Tell any resumed agent to check existing changes first. Resume only interrupted work that is not waiting on a user decision. Waiting-on-user items go on the held-for-user list.

## 6. Route the work

- The owner agent for an area goes first.
- Heavy local IDE coding and compile loops go to an IDE harness when it is authenticated and in budget.
- Research, coordination, docs, GitHub operations, and specs stay with the orchestrator when that is this harness's strength.
- Weigh each harness's remaining quota.
- Record the routing in the inventory.

## 7. Drive other harnesses through a supported door

Prefer a supported external door via skill `agent-bus`: ACP (for example `cursor-agent acp`, `agy acp`), a headless CLI (for example `cursor-agent -p --trust --workspace ...`), or a cloud agent API. Install or debug agent-bus when that door is missing.

Verify auth with `about` / `models` (or the catalog equivalent). A `status` command alone can mislead — a CLI may report installed after login has expired.

Do not type into existing desktop chat windows or harness state databases without explicit approval. Agent-bus worst-case and live-database rules still apply.

Give each driven agent its own worktree (skill `git-worktrees`). Register long-running or quota-limited sessions with agent-bus (`quota-resume`, or the current catalog equivalent) so a later run can continue them when the window reopens.

## 8. Execute

One tracked task per outcome. Work on local branches; push only under always-push or explicit approval. Design before building large ideas from note apps or sibling plans. Surface decisions on the held-for-user list. Do not invent a yes.

## 9. Report when the user returns

One concise summary:

- What resumed, what finished, and what was corrected (the transcript said interrupted; the repo showed it was done)
- The held-for-user decisions list
- Blockers (logins, expired CLI auth, disk space, missing tools)

## Related

- Skill `agent-bus` — external doors, auth, no live state-database writes without a yes
- Skill `rules-supply-chain-guard` / `sync-agent-rules` / `onboard-agent-rules`
- Skill `always-push-repos` and `general/end-of-run.md`
- Skill `routine-ledger` — failed routines and gap timestamps
- Skill `git-worktrees` — one worktree per driven agent
- Overlay overnight-sleep (or similar) when that rule is loaded
