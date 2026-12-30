---
name: duplicate-skills-audit
description: >-
  Use when duplicate or overlapping skills appear in context, ~/.agents/skills/
  collides with native harness plugins, re-enabling plugins causes duplicate
  Settings entries, running `harness skills audit`, or auditing semantic
  duplicate skills while preserving user-patched skills.
---

# Duplicate skills audit

Detects exact-name and near-identical semantic skill duplicates across discovery roots, explains the overlap clearly, and recommends clean fixes without disturbing intentional user patches.

## Source precedence

Always evaluate duplicates in this order:

1. **`user`** — canonical `$AGENT_RULES_PATH/skills/` and personal overlay skills. Presumed to be intentional surgical patches; **never** suggest deleting or suppressing these to match a plugin or shared copy.
2. **`native`** — harness-managed plugins and built-in skills.
3. **`shared_agents`** — unmanaged cross-agent folders such as `~/.agents/skills/` (often installed via `npx skills`).

## Procedure

1. **Inventory active skill roots** from `$HARNESS` (`SKILLS_DISCOVERY_ROOT`), any native plugin directories, and `~/.agents/skills/`.
2. **Run automated audit when available:**
   ```text
   harness skills audit
   ```
   Pass explicit `--skills-dir=...` flags when checking specific roots. The command reports both `same_name` collisions and `semantic_duplicate` pairs (`cosine >= 0.90`) across different source kinds.
3. **Explain the issue once:**
   - Name the exact colliding skills and their source kinds (`user`, `native`, `shared_agents`).
   - State that enabling both a plugin and an overlapping `~/.agents/skills/` copy loads both into context simultaneously, wastes skill budget, and accelerates silent truncation.
4. **Recommend the minimal fix:**
   - If `shared_agents` duplicates `native`: suggest removing the redundant copy from `~/.agents/skills/` (or disabling the overlapping plugin so only one source stays active).
   - If `user` overrides `native` or `shared_agents`: treat `user` as the active surgical patch and suggest removing only the lower-precedence redundant copy if unwanted.
   - Respect harness isolation: never modify another harness's private config or plugins without explicit user approval.

## Related

- `general/duplicate-skills-guard.md`
- `general/no-duplicate-plugin-suggestions.md`
