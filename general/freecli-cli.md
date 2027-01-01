# FreeCLI CLI stack

A CLI we build uses the FreeCLI standards and the prohelp library. Do not hand-write a second help screen.

| Job | Where |
| --- | --- |
| What the command prints | [CLI Output](https://docs.freecli.org/freecli/standard-cli-output/)/ (`CO-n`). Pointer: `general/cli-output.md`. A file-manager launch also follows `CO-28` to `CO-34` and skill `cli-file-manager-launch`. |
| Help | [CLI Help](https://docs.freecli.org/freecli/standard-cli-help/)/ (`CH-n`). The text is an authored `help.kdl`, rendered by [prohelp](https://github.com/FreeCLI/prohelp). |
| Which arguments are errors | [CLI Dispatch](https://docs.freecli.org/freecli/standard-cli-dispatch/)/ (`CD-n`). |
| More than one process | [Service Manager](https://docs.freecli.org/freecli/standard-service-manager/)/ (`SM-n`). Pointer: `general/service-manager.md`. |
| How the command gets on `PATH` | [CLI Shims](https://docs.freecli.org/freecli/standard-cli-shims/)/ (`SH-n`). Pointer: `general/cli-shims.md`. |

Console text (`CO-21` to `CO-26`): on Windows write UTF-16 with `WriteConsoleW` to a console and raw UTF-8 (no BOM) to files and pipes, and never change the console code page. A D tool imports `prohelp.termout` (in the next prohelp release) instead of the output names in `std.stdio`. See [Text encoding](https://docs.freecli.org/freecli/standard-cli-output.html#_text_encoding).

Skill: `freecli-cli` (formerly `openshell-cli`; the OpenShell name is retired). Order the topics in `help.kdl` in conceptual order (skill `conceptual-order-help`): simpler concepts with fewer dependencies first. The command's `--version` output comes from the project's version source (skill `version-source`; detail `general/version-source.md`), not a handwritten string.

Libraries:

- New D command: [prohelp-cli](https://github.com/FreeCLI/prohelp-cli) and arsd.cli, plus prohelp. Parsing stays in the router. Help stays in prohelp.
- D command that already has a parser: `prohelp.intercept` and `help.kdl` before that parser. `help.kdl` is the only help text.
- Any other language: the same `help.kdl`, rendered by the `prohelp` executable. Do not write another help renderer.
