---
name: org-wiki-hybrid
description: >-
  Use when offloading living, fast-moving reference docs, templates, or
  collaborative catalogs outside the Antora 3 compile pipeline; antora-wiki;
  hybrid wiki; @antora-supplemental/wiki-bridge; wiki: macro; wiki-callout;
  Special:AntoraBridge; multi-tenant wiki; private collaborative wiki;
  wiki.<domain>; <domain>/wiki; team.<domain>/wiki; Domain Connect wiki
  onboarding; /.well-known/design-system.kdl wiki theming; tenant registration.
---

# Org Hybrid Wiki (`antora-wiki`)

Standard pattern for moving fast-changing reference tables, operational notes, templates, and agent-edited catalogs out of the deterministic Git/Antora compile loop into the shared multi-tenant **`antora-wiki`** service (`antora-supplemental/antora-wiki`), while keeping versioned normative specs in Antora 3.

## When to use Antora vs. the hybrid wiki

| Surface | Put here | Why |
| --- | --- | --- |
| **Antora 3 (`{org}/docs`)** | Versioned specs, tutorials, approved policy, changelogs | Deterministic Git review, version pinning, Kroki/STEM build |
| **Hybrid Wiki (`antora-wiki`)** | Living reference matrices, templates, collaborative notes, agent catalogs | Sub-second D1/SQLite + FTS5 edits with scheduled atomic Git backups |

## Architecture (Two-Turn Exchange)

1. **Antora -> Wiki (`@antora-supplemental/wiki-bridge`):**
   * Resolves `wiki:Page_Title[Label]` inline macros and `wiki-callout::Page_Title[...]` block macros against `GET <wikiUrl>/api/v1/slugs`.
   * Emits `_/wiki-bridge/manifest.json`, addressable section HTML fragments, and search chunks.
   * When `syncOnPublish: true` and `ANTORA_WIKI_TOKEN` is set, pushes the manifest to `POST <wikiUrl>/api/v1/antora/ingest` on `sitePublished`.
2. **Wiki -> Antora:**
   * Authors write `[[docs:coord]]` links and `{{#antora:coord|section=...}}` live transclusions.
   * Drift shows up in `Special:AntoraBridge`.

## Shared multi-tenant service & routing

Register orgs as tenants on the hosted wiki (`POST /api/v1/tenants`, migration `0002_multi_tenant.sql`) rather than standing up redundant single-tenant servers unless full infrastructure isolation is required.

* **Visibility:** `public` (open reference wiki) or `private` (privately collaborative team wiki behind Cloudflare Access / OIDC; hidden from anonymous `/api/v1/tenants`).
* **Preferred URL layout (depth-1 origins):**
  * Public: `<domain>/docs` + `<domain>/wiki` (edge-routed; `docs.<domain>` and `wiki.<domain>` remain `301` URL-bar shortcuts)
  * Private: `team.<domain>/docs` + `team.<domain>/wiki` (shares one Access/OIDC gate; avoids depth-2 `team.docs.<domain>` and `wiki.docs.<domain>` Universal SSL wildcard gaps)
  * DNS-only fallback: `wiki.<domain>` (`routing_mode: "subdomain"`).
* **Request routing:** resolves via `X-Wiki-Tenant` header -> `Host` (`custom_hostname`) -> `/o/:slug` prefix -> `default`. Edge routers forwarding subpaths set `X-Wiki-Tenant` and `X-Forwarded-Prefix`.

## Automated domain onboarding

* **Subdomain DNS (open standard):** use **Domain Connect** (`GET /api/v1/tenants/:slug/dns/onboarding` probes `_domainconnect.<apex>` TXT via DoH and emits a 1-click synchronous consent URL from `deploy/domain-connect/devcentr.org.antora-wiki.json`), paired with Cloudflare for SaaS Custom Hostnames for TLS, plus Tier-3 manual `CNAME` / `TXT` records.
* **Subpath reverse-proxy routing (open-web gap):** no cross-provider protocol exists yet (see `general-knowledge` `explanation/infrastructure/org-web-surface-architecture.adoc` — "Edge Route Connect"). Supply the generated Cloudflare Worker route snippet as the interim mount.

## Design-system sync

Point each tenant's `design_system_url` at the org's machine-readable spec (`https://<domain>/.well-known/design-system.kdl`) and refresh via `POST /api/v1/tenants/:slug/design-system/refresh`. The service compiles and caches `--hybrid-*` / `--cs-*` custom properties and injects `<style data-tenant-design-system>` into SSR HTML.

## Shared catalog & declarative customization

* **Shared read-only catalog contract:** PackageHub (`packagehub.dev`) and Antora Extensions Registry (`registry.antora-supplemental.org`) keep specialized storefronts rather than merging into an extensible-schema meta-UI. Both expose read-only `GET /api/catalog/v1/snapshot` (`ETag`, `If-None-Match` -> `304`, CORS `*`, opaque namespaced `facets`) — zero OAuth app registration required for public browsing.
* **Wiki consumer:** `antora-wiki` reads `WIKI_CATALOG_URL` (default `https://registry.antora-supplemental.org/api/catalog/v1/snapshot?target=wiki`) via `GET /api/v1/catalog/extensions`.
* **Three-tier escape hatch (hosted vs. code hacking):**
  1. **Declarative hosted artifacts only** (`design-system`, `paint`, `wiki-template-pack`) installed via `POST /api/v1/tenants/:slug/extensions/install`. Executable plugin kinds (`antora-extension`, `server-plugin`, `script`) are explicitly rejected on the shared Worker.
  2. **External automation** via REST API, WebMCP, webhooks, or an org-owned edge Worker at `<domain>/wiki/*`.
  3. **Lossless self-hosted eject** from the atomic Git backup (`pages/`, `templates/`, `meta/`) onto Cloudflare Workers or Node 24 when teams need custom server code.
* **Chrome separation:** public readers on custom domains see zero host-service chrome; any future admin rail lives in an isolated Shadow DOM Context Edge visible only to authenticated tenant admins.

## Related

* **`antora-org-site`** — Antora 3 hub layout, depth-1 origins, and `@antora-supplemental/design-system`
* **`subscribe-docs-hub-rebuild`** — `repository_dispatch` rebuild signals (including `design-system.kdl` path triggers)
* **`dev-centr/general-knowledge`** — `explanation/infrastructure/org-web-surface-architecture.adoc`
