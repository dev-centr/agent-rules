# macOS environment

Use this file when `ENVIRONMENT = mac` in your profile (or when you are clearly on macOS).

## Shell and OS

- Assume a modern **macOS** release. Recommend **Nushell** (`nu`) as the default shell (Dev-Centr standard), not zsh, for user-facing workflows—unless the user explicitly wants zsh/bash for a task.
- After installing tools that modify your shell environment, **open a new terminal** or reload config so `PATH` updates apply.
- **CLI registration:** CLIs we ship register in the FreeCLI canonical shim directory (`~/.local/bin` or `$XDG_BIN_HOME` for user scope); they do not append a private install folder to `PATH`. Skill `cli-shims`; detail `general/cli-shims.md`.

## Node and Python tooling

- Use **`pnpm`** for Node when the project uses it. For one-off tools: `pnpm dlx`; for project binaries: `pnpm exec`. Global CLIs: `pnpm add -g`. Never bare `pnpm add` / `npm install` from the home directory — detail: `general/node-cli-install.md`. For short-lived one-off JS/TS scripts, prefer `bun run <file>` over `node`/`npx`/`tsx` when `bun` is installed (`general/js-script-runner.md`, `node` fallback).
- Use **`uv`** instead of `pip` for Python when applicable. Scripts may install `uv` if it is missing.

## Git hosting CLIs

- Prefer **`gh`** (GitHub) and **`glab`** (GitLab) for operations that are not covered by MCP.
