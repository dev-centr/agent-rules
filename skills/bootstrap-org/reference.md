# bootstrap-org reference

Agent loads this after `SKILL.md`. Commands assume GitHub `gh` unless the profile chose another forge.

## SDL profiles

Authoritative inventory is `profiles/catalog.sdl` plus one file per name. Do **not** keep a second name table in this file.

Compiled JSON (`profiles/catalog.json`) is a build artifact of those SDL files. The public selector on https://devcentr.org/skills/?cat=bootstrap is compiled from the same tree at site build — not a hand-maintained copy.

Merge order: catalog `defaults` → file or inline `profile` → user sentences in the prompt.

- `skip "…"` tags add to the skip-unless table for this session.
- `session_scope` sets the phase checklist; they may widen it.
- `site { if_auth { host "netlify" } }` applies only when they confirm login/dynamic this session.
- Unknown tags: keep them, do not fail. Do not invent a new built-in name mid-session; extra files live beside the catalog if they asked to save one.

These profiles stay classic SDL because the catalog reader and the site compiler read SDL. No Extended SDL/XDL. Strings are quoted; nested blocks as in the catalog.

## Skip unless

| Thing | Skip unless |
| --- | --- |
| New org at all | Named public story + several shippable projects |
| `.github-private` | Member-only text that **differs** from public |
| Notable-repo lists on profile | Never (site/docs instead) |
| Custom domain / CNAME file | Domain bought and TXT-verified |
| New static site / `{org}.github.io` | No homepage on any host is being imported in this init |
| Cloudflare orange-cloud in front of github.io | Never |
| Private team docs | Members + secrets |
| Org `infra` / Pulumi | DNS/email/keys they would otherwise copy again |
| News feed | Something actually newsworthy |
| Blog route | Essays that are not news |
| Workflow templates in `.github` | They will publish org starter workflows |
| Agent-rules overlay (`{org}/agent-rules`) | House-owned org this hive is initializing (not a third-party org) |
| DUB org Actions secrets (`DUB_REGISTRY_USER` / `DUB_REGISTRY_PASSWORD`) | Org primary language is D, or this session publishes to code.dlang.org |
| Legal entity / bank / Workspace | They asked this session |

## `gh` snippets

Org metadata (website = public site):

```powershell
# blog = the public homepage. Use the imported site URL when init brought one in.
gh api -X PATCH orgs/{org} -f name='Display Name' -f description='One line.' -f blog='https://{public-site}' -f company='@org' -f location='...'
gh api orgs/{org}/repos --jq '.[].name'
```

Public profile repo:

```powershell
gh repo create {org}/.github --public --confirm
# content: profile/README.md  +  profile/assets/  (+ optional root README for maintainers)
```

Agent rules wrapper (after `.github` exists - not inside it). **House workflow** for orgs this hive owns, not a requirement for every GitHub org:

```powershell
pwsh $CODE_ROOT/github.com/dev-centr/agent-rules/scripts/setup-org-agent-rules-wrapper.ps1 -Org {org}
```

Creates `{org}/agent-rules` with a pointer README and overlay `AGENTS.md`. Does **not** add a git submodule (a SHA pin goes stale). Writes `AGENT-RULES.md` in `{org}/.github`. Shared rules: clone/fetch `dev-centr/agent-rules` as `AGENT_RULES_PATH`. Shared changes: PR that repo. Org-only: commit the wrapper.

`DOCS_TEMPLATE` in the overlay is a URL (default `https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md`). The same URL is in `{org}/.github/AGENT-RULES.md`, so a clone of the org `.github` repo or the wrapper still shows the choice without a machine-local Cursor settings file. Pass `-DocsTemplateUrl` when intake chose a different template. Do not paste the template body into the org repo.

Skip this script for orgs the user does not own.

Git submodules record one commit. `git pull` on the wrapper does not float `dev-centr/agent-rules`. Dependabot can bump a SHA, but that is still a pin. House orgs therefore **point** at the canonical repo instead of vendoring it.

Visibility if they created `.github` private by mistake:

```powershell
gh repo edit {org}/.github --visibility public
```

Repo About (description + homepage). Homepage selection:

| Repo kind | `--homepage` |
| --- | --- |
| Product with its own domain / dedicated subdomain | That product URL |
| Main / marketing site repo (`{org}.github.io` or designated landing) | Org public site (org `blog`) |
| Other projects with org-hub docs | `https://docs.<org-or-custom>/<component>/` (hub component page, not a second Antora site) |
| Neither yet | Omit `--homepage` until one exists |

```powershell
# Library / CLI / tool → docs component (typical default)
gh repo edit {org}/{repo} --description '...' --homepage 'https://docs.devcentr.org/{component}/'

# Product with its own host
gh repo edit {org}/{product} --description '...' --homepage 'https://{product-domain}/'

# Org main / github.io site repo
gh repo edit {org}/{org}.github.io --description '...' --homepage 'https://{org}.github.io'
```

