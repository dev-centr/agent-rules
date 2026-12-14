# Conceptual order in help manuals

Skill: `skills/conceptual-order-help/SKILL.md`.

A help manual is written in **conceptual order**. Simpler concepts with fewer dependencies come first. Later sections build on earlier ones.

This applies to any commonplace help system: CLI help (`--help`, `help.sdl`), a local man page or git-style help document, a user guide, and a docs-site manual. It is not limited to a docs-site page.

**Exception:** if the help uses a more advanced structure than a commonplace linear manual (layered or nested interactive help, a task picker that is not a linear document, or a reference that is deliberately an alphabetized lookup), do not flatten that structure into a linear conceptual sequence. Linear teaching parts inside it still introduce a concept before they depend on it.

## What conceptual order means

- Order topics by dependency. A concept appears only after the ideas it needs have been introduced.
- Put the simpler idea first: fewer prerequisites, closer to what the reader already knows.
- Build up. Each section may assume earlier sections, and must not require later ones for its meaning.
- A later advanced topic may point back. The first pass should be readable top to bottom without a forward jump for required meaning.

## How this sits with other writing rules

- Skill `new-user-text` still owns the first screen: what it does, the actions to try, then the rest. Conceptual order applies to the body of the manual and to how topics are sequenced after that start path.
- Published pages still follow `general/documentation.md` (audience, Diátaxis). A tutorial or explanation uses conceptual order. A pure reference table may stay alphabetical or grouped by flag, but the pages or sections that teach those flags still introduce simpler ideas first.
- CLI help in `help.sdl` (skill `openshell-cli`) uses the same order. The `examples` topic comes first (there is no `start` topic). Commands under the `commands` topic go from least to most dependent, and each declares what it builds on with `depends-on` so prohelp renders that order and `prohelp check` flags cycles. Other topics go from simpler to more dependent.
- A public README (skill `public-readme`) is an entry point, not a full manual. Its usage section still starts with the simplest first commands.

## Do not

- Lead with architecture, internals, or edge cases before the reader can use the basic command or concept.
- Alphabetize a teaching manual just because the topics have names. Do not copy that as a teaching order.
- Require a later chapter to understand an earlier one.
- Rewrite an advanced, non-linear help UI into a flat man-page sequence.
