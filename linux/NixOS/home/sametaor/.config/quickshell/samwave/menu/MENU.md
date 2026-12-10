# Menu

Launcher for apps, open windows, processes, emoji and commands. One tab each, plus ALL.

## Install
1. Copy `menu/` (with `emoji.json`), `services/Launcher.qml`, `services/Settings.qml`, `services/Modules.qml`
   and `bar/controls/panel/ControlFlyout.qml` into the shell dir, then `git add` the new files.
2. In your `shell.qml` add `import qs.menu` and, next to the other windows, `Menu {}`.
3. Restart Quickshell fully (new files). Emoji copy needs `wl-clipboard` (`wl-copy`).

## Open it
    qs -c samwave ipc call menu toggle all      # all | apps | proc | emoji | cmds | wins
    qs -c samwave ipc call menu layout          # flip centred <-> sidebar
Key bindings are in the control panel under "Keyboard shortcuts" (Menu - ...), defaults:
all SUPER+ALT+A, windows SUPER+ALT+O, emoji SUPER+ALT+E, commands SUPER+ALT+X; apps and processes are unbound.
The layout also has a row in the control panel ("Menu layout") and is stored in `config/settings.json` (`menuSidebar`).

## Keys inside
Type to search - Up/Down move (Left/Right in the emoji grid) - Enter runs - Shift+Enter kills a process with -9 -
Tab / Shift+Tab or Ctrl+1..6 switch tab - Ctrl+M flips the layout - Esc closes.
In CMDS (and at the end of ALL) the typed line is run through `sh -c`; PATH matches complete the first word.

## Blur
The window's namespace is `cyberbar-menu`. Blur behind it is the compositor's job, e.g. a layer rule
for that namespace (Hyprland: `layerrule` with `blur` and `ignorealpha`, syntax depends on the version).

## Extras
- APPS tab: category chips (Alt+Left/Right), list/grid switch (button or Ctrl+G). Most launched entries come first.
- Prefixes: `>` command, `:` emoji, `@` window, `!` process, `=` calculator. Plain arithmetic in ALL also shows a result (Enter copies it).
- Launch counts and the grid choice are kept in `config/settings.json` (`launches`, `menuGrid`).
