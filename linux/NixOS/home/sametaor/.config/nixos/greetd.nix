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
  cfg = config.samwave.greeter;
  quickshellDir = ../quickshell;
  bar = quickshellDir + "/samwave";

  # files the greeter shares with the bar
  shared = [
<<<<<<< Updated upstream
    "components/ChamferBox.qml"
    "components/Hatch.qml"
    "components/MeterBar.qml"
    "services/Theme.qml"
    "services/Battery.qml"
  ];

  # The greeter runs as the `greeter` user and can't read ~/.config, so it is copied into the store.
  # There it is flattened into one directory with a hand-written qmldir, which plain Qt understands
=======
    "components/ChamferBox.qml";
    "components/Hatch.qml";
    "components/MeterBar.qml";
    "services/Theme.qml";
    "services/Battery.qml";
  ];

  # The greeter runs as the `greeter` user and can't read ~/.config, so it is copied into the store.
  # There it is flattened into the one directory with a hand-written qmldir, which plain Qt understands
>>>>>>> Stashed changes
  # without Quickshell's `qs.*` scanning (the `import qs.*` lines are dropped). The symlinks in greeter/
  # only serve running it straight from the repo.
  greeterConfig = pkgs.runCommand "samwave-greeter" { } ''
    mkdir -p $out
<<<<<<< Updated upstream
    cp ${quickshellDir + "/greeter"}/*.qml $out/
    ${lib.concatMapStrings (f: "cp ${bar + "/${f}"} $out/\n") shared}
    chmod u+w $out/*.qml
    sed -i '/^import qs\./d' $out/*.qml
    for f in $out/[A-Z]*.qml; do
      name=$(basename "$f" .qml)
      if grep -q '^pragma Singleton' "$f"; then echo "singleton $name $name.qml"; else echo "$name $name.qml"; fi
    done > $out/qmldir
=======
    cp ${quickshellDir + "/greeter"}/*.qml $out/ 
>>>>>>> Stashed changes
  '';

  avatarDir = pkgs.linkFarm "samwave-avatars" (
    lib.mapAttrsToList (name: path: { inherit name path; }) cfg.avatars
  );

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
    export SAMWAVE_CURL=${lib.getExe pkgs.curl}
    export SAMWAVE_AVATARS=${avatarDir}
    export SAMWAVE_LOCATION=${lib.escapeShellArg cfg.location}
    export SAMWAVE_NEWS_FEED=${lib.escapeShellArg cfg.newsFeed}
    exec ${lib.getExe pkgs.cage} -s -m last -- ${lib.getExe pkgs.quickshell} -p ${greeterConfig}
  '';
in
{
  options.samwave.greeter = {
    avatars = lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      example = lib.literalExpression ''{ sametaor = ./avatar.png; }'';
      description = "Login photo per user. Without one the greeter shows a placeholder.";
    };
    location = lib.mkOption {
      type = lib.types.str;
      default = "";
      example = "New Delhi";
      description = "Place for the weather module; empty = guessed from the IP address.";
    };
    newsFeed = lib.mkOption {
      type = lib.types.str;
      default = "https://feeds.bbci.co.uk/news/rss.xml";
      description = "RSS feed for the news module; empty hides the module.";
    };
  };

  config = {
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
  };
}
