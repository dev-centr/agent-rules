# GitHub push routing (permissions)

<!---
Portable policy: direct push vs branch+PR vs fork PR vs blocked.
Discovery + cache: skill `github-repo-access`; machine cache in `$CODE_ROOT/machine.md`.
--->

## Rule

Before **push** (only when the user asked to push or deploy — `general/end-of-run.md` is commit-only by default), the agent probes **this user's effective access** on the target repo and follows the route — even when the user or a teammate asked to push.

Load skill **`github-repo-access`** when push or PR is in scope.

## Why (when asked)

GitHub permissions are per **account**, not per chat instruction. A senior developer with **write** or **admin** on a repo can push directly; a **member** with **read** or a **protected default branch** cannot — the agent routes to a **PR** (or fork PR) so work still lands on the remote without pretending access exists.

Cached facts live in **`$CODE_ROOT/machine.md`** inside the **single canonical** `<!-- github-access:begin --> ... <!-- github-access:end -->` block (never scoped variants) so the agent does not re-probe every message. Update rows idempotently via `agent-rules machine record-access` (or UTF-8 no-BOM upsert — never PowerShell 5.1 regex/Set-Content rewrites); repair drift with `agent-rules machine sanitize`.

## Routes

| Route | When | Agent behavior |
| --- | --- | --- |
| `direct_push` | Write+ on unprotected default, or write on current branch policy | `git push` as today |
| `branch_pr` | Write+ but default branch protected | Push feature branch; `draft-pr` |
| `fork_pr` | Read/triage on upstream; local clone is a fork | Push fork; PR to parent |
| `blocked` | No write on upstream; not a fork | Commit locally if asked; explain; no push |

## Push requested but blocked

When the user asks to **push** (or repeats a teammate's push instruction) but route is not `direct_push`:

1. State the **access fact** (permission level, protection, fork).
2. Say what you **will** do (open PR, push fork branch).
3. Suggest they **share this text or a screenshot** with whoever told them to push — often missing **write** role, wrong remote, or branch protection — not something to override in the agent.

Do not treat standing end-of-run **commit** authorization (`general/end-of-run.md`) as permission to push, or as permission to bypass GitHub when a push *was* requested.

## Exceptions

- User explicitly said **not** to push — always honor.
- Secrets in tree — never push (`push-code` safety).
- `gh` not installed or not authenticated — stop and report; do not guess permissions.

## Related

- Skill `github-repo-access`
- Skill `push-code` — probes before step 4 push
- Skill `draft-pr` — when route is `branch_pr` or `fork_pr`
- `general/end-of-run.md` — local-first commit; permission-aware when a push is requested
- `machine.example.md` — cache block template
