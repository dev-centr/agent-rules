---
name: git-commit
description: >-
  Use when creating a git commit, writing a commit message, git commit,
  committing staged or unstaged changes, when the user asks to commit, or when
  end-of-run / push-code needs a dirty tree committed.
---

# Git commit

Create a commit when the user asked, **or** when `general/end-of-run.md` requires closing out a dirty tree at the end of an agent run. Default close-out is **local-only**, except for always-push repos. If the repo is an owned `agent-rules` clone, an owned `.issues` (`$ISSUES_REPO`) repo, or otherwise always-push (skill `always-push-repos`), commit and then continue with skill `push-code` in the **same run**. Do not ask for approval to push those repos. For every other repo, do not push unless the user asked (skill `push-code`). In solo owned repos, stack on the same feature branch (or an open PR branch) instead of starting a new one each turn. If unclear whether a mid-run snapshot should be committed, ask first.

**Exception:** owned `.issues` (`$ISSUES_REPO`) is an always-push repo whenever used (skill `always-push-repos` and skill `issues-repo-record`) — commit and continue with skill `push-code` in the same run without a separate ask.

## Provenance before committing

Load skill `code-provenance` before the first agent edit, not only at commit time.
Use native Git AI hooks when they are already installed and verified; otherwise
the house `agent-v1` checkpoints or the harness's own attribution trail are
enough. After committing, inspect notes/stats when Git AI is actually installed.
A missing install is not a reply topic — skill `code-provenance` ("Stay quiet"
and "When to speak"). Preserve existing author,
signing and Co-authored-by rules. Do not add a Co-authored-by trailer for a
model, and do not invent an email so a harness shows up on the contributors
graph. Optional model/harness trailers are owned-repo
only and must come from attribution data, never a manually remembered model list.
Do not use HEAD stats as the staged commit's provenance or automatically amend
signed commits. Notes may auto-sync on push: check the skill's upstream/privacy
policy before pushing; a local commit does not authorize notes publication.

## Safety

- NEVER update git config
- NEVER run destructive/irreversible commands (`push --force`, hard reset, etc.) unless the user explicitly asked
- NEVER skip hooks (`--no-verify`, `--no-gpg-sign`, etc.) unless the user explicitly asked
- If the encoding guard rejects the commit (mojibake), repair with `node $AGENT_RULES_PATH/tools/encoding-guard/check-mojibake.mjs --fix <paths>`, re-stage, and commit again. Never bypass it with `--no-verify` or `ENCODING_GUARD=0`.
- NEVER force-push to main/master; warn if they request it
- Avoid `git commit --amend`. Amend only when **all** of: they asked (or a hook auto-modified files from a commit you just created), HEAD was created by you this conversation (`git log -1 --format='%an %ae'`), and the commit has **not** been pushed
- If commit **failed** or was **rejected** by a hook: fix and make a **new** commit — do not amend
- If already pushed: NEVER amend unless they explicitly ask (requires force push)
- Do not commit secrets (`.env`, `credentials.json`, real keys)
- Never `git` commands with `-i` (no interactive add/rebase)
- Do not add extra exploratory commands beyond the git sequence below
- Empty tree: do not create an empty commit

## Sequence

Run in parallel:

- `git status`
- `git diff` (staged and unstaged)
- `git log` (recent messages — match this repo’s style)

Then:

1. Draft 1–2 sentences on **why**, not a file list. Match this repo’s tense/prefix style. `add` = new feature, `update` = enhancement, `fix` = bug fix.
2. Stage relevant files (not secrets).
   - Encoding check: the machine-wide pre-commit hook runs it (`tools/encoding-guard`). If hooks are not installed on this machine, run `node $AGENT_RULES_PATH/tools/encoding-guard/check-mojibake.mjs --staged`; on failure `--fix` the listed files and re-stage (rule: `general/text-encoding.md`). A hook rejection is not a reason for `--no-verify`.
3. Commit with a here-string (correct formatting; no interactive editors).
4. `git status` to verify.

PowerShell:

```powershell
git commit -m @"
Commit message here.

"@
```

Windows PowerShell 5.1: pass the message with `-m` as above, or with `-F <file>` written by .NET `UTF8Encoding($false)`. Never pipe it into `git commit -F -`: 5.1 encodes pipeline input to native commands with `$OutputEncoding` (US-ASCII by default), so every non-ASCII character becomes `?`. Write files only with `UTF8Encoding($false)`; 5.1 `Set-Content` / `Out-File` / `>` write ANSI or UTF-16, and `-Encoding UTF8` adds a BOM (`general/text-encoding.md`).

POSIX bash:

```bash
git commit -m "$(cat <<'EOF'
Commit message here.

EOF
)"
```

If the repo is always-push (owned `agent-rules`, owned `.issues` / `$ISSUES_REPO`, or `.agent-push-policy.json5`), continue with skill `push-code` in the same run. Do not ask for approval. For every other repo, do not push unless they asked.
