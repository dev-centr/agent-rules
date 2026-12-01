# Agent-operable web UI (WebMCP)

**WebMCP** (`document.modelContext`) is a mandatory **Web Band A** baseline across **all** new web designs—including marketing, landing, brochure, and documentation sites as well as interactive web apps. Even marketing pages act as entry points where agents look for sign-in, app launch, docs search, pricing, or contact forms.

## Tiers by web surface

1. **Marketing, landing, and docs sites (mandatory baseline):** pair `general/web-crawlability.md` with lightweight feature-detected `document.modelContext` entry-point/navigation tools (`get_site_entrypoints`, `navigate_to_login`, `open_app`, docs search) plus declarative `<form toolname="..." tooldescription="...">` on any HTML forms.
2. **Existing interactive SPAs:** register typed domain queries and gated actions via feature-detected `document.modelContext.registerTool(...)`. Always target `document.modelContext` (not the deprecated early-2026 `navigator.modelContext` alias) and no-op cleanly when absent.
3. **New or cross-framework UI primitives:** optionally evaluate **Vercel UI SDK** (also known as **shadcn UI SDK**; `vercel-labs/ui` / `ui-sdk.dev`, Apache-2.0, public beta `0.1.0-beta.x`, `@ui-sdk/core` + framework adapters + `createAgent` / `registerTools`). WebMCP is mandatory; UI SDK stays an optional beta reference implementation rather than a forced dependency.

## SolidJS version floor (mandatory)

- Because WebMCP is mandatory and `@ui-sdk/solid` targets **SolidJS 2.0** (`solid-js >=2.0.0 <3` and `@solidjs/web >=2.0.0 <3`; Solid 1.x is unsupported), all new SolidJS and SolidStart web sites, docs shells, and web apps MUST use **SolidJS v2.0+ (`>=2.0.0 <3`)**.
- Do not scaffold new web projects on Solid 1.x. When retrofitting existing Solid 1.x sites for WebMCP, either upgrade to Solid 2.0+ (required for `@ui-sdk/solid`) or wire plain feature-detected `document.modelContext` until the Solid 2.0+ upgrade lands.

## Safety and provenance rules

- **Gate destructive and external-effect mutations:** intercept delete, billing, permission, account, and external-send actions behind explicit human confirmation (`allow` hook or confirmation flow).
- **Keep server authorization authoritative:** client-side agent gates never replace server authentication, RBAC, CSRF/origin checks, or tenant isolation.
- **Record provenance and protect secrets:** tag agent-initiated changes (`details.source === "agent"` or equivalent) and never expose tokens or secrets in labels, `snapshot()` output, or tool payloads.

## Canonical docs

- Reference: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/reference/agent-operable-web-ui.adoc` (`https://docs.devcentr.org/general-knowledge/reference/agent-operable-web-ui/`)
- How-to: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/how-to/add-agent-operable-web-ui.adoc` (`https://docs.devcentr.org/general-knowledge/how-to/add-agent-operable-web-ui/`)
- Web Band A matrix: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/classes/web.adoc`
