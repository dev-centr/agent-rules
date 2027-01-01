---
name: freecli-cli
description: >-
  Use when creating or changing a CLI, FreeCLI standards, command-line help,
  help.kdl, prohelp, prohelp-cli, arsd.cli, --help, -help, first-run usage
  text, a daemon serve command, a hand-written help string, a CLI started from
  a file manager, registering a CLI on PATH, canonical shim directory,
  osh-shim, or .shim.kdl. Legacy aliases
  (retired names for FreeCLI, still matched): openshell, OpenShell,
  openshell-cli, OpenShellOrg, openshellorg.
---

# FreeCLI CLI

A CLI uses the FreeCLI standards and the prohelp library. Detail: `general/freecli-cli.md`. Do not invent a second help screen in source code.

Formerly skill `openshell-cli`. The OpenShell name is retired (the org is FreeCLI); old prompts and references to `openshell-cli` still land here.

## Before writing the command

Read the page that matches the change:

- What it prints: [CLI Output](https://docs.freecli.org/freecli/standard-cli-output/)/ (`CO-n`). House pointer `general/cli-output.md`.
- Started from a file manager: skill `cli-file-manager-launch` (`CO-28` to `CO-36`). The notice stays open after the command exits. It names a designated GUI by window title and does not start it.
- Console text (`CO-21` to `CO-26`): on Windows write UTF-16 with `WriteConsoleW` to a console and raw UTF-8 (no BOM) to files and pipes, and never change the console code page. A D tool imports `prohelp.termout` (in the next prohelp release) instead of the output names in `std.stdio`. See [Text encoding](https://docs.freecli.org/freecli/standard-cli-output.html#_text_encoding).
- Help: [CLI Help](https://docs.freecli.org/freecli/standard-cli-help/)/ (`CH-n`).
- Which arguments are a usage error: [CLI Dispatch](https://docs.freecli.org/freecli/standard-cli-dispatch/)/ (`CD-n`).
- More than one running process: skill `service-manager` and [Service Manager](https://docs.freecli.org/freecli/standard-service-manager/)/ (`SM-n`).
- How the command gets on `PATH`: skill `cli-shims` and [CLI Shims](https://docs.freecli.org/freecli/standard-cli-shims/)/ (`SH-n`). House pointer `general/cli-shims.md`.

## Which library

- A new D command uses [prohelp-cli](https://github.com/FreeCLI/prohelp-cli) and arsd.cli, and depends on [prohelp](https://github.com/FreeCLI/prohelp). The router parses and runs. Prohelp renders help.
- A D command that already has a parser calls `prohelp.intercept` on the argument list before that parser, with the authored `help.kdl` passed in (`InterceptConfig.fromContent` or `fromFile`). Bare invocation and `?`, `help`, `-h`, and `-help` render that file.
- Node, or any other language, ships the same `help.kdl` and renders it with the `prohelp` executable (`prohelp -f <file> ?`). It does not keep a `printHelp` string.

`help.kdl` is the only copy of the help. A string in `main` that repeats it is a bug.

The command's `--version` / `-V` output is read from the project's version source at build time. Do not hard-code a version string in the CLI. Skill `version-source`.

Creating or changing `help.kdl` loads skill `config-file-ownership` and updates `.devcentr/file-ownership.kdl` in the same change.

## Help file

The file is KDL because prohelp reads KDL. The root is `command "<name>"` with `summary`, `description`, and `section` blocks. Each `section` block is a **topic** (help is a directory of topics); a *section* is a labeled zone of the rendered page (the grey divider label). Do not add a `start` topic. The first topic is `examples`: the commands a new person tries first, as `example` lines (the start path from skill `new-user-text`). The tool's commands are children of a `commands` topic, which prohelp lists under a *Commands* label. Order commands by conceptual dependency, least dependent first (skill `conceptual-order-help`), and declare what each builds on with `depends-on "<sibling>"` so prohelp keeps that order and `prohelp check` catches cycles and stale names. Other topics follow the same conceptual order. A service start topic matches the Service Manager card: background by default, the id, the stop command, and `-listen`.

Help shows the consuming program's version. Pass it from the version source at build time with `InterceptConfig.withVersion(import("VERSION"))` (prohelp 0.6.0+); never write it in `help.kdl`.

Cite `CO-n`, `CH-n`, `CD-n`, `SM-n`, and `SH-n` in the change notes. Do not paste those standards into the tool's repository.
