# Rules and skills — sync on drift

<!---
Always-on obligation: keep local skill discovery and rule overlays aligned with
the shared agent-rules reference so every machine stays current.
--->

## Rule

When **this harness's** local skills, rule overlays, or rules/skills dependencies **drift** from the shared reference (`$AGENT_RULES_PATH`), the agent **must** run skill **`sync-agent-rules`** and **apply** updates (fetch the reference, run skill **`rules-supply-chain-guard`** before any pull or apply, repair **this harness's** discovery installs directly from canonical repos, verify `PATH` integrity and auto-install missing rules/skills dependencies, refresh **this harness's** `$LOCAL_RULES_DIR` / always-on pointers, and stamp **this harness's** SHA + label in `$HARNESS`). Do not only diagnose.

**Always sync when local is out of date - no asking, no deferring.** Check at session start (before relying on skills) and again after you commit to, pull, or push `$AGENT_RULES_PATH` yourself: your own commits move `HEAD` past this harness's `AGENT_RULES_SYNCED_SHA` and may add catalog skills that are not yet installed. Nothing else updates the stamp automatically.

**Before any pull or apply** of `$AGENT_RULES_PATH`, an org `agent-rules` overlay, or a personal `agent-rules` repo: run skill **`rules-supply-chain-guard`**. `git fetch` first (never a blind `git pull`). Inspect `HEAD..@{u}`, scan for malicious changes, and confirm the guard rule, skill, and mandatory pointers are still present and unweakened in the incoming ref. If the review fails, abort, keep local rules pinned at the last known-good SHA, and wait for explicit human approval. An agent must never delete, rename, or weaken this guard. Detail: `general/rules-supply-chain-guard.md`.

**Canonical-first, harness-isolated:** never author a shared skill directly inside a harness's private skills directory. Add it under `$AGENT_RULES_PATH/skills/<name>/` and register it in `skills/CATALOG.md`. Each harness owns **only its own** discovery directory, local rules/shims, and sync stamp in `$HARNESS` — never depend on or edit another harness's rules or skills files. Other harnesses on the same workstation detect drift against their own sync stamps and update themselves when they next run.

**Dependencies & Windows `PATH` check:** before reporting a dependency CLI (`git-ai`, `uv`, `hive-watch`, etc.) missing on Windows, compare process `PATH` against Registry `Machine` + `User` `PATH` to catch Explorer `PATH`-length truncation (`general/windows.md`). Auto-install missing ungated dependencies (`encoding-guard`, `uv`, etc.). Do not install `git-ai` from sync and do not mention it in chat. Record a `#2399` / `#2485` hold in `$HARNESS`. The only chat alert is the superiority test in skill `code-provenance`.

## Version model (dual strategy)

| Layer | What | Role |
| --- | --- | --- |
| **Authoritative (exact, forge-neutral)** | git **SHA** of `$AGENT_RULES_PATH` | Drift detection (`AGENT_RULES_SYNCED_SHA`) and supply-chain guard (`HEAD..@{u}`) |
| **Consumer milestone (human + API)** | Immutable git tag `skills-set/YYYY.MM.DD` (optional `.N` same day), **automatically published as a GitHub Release** (`.github/workflows/skills-set-release.yml`) | Readable set version (`AGENT_RULES_SYNCED_LABEL`), release notes, compare links, Atom feed, and 1-call `releases/latest` check |
| **Avoid** | Per-skill SemVer, or hand-bumped version headers inside `user.md` / rule files | Avoids bump-commit noise, bot PR churn, and merge conflicts in personal forks |

After a successful sync, record in machine-local `$CODE_ROOT/harness.md`:

```text
AGENT_RULES_SYNCED_SHA = <sha>
AGENT_RULES_SYNCED_LABEL = <skills-set/YYYY.MM.DD or empty>
AGENT_RULES_SYNCED_AT = <ISO-8601 date>
```

Cut `skills-set/*` annotated tags on meaningful set milestones (skill `sync-agent-rules`); pushing the tag publishes the matching GitHub Release automatically.

## Checking updatedness without burning turns

- **Live clones (routine session start — 0 extra turns, 0 GitHub API calls):** compare local `HEAD` to `AGENT_RULES_SYNCED_SHA` in `$HARNESS` and read `$CODE_ROOT/hive-watch.status.json` (`hive-watch` handles scheduled remote fetches). Do **not** poll the GitHub Releases API at every session start.
- **Live clones (during `sync-agent-rules` — 0 extra turns):** `git fetch --tags` already pulls `skills-set/*` tags in the same fetch.
- **Non-clone, fork, or pasted-preamble consumers (on demand — 1 call):**
  - **Zero-rate-limit HTTP HEAD redirect:** `curl -fsSI https://github.com/dev-centr/agent-rules/releases/latest` (`Location:` ends in `.../releases/tag/skills-set/YYYY.MM.DD`).
  - **Forge-neutral git (no clone):** `git ls-remote --tags --sort=-v:refname https://github.com/dev-centr/agent-rules.git 'refs/tags/skills-set/*'`.
  - **GitHub CLI (includes release notes/date):** `gh release view --repo dev-centr/agent-rules --json tagName,name,publishedAt,url`.
  - **Human subscribers:** GitHub **Watch → Custom → Releases** or `/releases.atom`.

Always run skill **`rules-supply-chain-guard`** before applying any incoming update.

## What counts as drift

- Active catalog skill missing from `$SKILLS_DISCOVERY_ROOT` (when discovery is used)
- Broken or wrong-target skill link/copy
- Deprecated skill still installed under discovery
- `$AGENT_RULES_PATH` **behind** its upstream (skills + shared policy live here)
- `HEAD` of `$AGENT_RULES_PATH` ≠ `AGENT_RULES_SYNCED_SHA` (or stamp missing)
- Always-on / local IDE rules missing the sync-on-drift obligation or pointing at removed skills
- Personal **overlay** fork used as a compose/paste source is behind *its* origin (refresh overlays only — **not** a requirement that personal HEAD equal template HEAD)

Label mismatch with a matching SHA is informational only. Layered model: personal fork is deltas; do not treat rebase parity with the team template as sync success.

## What stays machine-local

- `$CODE_ROOT/harness.md`, `$CODE_ROOT/machine.md` (including the sync stamp)
- Hive paths in `$LOCAL_RULES_DIR` only — never in account-synced always-on paste

## Related

- Skill `sync-agent-rules`
- Skill `rules-supply-chain-guard` (mandatory before pull/apply) — `general/rules-supply-chain-guard.md`
- Skill `harness-setup` (first probe / missing `harness.md`)
- `skills/CATALOG.md`, `skills/BOOTSTRAP.md`
- `general/harness-boundary.md`
