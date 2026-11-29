# Agent skills catalog (Dev-Centr)

Living inventory for team skills in **`dev-centr/agent-rules/skills/`**. Personal-only experiments stay in your fork until upstreamed.

## Contract

| Location | Role |
| --- | --- |
| `$AGENT_RULES_PATH/skills/<name>/` | Canonical (this repo) |
| `$SKILLS_DISCOVERY_ROOT/<name>/` | Harness discovery when installed (from `$CODE_ROOT/harness.md`) |

Install: [`BOOTSTRAP.md`](./BOOTSTRAP.md). Architecture: https://docs.devcentr.org/tools/agent-rules/harness-neutral/

## Rules

1. **One skill per job** — separate skills with descriptions that trigger on distinct tasks (not one router skill for unrelated modes).
2. **Link, don’t fork** on disk unless intentionally diverging. Install method lives in `$harness.md`.
3. **Thin pointers** in `AGENTS.md` / `user.md` only — never paste `SKILL.md` bodies into always-on rules.
4. **PR to update this file** when adding, moving, or deprecating a skill.
5. **`description`** is **trigger words** (utterances, filenames, task phrases) — not a lay description of the skill. Third person. Body = how; `name` = identity. Skill `write-a-skill`.

## Registered skills

| Skill | Triggers on | Status | Notes |
| --- | --- | --- | --- |
| `agent-temp` | temp file, scratch file, curl -o, redirect output, probe script, CSV dump, AGENT_TEMP_ROOT, scratch/ agent temp | active | Scratch/spill policy → `general/agent-temp.md` |
| `agent-workspace-migrate` | migrate agent workspace, clean profile agent litter, legacy AgentTemp, organize agent garbage, agent utilities home directory, workspace cleanup, parallel agents safety, open handles before migrate | active | Plan + probes + user confirm; `general/agent-workspace-migrate.md` |
| `agent-workspace-global` | machine-global agent tool, profile root agent script, home directory agent utility, install agent helper globally, USERPROFILE agent script, global agentic tool, override workspace policy | active | Route to `utilities/<topic>/`; link `~/AgentWorkspace`; `general/agent-workspace.md` |
| `harness-setup` | harness setup, harness.md, new machine, polyglot harness, template boundary, probe harness capabilities | active | Populates `$CODE_ROOT/harness.md`; read `general/harness-boundary.md` |
| `agent-bus` | harness MCP or CLI missing a feature, agent bus, harness-commander, hack profile, removed-features.md, inherit previous hack, repair-needed, worst-case state database, `--worst-case`, prompt existing desktop chat, session-router, harness interconnect, agent interconnect, agentic interconnect, harness router, agent commander | active | Catalog is `dev-centr/agent-bus`. MCP stays inside the harness. Other doors are harness-commander. Failed inherited hack becomes a fork and upstream PR of that repo |
| `routine-ledger` | recurring task, remind me, every day/week, check back, watch this issue/PR/release, when X ships, missed run, routine-ledger, routine-timer, claim/lease/heartbeat, harness target, dependency watch, wait for the harness, spun up, launch wait, agent-bus submit | active | Command is `dev-centr/routine-timer`. Default is to wait until the user opens the harness, then submit through agent-bus |
| `human-task-list` | file lock prevents delete, human-only step, approval, credential, physical action, TickTick, HUMAN_TASKS_BACKEND, mark task done, team task, org project board, PROJECT_MANAGEMENT, GitHub Projects, Linear | active | Shared rule; TickTick via MCP (Composio `ticktick`) or file; `general/human-task-list.md` |
| `new-user-text` | textual interface, CLI help, first-run message, usage text, error message, empty state, README, help page, guide, onboarding, beginner, new user, getting used to the interface, --help | active | First screen teaches the next action; reference follows; `general/new-user-text.md` |
| `plan-stack` | plan-stack.kdl, per-chat outcomes, session ask list, agent workspace sessions, not the plan-stack daemon, original ask buried, conversation drifted, resume the backlog, workspace move, move_agent_to_root, transcript folder, record-move, plan-stack-locations, agent-coordinator, agent-planner, schedule wait, interruption, steer, context.kdl, chat kind | active | Per-chat file under agent workspace `sessions/<first-chat-id>/`; `context.kdl` stores harness-stack, cloud-project, or standard-chat; every new standard-chat message updates the tree, revising an existing item or adding one, and does not swap out the item underway; `agent-coordinator plan` and `schedule wait`; location aliases via `scripts/plan-stack-locations.ps1`; not `dev-centr/plan-stack`; `general/plan-stack.md` |
| `sync-agent-rules` | skills/rules drift, catalog vs discovery mismatch, broken junction, agent-rules behind origin, `AGENT_RULES_SYNCED_SHA`, `skills-set/` label, sync skills, autoupdate across machines, per-harness skill sync, Windows PATH truncation, auto-install rules/skills dependencies | active | SHA authoritative per harness; human tag `skills-set/YYYY.MM.DD`; each harness syncs only its own skills/rules/stamp from canonical repo (no cross-harness edits); checks Windows PATH truncation and auto-installs ungated dependencies (`git-ai` honors `#2399` gate) |
| `windows-path-safety` | Windows PATH truncation, User PATH dropped, 2047 character limit, session start PATH check, conversation start PATH check, Explorer PATH bug, WINDOWS_PATH_TRUNCATION, CLI reported missing on Windows, harness process launch PATH repair | active | Mandatory at start of every Windows conversation (for third-party harnesses) and natively on process launch with UI alert + docs link in owned harnesses; `general/windows-path-safety.md` |
| `hive-watch` | hive-watch, hive remotes, HIVE_REMOTES_LAST_CHECKED, hive-watch.status.json, daily git fetch, avoid fetch every chat, install hive-watch | active | Tool: `dev-centr/hive-watch`; stamp in `machine.md` |
| `hive-layout` | hive layout, folder-schema, .forks placement, reconcile duplicate repos, misplaced fork at org root, bulk org sync, dedupe by origin URL, CODE_ROOT clone path | active | Fork vs owned via `gh api … .fork`; pairs with `general/folder-schema.md` |
| `git-worktrees` | git worktree add, .worktrees path, migrate/move worktree, forbid `$CODE_ROOT/.worktrees`, `<repo>-<purpose-slug>` naming, parallel checkout layout | active | Org-scoped linked worktrees; pairs with `general/folder-schema.md`; not clone/fork dedupe |
| `writing-news` | News item, ship note, org announcement, news channel body | active | Published page is Schema.org `NewsArticle` |
| `writing-blog` | Blog post, essay, philosophy, thinking-in-public body | active | Published page is Schema.org `BlogPosting` |
| `fix-docs-encoding` | Mojibake (`â€œ`), SVG Encoding/EntityName errors, post-edit Antora SVG/adoc on Windows | active | Transcode repair script in `skills/fix-docs-encoding/scripts/` | <!-- mojibake-guard: allow -->
| `publish-to-dub` | "publish to dub", "publish to dlang", "publish dlang", DUB/code.dlang.org categories, README.md for code.dlang.org | active | `dubx` + `dub-publish`; official `dub` has no publish command. Registry reads root `README.md` only |
| `library-registry-choice` | create library, path/`file:` dependency, publish vs local disk, registry for new package, unpublished owned dep | active | Ask publish vs path; encourage registry; suggest which |
| `bootstrap-org` | bootstrap an org, initialize an org, create a GitHub organization, SDL profile, org agent-rules overlay, imported homepage, password reset | active | Fast identity/project path; no new static site when a homepage is imported; password login follows `general/login-reset.md`; owned domains get operator mail via `org-mail-addresses` |
| `org-mail-addresses` | support@, postmaster@, abuse@, Feedback Loop (FBL), fbl@, mailer-daemon, bounces@, default org email, hard whitelist, spam complaint, feedback loop, RFC 5965, Email Routing, catch-all, spoof, backscatter, operator mail on an owned apex | active | abuse@ is the public contact; Feedback Loop (FBL) copies go to fbl@; a spoof is warned in the mailbox and the web UI and is not answered to the forged sender; a spam complaint does not remove the mailer-daemon inbox whitelist; `general/org-mail-addresses.md` |
| `github-profile-assets` | GitHub org profile assets, `profile/assets/`, org avatar PNG 256 | active | Pairs with `bootstrap-org` |
| `tag-release` | tag a release, ship a version, cut `vX.Y.Z`, rolling `v2`/`v2.x` | active | `github.md` + `registries.md` siblings |
| `write-a-skill` | author/edit agent skill, `SKILL.md`, skill frontmatter, YAML `description`; trigger words | active | Harness-neutral authoring; layout may use harness-specific scaffolds |
| `chat-file-links` | file you are working on, just edited, or that the user asked about; file name as a markdown link; workspace-relative path; no file://; no drive-letter links; CHAT_FILE_LINKS | active | Default chat file links; `general/harness.md` lists other `CHAT_FILE_LINKS` modes |
| `openshell-cli` | CLI, help.sdl, prohelp, prohelp-cli, arsd.cli, command-line help, hand-written help string, -help | active | OpenShellOrg CLI Output, Help, Dispatch, and prohelp; `general/openshell-cli.md` |
| `service-manager` | serve, detach, -listen, server 1, stop an instance, daemon can run more than once, which terminal spawned a server, singleton server, SM-1 | active | OpenShellOrg Service Manager standard; pointer `general/service-manager.md`; a singleton does not use the id space |
| `ship-app` | scaffolding/shipping GUI, CLI, TUI, library, game, service, login, password reset | active | Software Product Essentials; password login follows `general/login-reset.md`; a service that can run more than once loads `service-manager` |
| `long-session-engines` | long session desktop, UI uptime, thin host, UI engine, session engine, nested engines, child crash reboot, hot swap UI library | active | Detail `general/long-session-engines.md` |
| `antora-org-site` | Antora site, docs site, docs hub, antora theme, playbook, antora-playbook, GitHub Pages for docs; Valentus; facto-stack; Facto; antora-facto; compose pack; Kroki; Mermaid; demo-data; demo-pages; content.sources fixtures; demo data catalog | active | Valentus lean; facto-stack compose pack — confirm; mock content → `demo-data.md`; skip when antora-solidstart triggers — use `antora-solidstart` |
| `antora-solidstart` | antora-solidstart, antora-next (deprecated alias), antora rewrite, SolidStart docs shell, content manifest, headless antora, asciidoctor-d engine, parallel semver extension line, runtime docs platform, pattern C split artifact, not Antora 3, upstream not fork | active | Load before Antora 3 extension/hub defaults; hub proposal `antora-next-shell.adoc`; repo `antora-supplemental/antora-solidstart` |
| `docs-hub-link-invalidate` | repository_dispatch, link-cache-invalidate, link validator cache, LINK_VALIDATOR_INVALIDATE_SOURCES, LINK_VALIDATOR_INVALIDATE_URLS, aggregator hub, surgical invalidation, DOCS_HUB_DISPATCH_TOKEN, notify docs hub, multi-hub, dlang-supplemental/docs, antora-supplemental/docs | active | Multi-hub table in skill; org reusable in `ORG/.github`; hub how-tos on each aggregator |
| `subscribe-docs-hub-rebuild` | subscribe docs hub, repository_dispatch listener, docs-source-updated, extension-updated, notify-docs-hub.yml, notify-docs-hub-extension.yml, DOCS_DISPATCH_TOKEN, hub deploy.yml, antora-github-deploy-template, wire new playbook, content source poke hub, site-rebuild v1, scaffold without update-consumers, redeploy docs site on push | active | Subscriber required on hub; prefer GitHub CI auto-notify (`notify-docs-hub.yml` + dispatch token) with quiet `gh api` dispatch fallback when CI notify is missing/unset; pairs with `antora-extension-consumers` for pins only |
| `hub-home-overview` | hub home component, `name: home`, `site.start_page: home::index.adoc`, Overview nav, portal H1, `/docs/docs/` avoid, Dev-Centr hub pattern | active | Pairs with `antora-org-site`. Playbook `schema_org_name` / `schema_org_url` |
| `update-consumers` | update consumers, bump dependents, recursive fan-out, consumers of consumers, discover dependents after ship, specialization scan | active | Generic BFS; loads `update-consumers.when` specializations |
| `antora-extension-consumers` | Antora extension consumers, antora-supplemental topics, `topic:antora-search-chat`, SemVer git pins, uses-* rename | active | specializes: update-consumers; topic = repo name |
| `antora-registry-ready` | Antora extension/theme/paint/UI bundle create or edit, registry.antora-supplemental.org, antoraRegistry block, @color-schemes, preview.png, antora-light-theme / antora-dark-theme topics, engines.antora, +antora.N, Antora 3 vs 4 compat, catalog-sync, theme not listed | active | Always-on rule in `agents/engineering/antora.md`; pairs with `antora-extension-consumers`, `tag-release` |
| `link-registry` | link registry, named links, `{url-...}` attributes, links:check, links:fix, literal URL rejected in CI, outbound link index, `needs: links` docs CI gate | active | Pairs with `antora-org-site`; tool repo antora-supplemental/link-registry |
| `public-readme` | README.md, README.adoc, public repo face, Best-README, code.dlang.org readme, npm readme | active | GitHub adapter default. DUB and npm need root `README.md`. Schema.org stays on the public HTML page |
| `draft-pr` | open/draft a pull request, `gh pr create`, PR title, PR summary | active | Voice in `skills/draft-pr/voice.md` |
| `code-provenance` | before agent edits, Git AI, git-ai, agent-v1, code provenance, unknown harness/model, AI blame, notes, provenance trailers, Harness trailer, Model trailer, former name agent-provenance | active | Native hooks or generic before/after checkpoints; separate user/harness/model; owned-only notes sharing; optional completed-note trailer exporter |
| `git-ai-guest-repos` | guest repos, upstream forks, Git AI notes on push, refs/notes/ai, proposing Git AI to a project, git-ai#2399 | active | No notes to guest remotes until the project agrees; #2399 install gate with self-verified fixes; drafted-first negotiation; post-push ls-remote check |
| `git-commit` | git commit, commit message, commit staged/unstaged changes | active | User ask **or** end-of-run (`general/end-of-run.md`) |
| `push-code` | pushing code, git push, push changes, push to remote; end of agent run; batched push after parallel workers (GIT_CLOSEOUT) | active | Logical commits then push; standing end-of-run auth; workers commit-only in swarms |
| `github-repo-access` | github permissions, viewerPermission, can't push, push, member role, push vs PR, branch protection, record github access | active | Probe + cache in `machine.md`; routes push vs PR (`general/github-push-routing.md`) |
| `owned-changelog` | changelog, changelog-details, backfill from git, functional change in owned project, save this report, save the prompt, historical context, migration notes, analysis doc, stray root files, changelog-details/history | active | Match existing repo style; history artifacts → `changelog-details/history/`, never repo root |
| `env-names-registry` | env vars, `.env.example`, `environment-variables.adoc` (5-column table); names only | active | Never store secret values |
| `outdated-code-protocol` | Context7 unavailable, stale APIs, local library-docs fallback | active | Fallback when Context7 missing |
| `issue-reports` | issue report, bug report, blocker, upstream coordination, `gh issue create` | active | When filing warranted — not after every owned-repo change; Community discussions → `github-community-discussions` first |
| `github-community-discussions` | GitHub Community discussions, `orgs/community`, `community/community`, `DISCUSSION_TEMPLATE`, `source:ui`, Product Feedback, `gh discussion create` community, paste pack | active | UI+template only; never API/CLI create; standalone (`.issues` optional) |
| `issues-repo-record` | record issue/PR to `.issues`, `submissions/`, `gh --attach`, push ISSUES_REPO | active | Always commit+push; prefer `--attach`; `images/` = backup; pairs with `issue-reports` |
| `polyglot-ci` | GitHub Actions, release.yml, win/mac/lin/BSD, polyglot pack, action versions, Node 20 deprecation, dependabot.yml | active | Expands `release-targets` patterns; macOS arm64 only; verified node24 action majors + monthly grouped `dependabot.yml` (`general/github-actions-versions.md`) |
| `release-targets` | release architectures, common/desktop/lab/omnibus, common/2026, patterns.sdl, win/lin x64 arm64 defaults | active | Year-dated sets; detail `general/release-target-patterns.md` |
| `package-formats` | package formats, Snap/Flatpak, MSI/winget, .pkg/.dmg, Homebrew tap, .deb/.rpm, nfpm, AUR, Nix flake, container, systemd | active | Defaults per software type with reasons; pairs with `release-targets`, `polyglot-ci` |
| `secret-pipe` | mint/rotate/move tokens, gh secret set, Bitwarden, secret never printed | active | Pipes and in-memory only; quarantine secret files per `general/agent-workspace-migrate.md` |
| `record-rule` | make that a rule, save this rule, record a rule, persist preference, agent-rules layer; update AI rules/skills; sync harness + template | active | Routes to portable/org/project/harness-local per `harness-boundary` |
| `self-host-fonts` | Google Fonts, Fontsource, `@fontsource`, FOUC, preload woff2, self-host fonts, CDN webfonts | active | Prefer bundled fonts; never wait on CDN for paint |
| `typeface-selection` | choose fonts, type foundry, typography quality, Google Fonts vs retail, optical sizing, variable font, Colophon Lineto Klim, UI font stack | active | Pairs with `self-host-fonts`; detail `general/type-foundries-and-font-quality.md` |
| `font-project-lock` | project font lock, .devcentr/fonts.sdl, Fontsource npm, paid vs OSS, retail license, Vite Flutter Antora VAE typography pin | active | Catalog `catalogs/project-typefaces.sdl`; detail `general/font-project-lock.md` |
| `web-crawlability` | public website/content route, sitemap.xml, robots.txt, crawler/indexing, SSR/SSG/prerender, empty app container, RSS/Atom, schema.org, JSON-LD | active | Meaningful raw HTML; generated discovery files; Schema.org JSON-LD; CI maintenance checks |
| `agent-operable-web-ui` | interactive web app for AI agents, WebMCP, document.modelContext, registerTool, toolname, UI SDK, vercel-labs/ui, @ui-sdk/core, createAgent, registerTools, snapshot/query/act, avoid DOM scraping, Web Band B agent UI | active | Progressive semantic state/action layer (WebMCP + UI SDK beta reference); `allow` gates + server authz; N/A for static sites; `general/agent-operable-web-ui.md` |
| `demo-site-wiring` | interactive demos, new UI concept / layout / chrome / windowing idea, demos browser/index, demo breadcrumb, VCS logo on demo chrome, lay demo copy, selector hub, separate variant pages, variant tabs, mockup-as-nav, multi-variant desk, intro anchoring screenshot/mockup, org-site demo catalog, Edge Bar, context edges, Antora stack demo, facto-stack demo, demo-data, demo-pages | active | Auto on UI invent/ship (owned orgs); selector→pages default; public HTML includes Schema.org JSON-LD; Antora fixtures → pair `antora-org-site` `demo-data.md`; grandfather old demos; no push/PR suppress |
| `tool-inventory` | tools changed, record tool inventory, update local tool list snapshot | active | Harness-agnostic; writes via `machine.md` or `TOOL-INVENTORY.md` |
| `logo-svg-marks` | create product logo/icon/favicon SVG on first scaffold or brand pass; `assets/icons`; glyph/mark/mono; redo logo; hideous icon | active | **First try** via Opus design subagent — not only after rejection |
| `web-ui-design-references` | good design, better design, visual polish, website UI inspiration, redesign landing page, draw inspiration from good website designs, avoid generic AI/Tailwind defaults, notable-web-ui-designs.adoc | active | Loops into `general-knowledge` `reference/notable-web-ui-designs.adoc` + `ai-site-design-contract.adoc`; requires date added + direct Wayback snapshot in source; detail `general/web-ui-design-references.md` |
| `ux-defaults` | sign-in, login, join, sign-up, auth pages, tabbed Sign in / Join or Log in / Sign up switcher, Join now footer link, mobile/phone header, hamburger menu vs dual-row header, header slot priority, page role, advisory UX defaults | active | Advisory defaults (not view-check rules); HCI Nerdz `ux-defaults.adoc`; detail `general/ux-defaults.md` |
| `view-conformance` | page layout, mobile header/nav, edge inset, tap/touch target size, WCAG 2.2 target size, aria-disabled buttons, OAuth not enabled, tooltip or click hint, iOS input zoom, clipped/truncated text, card grid, page class, data-view-check-page, data-view-check-ignore, view-check | active | HCI Nerdz `view-conformance.adoc` + `dev-centr/view-check`; detail `general/view-conformance.md` |
| `diagram-svg-output` | create/render/export/edit diagram, flowchart, architecture map, sequence diagram, Mermaid, PlantUML, Kroki, Graphviz, diagram SVG, themed SVG, dark/light diagram, web-compatible SVG | active | Runtime-inline host default; external adaptive + fixed/paired modes; semantic token presets |

## Adding a skill (checklist)

- [ ] One job per skill; `description` is trigger words only (not a lay summary)
- [ ] Create `skills/<name>/SKILL.md` + progressive-disclosure siblings
- [ ] Install per `$CODE_ROOT/harness.md` (`SKILLS_INSTALL` → `$SKILLS_DISCOVERY_ROOT/<name>/`)
- [ ] Add row to this catalog
- [ ] Optional one-line pointer in `AGENTS.md`
- [ ] New agent chat → verify discovery or direct read

## Deprecating

Mark `deprecated`, point to replacement, remove discovery install after team notice. Changelog entry in this repo.

**Removed:** `writing-news-vs-blog` (router) — replaced by `writing-news` + `writing-blog`.

**Renamed:** `write-skill` → `write-a-skill` (slug was ambiguous with “write” as a verb).
