---
name: cli-file-manager-launch
description: >-
  Use when a CLI can be started from a file manager, Explorer, a desktop
  shortcut, or a launcher; when a console window flashes and closes; when
  adding DUI_CLI_WINDOW, a designated GUI window title, dui.cli_launch,
  runCliWithLaunchWindow, runServiceWithLaunchWindow, dui-cli-notice, or
  CO-28 through CO-34.
---

# File-manager CLI launch

A CLI started from a file manager shows a small notice window. Detail: `general/cli-file-manager-launch.md`. Requirement ids: FreeCLI CLI Output `CO-28` through `CO-34`.

## When this applies

The person double-clicked the program, used a shortcut, or started it from a launcher. They are not already watching a terminal.

A shell launch, a pipe, CI, or an agent is not this case. Leave that output on the console or the pipe.

## What to show

1. Detect the launch before the command's normal exit. On Windows, the process owns the console when it is the only process on that console and stdout is the console. A windowed binary with no stdout, started by a file manager, counts too.
2. Show a small window with a plain sentence about what they started and the text the command printed.
3. Keep the window open until they close it.
4. If the command is a service, show the window while it runs. Say that closing the window leaves it running. Do not stop the service when the window closes.
5. If the tool has a separate GUI, set `designatedGuiTitle` to that window's title. The notice tells the person to look for the title in the launcher. Do not add a button that starts the GUI.

## How to wire it

- D: `import dui.cli_launch` and `import dui.window.cli_launch_window`. Command: `runCliWithLaunchWindow`. Service: `runServiceWithLaunchWindow`.
- Another language: detect the launch in the CLI, capture its output, then run `dui-cli-notice --tool "<name>" --gui "<window title>" --exit <code>` and pass the output on stdin. `dui-cli-notice --probe` only reports the helper's own launch.
- `DUI_CLI_WINDOW=0` disables the window. `DUI_CLI_WINDOW=force` shows it. CI does not show it.

Do not launch the designated GUI from the notice.
