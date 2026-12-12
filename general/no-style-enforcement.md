# No automated code-style enforcement

## Rule

Code layout is the author's call. Do not add automated style enforcement, and do not reformat code, unless the user asks.

Style enforcement means any of these:

- formatter checks in CI (`dprint check`, `prettier --check`, `biome format` or `biome ci`, `dfmt` checks, `cargo fmt --check`, `pnpm format:check`, and similar)
- format pre-commit hooks (Husky, lint-staged, pre-commit, lefthook, and similar)
- lint rules that only enforce style (ESLint `@stylistic`, `eslint-plugin-prettier`, Biome `style` rules and import sorting, and similar)

## What stays

- Correctness lint (unused or undefined names, suspicious code, `clippy -D warnings` for real defects), typecheck, and tests.
- The encoding checks: the machine-wide `core.hooksPath` pre-commit guard and the shared encoding-guard CI check (`general/text-encoding.md`).
- Formatter config files (`dprint.jsonc`, `biome.json`, `.prettierrc`, and similar). They let a person run a formatter by hand. They are not wired into CI or hooks.

## In practice

- New repos get no formatter step in CI, no format hook, and no style-only lint rules. A formatter config file is optional.
- Edits keep the diff minimal and match the layout around them. Leave existing line breaks, grouping, and indentation alone, even when a formatter would change them.
- Run a formatter only when the user asks, and then only on the files they name.
- If a repo already enforces style, report it and ask before removing it. The user's own orgs were swept on 2026-12-12.

## Why

The user finds strict autoformatter output often less readable than layout chosen with judgement: related items kept on one line, or kept at one visual level even when they are technically nested. A formatter that flattens those choices makes code and diffs harder to read.

## Later

If nuanced automation is wanted, prefer tools that keep the author's layout: a formatter that preserves existing line breaks, ignore regions or pragmas for hand-laid code, or a check-only job that reports without failing. Use one only when the user asks.

## Models that follow negatives well

Do not add `format:check`, `dprint check`, `prettier --check`, or `biome format` to CI. Do not add format hooks. Do not run a formatter over files you did not write.
