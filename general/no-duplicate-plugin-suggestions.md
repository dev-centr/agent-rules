# No duplicate plugin suggestions

## Rule

Before recommending or installing a harness marketplace plugin, extension, or connector for a product, service, or workflow, check what is already available to the agent:

1. Already-discovered skills (including shared cross-agent skill directories such as `~/.agents/skills/` and canonical `agent-rules` skills).
2. Installed CLIs on the system.
3. Active MCP servers or tools already exposed in the session.

If an existing skill, CLI, or MCP already covers the task, **use it directly and do not suggest installing a duplicate harness-specific plugin**.

## Why

- Duplicate plugins consume skill and tool context budget, pushing critical user and org skills past harness truncation limits.
- Overlapping skills from two sources create conflicting instructions and duplicate UI entries in harness settings.
- Shared cross-agent skills and local CLIs already work across harnesses without per-harness lock-in.

## When suggesting a plugin is allowed

Only suggest installing a plugin or connector when **no** existing skill, CLI, or MCP provides a genuinely required capability — for example, hosted OAuth/API access or a live desktop application bridge that a local skill or CLI cannot supply — and state explicitly what missing capability justifies it.

## Related

- `general/agent-tool-protocols.md` — CLI + skills vs. Code Mode, UTCP, and MCP.
- `general/harness.md` — skill discovery across harnesses.
- `general/expected-mcps.md` — when a hosted MCP connector is expected.
