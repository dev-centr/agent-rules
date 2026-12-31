---
name: sync-agent-rules
description: >-
  Use when skills or rules drift from the shared reference, installed skills
  are missing/stale, catalog vs discovery mismatch, broken skill junction,
  agent-rules behind origin, AGENT_RULES_SYNCED_SHA / AGENT_RULES_SYNCED_LABEL
  mismatch, skills-set releases / releases/latest check, syncing local skills
  or harness install, new machine catch-up, or pre-pull
  rules-supply-chain-guard (HEAD..@{u}).
---

# Sync agent rules and skills

Keep **this machine’s** install aligned with the **shared reference** clone. Do not wait for the user to ask once drift is visible.

## Version model (dual strategy)

| Layer | What | Role |
| --- | --- | --- |
| **Authoritative** | git **SHA** of `$AGENT_RULES_PATH` | Exact drift detection, untagged-commit catch, and `rules-supply-chain-guard` diff (`HEAD..@{u}`) |
| **Consumer milestone** | Immutable annotated git tag `skills-set/YYYY.MM.DD` (optional `.N` same day) + **GitHub Release** | Readable set version (`AGENT_RULES_SYNCED_LABEL`), release notes, compare links, Atom feed, and 1-call `releases/latest` check |
| **Not used** | Per-skill SemVer or in-file version headers in `user.md` | Avoids bump-commit noise and fork merge conflicts |

After a successful sync, stamp SHA, label (nearest `skills-set/*` on `HEAD`, if any), and date in machine-local `$CODE_ROOT/harness.md`.

### Cutting a `skills-set/*` tag (auto-publishes GitHub Release)

On `$AGENT_RULES_PATH` after a meaningful skills/rules-set change lands on the default branch (batch related same-day edits before tagging so each GitHub Release represents a real consumer milestone; use `.1`, `.2`, … only for genuine same-day follow-ups):

1. Choose label: `skills-set/YYYY.MM.DD` (UTC or local ship date). If that tag exists, use `skills-set/YYYY.MM.DD.1`, `.2`, …
2. Annotated tag on the release commit, then push that tag:

```powershell
git tag -a skills-set/YYYY.MM.DD -m "Skills/rules set YYYY.MM.DD"
git push origin skills-set/YYYY.MM.DD
```

Pushing `skills-set/*` automatically triggers `.github/workflows/skills-set-release.yml`, which runs `scripts/publish-skills-set-release.mjs` to publish the GitHub Release (no manual `gh release create` needed). Use `node scripts/publish-skills-set-release.mjs --tag <tag> --dry-run` to preview notes or recover/backfill if a workflow run was skipped.

Do not move existing `skills-set/*` tags. SHA remains source of truth if a machine has not fetched tags yet.

## Consumer updatedness check (zero / one turn)

- **Live clones (routine session start — 0 extra turns, 0 API calls):** compare local `HEAD` to `AGENT_RULES_SYNCED_SHA` in `$HARNESS` and read `$CODE_ROOT/hive-watch.status.json`. During sync, `git fetch --tags` already retrieves `skills-set/*` tags in the same single fetch.
- **Non-clone, fork, or pasted-preamble consumers (1 call on demand):**

```powershell
# Zero GitHub API rate-limit cost (HTTP 302 Location ends in .../releases/tag/skills-set/YYYY.MM.DD)
curl.exe -fsSI https://github.com/dev-centr/agent-rules/releases/latest

# Forge-neutral git alternative (no local clone needed)
git ls-remote --tags --sort=-v:refname https://github.com/dev-centr/agent-rules.git "refs/tags/skills-set/*"

# Rich metadata + release notes (uses gh auth)
gh release view --repo dev-centr/agent-rules --json tagName,name,publishedAt,url
```

Humans can also subscribe via GitHub **Watch → Custom → Releases** or `/releases.atom`. Still run `rules-supply-chain-guard` before applying updates.

## Shared reference

| Role | Path |
| --- | --- |
| Canonical skills + portable/org templates | `$AGENT_RULES_PATH` (usually `$CODE_ROOT/github.com/dev-centr/agent-rules`) |
| Personal overlay (optional) | fork under `$CODE_ROOT/.../<you>/.forks/agent-rules` — profiles / personal tweaks / personal-only skills; **not** a HEAD-parity mirror of the template |
| Discovery install | **This harness's** `$SKILLS_DISCOVERY_ROOT` from `$CODE_ROOT/harness.md` (its own harness section) |
| Machine-local IDE overlay | **This harness's** `$LOCAL_RULES_DIR` from `$harness.md` |
| Always-on paste slot | **This harness's** `$ALWAYS_ON_RULES` from `$harness.md` |
| Last successful sync | **Per-harness** `AGENT_RULES_SYNCED_SHA`, `AGENT_RULES_SYNCED_LABEL`, `AGENT_RULES_SYNCED_AT` in `$harness.md` |

If `$CODE_ROOT/harness.md` is missing (or lacks a section for the currently running harness), run skill **`harness-setup`** first, then continue here.

