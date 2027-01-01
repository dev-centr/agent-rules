---
name: cli-file-manager-launch
description: >-
  Use when a CLI can be started from a file manager, Explorer, a desktop
  shortcut, or a launcher; when a console window flashes and closes; when
  the notice must outlast the command, freeze CLI output, or stay after
  the process exits; when adding DUI_CLI_WINDOW, a designated GUI window
  title, dui.cli_launch, runCliWithLaunchWindow, runServiceWithLaunchWindow,
  dui-cli-notice, a scrollable notice output area, or CO-28 through CO-36.
---

# File-manager CLI launch

A CLI started from a file manager shows a small notice window. Detail: `general/cli-file-manager-launch.md`. Requirement ids: FreeCLI CLI Output `CO-28` through `CO-36`.

## When this applies

The person double-clicked the program, used a shortcut, or started it from a launcher. They are not already watching a terminal.

A shell launch, a pipe, CI, or an agent is not this case. Leave that output on the console or the pipe.

## What to show

1. Detect the launch before the command's normal exit. On Windows, a classic console launch owns the console when it is the only process on that console and stdout is the console. A ConPTY session used by Cursor, VS Code, or Windows Terminal can look the same; treat that as a file-manager launch only when a file manager is in the ancestry and no shell sits in between. An IDE or agent host, `CURSOR_AGENT`, `VSCODE_PID`, or `TERM_PROGRAM=vscode` means the person is already watching a terminal. A windowed binary with no stdout, started by a file manager, counts too.
2. Show a small window with a plain sentence about what they started and the text the command printed.
3. Keep that window open after the command process exits, with the output still readable, until the person closes it. Start the notice in its own process so the command can exit. Freezing the command until Close is allowed only when the output stays visible and the person can tell the window belongs to that command.
4. If the command is a service, show the window while it runs. Say that closing the window leaves it running. Do not stop the service when the window closes. When the service exits, leave the notice open with the output frozen.
5. Make the output area scroll. Put Close on the right of a bottom bar.
6. Follow the system light or dark theme. Do not add a theme control, and do not label a control Light or Dark. A lasting window uses an iconified theme button; this notice does not.
7. If the tool has a separate GUI, set `designatedGuiTitle` to that window's title. The notice tells the person to look for the title in the launcher. Do not add a button that starts the GUI.

## How to wire it

- D: `import dui.cli_launch` and `import dui.window.cli_launch_window`. Command: `runCliWithLaunchWindow`. Service: `runServiceWithLaunchWindow`. The wrapper starts the notice process.
- The notice relaunches the same binary with `--dui-cli-notice`. If the binary also opens a GUI, handle that flag with `runCliWithLaunchWindow` before opening the real window.
- Another language: detect the launch in the CLI, capture its output, then start `dui-cli-notice --tool "<name>" --gui "<window title>" --exit <code> --file <output>` and exit without waiting for the notice. `dui-cli-notice --probe` only reports the helper's own launch.
- `DUI_CLI_WINDOW=0` disables the window. `DUI_CLI_WINDOW=force` shows it. CI does not show it.

Do not launch the designated GUI from the notice.
