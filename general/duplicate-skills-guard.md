# Duplicate skills guard

## Rule

Whenever an agent notices duplicate skill names or near-identical skill descriptions in the active skills list — most commonly a shared cross-agent folder (`~/.agents/skills/`) overlapping a harness marketplace plugin — **never blindly suggest deleting `~/.agents/skills/`**. It is a shared cross-harness store used by Cursor, OpenCode, Codex, Claude, `dev-centr/harness`, and other agents.

Instead, follow these steps:

1. **Check the consumer registry first (`~/.agents/skills/.consumers.kdl`).** Harnesses that consume shared skills sign `consumer "<harness>"` entries there (for example via `harness skills register-consumer --name=<harness>`).
2. **Surface a brief one-time notice** naming the colliding sources (`user`, `native`, `shared_agents`) and listing any signed consumers.
3. **Preserve precedence (`user` > `native` > `shared_agents`)** — user-authored skills (`$AGENT_RULES_PATH/skills/` or personal overlays) are presumed to be intentional surgical patches and must **never** be removed or suppressed automatically.
4. **Recommend the safe fix:**
   - When `~/.agents/skills/` has signed consumers (or the user runs multiple harnesses), **keep `~/.agents/skills/`** and recommend **disabling the overlapping harness-specific plugin** (or relying on harness-side deduplication).
   - Owned harnesses (such as `dev-centr/harness`) respect existing `~/.agents/skills/` entries and refuse to install duplicate copies (`harness skills check-install`).
   - Only suggest deleting a `~/.agents/skills/` entry if **no** active consumer relies on it — and always confirm with the user first.

## Diagnostic workflow

Use skill `duplicate-skills-audit` when auditing or resolving duplicates. When `harness` is available, run `harness skills audit` to inspect exact-name collisions, dual-gate semantic collisions (`sha256` identical or `cosine >= 0.90` + description Jaccard `>= 0.60`), and signed `.consumers.kdl` entries.

## Related

- `general/no-duplicate-plugin-suggestions.md` — avoid suggesting plugins already covered by existing skills, CLIs, or MCPs.
- `general/harness.md` — skill discovery and harness isolation.
