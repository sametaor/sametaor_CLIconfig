# greetd with a Quickshell (Qt/QML) greeter and tuigreet as a safety net. Import from configuration.nix:
#   imports = [ ./greetd.nix ];
# Expects the repo layout  .config/nixos/greetd.nix  and  .config/quickshell/{samwave,greeter}.
#
# Boot flow: greetd -> samwave-greeter-session -> cage -> quickshell greeter.
# If cage or the QML never gets ready (crash, load error, no GPU), the same script execs tuigreet instead,
# so there is always a login prompt. Log of the last attempt: /var/cache/samwave-greeter/greeter.log
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.samwave.greeter;

  quotesJson = pkgs.writeText "samwave-quotes.json" (builtins.toJSON cfg.quotes);
  quotesPath =
    if cfg.quotesFile != null then
      cfg.quotesFile
    else if cfg.quotes != [ ] then
      quotesJson
    else
      null;
  quickshellDir = ../quickshell;
  bar = quickshellDir + "/samwave";
  stateDir = "/var/cache/samwave-greeter";
  tuigreet = pkgs.tuigreet or pkgs.greetd.tuigreet;
  waylandSessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";

  # files the greeter shares with the bar
  shared = [
    "components/ChamferBox.qml"
    "components/Hatch.qml"
    "components/Smooth.qml"
    "components/ButtonFx.qml"
    "components/GlitchFx.qml"
    "components/Decode.qml"
    "components/SunLoader.qml"
    "components/LoadingHud.qml"
    "components/BootOverlay.qml"
    "components/CircuitPattern.qml"
    "components/circuit.js"
    "services/Theme.qml"
    "services/Battery.qml"
  ];

  # The greeter runs as the `greeter` user and can't read ~/.config, so it is copied into the store.
  # There it is flattened into one directory (the `import qs.*` lines are dropped); Quickshell builds the
  # qmldir for a flat config itself, so none is written here. The symlinks in greeter/ only serve running
  # it straight from the repo.
  greeterConfig = pkgs.runCommand "samwave-greeter" { } ''
    mkdir -p $out
    cp ${quickshellDir + "/greeter"}/*.qml $out/
    ${lib.concatMapStrings (f: "cp ${bar + "/${f}"} $out/${baseNameOf f}\n") shared}
    chmod u+w $out/*.qml
    sed -i '/^import qs\./d' $out/*.qml
  '';

  avatarDir = pkgs.linkFarm "samwave-avatars" (
    lib.mapAttrsToList (name: path: { inherit name path; }) cfg.avatars
  );

  # Login sessions (Hyprland, mango, ...) as JSON, read by the greeter
  sessionsJson =
    pkgs.runCommand "samwave-sessions.json" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        for f in ${waylandSessions}/*.desktop; do
          jq -n \
            --arg id "$(basename "$f" .desktop)" \
            --arg name "$(sed -n 's/^Name=//p' "$f" | head -n1)" \
            --arg exec "$(sed -n 's/^Exec=//p' "$f" | head -n1)" \
            --arg desktop "$(sed -n 's/^DesktopNames=//p' "$f" | head -n1 | sed 's/;$//; s/;/:/g')" \
            '{ id: $id, name: $name, exec: $exec, desktop: $desktop }'
        done | jq -s . > $out
      '';

  loginUsers = lib.attrNames (lib.filterAttrs (_: u: u.isNormalUser) config.users.users);

  tuigreetCmd = lib.concatStringsSep " " [
    (lib.getExe tuigreet)
    "--time"
    "--asterisks"
    "--remember"
    "--remember-user-session"
    "--sessions ${waylandSessions}"
    "--cmd ${lib.escapeShellArg cfg.tuigreetFallbackCommand}"
  ];

  greeterSession = pkgs.writeShellScript "samwave-greeter-session" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils ]}:$PATH
    log=${stateDir}/greeter.log
    ready=${stateDir}/ready
    launched=${stateDir}/launched
    force=${stateDir}/force-tuigreet
    once=${stateDir}/once-tuigreet

    fallback() {
      echo "samwave-greeter: $1 -> falling back to tuigreet" | tee -a "$log" >&2
      exec ${tuigreetCmd}
    }

    [ -e "$log" ] && mv -f "$log" "$log.prev"
    echo "=== $(date) samwave greeter start ===" > "$log"

    ${lib.optionalString (!cfg.quickshell.enable) ''fallback "quickshell greeter disabled in config"''}

    # ways to get tuigreet without rebuilding:
    #   - boot with `samwave.tuigreet` added to the kernel command line (systemd-boot: press e)
    #   - touch ${stateDir}/force-tuigreet from a TTY (rm it to undo)
    #   - press F12 in the greeter (tuigreet for this login only)
    #   - automatic: the greeter came back right after a login (login loop)
    grep -qw samwave.tuigreet /proc/cmdline && fallback "kernel parameter samwave.tuigreet"
    [ -e "$force" ] && fallback "flag file $force"
    if [ -e "$once" ]; then
      rm -f "$once"
      fallback "tuigreet requested from the greeter (F12)"
    fi
    if [ -e "$launched" ]; then
      age=$(( $(date +%s) - $(stat -c %Y "$launched") ))
      rm -f "$launched"
      ${lib.optionalString (cfg.loopGuardSeconds > 0) ''
        if [ "$age" -lt ${toString cfg.loopGuardSeconds} ]; then
          fallback "greeter restarted $age s after a login (login loop?)"
        fi
      ''}
    fi
    rm -f "$ready"

    export XCURSOR_THEME=Breeze_Hacked
    export XCURSOR_SIZE=24
    export XCURSOR_PATH=${pkgs.breeze-samwave}/share/icons
    export XDG_CACHE_HOME=${stateDir}
    export XDG_STATE_HOME=${stateDir}
    export WLR_NO_HARDWARE_CURSORS=1
    # scan-out failures on some Intel/NVIDIA setups make wlroots drop the greeter; a greeter does not need it
    export WLR_SCENE_DISABLE_DIRECT_SCANOUT=1
    ${lib.optionalString cfg.debug "export QML_IMPORT_TRACE=1"}
    ${lib.optionalString (cfg.drmDevice != "") ''
      # WLR_DRM_DEVICES is colon separated, so a by-path link (it contains colons) must be resolved first
      drm=$(readlink -f ${lib.escapeShellArg cfg.drmDevice})
      [ -e "$drm" ] && export WLR_DRM_DEVICES="$drm"
    ''}
    export SAMWAVE_JOURNALCTL=${config.systemd.package}/bin/journalctl
    ${lib.optionalString (cfg.background.image != null) ''
      export SAMWAVE_BG=${cfg.background.image}
      export SAMWAVE_BG_BLUR=${toString cfg.background.blur}
      export SAMWAVE_BG_BRIGHTNESS=${toString cfg.background.brightness}
      export SAMWAVE_BG_CONTRAST=${toString cfg.background.contrast}
      export SAMWAVE_BG_SATURATION=${toString cfg.background.saturation}
      export SAMWAVE_BG_DIM=${toString cfg.background.dim}
    ''}
    export SAMWAVE_USERS=${lib.concatStringsSep "," loginUsers}
    export SAMWAVE_SESSIONS=${sessionsJson}
    export SAMWAVE_STATE=${stateDir}
    export SAMWAVE_READY="$ready"
    export SAMWAVE_LAUNCHED="$launched"
    export SAMWAVE_ONCE="$once"
    export SAMWAVE_TOUCH=${pkgs.coreutils}/bin/touch
    export SAMWAVE_SHELL=${pkgs.bash}/bin/bash
    export SAMWAVE_HOST=${config.networking.hostName}
    export SAMWAVE_CURL=${lib.getExe pkgs.curl}
    export SAMWAVE_AVATARS=${avatarDir}
    export SAMWAVE_LOCATION=${lib.escapeShellArg cfg.location}
    export SAMWAVE_QUOTES=${lib.escapeShellArg (if quotesPath == null then "" else "${quotesPath}")}
    export SAMWAVE_NEWS_FEEDS=${lib.escapeShellArg (if cfg.newsFeeds == [ ] then "-" else lib.concatStringsSep " " cfg.newsFeeds)}

    {
      echo "--- greeter config ---"
      ls -l ${greeterConfig}
      echo "--- start ---"
    } >> "$log" 2>&1

    # right after a logout the old session can still hold the GPU/VT for a moment, so retry before giving up
    pid=
    for attempt in 1 2 3 4; do
      rm -f "$ready"
      echo "--- attempt $attempt ---" >> "$log"
      ${lib.getExe pkgs.cage} -d -s -m last -- ${lib.getExe pkgs.quickshell} -p ${greeterConfig} >> "$log" 2>&1 &
      pid=$!
      for _ in $(seq 1 ${toString (cfg.readyTimeout * 4)}); do
        [ -e "$ready" ] && break 2
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.25
      done
      kill -TERM "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null
      sleep 2
    done

    if [ ! -e "$ready" ]; then
      fallback "quickshell greeter did not start (see $log)"
    fi

    # up and running. greetd only starts the session when the greeter exits 0, and cage can return
    # non-zero after the greeter quits to hand over the login, so report success in that case
    wait "$pid"
    status=$?
    echo "=== greeter exited with status $status, login handed over: $([ -e "$launched" ] && echo yes || echo no) ===" >> "$log"
    if [ -e "$once" ]; then
      rm -f "$once"
      fallback "tuigreet requested from the greeter (F12)"
    fi
    if [ -e "$launched" ]; then exit 0; fi
    exit $status
  '';
in
{
  options.samwave.greeter = {
    quickshell.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use the Quickshell greeter; false means tuigreet only.";
    };
    debug = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Verbose QML import tracing in the greeter log.";
    };
    loopGuardSeconds = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 15;
      description = "If the greeter restarts within this many seconds of a login, assume a login loop and show tuigreet once. 0 disables.";
    };
    readyTimeout = lib.mkOption {
      type = lib.types.ints.positive;
      default = 25;
      description = "Seconds to wait for the Quickshell greeter before falling back to tuigreet.";
    };
    drmDevice = lib.mkOption {
      type = lib.types.str;
      default = "";
      example = "/dev/dri/by-path/pci-0000:00:02.0-card";
      description = "GPU for the greeter (WLR_DRM_DEVICES); pick the iGPU to keep the NVIDIA card asleep. Empty = automatic.";
    };
    tuigreetFallbackCommand = lib.mkOption {
      type = lib.types.str;
      default = "uwsm start default";
      description = "Session tuigreet starts when none is picked from its list.";
    };
    background = {
      image = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = lib.literalExpression "./wallpaper.png";
        description = "Wallpaper for the greeter; null keeps the violet gradient.";
      };
      blur = lib.mkOption {
        type = lib.types.numbers.between 0 1;
        default = 0.4;
        description = "Blur amount, 0 (sharp) to 1 (strongest).";
      };
      brightness = lib.mkOption {
        type = lib.types.numbers.between (-1) 1;
        default = 0;
        description = "Brightness, -1 to 1 (0 = unchanged).";
      };
      contrast = lib.mkOption {
        type = lib.types.numbers.between (-1) 1;
        default = 0;
        description = "Contrast, -1 to 1 (0 = unchanged).";
      };
      saturation = lib.mkOption {
        type = lib.types.numbers.between (-1) 1;
        default = 0;
        description = "Colour saturation, -1 (grey) to 1 (0 = unchanged).";
      };
      dim = lib.mkOption {
        type = lib.types.numbers.between 0 1;
        default = 0.35;
        description = "Dark overlay on top of the picture to keep the panels readable.";
      };
    };
    avatars = lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = { };
      example = lib.literalExpression "{ sametaor = ./avatar.png; }";
      description = "Login photo per user. Without one the greeter shows a placeholder.";
    };
    location = lib.mkOption {
      type = lib.types.str;
      default = "";
      example = "New Delhi";
      description = "Place for the weather module; empty = guessed from the IP address.";
    };
    newsFeeds = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "https://feeds.bbci.co.uk/news/rss.xml"
        "https://www.aljazeera.com/xml/rss/all.xml"
      ];
      description = "RSS/Atom feeds for the news module, one page per feed; an empty list hides the module.";
    };
    quotes = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            text = lib.mkOption { type = lib.types.str; };
            author = lib.mkOption {
              type = lib.types.str;
              default = "";
            };
          };
        }
      );
      default = [ ];
      example = lib.literalExpression ''[ { text = "Simplicity is the ultimate sophistication."; author = "Leonardo da Vinci"; } ]'';
      description = "Quotes for the quote module, one picked per day. Empty = online quote of the day. Also written to /etc/samwave/quotes.json for the lock screen.";
    };
    quotesFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "JSON or TOML file of quotes, used instead of the quotes option.";
    };
  };

  config = {
    environment.etc = lib.mkMerge [
      (lib.mkIf (quotesPath != null) { "samwave/quotes.json".source = quotesPath; })
      # the lock screen uses this when lock.conf sets no wallpaper of its own
      (lib.mkIf (cfg.background.image != null) { "samwave/wallpaper".source = cfg.background.image; })
    ];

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

    users.users.greeter.extraGroups = [
      "video"
      "systemd-journal"
    ];
    systemd.tmpfiles.rules = [
      "d ${stateDir} 0755 greeter greeter -"
      "d /var/cache/tuigreet 0755 greeter greeter -"
    ];

    # unlock gnome-keyring with the login password
    security.pam.services.greetd.enableGnomeKeyring = true;
  };
}