Transfer (REST, not `gh repo` alone):

```powershell
gh api -X POST repos/{owner}/{repo}/transfer -f new_owner={org}
```

Pages HTTPS / custom domain: follow general-knowledge **GitHub Pages custom domain** (grey-cloud). Poll Pages API; do not orange-cloud github.io.

## Repo essentials (new repos)

```bash
mkdir -p .github/workflows
cp "$AGENT_RULES_PATH/skills/polyglot-ci/dependabot.yml" .github/dependabot.yml   # github-actions, grouped, monthly
# plus the encoding-guard caller from general/text-encoding.md
```

Dependabot version updates need nothing else on GitHub Free: no org setting enables or blocks them; the file is the switch. If Actions is disabled for the repo, CI will not run on the Dependabot PRs, so there is nothing to tell you a bump broke the build. Action versions: `general/github-actions-versions.md`.

## Profile vs Settings

GitHub renders org profile from **`{org}/.github` / `profile/README.md`**. Views: `https://github.com/{org}?view_as=public` and `?view_as=member`.

Wrong audience = first-person maintainer notes, “start here”, duplicating Display name as H1, listing repos GitHub already shows.

## Site vs docs

- **Site** (`{org}.github.io` or custom domain): landing, news/blog routes, partner links, CTA to docs.
- **Docs hub**: teaching + reference; one public Antora (or peer) site per org — playbook + Pages live in **`{org}/docs`**, not nested under the marketing repo.
- Do **not** embed the public Antora hub in `{org}.github.io` (no `docs:build` into `public/docs/`). Website **links**; docs repo **publishes**. Skill `antora-org-site` owns hub wiring, cutover order, and refresh triggers.
- Generate `{org}.github.io` only when init is not importing a homepage on any host (Netlify, Cloudflare Pages, Vercel, a custom domain, or another Pages site). An imported homepage is the org site. Do not add a second static site or a stub beside it.

Private member docs (Access in front of static) are **not** the public hub. See Business Bootstrap org infra + general-knowledge Cloudflare Access how-to.

## News vs blog (reminder)

News = outward dated record. Blog = inward argument. Titles/stance stay in thin rules; bodies in `writing-news` / `writing-blog` skills.

## Email lanes (when phase 8 is in scope)

Do not pick one ESP for everything.

| Lane | Job | Lean default (see BB) |
| --- | --- | --- |
| Human / org mail | Inbox, Gmail send-as | Routing inbound + dedicated human SMTP |
| Product / app mail | Transactional API | ESP on a **subdomain**, not apex |
| Marketing journeys | Campaigns / events | Separate vendor and host |

Tracking hostnames (`links`, not `click` unless making a privacy claim); do not mix lanes on apex. Encode DNS in `{org}/infra` when they would otherwise paste records twice.

## Pitfalls

1. **`.github` is private** → profile looks vacant. Make it public.
2. **Profile text in repo-root `README.md`** → GitHub ignores it for the org landing. Use `profile/README.md`.
3. **Personal-account stubs** (`user/{org}-private`, leftover Actions) after a transfer. Move or delete; the real private org bootstrap is `{org}/.github-private` only if needed.
4. **Rename leftover**: remotes vs hive folder vs in-repo URLs; do not treat the org directory as one git repo.
5. **Cloudflare proxy + github.io** → redirect loops. DNS-only for that CNAME. MX/TXT on the same zone are fine.
6. **Antora** `GITHUB_TOKEN` cannot clone **other** private org repos.
7. Playbook `start_path` missing on the source default branch.
8. Theme pin to a one-off `2.0.0` instead of the org’s current v2 line.
9. Dual copies after a failed transfer — merge unique commits, delete the leftover remote.
10. Brand assets only in the site **or** only in `.github`.
11. Forks-org over-sync: prefer `.clones` + selective rebrand over mirroring every upstream repo live.
12. Registry identity (npm, DUB, …) does not follow GitHub transfer until package metadata is updated.
13. **github.io beside an imported homepage.** A Netlify, Pages, or custom-domain site that arrived with the project is already the homepage. Creating `{org}.github.io` duplicates it.
14. **Per-repo `DUB_REGISTRY_*` secrets** when the org can store org secrets. Init once at the org (skill `publish-to-dub`, § Init org secrets).

## Hand-off (do not duplicate)

Capability-area literature stays in Business Bootstrap. Fast path page: `business-bootstrap` **Fast org bootstrap**.

- Stage defaults, stack map, bootstrap org email, org infra repo pattern
- Vibe coding / agent skills bootstrap (AI studio — sibling, not this skill)
- Agent-rules shop: `skills/BOOTSTRAP.md` (installing skills, not orgs)