**Canonical-first, harness-isolated rule:**
- Never author a shared/team skill directly inside a harness's private skills folder. Create or edit the canonical folder under `$AGENT_RULES_PATH/skills/<name>/` and register it in `skills/CATALOG.md`.
- **Each harness maintains only its own skills, rules, and sync stamp.** Do **not** depend on, import from, or edit another harness's files (for example, Antigravity must not read from or edit `~/.cursor/`, and Cursor must not touch `~/.gemini/` or `~/.claude/`). When another harness next runs, it compares `$AGENT_RULES_PATH` `HEAD` against **its own** sync stamp in `$harness.md` and updates its own files autonomously.
- If a harness struggles to follow multi-hop references to canonical files, generate thin one-level shim skills/rules inside **this harness's** own directory pointing at the canonical files rather than crossing into another harness's directory.

## When (mandatory)

Run this skill **before** relying on installed skills, and whenever any of these appear:

- Catalog skill missing from `$SKILLS_DISCOVERY_ROOT`
- Discovery entry points at the wrong path, a dead target, or a deprecated skill
- `$AGENT_RULES_PATH` is **behind** its upstream (authoritative for skills + shared policy)
- `HEAD` of `$AGENT_RULES_PATH` ≠ `AGENT_RULES_SYNCED_SHA` in `$harness.md` (missing stamp counts as drift)
- Always-on paste / `$LOCAL_RULES_DIR` still describes an old skill set or omits this sync obligation
- Personal overlay fork used as a compose/paste source is behind *its* origin (refresh deltas only)
- User says skills/rules feel out of date on this machine
- **You just committed, pulled, or pushed `$AGENT_RULES_PATH`** (your own commits move `HEAD` past the stamp and may add uninstalled catalog skills) - sync before ending the run

**Always sync when local is out of date** - do not ask first. Nothing updates the stamp automatically; hive-watch only fetches remotes.

**Hive git remotes:** skill **`hive-watch`** + `$CODE_ROOT/hive-watch.status.json` handle routine remote fetch. Do not conflate “repo behind origin” with skills install drift — run this skill for the latter; run hive-watch (or read its status file) for the former.

Autoupdate. Do not only report drift. Label mismatch alone is informational if SHA already matches.

**Not drift:** personal fork HEAD ≠ template HEAD. Layered geography keeps the personal repo as an overlay; do not rebase the overlay onto the template just to “catch up” unless the user asks.

## Sequence

### 1. Fetch shared trees

In `$AGENT_RULES_PATH` first (skills + shared templates). Also fetch the personal overlay fork when it supplies compose/paste inputs (`profiles/`, personal tweaks) — that refresh is **overlay currency**, not template parity:

1. `git fetch` (include tags: `git fetch --tags` or `git fetch origin tag skills-set/*` as needed). **Never** run a blind `git pull`.
2. **If the tracking branch is behind:** before any merge, rebase, reset, checkout, or `git pull`, load skill **`rules-supply-chain-guard`** and complete its review and presence check on `HEAD..@{u}` (`general/rules-supply-chain-guard.md`). If that skill aborts, stop here — do not apply the update and do not stamp `AGENT_RULES_SYNCED_SHA` to the incoming SHA.
3. Only after that review passes, and if the working tree is clean enough to fast-forward/rebase: pull or rebase onto upstream.
4. If local **owned** commits would be overwritten or the tree is dirty with unrelated WIP: stop, report, and ask — do not destroy work.

Do **not** force-push. Do **not** reset away uncommitted user edits. Do **not** merge the team template into the personal overlay unless the user requests that.

Record after fetch/pull:

- `REF_SHA=$(git -C $AGENT_RULES_PATH rev-parse HEAD)`
- `REF_LABEL` = newest `skills-set/*` tag that points at `HEAD`, else newest `skills-set/*` reachable from `HEAD` (`git describe --tags --match "skills-set/*" --exact-match` then fall back to `git describe --tags --match "skills-set/*" --abbrev=0`), else empty

### 2. Reconcile this harness's own skill discovery

When **this harness's** `SKILLS_DISCOVERY_ROOT` is set and `SKILLS_INSTALL` supports linking, copying, or shim generation:

1. Read `skills/CATALOG.md` — active team skills only (skipping any skill explicitly listed in this harness's `SKILLS_EXCLUDED` setting in `$harness.md`), plus any personal skills from the personal overlay repo when configured.
2. For each active skill: ensure **this harness's** `$SKILLS_DISCOVERY_ROOT/<name>/` exists and resolves directly to `$AGENT_RULES_PATH/skills/<name>/` (junction, symlink, copy, or thin shim — never pointing into another harness's discovery directory).
3. Remove or replace **broken** links and **deprecated** discovery entries (e.g. removed routers) inside **this harness's** discovery root only.
4. Leave **personal-only** packs that are not in the shared catalog (document them; do not delete without asking).
5. **Do not modify other harnesses' discovery roots, rules, or sync stamps.** Leave other harnesses' sections in `$harness.md` untouched so they detect drift and self-update on their next run.

