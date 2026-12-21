---
name: subscribe-docs-hub-rebuild
description: >-
  Use when wiring a new Antora docs hub or playbook that depends on
  antora-supplemental extensions, themes, compose packs, or remote content
  sources; subscribe docs hub to repository_dispatch; docs-source-updated;
  extension-updated; notify-docs-hub.yml; notify-docs-hub-extension.yml;
  DOCS_DISPATCH_TOKEN; DOCS_DISPATCH_TOKEN missing or unset; dependency released so rebuild and redeploy consumers; rolling release moved, redeploy hubs; facto-stack or Valentus release signals hubs; frozen lockfile keeps old facto-stack sha; pnpm update facto-stack lockfile-only; docs-hub-extension-dispatch.yml; notify-hubs job; deploy.yml listener; hub rebuild poke; site-rebuild v1;
  antora-github-deploy-template; scaffold hub CI without update-consumers fan-out.
---

# Subscribe docs hub rebuild signals (v1)

Star topology: **sources poke the hub** → hub runs a full Antora generate → Pages. No polling, no subscriber UUID registry. Architecture narrative: antora-supplemental/docs `site-rebuild.adoc` (v1).

## When to load

* **New hub or playbook** in `{org}/docs` (or greenfield from `antora-github-deploy-template`) that aggregates content sources and/or `@antora-supplemental/*` UI.
* **Adding** a new `content.sources` entry or wiring another extension/theme/pack the hub consumes.
* **Fixing** a hub that only rebuilds on `push` to `main` (component pushes never refresh the public site).

Pair with skill **`antora-org-site`** for playbook layout; pair with **`antora-extension-consumers`** for GitHub `topic:*` pins and provider/facto-stack rules only — not for dispatch wiring.

## Subscriber side (required on the hub)

The **Antora playbook repo** (`{org}/docs`) must listen on its deploy workflow.

### Event types

| Type | Meaning |
| --- | --- |
| `docs-source-updated` | A playbook content source pushed docs |
| `extension-updated` | Theme, UI bundle, extension, or compose pack changed |
| `link-cache-invalidate` | Optional surgical link-validator invalidation (skill **`docs-hub-link-invalidate`**) |

### Workflow `on:` block

Add `repository_dispatch` beside existing `push`, `workflow_dispatch`, and PR triggers:

```yaml
on:
  push:
    branches: [main]
  workflow_dispatch:
  repository_dispatch:
    types: [docs-source-updated, extension-updated, link-cache-invalidate]
```

### Deploy job must not be push-only

Pages deploy often gates on `github.ref == refs/heads/main`. **Also allow** `github.event_name == 'repository_dispatch'` so a poke from another repo still publishes.

Example pattern (exemplar: `antora-supplemental/docs` `.github/workflows/deploy.yml`):

```yaml
deploy:
  if: >
    github.event_name != 'pull_request' &&
    (github.ref == 'refs/heads/main' || github.event_name == 'repository_dispatch')
```

Optional: resolve `github.event.client_payload.ref` for checkout when dispatch carries a non-default branch.

### References

* Exemplar hub workflow: https://github.com/antora-supplemental/docs/blob/main/.github/workflows/deploy.yml
* Greenfield template: https://github.com/antora-supplemental/antora-github-deploy-template
* How-to prose: https://docs.antora-supplemental.org/antora-deployment/#auto-rebuild-when-content-sources-or-extensions-update

## Publisher side (prefer GitHub CI automation; quiet agent fallback)

**Preferred:** let **GitHub Actions** detect docs pushes and trigger the hub automatically via `repository_dispatch` (`notify-docs-hub.yml` + org/repo secret `DOCS_DISPATCH_TOKEN` or `DOCS_HUB_DISPATCH_TOKEN`) instead of relying on agents to redeploy hubs manually.

