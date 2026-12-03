# greetd + Quickshell greeter (replaces SDDM). Import from configuration.nix:
#   imports = [ ./greetd.nix ];
# Expects the repo layout  .config/nixos/greetd.nix  and  .config/quickshell/{samwave,greeter}.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  quickshellDir = ../quickshell;

  # The greeter runs as the `greeter` user and can't read ~/.config, so it is copied into the store.
  # The symlinks in greeter/ only serve running it from the repo; the shared files are copied by path.
  greeterConfig = pkgs.runCommand "samwave-greeter" { } ''
    mkdir -p $out/components $out/services
    cp ${quickshellDir + "/greeter"}/*.qml $out/
    cp ${quickshellDir + "/samwave/components/ChamferBox.qml"} $out/components/
    cp ${quickshellDir + "/samwave/services/Theme.qml"} $out/services/
  '';

  # Login sessions (Hyprland, mango, ...) as JSON, read by the greeter
  sessionsJson =
    pkgs.runCommand "samwave-sessions.json" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        for f in ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions/*.desktop; do
          jq -n \
            --arg id "$(basename "$f" .desktop)" \
            --arg name "$(sed -n 's/^Name=//p' "$f" | head -n1)" \
            --arg exec "$(sed -n 's/^Exec=//p' "$f" | head -n1)" \
            '{ id: $id, name: $name, exec: $exec }'
        done | jq -s . > $out
      '';

  loginUsers = lib.attrNames (lib.filterAttrs (_: u: u.isNormalUser) config.users.users);
  stateDir = "/var/cache/samwave-greeter";

  greeterSession = pkgs.writeShellScript "samwave-greeter" ''
    export XCURSOR_THEME=Breeze_Hacked
    export XCURSOR_SIZE=24
    export XCURSOR_PATH=${pkgs.breeze-samwave}/share/icons
    export XDG_CACHE_HOME=${stateDir}
    export XDG_STATE_HOME=${stateDir}
    export SAMWAVE_USERS=${lib.concatStringsSep "," loginUsers}
    export SAMWAVE_SESSIONS=${sessionsJson}
    export SAMWAVE_STATE=${stateDir}
    export SAMWAVE_SHELL=${pkgs.bash}/bin/bash
    export SAMWAVE_HOST=${config.networking.hostName}
    exec ${lib.getExe pkgs.cage} -s -m last -- ${lib.getExe pkgs.quickshell} -p ${greeterConfig}
  '';
in
{
  services = {
    displayManager.sddm.enable = lib.mkForce false;
    greetd = {
      enable = true;
      settings.default_session = {
        command = "${greeterSession}";
        user = "greeter";
      };
    };
  };

  users.users.greeter.extraGroups = [ "video" ];
  systemd.tmpfiles.rules = [ "d ${stateDir} 0755 greeter greeter -" ];

  # unlock gnome-keyring with the login password
  security.pam.services.greetd.enableGnomeKeyring = true;
}
