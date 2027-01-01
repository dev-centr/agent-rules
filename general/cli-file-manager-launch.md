# File-manager CLI launch

A CLI a person can start from a file manager, a shortcut, or a desktop launcher must detect that launch and show a small window. The window says, in ordinary language, what they started, and it shows the text the command printed. Detail and requirement ids: FreeCLI [CLI Output](https://docs.freecli.org/freecli/standard-cli-output/) `CO-28` through `CO-36`.

This applies to every CLI we ship, and to every DUI app that also has a command-line entry.

## What the window does

- A terminal, script, pipe, CI, or agent launch keeps the usual console output and does not open the window. A Cursor or VS Code terminal is a terminal even when the process is alone on a ConPTY.
- The notice stays open after the command process exits, and the captured output stays readable until the person closes the window. Run the notice in its own process. Do not tie the window's life to the command process.
- A service started this way shows the window while it runs. Closing the window does not stop the service. When the service exits, the notice stays open with the output frozen.
- The output area scrolls. Close sits on the right of a bottom bar.
- The notice follows the system light or dark theme and has no theme control. It is short-lived, so the system theme is enough. A lasting window still uses an iconified light and dark button, never the words Light or Dark. See `general/ux-defaults.md`.
- When the tool has a separate GUI, the notice names that GUI by its **window title** and tells the person to look for the title in the launcher. The notice does **not** offer a control that starts the GUI.
- `DUI_CLI_WINDOW=0` turns the notice off. `DUI_CLI_WINDOW=force` turns it on.

## How to implement it

- A D tool imports `dui.cli_launch` and `dui.window.cli_launch_window`. Wrap a command with `runCliWithLaunchWindow`. Wrap a service with `runServiceWithLaunchWindow`. Those wrappers start the notice in a separate process. Pass `designatedGuiTitle` when a separate window exists.
- The notice relaunches the same binary with `--dui-cli-notice`. A GUI entry that opens its own window must send that flag through `runCliWithLaunchWindow` before it opens the real window. Otherwise the relaunch opens the GUI instead of the notice.
- A CLI that cannot link DUI detects the launch itself, writes the captured output to a file or pipe, starts `dui-cli-notice` (`dlang-supplemental/dui`, `tools/cli-notice`), and exits without waiting for the notice to close.
- Do not add a Launch button.
- Do not add a Light or Dark button.

Skill: `cli-file-manager-launch`. CLI stack pointer: `general/freecli-cli.md`.
