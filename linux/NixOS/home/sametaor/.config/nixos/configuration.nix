# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  inputs,
  options,
  ...
}:
let
  flakePath = "/home/sametaor/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/nixos";
  optnixLib = inputs.optnix.mkLib pkgs;
  nur = pkgs.nur.repos;
  kdenlive-nvenc = pkgs.symlinkJoin {
    name = "kdenlive-nvenc-fixed";
    paths = [ pkgs.kdePackages.kdenlive ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/kdenlive \
        --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib"

      wrapProgram $out/bin/kdenlive_render \
        --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib"
    '';
  };
in
{
  nixpkgs.overlays = import ./overlays.nix { inherit inputs; };
  imports = [
    ./hardware-configuration.nix
    ./alg-rgb.nix
    ./rclone.nix
    ./cachix.nix
    ./greetd.nix
    ./fonts.nix
  ];
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocales = [ "en_IN/UTF-8" ];
  };
  sops = {
    defaultSopsFile = ./secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/home/sametaor/.config/sops/age/keys.txt";
  };
  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    libvirtd = {
      enable = true;
      qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
    };
    spiceUSBRedirection.enable = true;
    vmware.host.enable = false; # true;
  };
  musnix = {
    enable = true;
  };
  boot = {
    enableContainers = true;
    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
        edk2-uefi-shell.enable = true;
        memtest86.enable = true;
        netbootxyz.enable = true;
      };
      efi.canTouchEfiVariables = true;
      timeout = 0;
    };
    extraModprobeConfig = ''
      		options kvm_intel nested=1
      		options kvm_intel emulate_invalid_guest_state=0
      		options kvm ignore_msrs=1
      	'';
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;
    initrd = {
      allowMissingModules = false;
    };
    plymouth = {
      enable = true;
      #theme = "hexagon_dots_alt";
      # themePackages = with pkgs; [
      #   (adi1090x-plymouth-themes.override {
      #     selected_themes = [
      #       "hexagon_dots_alt"
      #     ];
      #   })
      # ];
      theme = "nixos-chase-glitch";
      themePackages = [
        inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.plymouth-nixos-chase-glitch
      ];
    };
    consoleLogLevel = 0;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=auto"
      "rd.udev.log_level=3"
      "i915.force_probe=46a3"
    ];
    tmp.cleanOnBoot = true;
    zswap = {
      enable = true;
      compressor = "zstd";
    };
    supportedFilesystems = [
      "btrfs"
      "fuse"
      "nfs"
      "ntfs"
    ];
  };
  console = {
    colors = [
      "283034"
      "F972AB"
      "72f1b8"
      "fcef52"
      "6d77b3"
      "ff2afc"
      "f6037d"
      "d9e0e9"
      "435056"
      "f88414"
      "72f1b8"
      "fff951"
      "41DEF4"
      "f93aa1"
      "E32B9F"
      "F4f6f9"
    ];
    font = "cybercafe.fnt";
  };
  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/5debb1a3-de12-4bf7-8cfb-17b3aa78106e";
    fsType = "btrfs";
    options = [
      "subvol=data"
      "compress=zstd:1"
      "noatime"
      "nofail"
      "exec"
    ];
  };
  networking = {
    hostName = "nixsametaor";
    networkmanager = {
      enable = true;
      dns = "none";
    };
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
      "8.8.8.8"
      "8.8.4.4"
    ];
  };
  documentation = {
    enable = true;
    man = {
      enable = true;
      cache.enable = false;
    };
    nixos.includeAllModules = false;
  };
  fonts = {
    packages = with pkgs; [
      corefonts
      vista-fonts
      noto-fonts-lgc-plus
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      twitter-color-emoji
      liberation_ttf
      nerd-fonts.symbols-only
      nerd-fonts.lilex
      nerd-fonts.iosevka-term-slab
      (iosevka.override {
        set = "SciFi";
        privateBuildPlan = ''
              [buildPlans.IosevkaSciFi]
              family = "Iosevka SciFi"
              spacing = "normal"
              serifs = "sans"
              noCvSs = false
              exportGlyphNames = true

                [buildPlans.IosevkaSciFi.variants]
                inherits = "ss08"
                  [buildPlans.IosevkaSciFi.variants.design]
                  one = "no-base"
                  two = "straight-neck-serifless"
                  three = "flat-top-serifless"
                  four = "open-non-crossing-serifless"
                  five = "upright-flat-hook-serifless"
                  six = "straight-bar"
                  seven = "straight-serifless-crossbar"
                  eight = "crossing"
                  nine = "straight-bar"
                  zero = "diamond-long-dotted"
                  capital-a = "straight-serifless"
                  capital-b = "standard-interrupted-serifless"
                  capital-c = "serifless"
                  capital-g = "flat-bottom-inward-serifed-hookless"
                  capital-h = "serifless"
                  capital-i = "short-serifed"
                  capital-j = "flat-hook-serifed"
                  capital-k = "symmetric-connected-serifless"
                  capital-m = "hanging-serifless"
                  capital-n = "standard-serifless"
                  capital-p = "open-serifless"
                  capital-q = "crossing"
                  capital-r = "straight-open-serifless"
                  capital-u = "flat-bottom-serifless"
                  capital-v = "straight-serifless"
                  capital-w = "straight-vertical-sides-serifless"
                  capital-x = "straight-serifless"
                  capital-y = "straight-serifless"
                  capital-z = "straight-serifless"
                  a = "single-storey-flat-top-serifless"
                  b = "flat-bottom-serifless"
                  d = "flat-bottom-serifless"
                  f = "flat-hook-serifless-crossbar-at-half-ascender-height"
                  g = "single-storey-flat-top-serifless"
                  i = "hooky-bottom"
                  j = "flat-hook-serifless"
                  k = "symmetric-connected-serifless"
                  l = "hooky-bottom"
                  m = "flat-top-short-leg-serifless"
                  n = "flat-top-straight-serifless"
                  p = "flat-top-serifless"
                  q = "flat-top-straight-serifless"
                  r = "flat-top-serifless"
                  t = "hookless"
                  u = "flat-bottom-serifless"
                  v = "straight-serifless"
                  w = "straight-vertical-sides-serifless"
                  x = "straight-serifless"
                  y = "straight-serifless"
                  z = "straight-serifless"
                  capital-eszet = "corner-serifless"
                  long-s = "flat-hook-descending-middle-serifed-half-ascender"
                  eszet = "longs-s-lig-serifless"
                  capital-thorn = "serifless"
                  lower-alpha = "crossing"
                  capital-delta = "straight"
                  lower-eta = "flat-top-serifless"
                  lower-iota = "semi-tailed"
                  lower-kappa = "symmetric-connected-serifless"
                  capital-lambda = "straight-serifless"
                  lower-lambda = "straight"
                  lower-mu = "flat-bottom-serifless"
                  lower-pi = "small-capital"
                  lower-tau = "tailless"
                  lower-upsilon = "casual-serifless"
                  lower-phi = "straight"
                  cyrl-a = "single-storey-flat-top-serifless"
                  cyrl-capital-zhe = "straight"
                  cyrl-zhe = "straight"
                  cyrl-capital-ka = "symmetric-connected-serifless"
                  cyrl-ka = "symmetric-connected-serifless"
                  cyrl-em = "hanging-serifless"
                  cyrl-capital-er = "open-serifless"
                  cyrl-er = "flat-top-serifless"
                  cyrl-capital-u = "straight-serifless"
                  cyrl-u = "straight-serifless"
                  cyrl-ef = "split-serifless"
                  cyrl-capital-ya = "straight-serifless"
                  cyrl-ya = "straight-open-serifless"
                  tittle = "square"
                  diacritic-dot = "square"
                  punctuation-dot = "square"
                  braille-dot = "square"
                  ellipsis-density = "normal"
                  tilde = "low"
                  asterisk = "turn-hex-mid"
                  underscore = "high"
                  caret = "high"
                  ascii-grave = "straight"
                  ascii-single-quote = "straight"
                  paren = "flat-arc"
                  guillemet = "straight"
                  number-sign = "slanted-open-tall"
                  at = "fourfold-solid-inner"
                  dollar = "through"
                  cent = "through"
                  percent = "rings-segmented-slash"
                  question = "corner-flat-hooked"
                  pilcrow = "low"
                  micro-sign = "flat-bottom-serifless"
                  decorative-angle-brackets = "tall"
                  lig-neq = "slightly-slanted"
                  lig-equal-chain = "without-notch"
                  lig-hyphen-chain = "without-notch"
                  lig-plus-chain = "without-notch"
                  lig-double-arrow-bar = "without-notch"
                  lig-single-arrow-bar = "without-notch"
                [buildPlans.IosevkaSciFi.ligations]
                inherits = "dlig"

              [buildPlans.IosevkaSciFi.weights.Regular]
              shape = 400
              menu = 400
              css = 400

              [buildPlans.IosevkaSciFi.weights.Bold]
              shape = 700
              menu = 700
              css = 700

          # --- RESTORED BLOCKS FOR WIDE VARIANT & ITALICS ---

              [buildPlans.IosevkaSciFi.slopes.Upright]
              angle = 0
              shape = "upright"
              menu = "upright"
              css = "normal"

              [buildPlans.IosevkaSciFi.slopes.Italic]
              angle = 9.4
              shape = "italic"
              menu = "italic"
              css = "italic"

              [buildPlans.IosevkaSciFi.widths.Extended]
              shape = 600
              menu = 7
              css = "expanded"
        '';
      })
    ];
    enableDefaultPackages = true;
    fontDir.enable = true;
    fontconfig.useEmbeddedBitmaps = true;
  };
  xdg.portal = {
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
    ];
    config = {
      common.default = "gtk";
      hyprland.preferred = [
        "hyprland"
        "gtk"
      ];
    };
  };
  hardware = {
    alsa.enablePersistence = true;
    acpilight.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings = {
        General.Experimental = true;
      };
    };
    enableAllFirmware = true;
    enableAllHardware = true;
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages32 = with pkgs.pkgsi686Linux; [ intel-media-driver ]; # Alder Lake (46a3) is only supported by iHD, not the old i965 driver
      extraPackages = with pkgs; [
        intel-compute-runtime
        intel-media-driver
        vpl-gpu-rt
        libva-vdpau-driver
        libvdpau-va-gl
      ];
    };
    sane = {
      enable = true;
      extraBackends = [ pkgs.hplipWithPlugin ];
    };
    nvidia-container-toolkit = {
      enable = true;
      suppressNvidiaDriverAssertion = true;
    };
    nvidia = {
      modesetting.enable = true;
      open = false;
      prime = {
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
      };
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      powerManagement = {
        enable = true;
        finegrained = true;
      };
      nvidiaSettings = true;
    };
    sensor.iio.enable = true;
  };
  nix = {
    nixPath = [
      "nixpkgs=${inputs.nixpkgs}"
    ];
    registry.nixpkgs.flake = inputs.nixpkgs;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      max-jobs = 8;
      max-substitution-jobs = 100;
      auto-optimise-store = true;
      download-buffer-size = 268435456;
      warn-dirty = false;
      substituters = [
        "https://cache.nixos.org"
        "https://cache.flox.dev"
        "https://cache.nixos-cuda.org"
        "https://nixpkgs-wayland.cachix.org"
        "https://hyprland.cachix.org"
        "https://nix-community.cachix.org"
        "https://cache.lantian.pub/lantian"
      ];
      trusted-substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [
        "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrE8sRho9R9HOLYA="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      ];
      trusted-users = [
        "root"
        "sametaor"
        "@wheel"
      ];
    };
  };

  time = {
    timeZone = "Asia/Kolkata";
    hardwareClockInLocalTime = true;
  };
  samwave.greeter = {
    drmDevice = "/dev/dri/by-path/pci-0000:00:02.0-card"; # Intel iGPU (your intelBusId 0:2:0), keeps the NVIDIA card asleep at login
    quickshell.enable = true;
    background.image = ./wallpaper.png;
    quotesFile = ./quotes.json;
  };
  services = {
    # greetd = {
    #   enable = true;
    #   settings = {
    #     default_session = {
    #       user = "greeter";
    #       command = lib.getExe' pkgs.tuigreet "tuigreet";
    #     };
    #   };
    # };
    archisteamfarm = {
      enable = true;
      bots.steamkisaan = {
        settings = {
          AcceptGifts = false;
          BotBehaviour = 0;
          FarmingOrders = 9;
          FarmingPreferences = 64;
          OnlineStatus = 7;
        };
        enabled = true;
        username = "sametaor";
      };
    };
    upower.enable = true;
    kmscon = {
      enable = true;
      config = {
        font-name = "Iosevka SciFi Extended, Symbols Nerd Font";
        font-size = 20;
        font-engine = "pango";
        hwaccel = true;
        term = "xterm-256color";
        drm = true;
        fbdev = true;
        listen = true;
      };
    };
    gnome.gnome-keyring.enable = true;
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [
        "/"
        "/data"
      ];
    };
    udisks2.enable = true;
    thermald.enable = true;
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitchDocked = "ignore";
    };
    xserver.videoDrivers = [
      "modesetting"
      "nvidia"
    ];
    printing = {
      enable = true;
      drivers = with pkgs; [
        cups-filters
        cups-browsed
      ];
    };
    ipp-usb.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
    };
    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      jack.enable = true;
      wireplumber.enable = true;
      extraConfig.pipewire."99-retroarch-fix" = {
        "context.properties" = {
          "default.clock.min-quantum" = 1024;
        };
      };
    };
    libinput = {
      enable = true;
      mouse = {
        clickMethod = "buttonareas";
        middleEmulation = true;
      };
    };
    openssh.enable = true;
    fstrim.enable = true;
    colord.enable = true;
    flatpak.enable = true;
    power-profiles-daemon.enable = true;
  };

  users = {
    users.sametaor = {
      isNormalUser = true;
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "audio"
        "aria2"
        "scanner"
        "lpadmin"
        "lp"
        "gamemode"
        "libvirtd"
        "kvm"
        "dialout"
        "uucp"
        "podman"
      ];
      packages = with pkgs; [
        tree
      ];
    };
  };

  programs = {
    tack = {
      enable = true;
      nixConfTokens = true;
    };
    optnix = {
      enable = true;
      settings = {
        scopes.nixos = {
          description = "NixOS options for sametaor";
          options-list-file = optnixLib.mkOptionsList {
            options = options // {
              musnix = options.musnix // {
                kernel = builtins.removeAttrs options.musnix.kernel [ "packages" ];
              };
            };
          };
          evaluator = "nix eval ${flakePath}#nixosConfigurations.nixsametaor.config.{{ .Option }}";
        };
      };
    };
    mango = {
      enable = true;
    };
    command-not-found.enable = false;
    nixcord = {
      enable = true;
      user = "sametaor";
      discord = {
        phoenix = {
          enable = true;
          clientMod = "sunbird";
        };
      };
      config = {
        autoUpdate = true;
        enableReactDevtools = true;
        transparent = true;
        useQuickCss = true;
        enabledThemeLinks = [
          "https://mixter213.github.io/Discord/Code/MixPack.css"
        ];
        frameless = true;
        plugins = {
          sunbird = {
            character-counter.enable = true;
            dearrow.enable = true;
            role-color-everywhere.enable = true;
            gif-provider-switcher.enable = true;
            blur-nsfw.enable = true;
            custom-sounds.enable = true;
            fakenitro.enable = true;
            favorite-anything.enable = true;
            better-youtube-embeds.enable = true;
            global-badges.enable = true;
            platform-indicators.enable = true;
            who-reacted.enable = true;
          };
          #fixImagesQuality.enable = true;
          #shikiCodeblocks = {
          #  enable = true;
          #  theme = "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/synthwave-84.json";
          #  useDevIcon = "COLOR";
          #};
          #showConnections.enable = true;
          #webKeybinds.enable = true;
          #webContextMenus.enable = true;
          #webRichPresence.enable = true;
          #bannersEverywhere = {
          #  enable = true;
          #  animate = true;
          #};
          #betterAudioPlayer = {
          #  enable = true;
          #  oscilloscope = true;
          #};
          #channelTabs = {
          #  enable = true;
          #  onStartup = "remember";
          #  showTabNumbers = true;
          #  switchToExistingTab = true;
          #  tabBarPosition = "bottom";
          #};
          #collapsibleUi = {
          #  enable = true;
          #  channelListCollapsed = false;
          #  chatButtonsCollapsed = true;
          #  guildBarCollapsed = true;
          #  headerBarCollapsed = false;
          #  membersListCollapsed = true;
          #  titleBarCollapsed = false;
          #  userAreaCollapsed = false;
          #};
          #fixFileExtensions.enable = true;
          #fixYoutubeEmbeds.enable = true;
          #imageFilename.enable = true;
          #musicControls = {
          #  enable = true;
          #  hoverControls = true;
          #  lyricsConversion = "Romanized";
          #};
          #noOnboardingDelay.enable = true;
          #splitLargeMessages.enable = true;
          #typingIndicator.enable = true;
          #typingTweaks.enable = true;
          #zipPreview.enable = true;
        };
      };
    };
    dconf.enable = true;
    nix-ld.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
    uwsm.enable = true;
    hyprland = {
      enable = true;
      withUWSM = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage =
        inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    };
    hyprlock.enable = true;
    dms-shell = {
      enable = true;
      systemd = {
        enable = true;
        restartIfChanged = true;
      };
    };
    git = {
      enable = true;
      config = {
        safe = {
          directory = [
            "/home/sametaor/Projects/github/sametaor_CLIconfig"
          ];
        };
        alias = {
          a = "add";
          all = "add .";
          c = "commit -v";
          ca = "commit -v -a";
          ci = "commit --interactive";
          cm = "commit -v -m";
          cl = "clone";
          ps = "push";
          pl = "pull";
          pr = "pull --rebase";
          s = "status";
          plps = "!git pull && git push";
          send = ''!f() { git add . && git commit -v -m "$1" && git push; }; f'';
        };
        feature = {
          manyFiles = {
            index.version = 4;
          };
        };
        fetch.parallel = 8;
        grep = {
          lineNumber = true;
          column = true;
          extendedRegexp = true;
          threads = 8;
        };
      };
    };
    bash = {
      completion.enable = true;
      enable = true;
    };
    bat.enable = true;
    nix-index.enable = true;
    nix-index-database.comma.enable = true;
    direnv = {
      enable = true;
      enableFishIntegration = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
    ente-auth.enable = true;
    fish = {
      enable = true;
      interactiveShellInit = ''
        set fish_greeting
        function mkcd --description 'mkdir -p and cd into it'
          mkdir -p -- $argv[1]; and cd -- $argv[1]
        end
      '';
    };
    fzf.fuzzyCompletion = true;
    fuse.userAllowOther = true;
    gamescope = {
      enable = true;
    };
    # gpg-agent is run by home-manager (services.gpg-agent in home.nix); running it here too
    # created a second set of user units/sockets fighting over SSH_AUTH_SOCK.
    gnupg.agent.enable = false;
    less.enable = true;
    localsend.enable = true;
    nano.enable = false;
    neovim.defaultEditor = true;
    nm-applet.enable = true;
    npm.enable = true;
    gamemode = {
      enable = true;
      settings.general.inhibit_screensaver = 0;
    };
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      package = (
        pkgs.steamWithMillennium.override {
          extraProfile = ''
            				export __NV_PRIME_RENDER_OFFLOAD=1
            				export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
            				export __GLX_VENDOR_LIBRARY_NAME=nvidia
            				export __VK_LAYER_NV_optimus=NVIDIA_only
            			'';
        }
      );
    };
    tmux = {
      enable = true;
      clock24 = true;
      historyLimit = 50000;
      keyMode = "vi";
      newSession = true;
    };
    virt-manager.enable = true;
    whois.enable = true;
    xwayland.enable = true;
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      enableBashCompletion = true;
      setOptions = [
        "INC_APPEND_HISTORY_TIME"
        "HIST_LEX_WORDS"
        "HIST_REDUCE_BLANKS"
        "AUTO_CD"
        "AUTO_PUSHD"
        "PUSHD_IGNORE_DUPS"
        "INTERACTIVE_COMMENTS"
        "PROMPT_SUBST"
        "EXTENDED_GLOB"
        "NO_ERR_RETURN"
      ];
    };
  };

  appstream.enable = true;
  systemd = {
    services = {
      NetworkManager-wait-online.enable = true;
      # After a driver bump the new NVML library can't talk to the still-loaded old kernel module,
      # so restarting this during `switch` fails and aborts activation (and the boot entry).
      # It runs fine at boot with matching versions, so don't restart it on switch.
      nvidia-container-toolkit-cdi-generator.restartIfChanged = false;
      plymouth-wait-animation = {
        description = "Wait for Plymouth animation to complete";
        wantedBy = [ "multi-user.target" ];
        before = [ "plymouth-quit.service" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.coreutils}/bin/sleep 8";
          RemainAfterExit = true;
        };
      };
    };
  };
  security = {
    wrappers = {
      btop = {
        enable = true;
        owner = "root";
        group = "root";
        source = "${pkgs.btop-cuda.override { cudaSupport = true; }}/bin/btop";
        capabilities = "cap_perfmon=ep";
      };
    };
    polkit.enable = true;
    sudo = {
      enable = true;
      execWheelOnly = true;
    };
    doas = {
      enable = true;
      extraRules = [
        {
          users = [ "sametaor" ];
          keepEnv = false;
        }
      ];
      wheelNeedsPassword = false;
    };
    pam = {
      loginLimits = [
        {
          domain = "sametaor";
          type = "hard";
          item = "nofile";
          value = "524288";
        }
      ];
    };
    rtkit.enable = true;
  };
  environment = {
    enableAllTerminfo = true;
    sessionVariables = rec {
      XDG_CACHE_HOME = "$HOME/.cache";
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME = "$HOME/.local/share";
      XDG_STATE_HOME = "$HOME/.local/state";
      NIXOS_OZONE_WL = "1";
      ZLE_RPROMPT_INDENT = "0";
      __GL_SHADER_DISK_CACHE = "1";
      __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
      __GL_SHADER_DISK_CACHE_SIZE = "10737418240";
    };
    variables = {
      EDITOR = "nvim";
      VISUAL = "$EDITOR";
      PAGER = "less";
      LESS = "-RFiX";
      LANG = "en_US.UTF-8";
      MANPAGER = "bat -plman";
      FZF_DEFAULT_OPTS = "--color=fg:-1,fg+:#d0d0d0,bg:-1,bg+:#20192b --color=hl:#6d77b3,hl+:#4adef5,info:#72f0b8,marker:#fede5d --color=prompt:#ff757f,spinner:#fede5d,pointer:#f1527e,header:#6d77b3 --color=border:#43c5fc,label:#ed70df,query:#efedfe --border='bold' --border-label='FZF' --border-label-pos='0' --preview-window='border-sharp' --padding='1' --margin='1' --prompt=' ' --marker=' ' --pointer='󰛡' --separator='─' --scrollbar='┃' --layout='reverse' --info='right' --tmux left,80% --height=80%";
    };
    shells = [ pkgs.zsh ];
    # Aliases can't take arguments ($1 was always empty), so mkcd is a function for bash/zsh; fish gets its own below.
    interactiveShellInit = ''
      mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
    '';
    shellAliases = {
      rebuild = "doas nixos-rebuild switch --flake ~/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/nixos\\#nixsametaor";
      sudo = "doas";
      sudoedit = "doas nvim -Z";
      ":q" = "exit";
      rm = "rm -I";
      rmf = "rm -irf";
      cp = "cp -irv";
      mkd = "mkdir -pv"; # mkdir has no -i flag; the old alias always errored
      dud = "du -d 1 -h";
      duh = "du -sh";
      t = "tail -f";
      path = "echo -e \"\${PATH//:/\\\\n}\"";
      fdir = "find . -type d -name";
      ff = "find . -type f -name";
      grep = "grep --color";
      sgrep = "grep -R -n -H -C 5 --exclude-dir={.git,.svn,CVS}";
      h = "history";
      hl = "history | less";
      hs = "history | grep";
      hsi = "history | grep -i";
      hgrep = "fc -El 0 | grep";
      help = "man";
      p = "ps -f";
      sortnr = "sort -n -r";
      unexport = "unset";
      cat = "bat";
      zipnew = "zip -r";
      zipadd = "zip -ur";
      zipls = "unzip -l";
      zipfix = "zip -F";
      zipdel = "zip -d";
      unzipt = "unzip -t";
      zipenc = "zip -er";
      tarc = "tar -czvf";
      tart = "tar -tvf";
      gpglk = "gpg --list-secret-key --keyid-format LONG";
      gpgep = "gpg --armor --export";
      "susc-lsu" = "sudo systemctl list-units";
      "susc-iact" = "sudo systemctl is-active";
      "susc-status" = "sudo systemctl status";
      "susc-show" = "sudo systemctl show";
      "susc-help" = "sudo systemctl help";
      "susc-lsuf" = "sudo systemctl list-unit-files";
      "susc-ien" = "sudo systemctl is-enabled";
      "susc-lsj" = "sudo systemctl list-jobs";
      "susc-showenv" = "sudo systemctl show-environment";
      "susc-cat" = "sudo systemctl cat";
      "susc-lst" = "sudo systemctl list-timers";
      "susc-start" = "sudo systemctl start";
      "susc-stop" = "sudo systemctl stop";
      "susc-reload" = "sudo systemctl reload";
      "susc-restart" = "sudo systemctl restart";
      "susc-trystart" = "sudo systemctl try-restart";
      "susc-iso" = "sudo systemctl isolate";
      "susc-kill" = "sudo systemctl kill";
      "susc-repass" = "sudo systemctl reset-failed";
      "susc-en" = "sudo systemctl enable";
      "susc-dis" = "sudo systemctl disable";
      "susc-reen" = "sudo systemctl reenable";
      "susc-pre" = "sudo systemctl preset";
      "susc-mask" = "sudo systemctl mask";
      "susc-unmask" = "sudo systemctl unmask";
      "susc-link" = "sudo systemctl link";
      "susc-load" = "sudo systemctl load";
      "susc-cancel" = "sudo systemctl cancel";
      "susc-setenv" = "sudo systemctl set-environment";
      "susc-unsetenv" = "sudo systemctl unset-environment";
      "susc-edit" = "sudo systemctl edit";
      "susc-ennow" = "sudo systemctl enable --now";
      "susc-disnow" = "sudo systemctl disable --now";
      "susc-masknow" = "sudo systemctl mask --now";
    };
    systemPackages =
      with pkgs;
      [
        _2048-in-terminal
        _7zip-zstd-rar
        _7zz-rar
        adbtuifm
        aerc
        age
        andcli
        android-tools
        ani-cli
        aria2
        ascii-image-converter
        assetripper
        astroterm
        bagels
        basalt
        bash-language-server
        bash-preexec
        better-adb-sync
        inputs.blender-bin.packages.x86_64-linux.default
        bluetui
        bluez
        bluez-tools
        brightnessctl
        browsh
        breeze-samwave
        (btop-cuda.override {
          cudaSupport = true;
        })
        btrfs-assistant
        btrfs-list
        btrfs-progs
        buku
        bzip2
        bzip3
        cachix
        candy-icons
        cargo-binstall
        chess-tui
        compsize
        cpu-x
        cpufetch
        crates-tui
        crowdin-cli
        cups-pdf-to-pdf
        dateutils
        direnv
        dnsmasq
        kdePackages.qtsvg
        kdePackages.kio
        kdePackages.kio-fuse
        kdePackages.kio-extras
        kdePackages.dolphin
        kdePackages.ark
        kdePackages.qt6ct
        dosfstools
        dotnet-runtime
        doxx
        duckdb
        dust
        efibooteditor
        efibootmgr
        electron
        ente-auth
        ente-cli
        exiftool
        ((pkgs.ffmpeg-full.override { withUnfree = true; }).overrideAttrs (_: {
          doCheck = false;
        }))
        ffmpegthumbnailer
        fish-lsp
        fontforge-gtk
        fontforge-fonttools
        font-manager
        fuse3
        fuzzel
        gh
        ghgrab
        gimp-with-plugins
        glava
        glaze
        goldberg-emu
        google-play
        gpg-tui
        gpgmepp
        guestfs-tools
        gzip
        harfbuzzFull
        (heroic.override {
          extraPkgs =
            pkgs': with pkgs'; [
              gamescope
              gamemode
            ];
        })
        hexyl
        hunspell
        hunspellDicts.en-us-large
        hwinfo
        hydroxide
        hyphenDicts.en_GB
        hyphenDicts.en_IN
        hyprland-workspaces-tui
        hyprlock
        hyprshade
        hyprsunset
        inkscape-with-extensions
        jackett
        jre
        kdenlive-nvenc
        lazydocker
        libisoburn
        libreoffice-qt
        lmstudio
        luarocks-nix
        lutris
        matcha
        mediainfo
        megacmd
        megasync
        mtools
        nbfc-linux
        nchat
        nix-bash-completions
        nix-top
        nix-zsh-completions
        nixfmt
        nvitop
        oh-my-posh
        ookla-speedtest
        ouch
        p7zip
        pandoc
        pear-desktop
        playerctl
        poppler
        poppler-utils
        poppler_data
        prettyping
        protonup-qt
        proton-vpn
        proton-vpn-cli
        pwvucontrol
        python3
        python3Packages.aiowinreg
        qbittorrent
        qdirstat
        qemu_kvm
        ramfetch
        rclone
        readest
        rsync
        searchix
        searxng
        shellcheck
        smartmontools
        sops
        speedtest-rs
        sshfs
        steam-art-manager
        steamtinkerlaunch
        stremio-linux-shell
        systemctl-tui
        tailscale
        telegram-desktop
        tenacity
        tg
        toilet
        trash-cli
        tre
        tuios
        tuisky
        tuxpaint
        (ueberzugpp.override {
          cudaSupport = true;
        })
        uv
        ventoy-full
        virt-viewer
        virtiofsd
        vlc
        vt-cli
        wakatime-cli
        wiki-tui
        wikiman
        winetricks
        wineWow64Packages.waylandFull
        wget
        wl-clipboard
        x264
        x265
        xwayland-satellite
      ]
      ++ [
        mesa-demos
        #nur.mic92.hello-nur
      ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  nixpkgs.config = {
    allowUnfree = true;
    skipKernelModulesVerification = true;
    permittedInsecurePackages = [
      "electron-39.8.10"
      "electron-40.10.5"
      "ventoy-1.1.18"
    ];
  };

  system = {
    stateVersion = "26.05";
  };
}
