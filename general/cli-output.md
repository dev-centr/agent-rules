# CLI output

CLIs we build follow the **FreeCLI CLI Output standard**: https://docs.freecli.org/freecli/standard-cli-output/
(source: https://github.com/FreeCLI/docs/blob/main/docs/modules/ROOT/pages/standard-cli-output.adoc).

The standard is canonical. Do not copy it here; read it when designing what a command prints. Short version:

- Default output: outcome, what changed, what needs a decision, then the absolute log path as the last line.
- Routine checks, progress, and dependency warnings go to a sectioned log (one-line summary at most, pointing at the log section).
- Failures print the reason inline; never make someone open the log to learn why it failed.
- On Windows, console text is UTF-16 via WriteConsoleW and everything else is raw UTF-8; never change the console code page (CO-21 to CO-26).
- Provide `--verbose` (+ `<TOOL>_VERBOSE`), `--json` / JSON Lines, per-OS log locations with rotation, meaningful exit codes, results on stdout and diagnostics on stderr.

Cite requirement ids (`CO-n`) in reviews and issues.

Help text is not a string in `main`. It is an authored `help.sdl` rendered by prohelp. Skill `openshell-cli`. Detail: `general/openshell-cli.md`.