When discovery is `none`: confirm this harness can read `$AGENT_RULES_PATH/skills/<name>/SKILL.md` directly; skip link repair.

### 2b. Check PATH integrity and auto-install rules/skills dependencies

Before declaring any dependency CLI (`git-ai`, `uv`, `node`, `pnpm`, `gh`, `hive-watch`, etc.) missing:

1. **Windows `PATH` truncation / corruption check (mandatory — skill `windows-path-safety`, `general/windows-path-safety.md`):** compare process `$env:Path` against Registry `Machine` + `User` `PATH` at session/conversation start (and before concluding any binary is missing). Windows Explorer and legacy process launchers can silently drop or truncate `User` `PATH` when `PATH` exceeds ~2,047 characters. Refresh `$env:Path` from Registry `Machine` + `User` when entries are dropped. Stay silent when the pathman shim dirs are already User `PATH` indices 0 and 1. Mention pathman only when that layout is missing. Record in `$harness.md` / `$machine.md`.
2. **Auto-install missing ungated dependencies** that the rules/skills system relies on:
   - **Encoding guard** (`tools/encoding-guard/install-global-hooks.mjs`): check `--status`; if not installed, install it machine-wide and re-verify.
   - **`uv`** (Python toolchain): install if missing after full-`PATH` refresh.
   - **`hive-watch`** (`dev-centr/hive-watch`): verify status/install per skill `hive-watch`; flag or install if absent.
3. **Git AI (`git-ai`):** do not install it from sync, and do not mention it in chat. Adoption waits on the maintainer.
   - On a workstation with guest repositories or forks, leave `git-ai` uninstalled while skill `git-ai-guest-repos` still gates on `#2399` and `#2485`.
   - Record `GIT_AI_STATUS = hold (git-ai#2399 and #2485 open; checked YYYY-MM-DD)` in `$HARNESS`. Do not tell the user, and do not offer an override.
   - Run the **When to speak** test in skill `code-provenance` only here (or in `harness-setup`). Alert once when a published release is a superior replacement for the house checkpoints, then set `GIT_AI_UPGRADE_ALERTED = <version> (YYYY-MM-DD)`. Install only after the maintainer asks.

### 3. Refresh local rule overlays (non-destructive)

1. Conditionalize reads on session permissions (`INSTALL-AGENT.md`): read `$AGENT_RULES_PATH` directly in Mode 1, `./.agent-rules/` in Mode 2, or `agent-rules bundle`/`read` in Mode 3.
2. Ensure `$LOCAL_RULES_DIR` (when set) has a short always-apply overlay that points at this skill and the sync obligation — machine paths only here, not in forkable templates.
3. Before modifying `$ALWAYS_ON_RULES` (or extrapolated `AGENTS.md`/`CLAUDE.md`/`GEMINI.md`), inspect existing on-disk rules (`agent-rules harnesses inspect <id>`) and preview a non-destructive diff (`agent-rules harnesses diff <id>`) so custom user rules outside `<!-- agent-rules:begin --> ... <!-- agent-rules:end -->` are never overwritten (`agent-rules harnesses apply <id> --yes`, or show the merged snippet to the user if restricted).
4. Never write hive drive letters into account-synced always-on rules.

### 4. Stamp and verify

1. Write into **this harness's** explicit `## Harness: <slug>` section of `$CODE_ROOT/harness.md` (machine-local only; shared machine-wide keys such as `WINDOWS_PATH_TRUNCATION` and `GIT_AI_STATUS` live under `## Shared (all harnesses on this machine)` — never leave an unlabeled top block or silently inherit another harness's block; shared multi-harness blocks require `HARNESS_NAMES` + per-harness `SIGNED_OFF_BY`):

```text
SIGNED_OFF_BY = <slug> (<ISO-8601 date>)
AGENT_RULES_SYNCED_SHA = <REF_SHA>
AGENT_RULES_SYNCED_LABEL = <REF_LABEL or empty>
AGENT_RULES_SYNCED_AT = <ISO-8601 date>
```

2. Spot-check: a newly required catalog skill is discoverable or directly readable.
3. Briefly report what was updated (fetch/pull, links fixed, rules refreshed, SHA + label stamp).

## Do not

- Paste skill bodies into always-on rules
- Commit `$CODE_ROOT/harness.md` or `$CODE_ROOT/machine.md`
- SemVer individual skill folders
- Move or rewrite existing `skills-set/*` tags
- Treat a dirty personal experiment under discovery as “drift” to wipe without asking
- Skip this skill after noticing drift “to save time”
- Poll the GitHub Releases API at every session start on a live clone (burns turns and hits rate limits; local SHA + `hive-watch` is authoritative)

## Related

- First-time probe → skill `harness-setup`
- Pre-pull / pre-apply security review → skill `rules-supply-chain-guard` (`general/rules-supply-chain-guard.md`)
- Persist a new preference → skill `record-rule`
- Product app version tags → skill `tag-release` (different axis from `skills-set/*`)
- Detail / always-on pointer → `general/rules-skills-sync.md`
