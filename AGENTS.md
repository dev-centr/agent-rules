# Dev-Centr org agent notes
<!-- Org-layer preamble for dev-centr org work. Paste into always-on rules **after** personal portable rules, or compose via agent-rules-manager. -->

## Constants (fill before paste)

- `CODE_ROOT` — your code hive (see `profiles/*.md` in your fork)
- `AGENT_RULES_PATH` — shared tree: `$CODE_ROOT/github.com/dev-centr/agent-rules` (clone/fetch this repo; do not submodule it). Satellite orgs add overlay `$CODE_ROOT/github.com/{org}/agent-rules/AGENTS.md` only.
- `ORG` — `dev-centr`
- `ISSUES_REPO` — path to your `.issues` workflow repo when used (often personal; see profile)
- `MACHINE` — `$CODE_ROOT/machine.md` (machine rules — this user's workstation; never commit)
- `PROJECT_MANAGEMENT` - `github-projects` (team tasks; skill `human-task-list`; Linear planned)
- `PROJECT_MANAGEMENT_URL` - `https://github.com/orgs/dev-centr/projects` (org projects index until the main roadmap board is pinned)
- `HARNESS` — `$CODE_ROOT/harness.md` (harness rules — discovery + behaviors; never commit)

## Layering (do not conflate)

| Layer | Files in this repo | When it applies |
| --- | --- | --- |
| Portable | `user.md` + `general/*` + your `profiles/*.md` | All coding work, including someone who uses this repo as their own template |
| **Org** | **`AGENTS.md`** + `agents/*` + org `skills/*` | Any `dev-centr` org repo. One org. A satellite org has its own thin `AGENTS.md` |
| House | No file yet. Conditional section in `general/creator.md`, adopted per org | Orgs this hive initialized, and only where that org's overlay says so. Not the personal fork, and not the portable paste |
| Product | `devcentr-agent-rules` (separate repo) | Dev-Centr app acting **for** the user |
| Project | `<repo>/AGENTS.md` | That repository only |

Machine rules → `MACHINE`. Harness rules → `HARNESS`. Project facts → repo `AGENTS.md` + docs. Editorial policy → `agents/editorial/` (site `STYLE.adoc` = thin pointer only, if present).

## Precedence (org work — explicit)

Harnesses **do not** automatically rank rule layers. When working in any **`dev-centr/*`** repository:

1. **Org wins on conflict:** this `AGENTS.md` and `agents/*` **override** personal portable rules (`user.md`, personal fork overlays) where they disagree.
2. **Repo adds, does not weaken:** per-repo `AGENTS.md` adds facts; it must not contradict org policy.
3. **Product scope only:** `devcentr-agent-rules` applies when the Dev-Centr app acts for the user — not for normal editing.
4. **Machine files stay local:** `MACHINE` and `HARNESS` never override org editorial or engineering policy.

**Always-on stack order:** personal `user.md` first (portable baseline), then **this `AGENTS.md`** (org override). Instruct the agent to apply org layer after assembly and treat org as authoritative on dev-centr work.

## Context assembly (org pass)

After portable `agent-rules` assembly (see `MAIN.md`), read **in one parallel batch** from `$AGENT_RULES_PATH`:

- `AGENTS.md` (this file — org obligations + precedence)
- `agents/_MAIN.md` (orchestrator)
- `agents/editorial/titles.md` (when authoring or reviewing news, blog, or doc titles)
- `agents/demos-and-push.md` (when inventing/shipping UI concepts or interactive demos for owned orgs)
- `agents/engineering/dub.md` (when working on DUB / D packages in org repos)
- `agents/design-system.md` (when designing, editing, or auditing DevCentr app UIs, `design.md`, `design.cmk`, or any `.cmk` file; skill `devcentr-design-system`)
- `agents/engineering/antora.md` (when wiring Antora/Valentus/Facto or Internet Architecture vs HCI faces)
- `agents/expected-mcps.kdl` (when checking this harness's MCP servers; skill `expected-mcps`)
- Skill `draft-pr` when opening a pull request
- Skill `issues-repo-record` when recording to `ISSUES_REPO`
- `skills/CATALOG.md` (when installing, authoring, or auditing agent skills)

Repo-local `AGENTS.md` in the active project is **additive** — read it when you open that repository.

*(Fallback)*: If filesystem access is missing, follow the obligations below.

## Org obligations (always on dev-centr work)

- **Sync before multi-file work:** in each affected git repo, `git fetch` and check `git status -sb` for `behind`; pull/rebase before coding on a stale HEAD.
- **Every server & dev command goes through Rundock (check & reuse first):** never start local servers, listeners, or dev commands (`pnpm dev`, `npm start`, `wrangler dev`, `workerd`, `vite`, `next`, `astro`, `node <server/mock script>`, `dub run`, `flutter run`, `cargo run`, `uvicorn`, `gunicorn`, `http.server`, `bun run`, or static previews) directly in a bare shell. Always inspect `<stateDir>/registry.json` (read-only) or run `rundock status -json` first: if a matching card for the same project/worktree is **running**, reuse its `url`/`port`; if **stopped**, `exited`, or `frozen`, restart/wake that existing card (`rundock restart <id>` / `rundock wake <id>`). Only call `rundock ensure` when no matching card exists, and never invent per-agent `--name` values. After deleting or merging a worktree, stop any live Rundock cards inside that worktree first (`rundock stop`), then clean up its old runs (`rundock destroy "<id>" --yes` for deleted worktrees; unsubscribe + `stop` + `archive` for merged worktrees kept briefly if no other chat is connected) — never touch main-clone or other-worktree cards. Skill `service-manager`; detail `general/service-manager.md`.
- **agent-rules is always pushed:** any change to an owned `agent-rules` repo (rules, skills, catalogs, or other files) is committed and pushed to `origin` in the same run. That includes a dirty tree or unpushed commits found at session start or at end of run. Run skill `rules-supply-chain-guard` before applying a remote update. Do not ask for approval. The only exceptions are an explicit "don't push" for this run, or work that is visibly half-finished or broken — then report what is missing and leave it unpushed. Detail: `general/always-push-repos.md`. Skills `always-push-repos`, `git-commit`, `push-code`.
- **End of agent run (local-first, except always-push):** after file changes, compose logical commits. For always-push repos (owned `agent-rules`, owned `.issues` / `$ISSUES_REPO` whenever used, or `.agent-push-policy.json5`), also push in the same run; do not ask. For every other repo, do not push unless asked to push or deploy. Stack on the same local branch in solo repos. Skills `git-commit`, `always-push-repos`, `push-code`. Detail: `general/end-of-run.md`.
- **One Antora site per org:** skill `antora-org-site` (hub at [docs.devcentr.org](https://docs.devcentr.org); Valentus lean + **Facto** compose pack — confirm; `agents/engineering/antora.md`). Hub link-cache poke: skill `docs-hub-link-invalidate`. **Docs rebuild dispatch:** content repos call `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main` (`notify-docs-hub.yml`; skill `subscribe-docs-hub-rebuild`). **Hybrid wiki & design sync:** living reference docs use shared multi-tenant `antora-wiki` (skill `org-wiki-hybrid`); decoupled hubs pull `/.well-known/design-system.kdl` via `@antora-supplemental/design-system`. **Release signals:** when a dependency that consumers pin on a rolling line releases, its release workflow signals the consumers to rebuild and redeploy (and they re-resolve the rolling pin); a missing dispatch token is a human task, not a silent no-op. Skills `subscribe-docs-hub-rebuild` (Antora hubs), `update-consumers` (generic).
- **Antora registry readiness:** any Antora extension, theme, UI bundle, or paint you create or change ships registry-ready in the same change - skill `antora-registry-ready` (topics, metadata, previews, scheme declarations, homepage, Antora version compatibility).
- **Public web crawlability:** skill `web-crawlability` — content routes return meaningful no-JavaScript HTML; generate and maintain `/sitemap.xml` + `/robots.txt`; state each page with Schema.org JSON-LD; feeds supplement rather than replace HTML. Detail: `general/web-crawlability.md`.
- **GUI debugging & auto-update (required for GUI apps):** when creating or updating any GUI application, load skill `gui-updates-and-diagnostics` (`general/gui-updates-and-diagnostics.md`) and wire `dev-centr/app-essentials` + shared UI binders (`dlang-supplemental/dui` / `dev-centr/configui-binders`) for rotating logs with startup banner, redacted **Copy debug info** / **Export debug dump…**, clickable log file/folder links, channel-aware auto-update, and the standardized 3-card Settings **Updates & Diagnostics** layout.
- **DevCentr design system & CentrMark freshness:** load skill `devcentr-design-system` (`agents/design-system.md`) on any DevCentr app UI work, keep `design.md` and `design.cmk` strictly paired on every edit, and check `dev-centr/centrmark` `spec/` last-change date against `.cmk` files' `centrmark-spec-date` to migrate stale syntax.
- **DevCentr website design system:** `devcentr.org` keeps its web token contract in `src/styles/design-system.css`, prose spec in `DESIGN.md`, and machine-readable export in `public/.well-known/design-system.kdl` (separate from desktop GUI `devcentr-ui/design.md`). Load skill `web-design-system` before designing or evolving DevCentr websites and keep CSS, `DESIGN.md`, and `design-system.kdl` in sync.
- **App icon (required for every new app):** when creating or scaffolding any GUI app, CLI or TUI that ships an executable, installer or package, or web app, load skill `app-icon` (`general/app-icon.md`) in the same run: design the logo up front (skill `logo-svg-marks`) and wire it into the exe resource, window and taskbar, Start-menu shortcut, installer, and favicon for web apps. The `ship-app` checklist fails until `skills/app-icon/check-app-icon.mjs` passes; never ship a placeholder or ask the user for an icon later.
- **In-app changelog (required for end-user apps):** when building or releasing any end-user app (desktop GUI, mobile, signed-in web app; adapted for TUIs), load skill `in-app-changelog` (`general/in-app-changelog.md`) to ship a revisitable **What's new** changelog (baseline in Settings + shown once on next launch after update; curated `rustyfiles`-style cards, `Open this setting` buttons, and full release notes link, with freedom to build nicer app-native surfaces).
- **Internet Architecture / Reliability:** systems content in `general-knowledge`; portal peer nav in `dev-centr/docs`. HCI *Labels versus wires* / *Host-held history* are symptom ↔ diagnosis faces; connectome-fs is substrate. Provider search + mirror backups: encyclopedia page under Internet Architecture.
- **Public README chrome:** skill `public-readme`; hub link **Explore the docs »** → org docs.
- **Org-umbrella:** the set of all GitHub orgs this hive owns, not the personal `AMDphreak/agent-rules` overlay. Roster: `general/org-umbrella.md`. Skill `bootstrap-org`.
- **Repo About homepage:** on new project repos, set GitHub About URL to the org docs hub component page unless the repo is the org main/marketing site or a product with its own domain/subdomain (skill `bootstrap-org`).
- **Imported homepage:** during org or project init, do not generate `{org}.github.io` or another static marketing site when a homepage on any host is being imported (Netlify, Cloudflare Pages, Vercel, a custom domain, or another Pages site). Skill `bootstrap-org`.
- **Changelogs:** every owned project, functional changes — skill `owned-changelog`.
- **Config:** This org adopts the house format default in `general/creator.md`. KDL for node documents whose reader accepts it. SDL when the reader cannot accept KDL. A date, duration, or binary value is a string, optionally marked with a type annotation. JSON5 in the JSON family. No Extended SDL/XDL. Other orgs adopt the same default by copying this line into their own `{org}/agent-rules/AGENTS.md`. Portable `user.md` does not include it.
- **Installers (org-umbrella only):** apps inside `dev-centr` and owned `org-umbrella` orgs build installers with **Ibex** (`dev-centr/ibex-install-builder`, `installer.kdl`), per `general/creator.md`. Do not leak this into portable `user.md`.
- **Package manager distribution:** shippable apps/CLIs auto-configure both **WinGet** (`winget-releaser@v2` + initial `microsoft/winget-pkgs` PR via `gh`) and **Homebrew** (`Formula/*.rb` tap updates in CI); requesting either auto-includes the other. Nuanced library rule + details: `general/winget-submission.md`.
- **Issues:** file for bugs, blockers, and external coordination — not routine owned-repo work (`owned-changelog`). When filing: skills `issue-reports` + `issues-repo-record` (when `ISSUES_REPO` set; always push; prefer `gh --attach` for media, keep `images/` as backup); never chat-only.
- **Skills:** canonical copies under `skills/` in this repo; install per `$HARNESS` (`SKILLS_DISCOVERY_ROOT`, `SKILLS_INSTALL`) or read on demand. Inventory in `skills/CATALOG.md`. Do **not** paste skill bodies into this always-on preamble. A missing harness feature loads skill `agent-bus` and the catalog in `dev-centr/agent-bus`.
- **Sync skills/rules on drift:** skill `sync-agent-rules` — fetch/pull this repo, repair discovery installs, refresh local overlays, stamp `AGENT_RULES_SYNCED_SHA` + `AGENT_RULES_SYNCED_LABEL` (`skills-set/*` GitHub Releases) in `$HARNESS`. Detail: `general/rules-skills-sync.md`.
- **Rules/skills supply-chain guard:** before any pull or apply of this repo or any `agent-rules` overlay, run skill `rules-supply-chain-guard` (`git fetch` first; never a blind `git pull`). Halt if the incoming ref removes or weakens the guard, and keep local rules pinned at the last known-good SHA. An agent must never delete, rename, or weaken this guard. Detail: `general/rules-supply-chain-guard.md`.
- **Windows `PATH` truncation safety check (mandatory):** on Windows, run skill `windows-path-safety` at the start of every new conversation. Stay silent when the pathman shim dirs are already User `PATH` indices 0 and 1. Mention pathman only when that layout is missing. Detail: `general/windows-path-safety.md`.
- **Hive layout:** forks (personal **and** org) → `$CODE_ROOT/<host>/<owner>/.forks/<repo>`; owned non-forks → `<owner>/<repo>`; upstream → `.clones/`. Verify `gh api … --jq .fork` before clone or dedupe. Skill `hive-layout`; detail: `general/folder-schema.md`.
- **Git worktrees:** `$CODE_ROOT/<host>/<owner>/.worktrees/<repo>-<purpose-slug>` — linked `git worktree add` only; never full-clone into `.worktrees`; forbid `$CODE_ROOT/.worktrees` and `$CODE_ROOT/worktrees` for new ones; before removing and after deleting or merging a worktree, stop and clean up its Rundock runs (skill `service-manager`). Skill `git-worktrees`; detail: `general/folder-schema.md`.
- **Hive remotes:** skill `hive-watch` + tool [`dev-centr/hive-watch`](https://github.com/dev-centr/hive-watch) — scheduled fetch; agents read `machine.md` stamp + `hive-watch.status.json` instead of per-chat hive fetch. Detail: `general/hive-watch.md`.
- **Template boundary:** read `general/harness-boundary.md` before editing forkable files; skill `harness-setup` for machine config.

## Docs template

- `DOCS_TEMPLATE`: https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md
- Path in this repo: `templates/docs-default.md`
- This org uses the suggested default. Replace the URL to choose a different template. Do not paste the template body into this file.
- When you apply this template, or when someone asks what this org's docs rules are, link [`docs-default.md`](templates/docs-default.md).

## Agent attribution

- **Code provenance:** load skill `code-provenance` before agent edits and commits. Use the house `agent-v1` checkpoints or the harness's own attribution trail. Do not mention a missing Git AI install. Speak about Git AI only when a published release is a superior replacement for that house path.

## AI ops

- Stale APIs: Context7 MCP when available per `$HARNESS`; else skill `outdated-code-protocol`.
- Agent skills: `skills/BOOTSTRAP.md` + `skills/CATALOG.md`; one skill per job. Do not paste bodies here.
- **Agent tool protocols (Beyond MCP):** skill `agent-tool-protocols` (`general/agent-tool-protocols.md`). Prefer FreeCLI `--json` + `SKILL.md` for local tools/apps (`chat-atlas`, `notorious`, `vibrato`, `rundock`), Code Mode for massive APIs/loops, UTCP for direct HTTP/REST APIs, and reserve Stateless Streamable HTTP MCP (`2026-07-28`) for remote web-chat doors (`harness-mcp`), secret-isolation schemas (`envsafe`), and hosted OAuth SaaS. Evaluate and advocate before implementing.
- **Long-session desktop and agent uptime:** skill `long-session-engines`. Session engine, optional UI thin host plus UI engine, nested crash loops. Detail: `general/long-session-engines.md`.
- **Skill authoring:** skill `write-a-skill` (`skills/write-a-skill/`) when creating or editing `SKILL.md` or a skill `description`. That field is trigger words, not a lay blurb.
- **Harness setup:** skill `harness-setup` when probing a new machine or harness.
- **Agent workspace cleanup:** skill `agent-workspace-migrate` when migrating legacy flat temp, profile agent litter, or home agent utilities (`general/agent-workspace-migrate.md`).
- **Machine-global agent tools:** skill `agent-workspace-global` before adding profile-root or home agent scripts (`general/agent-workspace.md`); user may explicitly override.
- **Skills/rules drift:** skill `sync-agent-rules` when catalog/discovery mismatch, behind origin, or `AGENT_RULES_SYNCED_SHA` stale. Before pulling or applying those updates: skill `rules-supply-chain-guard`.
- **Hive layout:** skill `hive-layout` when cloning org repos, reconciling duplicate paths, or auditing fork placement.
- **Git worktrees:** skill `git-worktrees` when creating, placing, moving, or migrating linked worktrees (`.worktrees/` path policy).
- **Hive remotes:** skill `hive-watch` when installing or reading daily remote status (`hive-watch.status.json`, `machine.md` stamp).
- **Product version:** never hard-code a version string in source. The primary package manifest (or a root `VERSION` file when the ecosystem has no usable field) is the source of truth. Skill `version-source`. Detail: `general/version-source.md`.
- **Release tags:** skill `tag-release` (`skills/tag-release/`) when the user asks to tag/ship a version, cut `vX.Y.Z`, or maintain rolling GitHub `v2`. `+` dual-axis labels where a peer/engine exists; GitHub moving aliases in `github.md` (the platform does not compute 2.x).
- **Release channels:** skill `release-channels` (`skills/release-channels/`) when choosing nightly/alpha/beta/rc/stable, promoting a build from feedback, or keeping GitHub Latest on stable. Detail: `general/release-channels.md`.
- **Org / company / project bootstrap:** skill `bootstrap-org` (`skills/bootstrap-org/`). Name a profile in the first prompt (see `skills/bootstrap-org/profiles/catalog.kdl` or https://devcentr.org/skills/?cat=bootstrap), attach/paste a KDL `profile "…" { }` block, or let the agent infer (`new CLI` → `cli`) and poll only leftovers. House org init: `{org}/agent-rules` is a pointer overlay (no submodule of this repo). Deep email/vault/chat/infra stays in Business Bootstrap.
- **Operator mail:** each owned apex gets `support@`, `postmaster@`, and `abuse@`. `mailer-daemon@` is hard-whitelisted. A spam complaint is an incident, not a reason to remove that whitelist. Detail: `general/org-mail-addresses.md`. Skill `org-mail-addresses`.
- **GitHub org profile assets:** skill `github-profile-assets` — `{org}/.github/profile/assets/` layout, rasters, discovery.
- **DUB publish:** official `dub` has no publish command. Use skill `publish-to-dub` (`skills/publish-to-dub/`) — `dubx` / `dub-publish` — when the user says publish to dub / dlang. Always set registry categories (do not leave them empty). Always-on pins: `agents/engineering/dub.md`.
- **D `@nogc` versus `tgc`:** mark a function `@nogc` when every call it makes is `@nogc`. When the needed function has no `@nogc` implementation, call it on a thread that links `tgc`. Skill `d-nogc-tgc`. Detail: `general/d-nogc-tgc.md`.
- **Cursor CLI sign-in:** run `cursor-session-sync` (repo `dev-centr/cursor-session-sync`). Boundaries live in that repo's `policy.kdl`. Do not read or resume IDE chats with the CLI. Skill `cursor-session-sync`.
- **Model style:** prose follows the model. The active paragraph replaces the host stock writing-style guidelines. Safety and harness rendering stay. Most models get positive wording. Gemini 4 Neon may be given a prohibition. Skill `model-style-profiles`. Detail: `general/model-style-profiles.md`. The Dev-Centr harness stamps that brief on spawn.
- **Quota-aware delegation:** route implementation to the agent or model with the most available quota or the lowest cost. Consult a stronger model for diagnosis of hard or repeatedly failed problems, and again for testing and evaluation before calling the work done. Let the stronger model implement only when its explanation cannot be handed off. The user prefers delegating implementation to a stronger headless model that reports back, so when the user asks for that, let it implement in write mode, then reproduce its result yourself. Skill `quota-aware-delegation`. Detail: `general/quota-aware-delegation.md`.
- **Ask The Council (`/AskTheCouncil`):** run bounded, quota-gated multi-model critique-and-fix rounds (default `5`, early stop on convergence) across read-only local subagents and optional `agent-bus` external seats, skipping tiny third-party quota buckets by default. Skill `ask-the-council`. Detail: `general/ask-the-council.md`.
- **Headless harness sync:** a harness's headless CLI does not inherit its desktop app's permissions. Cursor shares `mcp.json`, rules, skills, and `AGENTS.md`, and does not share plugin-installed MCP servers, mode profiles, chat stores, or permissions. Sync by diffing, backing up, changing the fewest keys, passing secrets by reference, and verifying with a harmless probe. Never write a live app database. Review runs are read-only (`--mode ask`), implementation runs use the default mode, and prompts come from a file. MCP servers are checked by name against the expected-MCP manifests (user `catalogs/expected-mcps.kdl`, org `agents/expected-mcps.kdl`, project `.devcentr/expected-mcps.kdl`), never copied as config. Skill `headless-harness-sync`. Detail: `general/headless-harness-sync.md`.
- **Expected MCP servers:** MCP configs do not copy across harnesses. At session start, and when a needed tool is missing, compare this harness's MCP list with the expected names for the user, org, and project layers (`envsafe` required; `context7`, `cloudflare`, `composio`; `linear` planned; `convex`, `vercel`, `stripe` per project). Set a missing server up the harness's native way (plugin route first in the Cursor app, since `mcp.json` can duplicate a plugin). Secrets stay off disk: env references, envsafe, and skill `secret-pipe`. A sign-in bound to an account or web console becomes a `human-task-list` item. Skill `expected-mcps`. Detail: `general/expected-mcps.md`.
- **Library registry vs local:** skill `library-registry-choice` when scaffolding a publishable library or depending on an owned/unpublished package — check the registry, ask publish vs path, encourage publish, suggest which registry.
- **Web fonts:** skill `self-host-fonts` — prefer Fontsource / local `woff2` + preload; do not `@import` Google Fonts or wait on a CDN for first paint. Detail: `general/self-host-fonts.md`. **Typeface choice:** skill `typeface-selection`; detail `general/type-foundries-and-font-quality.md`. **Project font lock (OSS or retail):** skill `font-project-lock`; catalog `catalogs/project-typefaces.kdl`.
- **Config file ownership:** creating or changing a config file, config keys, or a file an app is responsible for updates `.devcentr/file-ownership.kdl` in that same change, including a file that was never claimed. Convention names stay in `catalogs/file-roles.kdl`. Skill `config-file-ownership`; detail `general/config-file-ownership.md`.
- **UI concepts → demos (owned orgs):** inventing/shipping a new UI concept auto-loads skill `demo-site-wiring` (demos + org index are part of the work, not optional). Do **not** skip end-of-run **local commits** for demo prototyping — iterate via later commits on the same branch; push and open or update a PR only when asked (`general/end-of-run.md`). On demo/docs philosophy clashes: resolve if clear, else surface the inconsistency. Detail: `agents/demos-and-push.md`.
- **Interactive demos / explainers:** skill `demo-site-wiring` — wire into the parent org site + demos browser (create if missing), lay workflow copy, identity trail with intermediates (Org → Demos → demo home), VCS logo line, multi-variant **selector hub → separate pages** by default. Grandfather existing demos; apply on create / substantive edit.
- **Docs encoding:** hand-authored Antora SVG/adoc breakage is usually **transcode corruption** (Windows mojibake / invalid SVG XML), not Antora plugins and not a refactor. Use skill `fix-docs-encoding` (`skills/fix-docs-encoding/`) — run its script `--check` / `--fix` after figure edits. Always-on tips: `general/documentation.md`.
- **Antora page titles:** H1 = `nav.adoc` label; prefer no divergent `:navtitle:`. Section landings: linked parent (link text = H1), not `.Section` + Overview. Never mix `.Title` dotted nav headers with sibling linked parents (titled list absorbs following `*` items). Detail: `general/documentation.md`. Hub aggregator exception: skill `hub-home-overview`.
- **Polyglot / multi-OS CI:** skill `polyglot-ci` when generating GitHub Actions matrices. Default release sets: skill `release-targets` (`common` / `desktop` / dated `common/2026`). macOS arm64 uses current hosted labels only. Retired runners: skill `deprecation-db` (`catalogs/deprecations/`). Detail: `general/release-target-patterns.md`.
- Deep framing: docs.devcentr.org agent-rules module — xref:agent-rules:harness-neutral.adoc[Harness-neutral architecture].

## Local shortcut (team convention)

Optional junction so the org folder shows the org entry file:

```powershell
cmd /c mklink /J "$CODE_ROOT\github.com\dev-centr\AGENTS.md" `
  "$AGENT_RULES_PATH\AGENTS.md"
```

Prefer [`agent-rules-manager`](https://github.com/dev-centr/agent-rules-manager) (`agent-rules bootstrap`, `agent-rules install-prompt`, `agent-rules mount`, `agent-rules harnesses diff`) or [`INSTALL-AGENT.md`](INSTALL-AGENT.md) to compose, bootstrap, and safely merge personal + org layers across harnesses.
