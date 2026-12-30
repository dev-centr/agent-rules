---
name: agent-operable-web-ui
description: >-
  Use when designing, scaffolding, or extending ANY web site or app—marketing
  site, landing page, docs hub, form workflow, SPA, or dashboard; WebMCP,
  document.modelContext, navigator.modelContext, registerTool, toolname,
  tooldescription, Vercel UI SDK, shadcn UI SDK, ui-sdk, vercel-labs/ui,
  @ui-sdk/core, createAgent, registerTools, snapshot, query, act, agent bridge,
  avoiding DOM scraping or screenshot traversal, or checking Web Band A
  agent-operable UI.
---

# Agent-operable web UI (WebMCP)

Apply [`general/agent-operable-web-ui.md`](../../general/agent-operable-web-ui.md) and consult the canonical Dev-Centr docs in `general-knowledge`:

- Reference: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/reference/agent-operable-web-ui.adoc`
- How-to: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/how-to/add-agent-operable-web-ui.adoc`
- Web class matrix: `$CODE_ROOT/github.com/dev-centr/general-knowledge/docs/modules/ROOT/pages/explanation/architecture/classes/web.adoc`

## Workflow

1. **Apply mandatory WebMCP (Web Band A) to every web surface—no marketing/static exemption:**
   - **Marketing, landing, and docs sites:** pair with skill `web-crawlability` AND register feature-detected `document.modelContext` entry-point/navigation tools (`get_site_entrypoints`, login/app/docs/pricing routes) plus declarative `<form toolname tooldescription>` on any HTML forms.
   - **Existing interactive SPAs:** feature-detect `document.modelContext` (not deprecated `navigator.modelContext`) and register typed domain tools via `document.modelContext.registerTool(...)`.
   - **New or cross-framework UI primitives:** optionally evaluate **Vercel UI SDK** (also known as **shadcn UI SDK**, `vercel-labs/ui`, Apache-2.0, beta — `@ui-sdk/core` + framework adapter + `createAgent` + `registerTools`); pin beta versions intentionally.
   - **SolidJS version floor:** all new SolidJS / SolidStart sites and apps MUST target **SolidJS v2.0+ (`solid-js >=2.0.0 <3`, `@solidjs/web >=2.0.0 <3`)** for `@ui-sdk/solid` compatibility (Solid 1.x is unsupported). Never scaffold Solid 1.x.
2. **Wire safety and provenance:**
   - Gate destructive, billing, permission, account, and external-send actions with explicit human confirmation (`allow` hook or modal).
   - Keep server-side authn/authz authoritative for every request.
   - Tag agent-originated state updates (e.g., `details.source === "agent"`) and keep secrets out of snapshots, labels, and tool payloads.
3. **Verify:**
   - Inspect registered tools / `snapshot()` for clear, secret-free labels and canonical routes.
   - Test entry-point tools or `query()` on closed/virtualized controls without DOM traversal.
   - Confirm destructive mutations pause or block at the `allow` gate.
   - Confirm clean no-op fallback when `document.modelContext` is `undefined`.
