# SAMWAVE greetd greeter

1. Copy `greeter/` (it contains two symlinks into `../samwave`; keep them, e.g. `cp -a`) to `~/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/quickshell/greeter/`
2. Copy `greetd.nix` next to `configuration.nix` and add it to `imports`.
3. In `configuration.nix` delete the whole `services.displayManager.sddm = { ... };` block.
4. `git add` both (flakes only see tracked files), then `rebuild`. Reboot (or `systemctl restart greetd` from a TTY) to see it.

If the Quickshell greeter can't start you land in tuigreet instead, and `/var/cache/samwave-greeter/greeter.log` (readable from a TTY after login) says why. `samwave.greeter.quickshell.enable = false;` forces tuigreet. Ctrl+Alt+F2 always gives a plain login.

Test without rebooting: `quickshell -p ~/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/quickshell/greeter` inside a Wayland session shows the UI (the real login needs greetd).

Options (all optional), e.g. in configuration.nix:

    samwave.greeter = {
      avatars.sametaor = ./avatar.png;   # copied into the store, shown on the login screen
      location = "New Delhi";            # weather place; empty = from IP
      background = {
        image = ./wallpaper.png;  # omit for the violet gradient
        blur = 0.4;  # 0..1
        brightness = 0;  # -1..1
        contrast = 0;  # -1..1
        saturation = 0;  # -1..1
        dim = 0.35;  # 0..1 dark overlay
      };
      newsFeeds = [ "https://feeds.bbci.co.uk/news/rss.xml" "https://www.aljazeera.com/xml/rss/all.xml" ];  # [ ] hides the news pane
    };

Weather (wttr.in), the quote (zenquotes.io) and headlines need network at the login screen; the panes fill in once it is up.

Getting to tuigreet without rebuilding (e.g. a login loop):
  - automatic: if the greeter reappears within `samwave.greeter.loopGuardSeconds` (15) of a login, the next round is tuigreet
  - press F12 on the graphical greeter
  - add `samwave.tuigreet` to the kernel command line (systemd-boot menu: hold Space at boot, press e)
  - from a TTY (Ctrl+Alt+F2): `touch /var/cache/samwave-greeter/force-tuigreet`, then `doas systemctl restart greetd`; `rm` it to undo

## Circuit pattern
Greeter panes (weather, QOTD, battery, boot log, news, avatar) now draw the circuit pattern via `ChamferBox.pattern`. The Backdrop is deliberately left plain. Needs `samwave/components/CircuitPattern.qml` and `circuit.js` (from the circuit-pattern package); the greeter's `components/` symlinks them. The clip mask needs the GPU Qt renderer.
