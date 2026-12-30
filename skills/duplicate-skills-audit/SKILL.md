---
name: duplicate-skills-audit
description: >-
  Use when duplicate or overlapping skills appear in context, ~/.agents/skills/
  collides with native harness plugins, checking ~/.agents/skills/.consumers.kdl,
  signing a shared skills consumer, re-enabling plugins causes duplicate Settings
  entries, running `harness skills audit` or `check-install`, or preserving
  user-patched skills.
---

# Duplicate skills audit

Detects exact-name and near-identical semantic skill duplicates across discovery roots, checks who consumes `~/.agents/skills/` via `.consumers.kdl`, and recommends safe fixes without breaking other harnesses or disturbing intentional user patches.

## Source precedence

Always evaluate duplicates in this order:

1. **`user`** — canonical `$AGENT_RULES_PATH/skills/` and personal overlay skills. Presumed to be intentional surgical patches; **never** suggest deleting or suppressing these to match a plugin or shared copy.
2. **`native`** — harness-managed plugins and built-in skills.
3. **`shared_agents`** — cross-agent shared folder (`~/.agents/skills/`), often consumed simultaneously by Cursor, OpenCode, Codex, Claude Code, and `dev-centr/harness`.

## Procedure

1. **Read `~/.agents/skills/.consumers.kdl` first** (if present) to see which harnesses depend on the shared folder. Never blindly suggest deleting `~/.agents/skills/`.
2. **Inventory active skill roots** from `$HARNESS` (`SKILLS_DISCOVERY_ROOT`), any native plugin directories, and `~/.agents/skills/`.
3. **Run automated audit when available:**
   ```text
   harness skills audit
   ```
   Pass explicit `--skills-dir=...` flags when checking specific roots. The command reports `sharedConsumers`, `same_name` collisions, and `semantic_duplicate` pairs (`sha256` identical, or `cosine >= 0.90` + description Jaccard `>= 0.60`).
   Before installing a new skill into a harness, run `harness skills check-install --name=<skill>` to refuse duplicate installs when a shared/user copy already exists.
4. **Explain the issue once:**
   - Name the colliding skills, source kinds (`user`, `native`, `shared_agents`), and any signed consumers from `.consumers.kdl`.
   - State that enabling both a plugin and an overlapping `~/.agents/skills/` copy loads both into context simultaneously, wastes skill budget, and accelerates silent truncation.
5. **Recommend the safe fix:**
   - If `shared_agents` has active consumers (or multiple harnesses are used): **keep `~/.agents/skills/`** and suggest **disabling the overlapping harness plugin** instead (or relying on harness deduplication).
   - Only suggest deleting a `~/.agents/skills/` copy when **no** active consumer relies on it (and confirm first).
   - If `user` overrides `native` or `shared_agents`: treat `user` as the active surgical patch.
   - Respect harness isolation: never modify another harness's private config or plugins without explicit user approval.

## Related

- `general/duplicate-skills-guard.md`
- `general/no-duplicate-plugin-suggestions.md`
