# JavaScript and TypeScript one-off script runner

Prefer **`bun run <file>`** (or `bun -e ...`) over `node`, `npx`, `tsx`, or `ts-node` when executing short-lived, one-off JS/TS scripts, helper checks, and ad-hoc agent invocations — **when `bun` is installed**.

## Core rule

| Task | Use | Avoid |
| --- | --- | --- |
| One-off JS/TS script | `bun run <file>` | `node <file>`, `tsx <file>`, `ts-node <file>` |
| Inline one-liner | `bun -e "<expr>"` | `node -e "<expr>"`, `npx tsx -e ...` |
| Project-installed binary | `pnpm exec <bin>` (or `node_modules/.bin/<bin>`) | `npx <bin>` |
| Uninstalled one-off CLI | `pnpm dlx <pkg>` (or `bunx <pkg>`) | repeated `npx <pkg>` |
| Package management | Project's package manager (`pnpm` by default) | migrating lockfiles to Bun unasked |
| Long-lived dev/mock/preview server | Project server manager (Rundock) | bare `bun run` / `node` server in terminal |

## Why

- **Cold-start overhead:** Bun (JavaScriptCore) typically starts significantly faster than Node (V8) for short-lived CLI scripts and runs TypeScript natively without `tsx`/`ts-node` transpilation overhead.
- **Avoid `npx` tax:** Repeated `npx` calls pay package-resolution, wrapper-process, and Windows real-time antivirus scan overhead on every invocation.
- **Package manager stays separate:** You do **not** need to migrate `package.json`, dependencies, or lockfiles away from `pnpm`. Bun is used here strictly as the fast script runner.

## Batch or persist hot helpers

If an agent invokes the same script or helper repeatedly in a loop:

1. Batch the work into a single script invocation (pass a list or JSON payload instead of spawning dozens of processes).
2. For frequently reused tooling, prefer a compiled native binary or a lightweight persistent daemon/service rather than repeatedly cold-starting any JS runtime.

## Server boundary

`bun run` for a **long-lived dev, mock, preview, or watch server** is still a server and must go through the service manager (`general/service-manager.md`, skill `service-manager`). This rule applies only to short-lived one-off scripts that exit promptly.

## Fallback to Node

Keep `node` installed and fall back to `node` when:

- `bun` is not installed on the machine.
- A script depends on V8-specific native add-ons (`node-gyp` or N-API edge cases).
- A script hits a niche Node API incompatibility under Bun.

## Related

- `general/node-cli-install.md` — package install locations (`pnpm`, no home-dir installs)
- `general/service-manager.md` — dev/test/preview server management
- `general/agent-host-performance.md` — preventing host freezes, runaway shells, and process-spawn storms
