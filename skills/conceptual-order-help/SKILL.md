---
name: conceptual-order-help
description: >-
  Use when writing a help manual, user guide, CLI help, --help, help.sdl, man
  page, local help docs, docs page ordering, tutorial structure, conceptual
  order, simple concepts first, help topic order, reference manual, command
  help ordering, or rewriting help in dependency order.
---

# Conceptual order in help manuals

Write a help manual in conceptual order: simpler concepts with fewer dependencies first, then build up. Detail: `general/conceptual-order-help.md`.

This is for any commonplace help system — CLI help, a local man page, a user guide, or a docs-site manual — not only a docs-site page.

## Order

1. Start with the ideas that have the fewest prerequisites.
2. Introduce a concept only after the ideas it depends on have already been explained.
3. Let later sections assume earlier ones. Do not make an earlier section require a later one.
4. Keep the first pass readable top to bottom. Link back from advanced topics; do not force a forward jump for required meaning.

Skill `new-user-text` still owns the first screen (what it does, then the actions to try). After that start path, sequence the remaining topics by conceptual dependency. In `help.sdl` the actions to try are the `examples` topic, and commands under the `commands` topic declare `depends-on` so they render least dependent first (skill `openshell-cli`).

## Exception

If the help uses a more advanced structure than a commonplace linear manual (layered or nested interactive help, a non-linear task picker, or a deliberate alphabetized lookup), do not flatten that structure. Linear teaching parts inside it still introduce a concept before they depend on it.

A pure reference table may stay alphabetical or grouped by flag. The pages or sections that teach those flags still follow conceptual order.

## Related

- Skill `new-user-text` and `general/new-user-text.md` — first screen and glosses
- Skill `openshell-cli` — `help.sdl` section order
- Skill `public-readme` — usage section of a repo face
- `general/documentation.md` — audience and Diátaxis
