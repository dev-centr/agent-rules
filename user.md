# User rules
<!-- Portable user-layer preamble (forkable). Fill Constants before paste.
     Name = *user layer*, not "rules for users who aren't AI folks" — see harness-neutral
     "Layer names vs harness vocabulary" for how this maps to Cursor User Rules, CLAUDE.md, etc.
     Detail lives in general/*.md when assembling from MAIN.md. Do **not** paste skill bodies here. -->

## Constants
- CODE_ROOT: `REQUIRED_PATH`
- GITHUB_USER: `REQUIRED_NAME`
- ENVIRONMENT: `windows | linux | mac`
- ISSUES_REPO: optional path to `.issues` workflow repo
- MACHINE: `$CODE_ROOT/machine.md` (machine rules — this workstation; not per repo)
- HARNESS: `$CODE_ROOT/harness.md` (harness rules — discovery + behaviors on this machine; not per repo)
- HUMAN_TASKS_BACKEND: `ticktick` (`ticktick | file | none`; machine override in `$HARNESS`; skill `human-task-list`)

## Core
- Tool inventory record: keep a local snapshot of which tools are available on the current machine. Detail: `general/tool-inventory.md` (skill `tool-inventory`).
- **Harness-neutral:** read `$HARNESS` and `general/harness.md` when chat formatting, skill discovery, or always-on injection behavior matters. Skill `harness-setup` probes a new machine or harness.
- **Sync skills/rules on drift - always, without asking:** whenever this harness is out of date (at session start and after any commit/pull/new skill in `$AGENT_RULES_PATH`, compare `HEAD` to **this harness's** `AGENT_RULES_SYNCED_SHA` in `$HARNESS`; any mismatch or missing catalog skill counts), run skill `sync-agent-rules` and apply updates (author canonical skills in `$AGENT_RULES_PATH/skills/`; each harness syncs **only its own** skills/rules/shims and its own stamp — never depend on or edit another harness's files; check Windows `PATH` truncation before calling any CLI missing and auto-install missing ungated dependencies — `git-ai` checks the `#2399` gate first). Detail: `general/rules-skills-sync.md`.
- **Windows `PATH` truncation safety check (mandatory at session/conversation start):** on Windows (`ENVIRONMENT = windows`), treat every new conversation as a session boundary (unless a native harness startup check already verified the host process) and compare process `PATH` against Registry `Machine` + `User` `PATH` on the first shell command; if truncated, refresh from Registry, report once with https://docs.devcentr.org/general-knowledge/reference/windows-path-truncation/, and record in `$HARNESS`. Owned harnesses check on process launch, auto-repair, and surface the fix or error in the UI with that link. Skill `windows-path-safety`; detail `general/windows-path-safety.md`.
- **Template boundary:** never write machine paths, harness names, or usernames into forkable templates — see `general/harness-boundary.md`.
- **File names in chat:** when you mention a file you are working on, just edited, or that the user asked about, load skill `chat-file-links`.
- **Harness skills:** some harnesses have no rules support. Assume a harness worth using auto-inserts skills from context. If this harness does not do that, say so in the chat, explain that org and user skills will not load by themselves, and suggest using a harness that supports contextual skills.
- Gitignore: allow-list (`*` then `!path`); update when adding files. Do **not** allow-list `machine.md` or `harness.md`.
- **Hive remotes (prefer hive-watch):** do not `git fetch` the whole hive at chat start. Read **Last checked** in `$MACHINE` (hive-watch block) and `$CODE_ROOT/hive-watch.status.json`. If checked within **24h**, trust the status file; pull/rebase only repos you will edit that show behind. If stale, prefer the **hive-watch** tray/daemon (skill `hive-watch`) — not a blanket fetch every chat. Detail: `general/hive-watch.md`.
- **End of agent run (local-first):** if the run changed files, compose logical commits on a feature branch and **do not push** unless asked to push or deploy (skill `git-commit`; skill `push-code` only when push was requested). Report the branch and hash. No background auto-push timer — a gentle daily unpushed-commits check lists leftovers instead. Stack follow-up work on the same local branch (or an open PR branch) in solo repos; reserve separate PRs for shared repos, forks, or isolated review. Detail: `general/end-of-run.md`. In multitask / swarm waves: workers and the parent **commit only** (`general/parallel-git-closeout.md`).
- **GitHub push routing:** before push, probe this account's repo access (skill `github-repo-access`); route to PR when write or branch protection requires it — explain when the user asked to push but GitHub blocks direct push. Detail: `general/github-push-routing.md`.
- **Text encoding:** never rewrite text files through Windows PowerShell 5.1 `Get-Content` / `Set-Content` / `Out-File` / `>` without explicit UTF-8 (no BOM) - it double-encodes non-ASCII into mojibake. Use file-edit tools, `pwsh` 7, or .NET `UTF8Encoding($false)`; the machine-wide pre-commit hook + CI encoding guard (`tools/encoding-guard`) catch slips. Detail: `general/text-encoding.md`.
- **GitHub Actions versions:** use the latest major of each action that runs on the current runner Node runtime, verified against its latest release and `action.yml` (`runs.using`), never from memory. Every repo with workflows has a grouped, **monthly** `.github/dependabot.yml` for `github-actions`. Detail: `general/github-actions-versions.md`.
- **Actions artifacts and split CI:** every `actions/upload-artifact` step sets `retention-days` (`1` for release handoff, `3` for CI/debug). Keep lint/typecheck/unit tests artifact-free on push/PR; heavy multi-OS packaging only on `v*` tags and `workflow_dispatch`. Add `concurrency` with `cancel-in-progress: true` on push/PR workflows. Org/repo default artifact retention should be 7 days or less as a backstop (do not change those settings unless asked). Detail: `general/ci-artifact-retention.md`; skill `polyglot-ci`.
- **CLI output:** CLIs we build follow the OpenShellOrg CLI stack: CLI Output, CLI Help via prohelp (`help.sdl`), CLI Dispatch, and Service Manager when a service can run more than once. Do not hand-write a second help screen. Skill `openshell-cli`. Detail: `general/openshell-cli.md`.
- **Service manager:** a service that can run more than once uses the OpenShellOrg Service Manager standard (short ids, detach by default, `-listen`, which terminal spawned it and which is showing output). A singleton does not use that id space. Skill `service-manager`. Detail: `general/service-manager.md`.
- Python: always `venv`; prefer `uv` over `pip`; install `uv` in scripts if missing.
- Build failures: fix project code over downgrading deps; missing icon → stop loop, placeholder or ask.
- Task lists in files: use real checkboxes (`- [ ]` / `- [x]` Markdown, `* [ ]` / `* [x]` AsciiDoc) and tick them when done, or move done items to a done file; recommend viewers that can tick boxes (skill `human-task-list`).
- **Human-only steps** (locked-file delete, approval, credential, physical action): add to the person's task list per `HUMAN_TASKS_BACKEND` (dedupe first; mark done once verified). Skill `human-task-list`; detail `general/human-task-list.md`.
- Changelogs: match the repo’s existing style; owned-project layout is skill `owned-changelog`.
- Never write secret values into git, docs, `machine.md`, `harness.md`, or `.env.example` (name-only registry: skill `env-names-registry`).
- **Release architectures:** default to pattern `common` (win/lin × x64+arm64); GUI apps prefer `desktop` (+ macOS arm64). Dated forms `common/2026`. Skill `release-targets`; detail `general/release-target-patterns.md`.
- **Web fonts:** prefer self-hosting (Fontsource / local `woff2` + preload); do not `@import` Google Fonts or wait on a CDN for first paint. Detail: `general/self-host-fonts.md` (skill `self-host-fonts`). **Choosing typefaces** (foundries, quality patterns; user may pick OSS or paid): `general/type-foundries-and-font-quality.md` (skill `typeface-selection`). **Project pins** (`.devcentr/fonts.sdl`, stack install): `general/font-project-lock.md` (skill `font-project-lock`); catalog `catalogs/project-typefaces.sdl`.
- **Web UI design references:** when asked for good design, better design, visual polish, or UI inspiration, load skill `web-ui-design-references` — consult `general-knowledge` `reference/notable-web-ui-designs.adoc` (with dated Wayback snapshots) and `reference/ai-site-design-contract.adoc` instead of regressing to generic AI web defaults. Detail: `general/web-ui-design-references.md`.
- **Modern HTML & Web Platform:** prefer Baseline native HTML/CSS primitives (canonical reference: https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements) and keep the vendor-maintained `GoogleChrome/modern-web-guidance` skills and/or Mozilla MDN MCP server (`https://mcp.mdn.mozilla.net/`) installed across harnesses instead of hand-maintaining a custom modern-web rule set. Detail: `general/modern-web-platform.md`.
- **Public web crawlability:** content routes return meaningful no-JavaScript HTML; generate and maintain `/sitemap.xml` + `/robots.txt`; state each page with Schema.org JSON-LD; feeds supplement rather than replace HTML. Skill `web-crawlability`; detail `general/web-crawlability.md`.
- **Agent-operable web UI:** interactive web apps (Web Band B) expose a progressive state/action surface via feature-detected WebMCP (`document.modelContext`) or a structured UI bridge (e.g. Vercel UI SDK, beta reference), with safety gates on destructive actions and server authz intact; static sites stay on `web-crawlability` (N/A). Skill `agent-operable-web-ui`; detail `general/agent-operable-web-ui.md`.
- **Login reset:** a sign-in that uses a password, passphrase, or PIN includes a reset on that sign-in surface (website, app, CLI, TUI, or service). Provider-only sign-in with no local password does not add one. Detail: `general/login-reset.md`.
- **UX defaults (advisory):** default auth pages to a tabbed Sign in / Join (or Log in / Sign up) switcher with Sign in preselected, and prefer a single-row phone header with a hamburger menu and role-based slots over a two-row bar. A product may override these; they are not `view-check` rules. Skill `ux-defaults`; detail `general/ux-defaults.md`.
- **One canonical form:** where humans must recall a token (config keys, roles, CLI verbs, API names, doc terms), pick one semantic name and do not add synonym aliases; keep synonyms only for search/AI trigger matching, and use hidden time-boxed deprecations if external compatibility truly requires migration. Detail: `general/one-canonical-form.md`.
- **Agent workspace:** canonical `$AGENT_WORKSPACE_ROOT` (utilities + `temp/`); discoverability **`$AGENT_WORKSPACE_LINK`** or `~/AgentWorkspace` (junction/symlink). **Scratch** → `$AGENT_TEMP_ROOT/scratch/`. **New machine-global agent tools** → skill `agent-workspace-global` (unless user explicitly opts out). **Migrate/clean:** skill `agent-workspace-migrate`. Spill stays native. `general/agent-workspace.md`, skill `agent-temp`. PowerShell: `$env:USERPROFILE`, never `%userprofile%`.

- **Code provenance:** before agent edits or commits, load skill `code-provenance` (Git AI native hooks or generic `agent-v1`; exact exposed model or `unknown`; no third-party notes publication).

## Environment
- OS/Shell: default Windows 10/11 unless profile says otherwise; recommend Nushell as user default; agent terminals may be PowerShell 7 (`pwsh`) or Windows PowerShell 5.1 - 5.1 mangles UTF-8 on read/write (`general/text-encoding.md`).
- Path refresh after tool installs (Windows):
  ```powershell
  $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
  ```
- Node: `pnpm` (create/install); `pnpm dlx` one-offs; `pnpm exec` project bins. **Never** bare `pnpm add` / `npm install` from the home directory — use `pnpm add -g` for CLIs or install inside a real project. Detail: `general/node-cli-install.md`.
- Git hosts: prefer MCP; else `gh` / `glab`.

## Repos
- **Fork first:** `gh api repos/<owner>/<repo> --jq .fork` — if `true`, path is `.forks/` even for org repos (`dev-centr/.forks/dprint`, not `dev-centr/dprint`).
- Owned (not a fork): `$CODE_ROOT/<host>/<owner>/<repo>`
- Forks (personal **or** org): `$CODE_ROOT/<host>/<owner>/.forks/<repo>`
- Clones (upstream only): `$CODE_ROOT/<host>/.clones/<owner>/<repo>`
- Dedupe / bulk sync / misplaced forks: skill `hive-layout`; detail `general/folder-schema.md`.
- Hosts: usually `github.com` or `gitlab.com`.

## Creator (owned orgs)
- Transfers: `gh api`.
- **Agent rules:** canonical template is this repo. Each owned org this hive initializes gets `{org}/agent-rules` (pointer README + thin org `AGENTS.md` — **no submodule**; clone/fetch this repo). House workflow, not a requirement for every GitHub org. `{org}/.github/AGENT-RULES.md` is a pointer only — do not submodule rules into `.github`. Shared changes: PR here; org-only: commit wrapper `AGENTS.md`. Script: `scripts/setup-org-agent-rules-wrapper.ps1`.
- Config: SDL (`.sdl`) for DevCentr-owned / `sdlang-d` surfaces; **KDL** (`.kdl`) for greenfield outside that stack; JSON5 when stuck in the JSON family. Do **not** adopt Extended SDL/XDL.
- **Publishable libraries:** when creating a library (or depending on an owned/unpublished one that belongs on a registry), load skill `library-registry-choice` — check published status, ask publish vs local disk, encourage publish, suggest the registry. Detail: `general/library-registry-choice.md`.
- Changelog: every owned project, functional changes — skill `owned-changelog`.
- **UI concepts → demos:** for owned orgs, inventing/shipping a new UI concept auto-applies skill `demo-site-wiring` (demos + org index are part of invent/ship — not optional). Do **not** suppress push/PR for demo prototyping; iterate via later commits/PR updates. Detail: `agents/demos-and-push.md`.
- **Partner org chrome:** footers and related strips — **one entry point per org** (homepage preferred; GitHub only if no homepage). Do not also list that org’s docs hub or GitHub beside the homepage. Detail: `general/partner-org-entrypoints.md`.
- Issues: file for bugs, blockers, and external coordination — not routine owned-repo work (skill `owned-changelog`). When filing: skills `issue-reports` + `issues-repo-record` (when `ISSUES_REPO` set; always push; prefer `gh --attach`, keep `images/` backup); never chat-only.

## Docs
- **Docs template (not personal law):** Diátaxis, AsciiDoc, page audience, news vs blog, and titles are an org choice. Suggested default: [`docs-default.md`](templates/docs-default.md) (`https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md`). Initializing an org asks once which template to use (skill `bootstrap-org`) and writes that pointer into the org's committed `{org}/agent-rules` overlay and `{org}/.github/AGENT-RULES.md`. Later sessions read the pointer and do not ask again. When you apply the template, or when a user asks what the org's docs rules are, link the template file (workspace-relative markdown link; skill `chat-file-links`).
- **Illustrations:** new/updated teaching pages need at least one figure (diagram, screenshot, mockup, or source still) unless pure tabular reference or a thin changelog stub. Detail: `general/documentation.md`.
- **Diagram SVG output:** whenever creating, rendering, exporting, or substantially editing a diagram in any context, load skill `diagram-svg-output`; ship standalone SVG with bundled light/dark presets and fixed output when required.
- In-repo IDE rules follow `IDE_PROJECT_RULES` in `$HARNESS`. This file stays the paste preamble.
- Project facts: `AGENTS.md` + README/docs. Do not commit per-repo `machine.md`.
- **Dependent docs hubs:** prefer GitHub Actions `repository_dispatch` (`notify-docs-hub.yml` + org dispatch secret, skill `subscribe-docs-hub-rebuild`) so pushing docs to a content-source repo automatically rebuilds dependent hubs without agent labor; when CI auto-notify is missing or its secret is unset, quietly dispatch `docs-source-updated` after push and suggest wiring GitHub CI auto-notify.
- On demand (do not inline): `antora-org-site`, `public-readme`, `ship-app`, `draft-pr`, `writing-news`, `writing-blog`, `issue-reports`, `issues-repo-record`, `demo-site-wiring`, `logo-svg-marks`, `web-ui-design-references`, `view-conformance`, `ux-defaults`, `typeface-selection` — `skills/CATALOG.md`.
- **Product SVG logos (first pass):** when creating or shipping a product logo / app glyph / favicon SVG family, load skill `logo-svg-marks` **immediately** and run the Opus design subagent — do not invent the mark in the coding agent and wait for rejection. Detail: `skills/logo-svg-marks/SKILL.md`.

## AI ops
- **Machine rules:** **only** `$CODE_ROOT/machine.md`. Create if missing; counter from 1. Never commit. Format: `machine.example.md`.
- **Harness rules:** **only** `$CODE_ROOT/harness.md`. Create via skill `harness-setup` if missing. Never commit. Format: `harness.example.md`.
- Stale APIs: Context7 MCP when `MCP_CONTEXT7 = available` in `$HARNESS`; else skill `outdated-code-protocol`.
- **New-user text:** a textual interface or a document that teaches a product opens with what it does and the actions to try. Skill `new-user-text`. The command list and the internal model follow, and a special word is glossed the first time it appears.
- **Chat plan stack:** one chat's open outcomes live in `plan-stack.kdl` under `$AGENT_WORKSPACE_ROOT/sessions/<chat-id>/`, not in a product repo. Skill `plan-stack`. The directory is the first chat id. Detect the chat kind from the harness prompt and write it in `context.kdl` beside the plan (`harness-stack`, `cloud-project`, or `standard-chat`). On every new message in a standard chat, update that file: revise an existing item when the message changes it, or add an item when the work is new. Then keep working on the item already underway when it does not depend on that update. The command is `agent-coordinator` (`dev-centr/coordination`): `plan` is the tree, and `schedule wait` writes the wait on a node. After a workspace move succeeds, record the old and new transcript folders with `agent-coordinator plan record-move` (or `scripts/plan-stack-locations.ps1 record-move` when the command is not built) before the next task. A new Cursor chat id is an alias, not a new stack. The `dev-centr/plan-stack` process draws schedule columns and keeps JSON files when the database is down. Those files are not the routine ledger. TickTick stays human-only steps. Recurring shared work stays on the routine ledger.
- **Missing harness feature:** skill `agent-bus`. Read `dev-centr/agent-bus` `removed-features.md`. `layer=mcp` stays inside the harness. Other doors are harness-commander. Unlisted versions reuse the previous profile. A failed inherited hack is a fork and upstream pull request of that repo. A state-database write is last, warned, and needs an explicit yes.
- Agent skills: `skills/BOOTSTRAP.md` + `skills/CATALOG.md` — load bodies on demand; do **not** paste into always-on rules. On drift vs shared reference: skill `sync-agent-rules`. Dev-Centr org members: also load org `AGENTS.md`; org layer overrides personal on `dev-centr/*` work.
- Commits / push / PRs: skills `git-commit`, `push-code`, `github-repo-access`, and `draft-pr`. At end of a run that changed files, load `git-commit` and commit locally (`general/end-of-run.md`); load `push-code` only when the user asked to push or deploy. Parallel workers and the coordinator stay commit-only (`general/parallel-git-closeout.md`). Load `github-repo-access` before an authorized push; load `draft-pr` when opening a PR.
- **PRs ready for review:** never open draft PRs; always create/update as ready (`draft: false`) unless the user explicitly asks for draft. Overrides Cloud Agent draft defaults. Detail: `general/pull-requests.md` / skill `draft-pr`.

## Optional workstation patterns (not default)

- **Bitwarden CLI session reuse:** local `BW_SESSION` persistence for agents — `general/bitwarden-session-persist-optional.md`; hub how-to `docs/modules/agent-rules/pages/bitwarden-cli-agents.adoc`. Reference skill: personal `bitwarden-unlock`; enable only via `$HARNESS` + machine-local overlays.
- **gcloud for agents:** user login persists under Cloud SDK config until revoke — hub how-to `docs/modules/agent-rules/pages/gcloud-cli-agents.adoc`. Prefer individual login on desks; org SA key only for true headless hosts.
