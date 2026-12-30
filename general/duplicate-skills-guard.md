# Duplicate skills guard

## Rule

Whenever an agent notices duplicate skill names or near-identical skill descriptions in the active skills list — most commonly a shared cross-agent folder (`~/.agents/skills/`) overlapping a harness marketplace plugin — **surface a brief one-time notice** explaining:

1. **Which sources collide** (for example, `shared_agents` vs. `native` plugin vs. `user` skill).
2. **Why keeping both is an antipattern** — duplicate skills double context-budget consumption, trigger silent skill truncation, and risk conflicting instructions.
3. **Precedence (`user` > `native` > `shared_agents`)** — user-authored skills (`$AGENT_RULES_PATH/skills/` or personal overlays) are presumed to be intentional surgical patches and must **never** be removed or suppressed automatically.
4. **How to fix it** — recommend removing the redundant `~/.agents/skills/` copy (or disabling the overlapping plugin), never silently editing another harness's private configuration.

## Diagnostic workflow

Use skill `duplicate-skills-audit` when auditing or resolving duplicates. When `harness` is available, run `harness skills audit` to detect both exact-name and semantic-aggregate (`cosine >= 0.90`) collisions across roots.

## Related

- `general/no-duplicate-plugin-suggestions.md` — avoid suggesting plugins already covered by existing skills, CLIs, or MCPs.
- `general/harness.md` — skill discovery and harness isolation.
