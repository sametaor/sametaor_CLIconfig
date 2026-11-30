# CyberBar (Quickshell)

    shell.qml                  entry point
    bar.conf                   cava config (path used by bar/media/Cava.qml)
    bar/
      Bar.qml                  the PanelWindow; places every module
      BarFrame.qml             bar outline, module frames, decorative slashes
      workspace/               WorkspaceIndicator (one box per tag), WorkspaceInfo (name + window title)
        overview/              Overview, OverviewPane, PillShape, overviewLayout.js
      media/                   MediaModule, MediaFlyout, MediaCard, MediaButton, Cava
      clock/                   ClockModule
        flyout/                DateFlyout, TodoPanel, CalendarPanel, TaskButton, TaskDetailFlyout, calendarLayout.js
      tray/                    TrayModule, TrayGlyph
      controls/                ControlStrip, Clipboard/Wifi/Sound/Battery/Control modules
      system/                  SysMon, Screenshot
    components/                shared widgets: BarBox, BarIcon, BarPopup, PopupRow, PopupSlider,
                               CutFrame, ChamferBox, PolyPath, Hatch
    services/                  Compositor (Hyprland | mango switch), Mango (mmsg), HyprDispatch, mangoParse.js

Cross-folder imports use `import qs.<folder>` (Quickshell 0.2.0+).

## Control panel and notifications

- `bar/controls/panel/` - the control panel flyout: header tab (power opens a 3x3 power grid to the left of the panel, gear opens host / power profile / now playing), six toggle tiles (Wi-Fi and Bluetooth have a chevron for their lists), volume / microphone / brightness bars styled like the media progress bar (glyph = mute, chevron or right-click = device list), notification history. The window has a fixed size and a click-through mask; only the drawn frame grows with the content, so nothing resizes while open (resizing popups misrenders under some compositors).
- `services/Notifs.qml` - the notification daemon (Quickshell `NotificationServer`). History persists in `~/.local/state/cyberbar/notifications.json`; toasts are drawn by `bar/notifications/NotificationToasts.qml`. Only one notification daemon can own the D-Bus name, so stop dunst/mako/dms first.
- Needs: `brightnessctl`, `nmcli`, `loginctl`/`systemctl`; night light uses `wlsunset` (mango) or `hyprsunset`.

## Scaling

Everything is drawn at a 1920 px wide design size; `services/Ui.qml` computes `scale` (screen width / 1920) and `components/ScaledItem.qml` applies it, so every window's content just uses design pixels. Set `CYBERBAR_SCALE=1.5` to override.

## Logo

Drop an image named `logo.png` (or `logo.svg`) next to `shell.qml` and it becomes the bar logo. Order: `CYBERBAR_LOGO` (glyph or image path) > `logo.png`/`logo.svg` > the distro logo from `/etc/os-release` > a fallback glyph.

## System flyout
Click the resource meter beside the clock: `bar/system/SystemFlyout.qml` shows CPU (load + temperature), memory (used / total) and network (down / up) as bars. `SysMon.qml` collects the numbers once a second; the flyout hangs from the lower bar's bottom edge, right-aligned to the step chamfer.

## Dated to-dos
Click a day in the calendar flyout to pick it; the TO-DO list shows that day's tasks (header shows the date, or TODAY). Days with tasks get a dot. Click the month title to jump back to today. Tasks are stored in `~/.local/state/cyberbar/todos.json` (`services/Todos.qml`); notes are still exported to `~/Documents/Notes`.

## Workspace switcher
Click the tag name / logo on the left of the bar. `bar/workspace/switcher/` draws 10 thumbnails (5x2). Hyprland: workspaces 1-10 with real window positions. mango: tags 1-9, and cell 10 is tag 1 again (click it to go to tag 1); thumbnails are laid out by each tag's own layout (tile, vertical_tile, center_tile, right_tile, scroller, vertical_scroller, grid, vertical_grid, deck, vertical_deck, monocle, dwindle, tgmix, fair). mango reports symbols (S, VS, DW, VF, M, ...); dwindle splits top/bottom first. The layout matcher is `kindOf` in `layout.js`.
