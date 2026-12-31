---
name: github-repo-access
description: >-
  Use when discovering GitHub repo permissions, viewerPermission, collaborator
  role, org member vs write access, can't push, user asks to push,
  push but no permission, branch protection blocks push, push vs PR routing, github role discovery,
  record github access to machine.md, or explaining why the agent opens a PR
  instead of pushing to main.
---

# GitHub repo access (discover + record + route)

Discover **this user's** GitHub identity and **effective repo access**, record it in **`$CODE_ROOT/machine.md`**, and route **direct push** vs **branch + PR** vs **fork PR** vs **blocked**.

Policy detail: `general/github-push-routing.md`.

## When to run

- Before an **authorized push** in a repo (skill `push-code` calls this when the user asked to push or deploy)
- Before **PR** when upstream write is missing (skill `draft-pr` pairs with this)
- User asks to **push** but access may not allow it
- First push/PR in a repo this session and cache is stale (>24h) or missing
- Harness setup on a new machine (optional identity probe)

## Step 1 — Auth + identity

```powershell
gh auth status
gh api user --jq '{login:.login}'
```

If not authenticated: stop, explain `gh auth login`, record nothing.

Resolve `GITHUB_USER` from `gh api user` (prefer over profile constant when they differ).

## Step 2 — Repo context

From the git remote of the repo being pushed:

```powershell
gh repo view --json nameWithOwner,isFork,parent,viewerPermission,defaultBranchRef `
  --jq '{repo:.nameWithOwner,fork:.isFork,parent:.parent.nameWithOwner,perm:.viewerPermission,default:.defaultBranchRef.name}'
```

If `gh repo view` fails (wrong remote, no access): treat as **blocked** with reason `auth_required` or `permission_denied`.

Optional branch protection (best-effort):

```powershell
$repo = "<owner>/<repo>"
$branch = "<default-branch>"
gh api "repos/$repo/branches/$branch/protection" 2>$null
```

If the API returns protection rules, set `default_branch_protected: true`. If 404, `false`.

## Step 3 — Routing decision

Use `viewerPermission` + fork + protection:

| Condition | Route | Agent action |
| --- | --- | --- |
| `ADMIN` / `MAINTAIN` / `WRITE`, not fork, default branch **not** protected | `direct_push` | Push current branch (incl. end-of-run) |
| `WRITE` (or above), default branch **protected** | `branch_pr` | Push **feature branch** only; open/update PR (`draft-pr`) — never push to protected default |
| `READ` / `TRIAGE` / missing perm, repo **is fork** | `fork_pr` | Push to **fork** remote; PR to parent |
| `READ` / `TRIAGE` / missing perm, **not** fork | `blocked` | Commit locally if asked; **do not push**; explain + offer fork/PR path or maintainer grant |
| User asks to **push** but route ≠ `direct_push` | (same as row) | **Refuse direct upstream push**; explain in plain language (see § Explain) |

Org **Member** role alone does not imply write — trust `viewerPermission` on the repo.

## Step 4 — Record in `$CODE_ROOT/machine.md` (idempotent upsert)

**Preferred (zero-token, UTF-8 safe, strictly idempotent):** when `agent-rules` (`dev-centr/agent-rules-manager`) is installed, run:

```text
agent-rules machine record-access --repo <owner>/<repo> --perm <PERM> --fork <true|false> --default <branch> --protected <true|false> --route <route> --identity <login> --checked <ISO-date>
```

If `agent-rules` is unavailable, upsert into the **single canonical** delimited block (do not commit this file):

```markdown
<!-- github-access:begin -->
Last checked: 2026-09-01T12:00:00-05:00
Identity: <login> (counter: 1)

| Repo | Perm | Fork | Default | Protected | Route | Checked |
| --- | --- | --- | --- | --- | --- | --- |
| dev-centr/agent-rules | WRITE | false | main | true | branch_pr | 2026-09-01 |
<!-- github-access:end -->
```

Rules:

- **One canonical block only:** NEVER invent scoped variants such as `<!-- github-access:<topic>:begin -->`.
- **Upsert by `<owner>/<repo>` (case-insensitive):** update the existing row in place rather than appending a duplicate row; bump `(counter: N)` on the single `Identity:` line.
- **No PowerShell regex rewrites:** NEVER mutate `machine.md` with PowerShell 5.1 `[regex]::Replace`, `Get-Content`, `Set-Content`, or `>` (causes splice corruption and UTF-8 mojibake). Always use `agent-rules machine record-access` or a clean UTF-8 (no BOM) file-edit tool with a unique anchor.
- **Repair drift:** run `agent-rules machine sanitize` to collapse duplicate blocks/rows and fix mojibake deterministically.
- Never store tokens or secret env values.
- If probe failed, upsert a row with `Route: blocked` and `Notes: <reason>`.

Pattern copied from hive-watch stamp in `machine.example.md`.

## Step 5 — Return to caller

Return JSON-shaped summary for push/PR skills:

```text
route: branch_pr | direct_push | fork_pr | blocked
repo: owner/name
permission: WRITE
reason: default branch protected
user_message: <one sentence for the user if route blocks their push request>
```

## Explain (when push is blocked)

When the user (or a teammate's instruction relayed through them) asked to **push** but route is not `direct_push`:

1. State **what GitHub reports** for this account on this repo (`viewerPermission`, protection, fork).
2. State **what the agent will do instead** (PR, push to fork, etc.) and **why** — access facts, not org politics.
3. If the user believes they should have access, ask them to **screenshot or paste** the agent's explanation (or `gh repo view --json viewerPermission`) and share with whoever told them to push — often a **policy or role** fix, not an agent override.
4. Do **not** force-push, bypass protection, or push to upstream without write.

When a push **was requested**, `general/end-of-run.md` **defers** to this skill when route ≠ `direct_push` — use PR path instead of failing silently. End-of-run itself does not push.

## Related

- `general/github-push-routing.md` — portable policy
- `general/end-of-run.md` — exceptions
- Skills `push-code`, `draft-pr`, `record-rule`
- `hive-layout` — fork detection (complements, does not replace permission probe)