1. **Canonical reusable caller (standard across all owned orgs):** copy a thin `.github/workflows/notify-docs-hub.yml` into every content-source repo calling `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main` (template: https://github.com/antora-supplemental/antora-workflow-templates).
   ```yaml
   name: Notify docs hub

   on:
     push:
       branches: [main]
       paths:
         - "docs/**"
         - "antora.yml"
     workflow_dispatch:

   permissions:
     contents: read

   jobs:
     notify:
       uses: antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main
       # Optional: override target hub(s) (space-separated). Defaults to "${github.repository_owner}/docs".
       # with:
       #   hubs: "dev-centr/docs dev-centr/team-docs"
       secrets:
         DOCS_DISPATCH_TOKEN: ${{ secrets.DOCS_DISPATCH_TOKEN }}
   ```
   * **Multi-hub or team-only sources:** pass `with: hubs: "org/docs org/team-docs"` (space-separated).
   * **Core marketing sites publishing `design-system.kdl`:** add `"public/.well-known/design-system.kdl"` to `paths:` so brand token changes automatically rebuild docs.
   * **Ref semantics:** the reusable workflow always sends `client_payload[ref]=main` (the **hub** checkout ref) and records the source branch as `client_payload[source_ref]=${GITHUB_REF}`.
   * **Extensions/themes/packs:** continue using `notify-docs-hub-extension.yml` (`extension-updated`).
2. Bulk install across all umbrella orgs: `pwsh $AGENT_RULES_PATH/scripts/wire-docs-hub-notify.ps1` (scans every org's `docs/` and `team-docs/` playbooks; uses detached worktrees when a repo is behind+dirty).
3. **Secret placement (`DOCS_DISPATCH_TOKEN`):** fine-grained PAT or GitHub App token with `contents: write` / `repository_dispatch` permission on target hub(s). **GitHub Free caveat:** org-level Actions secrets are only exposed to **public** repos — set a **repo-level** secret (`gh secret set DOCS_DISPATCH_TOKEN --repo owner/repo`) on private content-source repos. If unset, the reusable workflow warns in the summary and exits 0 (safe for forks).

**Quiet agent fallback (until GitHub CI auto-notify is active):** when an agent pushes `docs/**` changes to a content-source repo whose dependent docs hub is **not** yet auto-triggered by GitHub Actions (notify workflow missing, or `DOCS_DISPATCH_TOKEN` / `DOCS_HUB_DISPATCH_TOKEN` unset on org/repo):

1. Quietly trigger the dependent hub rebuild right after push:
   ```bash
   gh api repos/{org}/docs/dispatches \
     -f event_type=docs-source-updated \
     -f "client_payload[source]=<owner>/<repo>" \
     -f "client_payload[ref]=main" \
     -f "client_payload[sha]=<sha>"
   ```
2. **Suggest (or wire) the GitHub CI auto-notify workflow** (`notify-docs-hub.yml` + org dispatch secret) in lieu of repeated manual agent dispatches, and if the org secret is missing, add a one-time human task (`human-task-list`) to configure it.

**Do not** install publisher workflows on a brand-new extension until something actually depends on it — the hub subscription is what matters at scaffold time.

Link-only surgical notify uses **`DOCS_HUB_DISPATCH_TOKEN`** and reusable dispatch workflows; see skill **`docs-hub-link-invalidate`** (same star topology, different payload).

## Rolling-pin hubs: signal on release, refresh the lock (required)

A hub that pins a **rolling** line (`@antora-supplemental/facto-stack#v0.5`, Valentus `releases/download/v4/ui-bundle.zip`) must rebuild and redeploy by itself when that line moves. Three parts, all required:

1. **Hub listens.** Deploy workflow has `repository_dispatch: types: [docs-source-updated, extension-updated, link-cache-invalidate]` (see above).
2. **Hub refreshes the lock on `extension-updated`.** CI runs `pnpm install --frozen-lockfile` and `pnpm-lock.yaml` stores the **resolved sha** behind the `#v0.5` tag (for example `codeload.github.com/.../tar.gz/<sha>`), so a bare rebuild redeploys the old sha. In the hub's `build` job:
   * before the frozen install: step `Refresh rolling extension pins`, `if: github.event_name == 'repository_dispatch' && github.event.action == 'extension-updated'`, `run: pnpm update @antora-supplemental/facto-stack --lockfile-only`;
   * last step of the job: `Commit refreshed lockfile` (same `if`): `git add pnpm-lock.yaml`, commit, `git pull --rebase origin main && git push origin HEAD:main || echo "::warning::..."`. Without it the next ordinary `push` build restores the stale lock and silently downgrades the site. Job-level `permissions: contents: write` (copy the workflow's `pages`/`id-token` lines too). A `GITHUB_TOKEN` push does not retrigger workflows, so there is no loop.
   * Add a `pnpm update <pkg> --lockfile-only` for each **other** rolling git specifier the hub pins directly. Exact pins (npm `"0.2.3"`, `#v0.6.6`) are not rolling: those still need skill `update-consumers`.
3. **Producer signals after the release is complete.** The last job of the producer's `release.yml` (and of any manual re-roll workflow such as facto-stack `update-rolling-lines.yml`) calls the org reusable workflow once the GitHub Release, bundle assets and rolling tags exist:

   ```yaml
   notify-hubs:
     needs: release
     uses: antora-supplemental/.github/.github/workflows/docs-hub-extension-dispatch.yml@main
     with:
       release: ${{ github.ref_name }}
     secrets:
       DOCS_DISPATCH_TOKEN: ${{ secrets.DOCS_DISPATCH_TOKEN }}
   ```

   The consumer hub list lives **once**, in the `hubs` input default of `antora-supplemental/.github/.github/workflows/docs-hub-extension-dispatch.yml`. Add a new hub there when it lands on the facto-stack/Valentus rolling lines; drop it when it leaves them.

Producers wired: `facto-stack` (`release.yml`, `update-rolling-lines.yml`), `valentus-theme` (`release.yml`). Members of the pack (`site-nav-tree`, `antora-ui-chassis` packages, `page-context`, `soft-nav-page-toc`, ...) are pinned **exactly** inside facto-stack, so their releases reach hubs only through skill `update-consumers` (bump facto-stack's pin, release facto-stack, which then signals). Do not dispatch hubs straight from a pack member: the hub would rebuild the unchanged pack.

### Traps

* **Releases made with `GITHUB_TOKEN` do not fire `on: release` or `on: push: tags` workflows.** Do the signal inside the release workflow (a `needs: release` job), not in a separate workflow listening for the release.
* **Push-to-main notify is too early.** `notify-docs-hub-extension.yml` on `push: branches: [main]` fires before the tag, bundle and rolling alias exist, so the hub rebuilds the old line. It is fine as an extra, never as the release signal.
* **`client_payload.ref` is the hub's checkout ref**, not the producer's. Send `main`; put the producer ref in another field.
* **A missing secret looks green.** Notify jobs exit 0 when `DOCS_DISPATCH_TOKEN` is unset, so a run that says "success" may have notified nobody. Read the job summary (`Hubs NOT notified`) or run `gh secret list --org <org>` / `--repo`.
* **Token reach.** Hubs sit in many orgs. A fine-grained PAT has one resource owner, so it cannot dispatch across orgs; use a classic PAT, or a GitHub App installed on each org (mint per-org tokens with `actions/create-github-app-token`). Private hubs need the token to see them. The token needs `Contents: write` (the repository_dispatch permission) on each hub. A PAT is the user's, expires, and must be created by the human (skill `human-task-list`); never paste or print it.
* **Verify once, for real.** After wiring, `gh api repos/<hub>/dispatches -f event_type=extension-updated -f "client_payload[ref]=main"` and confirm the run's `Refresh rolling extension pins` and `Commit refreshed lockfile` steps and the lock sha.

## What this is not

| Do at scaffold / wire | Do after ship (`tag-release`) |
| --- | --- |
| Hub **`repository_dispatch`** listener | Skill **`update-consumers`** (BFS bump pins/changelogs via `topic:*`) |
| Optional notify workflows on sources | Required for **`facto-stack`** tag moves and direct git pin bumps on hubs |
| Manual `gh api …/dispatches` smoke test | Skill **`antora-extension-consumers`** for topic/pin semantics |

**`extension-updated`** triggers a full hub rebuild but **does not** change hub `package.json`. On hubs wired per "Rolling-pin hubs" it re-resolves the rolling `facto-stack` line in the lock (and commits it); exact pins stay untouched. Notify ≠ consumer fan-out — detail in **`antora-extension-consumers`** § Hub rebuild vs consumer pin fan-out.

**Do not** run **`update-consumers`** BFS when scaffolding a new hub or empty extension with no dependents.

## Checklist (agent)

1. Hub `deploy.yml` (or equivalent) lists all three dispatch types if the hub uses link-validator surgical mode; at minimum `docs-source-updated` and `extension-updated`.
2. Deploy job condition includes `repository_dispatch`.
3. Playbook `content.sources` and extension pins match **`antora-extension-consumers`** topics — separate skill, same hub.
4. Optionally copy notify workflows to repos that should auto-poke; confirm org secret name matches workflow (`DOCS_DISPATCH_TOKEN` for antora-workflow-templates).
5. After wiring, trigger one rebuild deliberately (`workflow_dispatch` or `gh api` dispatch) so new sources and assets go live.

## Related

* **`antora-org-site`** — one site per org, hub location, refresh overview
* **`antora-extension-consumers`** — SemVer git pins, `topic:*`, facto-stack provider rule
* **`docs-hub-link-invalidate`** — `link-cache-invalidate` payload and multi-hub table
* **`update-consumers`** — post-release dependent bumps (not scaffold); owns the generic "signal consumers when a dependency releases" rule
* **`site-rebuild.adoc`** — v1 vs v2 incremental roadmap
