# Bootstrap agent skills (this repo)

**One-stop for this repository.** Illustrated architecture: https://docs.devcentr.org/tools/agent-rules/harness-neutral/

Deep narrative (taxonomy, dual on-ramps, worked examples) may also live in general-knowledge — do not copy long bodies here:

- [Vibe coding bootstrap](https://docs.devcentr.org/general-knowledge/latest/explanation/infrastructure/vibe-coding-bootstrap.html) (explanation)

If docs are not published yet locally: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/agent-rules/pages/…`.

## Contract (agent-rules)

| Path | Role |
|------|------|
| `skills/<name>/SKILL.md` (+ siblings) | Canonical curriculum — **not** part of `MAIN.md` / `user.md` assembly |
| `$SKILLS_DISCOVERY_ROOT/<name>/` | Harness discovery path when installed (from `$CODE_ROOT/harness.md`) |
| `user.md` / always-on slot | At most a **one-line** pointer |
| `general/documentation.md` | Audience/POV gate + titles + thin News/blog tips (Nieman scene checklist) |
| `$CODE_ROOT/harness.md` | Machine-local: harness name, discovery root, install method |

Skills are for **heavy curricula** split **one skill per job** (e.g. `writing-news`, `writing-blog` — not a router skill). Keep short always-on tips in `general/documentation.md`. Inventory: `skills/CATALOG.md`.

## On-ramp A — configure yourself

1. Run **`agent-rules bootstrap`** first (zero-token deterministic init from `dev-centr/agent-rules-manager`) to create missing `$CODE_ROOT/harness.md` (`## Shared` + explicit `## Harness: <slug>` + `SIGNED_OFF_BY = pending`), `machine.md`, `always-push-repos.json5`, `AgentWorkspace/` dirs, and `AGENT-BOOTSTRAP.md`. Catalog: [`general/machine-files-catalog.md`](../general/machine-files-catalog.md).
2. Run skill **`harness-setup`** to probe live harness capabilities and sign off only this harness's `## Harness: <slug>` block (`SIGNED_OFF_BY = <slug> (YYYY-MM-DD)`). Do not install Git AI during setup. Record `GIT_AI_STATUS` in machine-local inventory. Speak about Git AI only when skill **`code-provenance`** says a published release is a superior replacement for the house checkpoints.
3. Install [**hive-watch**](https://github.com/dev-centr/hive-watch) — release installer or hive clone; tray + `hived` daemon; run once; enable start at login. Skill **`hive-watch`**. Agents read `machine.md` + `hive-watch.status.json` instead of fetching remotes every chat. Pairs with [**agent-rules-manager**](https://github.com/dev-centr/agent-rules-manager) (`agent-rules`) for agent-rules compose, bootstrap, and sync. Detail: `general/hive-watch.md`.
4. Create `skills/<skill-name>/` with `SKILL.md` (`name` + trigger-word `description` — skill `write-a-skill`) and progressive-disclosure siblings.
5. Install into `$SKILLS_DISCOVERY_ROOT` per `SKILLS_INSTALL` in `$harness.md` (junction, copy, or harness-native — **record method in harness.md, not in templates**).
6. Optional: one AI-ops line in `user.md` naming the skill.
7. New agent chat → verify discovery (or direct read from `$AGENT_RULES_PATH/skills/<name>/`).

## On-ramp B — drop this into a permissive agent

Paste (and read [`INSTALL-AGENT.md`](../INSTALL-AGENT.md), or run `agent-rules install-prompt`):

```text
Follow INSTALL-AGENT.md and skills/BOOTSTRAP.md in this agent-rules clone.
Detect session permissions first (Mode 1 Direct FS, Mode 2 `agent-rules mount`, Mode 3 `agent-rules bundle -json` / UTCP / Streamable HTTP MCP).
Run `agent-rules bootstrap` first (zero-token deterministic init of harness.md, machine.md, always-push-repos.json5, AgentWorkspace dirs, and AGENT-BOOTSTRAP.md; see general/machine-files-catalog.md).
Run skill harness-setup to probe live capabilities and sign off only this harness's `## Harness: <slug>` block (extrapolate native rule filenames; never overwrite user rules without inspect/diff/backup; halt with AGENT-RULES-INCOMPATIBLE if the harness cannot load/persist rules). Do not install Git AI. Stay quiet about a missing install. Skill code-provenance says when a published release is worth mentioning.
Install hive-watch (dev-centr/hive-watch); run once; schedule daily fetch.
Install agent skills under skills/<name>/ per harness.md.
YAML description = trigger words (skill write-a-skill), not a lay blurb.
Do not paste skill bodies into always-on rules — thin pointer only.
Read docs.devcentr.org/tools/agent-rules/harness-neutral/ for architecture.
```

Attach source notes or an export. Same end state as on-ramp A.

## House writing split

- **Audience/POV + titles / stance / Nieman anti-terse** → `general/documentation.md` (loaded when drafting docs).
- **News body** → skill `writing-news` (`skills/writing-news/`).
- **Blog body** → skill `writing-blog` (`skills/writing-blog/`).
- **Docs mojibake / SVG XML** → skill `fix-docs-encoding` (`skills/fix-docs-encoding/`).
- **DUB registry publish** → skill `publish-to-dub` (`skills/publish-to-dub/`).
- **Library publish vs local path** → skill `library-registry-choice` (`skills/library-registry-choice/`).
- **GitHub org / project bootstrap** → skill `bootstrap-org` (`skills/bootstrap-org/`).
- **Tag / ship a version** → skill `tag-release` (`skills/tag-release/`).
- **Release channel / nightly / beta / RC / GitHub Latest** → skill `release-channels` (`skills/release-channels/`).
- **Authoring a skill / `SKILL.md` / skill `description`** → skill `write-a-skill` (`skills/write-a-skill/`).
- **Ship an app** → skill `ship-app` (`skills/ship-app/`).
- **GUI Updates & Diagnostics (required for GUI apps)** → skill `gui-updates-and-diagnostics` (`skills/gui-updates-and-diagnostics/`).
- **App icon (required for every new app)** → skill `app-icon` (`skills/app-icon/`).
- **In-app changelog (required for end-user apps)** → skill `in-app-changelog` (`skills/in-app-changelog/`).
- **Antora / org docs hub** → skill `antora-org-site` (`skills/antora-org-site/`).
- **Update consumers / recursive fan-out (any lib)** → skill `update-consumers` (`skills/update-consumers/`).
- **Antora extension topics / pins** → skill `antora-extension-consumers` (`skills/antora-extension-consumers/`; specialization of `update-consumers`).
- **Public README** → skill `public-readme` (`skills/public-readme/`).
- **Draft a PR** → skill `draft-pr` (`skills/draft-pr/`).
- **Git commit** → skill `git-commit` (`skills/git-commit/`).
- **Push code** → skill `push-code` (`skills/push-code/`).
- **Owned changelog** → skill `owned-changelog` (`skills/owned-changelog/`).
- **Env names registry** → skill `env-names-registry` (`skills/env-names-registry/`).
- **Outdated code protocol** → skill `outdated-code-protocol` (`skills/outdated-code-protocol/`).
- **Issue reports** → skill `issue-reports` (`skills/issue-reports/`).
- **`.issues` record + push** → skill `issues-repo-record` (`skills/issues-repo-record/`) — prefer `gh --attach`; keep `images/` as backup.
- **Polyglot CI / release matrix** → skill `polyglot-ci`; named sets → skill `release-targets` (`common` / `desktop` / `lab`).
- **Harness setup / harness.md** → skill `harness-setup` (`skills/harness-setup/`).
- **Sync skills/rules on drift** → skill `sync-agent-rules` (`skills/sync-agent-rules/`).
- **Hive remotes / daily fetch** → skill `hive-watch` (`skills/hive-watch/`); tool [`dev-centr/hive-watch`](https://github.com/dev-centr/hive-watch).
- **Git worktrees / `.worktrees` placement** → skill `git-worktrees` (`skills/git-worktrees/`).
- One skill per job; descriptions must trigger on the matching task.

Portable skills upstream here; personal-only packs stay in your fork until PR.
