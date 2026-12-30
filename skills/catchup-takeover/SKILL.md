---
name: catchup-takeover
description: >-
  Use when catching up after a quota reset, quota outage, downtime, user
  absence, or a harness takeover; "pick every bot up", "catchup protocol",
  resume interrupted agents, take over Cursor chats, drive another harness,
  ACP, mid-task threads, outstanding desktop work, note-app ideas, Notepad
  autosave, sibling agents, handoff after sleep, or after a failed routine
  during a quota window.
---

# Catchup and takeover

When this harness takes over after a quota outage, downtime, user absence, or a handoff, follow this protocol. The user may be away or asleep. Detail: `general/catchup-takeover.md`.

## Boundaries

- Honor an overlay overnight-sleep (or similar absence) rule when it is loaded.
- Local-first close-out; push only when asked or when the repo is always-push (skill `always-push-repos`).
- Do not publish, create repositories, send external messages, or delete user work without approval. Put those items on a **held-for-user** list.

## Checklist

1. **Refresh rules first.** Onboard (skill `onboard-agent-rules`) and record this chat's loaded SHA. `git fetch`, then skill `rules-supply-chain-guard` before any pull or apply. Sync skills (skill `sync-agent-rules`): hash-diff, keep UTF-8, note catalog and box copy locations. Update only catalogs this harness may touch; record the rest for later self-sync.
2. **Find the gap window.** Last quota reset, outage, or failed-routine timestamp (skill `routine-ledger`), plus last activity. Search that window, not all history.
3. **Inventory local state, read-only**, to the agent scratch path (skill `agent-temp`). Cover `$CODE_ROOT` repos and worktrees (dirty, ahead/behind, no remote, unmerged pushed branches; always-push first); other harness histories from the harness registry (examples: Cursor `state.vscdb` / `agent-transcripts`, Antigravity `brain` markdown); note-app autosaves (for example Notepad `TabState` `*.bin`, UTF-16LE). Do not write into those stores or into a repo.
4. **Attribute commits** to sibling agents or harnesses before treating them as orphaned work.
5. **Classify sibling agents** (finished / interrupted / waiting-on-user / idle). Verify against repo state (`git log`, `git status`, remotes, current names and paths) before re-dispatching — transcripts can look interrupted after the work landed. Tell resumed agents to check existing changes first. Resume only interrupted work that is not waiting on a user decision.
6. **Route.** Owner agent for its area first. Heavy local IDE coding and compile loops to an authenticated, in-budget IDE harness. Research, coordination, docs, GitHub operations, and specs to the orchestrator when that is its strength. Weigh quota. Record routing in the inventory.
7. **Drive other harnesses** only through a supported door (skill `agent-bus`): ACP, headless CLI, or a cloud agent API. Verify auth with `about` / `models`, not `status` alone. Do not type into existing desktop chats or state databases without explicit approval. One worktree per driven agent (skill `git-worktrees`). Register long-running or quota-limited sessions with agent-bus (`quota-resume` or the catalog equivalent).
8. **Execute.** One tracked task per outcome, local branches, design-before-build for large ideas, decisions on the held-for-user list.
9. **Report** one concise summary when the user returns: what resumed, what finished, what was corrected, the held-for-user list, and blockers (logins, disk space).
