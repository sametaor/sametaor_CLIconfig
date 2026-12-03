# SAMWAVE greetd greeter

1. Copy `greeter/` to `~/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/quickshell/greeter/`
2. Copy `greetd.nix` next to `configuration.nix` and add it to `imports`.
3. In `configuration.nix` delete the whole `services.displayManager.sddm = { ... };` block.
4. `git add` both (flakes only see tracked files), then `rebuild`. Reboot (or `systemctl restart greetd` from a TTY) to see it.

Test without rebooting: `quickshell -p .../quickshell/greeter` inside a Wayland session shows the UI (the real login needs greetd).
