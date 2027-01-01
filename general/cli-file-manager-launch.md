# File-manager CLI launch

A CLI a person can start from a file manager, a shortcut, or a desktop launcher must detect that launch and show a small window. The window says, in ordinary language, what they started, and it shows the text the command printed. Detail and requirement ids: FreeCLI [CLI Output](https://docs.freecli.org/freecli/standard-cli-output/) `CO-28` through `CO-34`.

This applies to every CLI we ship, and to every DUI app that also has a command-line entry.

## What the window does

- A terminal, script, pipe, CI, or agent launch keeps the usual console output and does not open the window.
- The window stays until the person closes it.
- A service started this way shows the window while it runs. Closing the window does not stop the service.
- When the tool has a separate GUI, the notice names that GUI by its **window title** and tells the person to look for the title in the launcher. The notice does **not** offer a control that starts the GUI.
- `DUI_CLI_WINDOW=0` turns the notice off. `DUI_CLI_WINDOW=force` turns it on.

## How to implement it

- A D tool imports `dui.cli_launch` and `dui.window.cli_launch_window`. Wrap a command with `runCliWithLaunchWindow`. Wrap a service with `runServiceWithLaunchWindow`. Pass `designatedGuiTitle` when a separate window exists.
- A CLI that cannot link DUI detects the launch itself, then pipes the captured output to `dui-cli-notice` (`dlang-supplemental/dui`, `tools/cli-notice`).
- Do not add a Launch button.

Skill: `cli-file-manager-launch`. CLI stack pointer: `general/freecli-cli.md`.
