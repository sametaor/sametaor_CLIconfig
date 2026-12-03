{
  config,
  pkgs,
  inputs,
  lib,
  options,
  ...
}:
let
  optnixLib = inputs.optnix.mkLib pkgs;
  flakePath = "${config.home.homeDirectory}/.config/nixos";
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
    inputs.prismnix.homeModules.prismnix
    inputs.nvf.homeModules.default
    inputs.steam-config-nix.homeModules.default
    inputs.mangowm.hmModules.mango
    inputs.optnix.homeModules.optnix
  ];
  # Home Manager needs a bit of information about you and the paths it should manage.
  home = {
    username = "sametaor";
    homeDirectory = "/home/sametaor";
    file.".config/nixos".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/nixos";
    # Live (out-of-store) link: ~/.config/quickshell -> the quickshell folder in the repo.
    # Edits to the QML show up immediately, no rebuild needed. `qs -c samwave` / `quickshell -c samwave` now work.
    # Don't also set programs.quickshell.configs while this whole-folder link exists.
    file.".config/quickshell".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/quickshell";
    # This value determines the Home Manager release that your configuration is
    # compatible with. You should not change this, even if you update Home Manager.
    stateVersion = "26.05"; # Please check the release notes before changing
    # The home.packages option allows you to install packages to your user profilee
    packages = with pkgs; [
      azahar
      bigpemu
      brave-origin
      cbonsai
      cowsay
      curlFull
      eden
      figlet
      hoard
      jq
      libnotify
      libretro-core-info
      libretro-shaders-slang
      lolcat
      meli
      nethack
      nixfmt
      pipes-rs
      pureref
      rmatrix
      rpcs3
      vita3k
      vitetris
      wtfutil
      xemu
      xenia-canary
      ytui-music
      zed-editor
      inputs."bedrock-on-linux".packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.limo.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.lucidadl.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    pointerCursor = {
      enable = true;
      gtk = {
        enable = true;
        size = 24;
      };
      hyprcursor = {
        enable = true;
        size = 24;
      };
      package = pkgs.breeze-samwave;
      name = "Breeze_Hacked";
      size = 24;
    };
    preferXdgDirectories = true;
    shell = {
      enableShellIntegration = true;
    };
    shellAliases = {
      H = "head";
      T = "tail";
      G = "grep";
      L = "less";
      M = "most";
      LL = "2>&1 | less";
      CA = "2>&1 | cat -A";
      NE = "2> /dev/null";
      NUL = "> /dev/null 2>&1";
      P = "2>&1| pygmentize -l pytb";
      ping = "prettyping";
      what = "navi --query";
      lolcat = "lolcat -t";
      astro = "astroterm -cC -s 100 -f 60 -u -m -i Delhi";
      l = "eza -lhF";
      la = "eza -lAhF";
      lr = "eza -RhF -L 2";
      lt = "eza -l -h -t created -F";
      ll = "eza -l";
      ldot = "eza -ld .*";
      lS = "eza -1Ss Extension -hF";
      lart = "eza -1artF";
      lrt = "eza -1rtF";
      lsr = "eza -lARhF -L 2";
      lsn = "eza -1";
      ls = "eza -a -l --icons=always --colour=always --hyperlink -F always --color-scale-mode=gradient --git --git-repos -o";
      lsm = "eza -lbhHigUmua@ --time-style=long-iso --git --icons=always --colour=always";
      lst = "eza -a -l --icons=always --colour=always --hyperlink -F always --color-scale-mode=gradient --git --git-repos -o -T -L 2 --no-user";
      rsync-copy = "rsync -avz --progress -h";
      rsync-move = "rsync -avz --progress -h --remove-source-files";
      rsync-update = "rsync -avzu --progress -h";
      rsync-synchronize = "rsync -avzu --delete --progress -h";
      "sc-lsu" = "systemctl --user list-units";
      "sc-iact" = "systemctl --user is-active";
      "sc-status" = "systemctl --user status";
      "sc-show" = "systemctl --user show";
      "sc-help" = "systemctl --user help";
      "sc-lsuf" = "systemctl --user list-unit-files";
      "sc-ien" = "systemctl --user is-enabled";
      "sc-lsj" = "systemctl --user list-jobs";
      "sc-showenv" = "systemctl --user show-environment";
      "sc-cat" = "systemctl --user cat";
      "sc-lst" = "systemctl --user list-timers";
      "sc-start" = "systemctl --user start";
      "sc-stop" = "systemctl --user stop";
      "sc-reload" = "systemctl --user reload";
      "sc-restart" = "systemctl --user restart";
      "sc-trystart" = "systemctl --user try-restart";
      "sc-iso" = "systemctl --user isolate";
      "sc-kill" = "systemctl --user kill";
      "sc-repass" = "systemctl --user reset-failed";
      "sc-en" = "systemctl --user enable";
      "sc-dis" = "systemctl --user disable";
      "sc-reen" = "systemctl --user reenable";
      "sc-pre" = "systemctl --user preset";
      "sc-mask" = "systemctl --user mask";
      "sc-unmask" = "systemctl --user unmask";
      "sc-link" = "systemctl --user link";
      "sc-load" = "systemctl --user load";
      "sc-cancel" = "systemctl --user cancel";
      "sc-setenv" = "systemctl --user set-environment";
      "sc-unsetenv" = "systemctl --user unset-environment";
      "sc-edit" = "systemctl --user edit";
      "sc-ennow" = "systemctl --user enable --now";
      "sc-disnow" = "systemctl --user disable --now";
      "sc-masknow" = "systemctl --user mask --now";
      pipi = "pip install";
      pipiu = "pip install --upgrade";
      pipls = "pip list";
      pipu = "pip uninstall";
      pipr = "pip install -r requirements.txt";
      pygrep = "grep -nr --include=\"*.py\"";
      pyfind = "find . -name \"*.py\"";
      pyserve = "python3 -m http.server";
    };
    sessionPath = [ ];
    sessionSearchVariables = { };
    sessionVariables = {
      XCURSOR_THEME = "Breeze_Hacked";
      XCURSOR_SIZE = "24";
      HYPRCURSOR_THEME = "Breeze_Hacked";
    };
    activation.syncRetroarchAssets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      ASSETS_DIR="/data/Games/Retroarch/assets"
      OVERLAY_DIR="/data/Games/Retroarch/dot-art-overlay"

      if [ -d "/data/Games/Retroarch" ]; then
        run mkdir -p "$ASSETS_DIR"
        run ${pkgs.rsync}/bin/rsync -a --chmod=u+w "${pkgs.retroarch-assets}/share/retroarch/assets/" "$ASSETS_DIR/"

        if [ -d "$OVERLAY_DIR" ]; then
          run cp -rf "$OVERLAY_DIR/"* "$ASSETS_DIR/"
        fi
      fi
    '';
  };

  fonts.fontconfig = {
    enable = true;
    subpixelRendering = "rgb";
    defaultFonts = {
      emoji = [
        "Twitter Color Emoji"
      ];
      monospace = [
        "Iosevka SciFi Extended"
        "Symbols Nerd Font"
      ];
      sansSerif = [
        "Lilex Nerd Font"
      ];
      serif = [
        "IosevkaTermSlab Nerd Font"
      ];
    };
  };
  nix = {
    assumeXdg = true;
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
    registry.nixpkgs.flake = inputs.nixpkgs;
  };
  gtk = {
    enable = true;
    colorScheme = "dark";
    cursorTheme.name = "Breeze_Hacked";
    cursorTheme.size = 24;
    cursorTheme.package = pkgs.breeze-samwave;
    font = {
      name = "Iosevka SciFi Extended";
      size = 11;
    };
    theme = {
      package = pkgs.magnetic-catppuccin-gtk;
      name = "Catppuccin-GTK";
    };
    iconTheme = {
      name = "candy-icons";
      package = pkgs.candy-icons;
    };
    gtk3 = {
      bookmarks = [
        "file:///home/sametaor"
        "file:///data"
        "file:///home/sametaor/Downloads"
        "file:///home/sametaor/Documents"
        "file:///home/sametaor/Pictures"
        "file:///home/sametaor/Videos"
        "file:///home/sametaor/Music"
        "file:///home/sametaor/.config"
        "file:///home/sametaor/Projects/github"
      ];
    };
  };
  manual = {
    manpages.enable = true;
  };
  xdg = {
    enable = true;
    autostart = {
      enable = true;
      readOnly = true;
    };
    dataFile = {
      "color-schemes/Samwave.colors".text = ''
        [General]
        ColorScheme=Samwave
        Name=Samwave

        [Colors:Window]
        BackgroundNormal=32,25,43
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:View]
        BackgroundNormal=24,18,33
        BackgroundAlternate=32,25,43
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Button]
        BackgroundNormal=40,31,54
        BackgroundAlternate=32,25,43
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Tooltip]
        BackgroundNormal=24,18,33
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Complementary]
        BackgroundNormal=24,18,33
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Header]
        BackgroundNormal=32,25,43
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Selection]
        BackgroundNormal=248,9,201
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=32,25,43
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255
      '';
    };
    configFile = {
      "kdeglobals".text = ''
        [General]
        ColorScheme=Samwave
        Name=Samwave

        [Colors:Window]
        BackgroundNormal=32,25,43
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:View]
        BackgroundNormal=24,18,33
        BackgroundAlternate=32,25,43
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Button]
        BackgroundNormal=40,31,54
        BackgroundAlternate=32,25,43
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Tooltip]
        BackgroundNormal=24,18,33
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Complementary]
        BackgroundNormal=24,18,33
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Header]
        BackgroundNormal=32,25,43
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=239,238,255
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Colors:Selection]
        BackgroundNormal=248,9,201
        BackgroundAlternate=40,31,54
        DecorationFocus=248,9,201
        DecorationHover=54,248,236
        ForegroundActive=54,248,236
        ForegroundInactive=100,100,119
        ForegroundLink=54,248,236
        ForegroundNegative=246,3,125
        ForegroundNeutral=248,132,20
        ForegroundNormal=32,25,43
        ForegroundPositive=114,241,184
        ForegroundVisited=175,130,255

        [Icons]
        Theme=candy-icons
      '';
      "pipes-rs/config.toml".source = (pkgs.formats.toml { }).generate "pipes-rs-config" {
        bold = true;
        color_mode = "rgb";
        rainbow = 5;
        delay_ms = 25;
        inherit_style = true;
        kinds = [
          "heavy"
          "light"
          "knobby"
          "outline"
        ];
        num_pipes = 5;
        reset_threshold = 0.75;
        turn_chance = 0.05;
      };
      "rmpc/themes/theme.ron" = {
        text = ''
          #![enable(implicit_some)]
          #![enable(unwrap_newtypes)]
          #![enable(unwrap_variant_newtypes)]
          (
              default_album_art_path: None,
              lyrics: (
                timestamp: true,
              ),
              show_song_table_header: true,
              draw_borders: true,
              browser_column_widths: [20, 38, 42],
              background_color: None,
              text_color: None,
              header_background_color: None,
              modal_background_color: None,
              modal_backdrop: true,
              level_styles: (
                info: (fg: "blue", bg: "#000000"),
                warn: (fg: "yellow", bg: "#000000"),
                error: (fg: "red", bg: "#000000"),
                debug: (fg: "light_green", bg: "#000000"),
                trace: (fg: "magenta", bg: "#000000"),
              ),
              tab_bar: (
                  enabled: true,
                  active_style: (fg: "black", bg: "blue", modifiers: "Bold"),
                  inactive_style: (),
              ),
              highlighted_item_style: (fg: "blue", modifiers: "Bold"),
              current_item_style: (fg: "black", bg: "blue", modifiers: "Bold"),
              borders_style: (fg: "#0fffcf"),
              highlight_border_style: (fg: "blue"),
              format_tag_separator: "; ",
              symbols: (song: "󰝚 ", dir: "󱍙 ", marker: " ", ellipsis: "..."),
              progress_bar: (
                  symbols: ["◾", "⟧", "╾", "─", "┤"],
                  track_style: (fg: "blue", modifiers: "Bold"),
                  elapsed_style: (fg: "blue"),
                  thumb_style: (fg: "blue"),
              ),
              scrollbar: (
                  symbols: ["│", "█", "┌", "└"],
                  track_style: (modifiers: "Bold"),
                  ends_style: (),
                  thumb_style: (fg: "blue", modifiers: "CrossedOut"),
              ),
              song_table_format: [
                  (
                      prop:(kind: Property(Title), style: (modifiers: "Bold"),
                          default: (kind: Text("Unknown"))
                      ),
                      width: "35%",
                      label: Some("󰽰 Title")
                  ),
                  (
                      prop: (kind: Property(Artist),style: (modifiers: "Italic"),
                          default: (kind: Text("Unknown"))
                      ),
                      width: "20%",
                      label: Some("󰳩 Artist")
                  ),
                  (
                      prop: (kind: Property(Album), style: (fg: "white", modifiers: "Dim"),
                          default: (kind: Text("Unknown Album"), style: (fg: "white"))
                      ),
                      width: "30%",
                      label: Some("󰀥 Album")
                  ),
                  (
                      prop: (kind: Property(Duration),style: (modifiers: "Italic"),
                          default: (kind: Text("-"))
                      ),
                      width: "15%",
                      alignment: Right,
                      label: Some("󰔚 Duration")
                  ),
              ],
              layout: Split(
                  direction: Vertical,
                  panes: [
                    (
                      size: "1",
                      pane: Pane(Tabs),
                    ),
                    (
                      size: "100%",
                      borders: "ALL",
                      border_style: (fg: "#F809C9"),
                      pane: Split(
                        direction: Horizontal,
                        panes: [
                          (
                            size: "30%",
                            pane: Split(
                              direction: Vertical,
                              panes: [
                                (
                                  size: "7%",
                                  borders: "ALL",
                                  border_style: (fg: "#FEF709"),
                                  pane: Pane(Property(content: [
                                    (kind: Text("󰍰 Lyrics"), style: (fg: "blue", modifiers: "Bold")),
                                  ], align: Center,))
                                ),
                                (
                                  size: "93%",
                                  pane: Split(
                                    direction: Vertical,
                                      panes: [
                                        (
                                          size: "70%",
                                          borders: "ALL",
                                          border_style: (fg: "#FEF709"),
                                          pane: Pane(Lyrics),
                                        ),
                                        (
                                          size: "30%",
                                          borders: "ALL",
                                          border_style: (fg: "#72F1B8"),
                                          pane: Pane(Cava),
                                        )
                                      ]
                                  ),
                                ),
                              ]
                            ),
                          ),
                          (
                            size: "70%",
                            borders: "ALL",
                            border_style: (fg: "#F88414"),
                            pane: Pane(TabContent),
                          )
                        ]
                      )
                    ),
                    (
                      pane: Split(
                        direction: Horizontal,
                        size: "100%",
                        panes: [
                          (
                            size: "10",
                            pane: Pane(AlbumArt),
                            borders: "RIGHT",
                          ),
                          (
                            size: "100%",
                            pane: Split(
                              direction: Vertical,
                              panes:[
                                (
                                  size: "100%",
                                  pane: Pane(Header)
                                ),
                                (
                                  size: "2",
                                  pane: Pane(ProgressBar),
                                  borders: "TOP",
                                )
                              ]
                            ),
                          )
                        ]
                      ),
                      size: "6",
                      borders: "ALL",
                      border_style: (fg: "#41DEF4"),
                    ),
                  ],
              ),
              header: (
                  rows: [
                      (
                          left: [
                              (kind: Text("⟬"), style: (fg: "#fdef50", modifiers: "Bold")),
                              (kind: Property(Status(StateV2(playing_label: " Playing", paused_label: "󰏨 Paused", stopped_label: "󰙧 Stopped"))), style: (fg: "#fdef50", modifiers: "Bold")),
                              (kind: Text("⟭"), style: (fg: "#fdef50", modifiers: "Bold"))
                          ],
                          center: [
                                (kind: Text(" "), style: (fg: "#5df7f5", modifiers: "Bold")),
                                (kind: Property(Song(Title)), style: (fg: "#5df7f5",modifiers: "Bold"),
                                    default: (kind: Property(Song(Filename)), style: (fg: "#5df7f5", modifiers: "Bold"))
                                ),
                          ],
                          right: [
                              (kind: Text(" ")),
                              (kind: Property(Widget(Volume)), style: (fg: "blue"))
                          ]
                      ),
                      (
                          left: [
                              (kind: Text("󰔚 ")),
                              (kind: Property(Status(Elapsed))),
                              (kind: Text(" / ")),
                              (kind: Property(Status(Duration))),
                              (kind: Text(" (")),
                              (kind: Property(Status(Bitrate))),
                              (kind: Text(" kbps)"))
                          ],
                          center: [
                              (kind: Text("󰳩 "), style: (fg: "blue", modifiers: "Bold")),
                              (kind: Property(Song(Artist)), style: (fg: "blue", modifiers: "Bold"),
                                  default: (kind: Text("Unknown"), style: (fg: "blue", modifiers: "Bold"))
                              ),
                              (kind: Text(" - ")),
                              (kind: Text("󰀥 ")),
                              (kind: Property(Song(Album)),
                                  default: (kind: Text("Unknown Album"))
                              )
                          ],
                          right: [
                              (kind: Text("⟬ "),style: (fg: "blue")),

                              (kind: Property(Status(RepeatV2(

                                              on_label: " ", off_label: "󰑗 ",

                                              on_style: (fg: "white", modifiers: "Bold"), off_style: (fg: "#969696", modifiers: "Bold"))))),

                              (kind: Text(" ┃ "),style: (fg: "blue")),

                              (kind: Property(Status(RandomV2(

                                              on_label: " ", off_label: "󰒞 ",

                                              on_style: (fg: "white", modifiers: "Bold"), off_style: (fg: "#969696", modifiers: "Bold"))))),

                              (kind: Text(" ┃ "),style: (fg: "blue")),

                              (kind: Property(Status(ConsumeV2(

                                              on_label: "󰮯", off_label: "󰮯", oneshot_label: "󰮯󰇊",

                                              on_style: (fg: "white", modifiers: "Bold"), off_style: (fg: "#969696", modifiers: "Bold"))))),

                              (kind: Text(" ┃ "),style: (fg: "blue")),

                              (kind: Property(Status(SingleV2(

                                              on_label: "󰎤", off_label: "󰎦", oneshot_label: "󰇊", off_oneshot_label: "󱅊",

                                              on_style: (fg: "white", modifiers: "Bold"), off_style: (fg: "#969696", modifiers: "Bold"))))),

                              (kind: Text(" ⟭"),style: (fg: "blue")),
                          ]
                      ),
                  ],
              ),
              cava: (
                  bar_symbols: ['░', '▒', '▓', '█'],
                  bar_width: 1, bar_spacing: 1,
                  bar_color: Gradient({
                          0:   "#ed71df",
                          100: "#a166e4"
                      })
              ),
              browser_song_format: [
                  (
                      kind: Group([
                          (kind: Property(Track)),
                          (kind: Text(" ")),
                      ])
                  ),
                  (
                      kind: Group([
                          (kind: Property(Artist)),
                          (kind: Text(" - ")),
                          (kind: Property(Title)),
                      ]),
                      default: (kind: Property(Filename))
                  ),
              ],
          )
        '';
      };
      "rmpc/lyrics.sh" = {
        text = ''
          #!/usr/bin/env sh
          LRCLIB_INSTANCE="https://lrclib.net"
          if [ "$HAS_LRC" = "false" ]; then
              mkdir -p "$(dirname "$LRC_FILE")"
              LYRICS="$(curl -X GET -sG \
                  -H "Lrclib-Client: rmpc-$VERSION" \
                  --data-urlencode "artist_name=$ARTIST" \
                  --data-urlencode "track_name=$TITLE" \
                  --data-urlencode "album_name=$ALBUM" \
                  "$LRCLIB_INSTANCE/api/get" | jq -r '.syncedLyrics')"
              if [ -z "$LYRICS" ]; then
                  rmpc remote --pid "$PID" status "Failed to download lyrics for $ARTIST - $TITLE" --level error
                  exit
              fi
              if [ "$LYRICS" = "null" ]; then
                  rmpc remote --pid "$PID" status "Lyrics for $ARTIST - $TITLE not found" --level warn
                  exit
              fi
              echo "[ar:$ARTIST]" >"$LRC_FILE"
              {
                  echo "[al:$ALBUM]"
                  echo "[ti:$TITLE]"
              } >>"$LRC_FILE"
              echo "$LYRICS" | sed -E '/^\[(ar|al|ti):/d' >>"$LRC_FILE"
              rmpc remote --pid "$PID" indexlrc --path "$LRC_FILE"
              rmpc remote --pid "$PID" status "Downloaded lyrics for $ARTIST - $TITLE" --level info
          fi
        '';
        executable = true;
      };
    };
    localBinInPath = true;
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config = {
        common.default = "gtk";
        hyprland.preferred = [ "hyprland" "gtk" ];
        mango = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        };
      };
    };
    mimeApps = {
      enable = true;
      defaultApplications = {
        "text/html" = "zen-beta.desktop";
        "x-scheme-handler/http" = "zen-beta.desktop";
        "x-scheme-handler/https" = "zen-beta.desktop";
        "x-scheme-handler/about" = "zen-beta.desktop";
        "x-scheme-handler/unknown" = "zen-beta.desktop";
      };
    };
  };
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style = {
      name = "kvantum";
    };
    kvantum = {
      enable = true;
      settings = {
        General.theme = "Rosé Pine Iris";
      };
      themes = with pkgs; [
        rose-pine-kvantum
      ];
    };
  };

  # Home Manager can also manage your environment variables and git configurations natively
  wayland.windowManager = {
    hyprland = {
      enable = true;
      systemd.enable = false;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage =
        inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
      configType = "lua";
      settings = {
        bind = [
          {
            _args = [
              "SUPER + ALT_L"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wlr-which-key')")
              { release = true; }
            ];
          }
          {
            _args = [
              "SUPER_L + SUPER_R"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call spotlight-bar toggle')")
            ];
          }
          {
            _args = [
              "SUPER + A"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call spotlight toggle')")
            ];
          }
          {
            _args = [
              "SUPER + 1"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '1' })")
            ];
          }
          {
            _args = [
              "SUPER + 2"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '2' })")
            ];
          }
          {
            _args = [
              "SUPER + 3"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '3' })")
            ];
          }
          {
            _args = [
              "SUPER + 4"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '4' })")
            ];
          }
          {
            _args = [
              "SUPER + 5"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '5' })")
            ];
          }
          {
            _args = [
              "SUPER + 6"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '6' })")
            ];
          }
          {
            _args = [
              "SUPER + 7"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '7' })")
            ];
          }
          {
            _args = [
              "SUPER + 8"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '8' })")
            ];
          }
          {
            _args = [
              "SUPER + 9"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '9' })")
            ];
          }
          {
            _args = [
              "SUPER + 0"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = '10' })")
            ];
          }
          {
            _args = [
              "SUPER + K"
              (lib.generators.mkLuaInline "hl.dsp.workspace.toggle_special('spl')")
            ];
          }
          {
            _args = [
              "SUPER + Page_Down"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 'e+1' })")
            ];
          }
          {
            _args = [
              "SUPER + Page_Up"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 'e-1' })")
            ];
          }
          {
            _args = [
              "SUPER + mouse_down"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 'e+1' })")
            ];
          }
          {
            _args = [
              "SUPER + mouse_up"
              (lib.generators.mkLuaInline "hl.dsp.focus({ workspace = 'e-1' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 1"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '1' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 2"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '2' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 3"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '3' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 4"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '4' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 5"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '5' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 6"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '6' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 7"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '7' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 8"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '8' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 9"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '9' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + 0"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = '10' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + Page_Down"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 'e+1' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + Page_Up"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 'e-1' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + mouse_down"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 'e+1' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + mouse_up"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ workspace = 'e-1' })")
            ];
          }
          {
            _args = [
              "SUPER + left"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = 'l' })")
            ];
          }
          {
            _args = [
              "SUPER + down"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = 'd' })")
            ];
          }
          {
            _args = [
              "SUPER + up"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = 'u' })")
            ];
          }
          {
            _args = [
              "SUPER + right"
              (lib.generators.mkLuaInline "hl.dsp.focus({ direction = 'r' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + left"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ direction = 'l' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + down"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ direction = 'd' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + up"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ direction = 'u' })")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + right"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ direction = 'r' })")
            ];
          }
          {
            _args = [
              "SUPER + F"
              (lib.generators.mkLuaInline "hl.dsp.window.fullscreen({ mode = 'fullscreen', action = 'toggle'})")
            ];
          }
          {
            _args = [
              "SUPER + grave"
              (lib.generators.mkLuaInline "hl.dsp.window.float({ action = 'toggle' })")
            ];
          }
          {
            _args = [
              "SUPER + X"
              (lib.generators.mkLuaInline "hl.dsp.window.close()")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + X"
              (lib.generators.mkLuaInline "hl.dsp.window.kill()")
            ];
          }
          {
            _args = [
              "SUPER + I"
              (lib.generators.mkLuaInline "hl.dsp.window.pin()")
            ];
          }
          {
            _args = [
              "SUPER + C"
              (lib.generators.mkLuaInline "hl.dsp.window.center()")
            ];
          }
          {
            _args = [
              "SUPER + G"
              (lib.generators.mkLuaInline "hl.dsp.group.toggle()")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + left"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ into_group = 'l' })")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + down"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ into_group = 'd' })")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + up"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ into_group = 'u' })")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + right"
              (lib.generators.mkLuaInline "hl.dsp.window.move({ into_group = 'r' })")
            ];
          }
          {
            _args = [
              "SUPER + M"
              (lib.generators.mkLuaInline "hl.dsp.window.fullscreen({ mode = 'maximized', action = 'toggle' })")
            ];
          }
          {
            _args = [
              "SUPER + minus"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = -50, y = 0, relative = true})")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "SUPER + equal"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = 50, y = 0, relative = true})")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "SUPER + SHIFT+ minus"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = 0, y = -50, relative = true})")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "SUPER + SHIFT+ equal"
              (lib.generators.mkLuaInline "hl.dsp.window.resize({ x = 0, y = 50, relative = true})")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "SUPER + S"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms screenshot')")
              { release = true; }
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + S"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms screenshot window')")
              { release = true; }
            ];
          }
          {
            _args = [
              "SUPER + Print"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms screenshot full')")
              { release = true; }
            ];
          }
          {
            _args = [
              "SUPER + V"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call clipboard toggle')")
            ];
          }
          {
            _args = [
              "SUPER + W"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call dash toggle wallpaper')")
            ];
          }
          {
            _args = [
              "SUPER + P"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call powermenu toggle')")
            ];
          }
          {
            _args = [
              "SUPER + TAB"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call hypr toggleOverview')")
            ];
          }
          {
            _args = [
              "SUPER + L"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call lock lock')")
            ];
          }
          {
            _args = [
              "SUPER + Q"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('hyprshutdown')")
              { long_press = true; }
            ];
          }
          {
            _args = [
              "SUPER + R"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('reload_config')")
            ];
          }
          {
            _args = [
              "SUPER + mouse:272"
              (lib.generators.mkLuaInline "hl.dsp.window.drag()")
              { mouse = true; }
            ];
          }
          {
            _args = [
              "SUPER + mouse:273"
              (lib.generators.mkLuaInline "hl.dsp.window.resize()")
              { mouse = true; }
            ];
          }
          {
            _args = [
              "XF86AudioRaiseVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86AudioLowerVolume"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 1"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 2"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 3"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 4"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl previous')")
              {
                locked = true;
                long_press = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 5"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl play-pause')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + 6"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl next')")
              {
                locked = true;
                long_press = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + minus"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call brightness decrement 5')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + equal"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call brightness increment 5')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "CTRL + XF86AudioPrev"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl position -5')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "CTRL + XF86AudioNext"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl position +5')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioMute"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioMicMute"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call audio micmute')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPause"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl play-pause')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPlay"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl play-pause')")
              { locked = true; }
            ];
          }
          {
            _args = [
              "XF86AudioPrev"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl previous')")
              {
                locked = true;
                long_press = true;
              }
            ];
          }
          {
            _args = [
              "XF86AudioNext"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('playerctl next')")
              {
                locked = true;
                long_press = true;
              }
            ];
          }
          {
            _args = [
              "XF86MonBrightnessUp"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('brightnessctl set 5%+')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "XF86MonBrightnessDown"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('brightnessctl set 5%-')")
              {
                locked = true;
                repeating = true;
              }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + KP_Add"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('/home/sametaor/alg-rgb-transitions/rgb-transition.sh violet')")
              { desc = "Backlight on"; }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + KP_Subtract"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('/home/sametaor/alg-rgb-transitions/off.sh')")
              { desc = "Backlight off"; }
            ];
          }
          {
            _args = [
              "SUPER + CTRL + KP_Divide"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('/home/sametaor/alg-rgb-transitions/cycle-rgb.sh')")
              { desc = "Backlight change"; }
            ];
          }
          {
            _args = [
              "CTRL + SHIFT + Escape"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('ghostty -e btop')")
            ];
          }
          {
            _args = [
              "SUPER + SHIFT + Slash"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('dms ipc call keybinds toggle hyprland')")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + SHIFT + R"
              (lib.generators.mkLuaInline "hl.dsp.pass({ window = [[class:com\.obsproject\.Studio]] })")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + SHIFT + T"
              (lib.generators.mkLuaInline "hl.dsp.pass({ window = [[class:com\.obsproject\.Studio]] })")
            ];
          }
          {
            _args = [
              "SUPER + CTRL + SHIFT + P"
              (lib.generators.mkLuaInline "hl.dsp.pass({ window = [[class:com\.obsproject\.Studio]] })")
            ];
          }
        ];
        monitor = [
          {
            output = "";
            mode = "1920x1080@144";
            scale = "1";
            bitdepth = 10;
            sdr_eotf = "srgb";
            supports_wide_color = 1;
            position = "auto";
          }
        ];
        config = {
          general = {
            allow_tearing = true;
            border_size = 2;
            gaps_in = 2;
            gaps_out = 5;
            layout = "scrolling";
            locale = "en_US";
            col = {
              active_border = {
                colors = [
                  "#F809C9FF"
                  "#4F0C71FF"
                ];
                angle = 90.00;
              };
              inactive_border = {
                colors = [
                  "#F809C980"
                  "#4F0C7180"
                ];
                angle = 90.00;
              };
            };
            snap.enabled = true;
          };
          binds = {
            hide_special_on_workspace_change = true;
          };
          render = {
            async_commit = true;
          };
          scrolling = {
            direction = "right";
            column_width = 1.0;
          };
          decoration = {
            rounding = 25;
            rounding_power = 1.0;
            active_opacity = 1.0;
            inactive_opacity = 0.8;
            #screen_shader = "retro.frag";
            blur = {
              enabled = false;
              #  brightness = 1;
              #  contrast = 0.8916;
              #  input_methods = true;
              #  noise = 0.0117;
              #  passes = 1;
              #  popups = true;
              #  size = 8;
              #  special = false;
              #  variant = "prism";
              #  glass = {
              #    refraction = 20.0;
              #    roughness = 1.0;
              #    size = 7.5;
              #  };
            };
            glow = {
              enabled = true;
              color = {
                colors = [
                  "#F809C970"
                  "#4F0C7170"
                ];
                angle = 90.00;
              };
              range = 60;
              render_power = 4;
            };
          };
          misc = {
            allow_session_lock_restore = true;
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
            middle_click_paste = false;
            vrr = 3;
          };
          dwindle = {
            preserve_split = true;
          };
          master = {
            mfact = 0.5;
          };
          cursor = {
            no_hardware_cursors = 0;
          };
          ecosystem = {
            no_donation_nag = true;
            no_update_news = true;
          };
          input = {
            kb_layout = "us";
            numlock_by_default = true;
            follow_mouse = 0;
            touchpad = {
              tap_to_click = true;
              natural_scroll = true;
            };
          };
        };
      };
      extraConfig = ''
        hl.env("QT_QPA_PLATFORM", "wayland;xcb")
        hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
        hl.env("TERMINAL", "ghostty")
        hl.on("hyprland.start", function()
          hl.exec_cmd("${config.home.homeDirectory}/alg-rgb-transitions/rgb-transition.sh violet")
          hl.exec_cmd("systemctl --user start dms.service || dms run") -- no second copy if the NixOS dms unit already started it
          hl.exec_cmd("systemctl --user start quickshell.service")
        end)

        hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "default" })
        hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "default" })
        hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "default" })
        hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "default" })
        hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "default" })
        hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "default" })

        hl.window_rule({ match = { class = "^(org\\.wezfurlong\\.wezterm)$" }, tile = true })
        hl.window_rule({ match = { class = "^(org\\.gnome\\.)" }, rounding = 12 })
        hl.window_rule({ match = { class = "^(gnome-control-center)$" }, tile = true })
        hl.window_rule({ match = { class = "^(pwvucontrol)$" }, tile = true })
        hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, tile = true })
        hl.window_rule({ match = { class = "^(org\\.gnome\\.Calculator)$" }, float = true })
        hl.window_rule({ match = { class = "^(gnome-calculator)$" }, float = true })
        hl.window_rule({ match = { class = "^(galculator)$" }, float = true })
        hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
        hl.window_rule({ match = { class = "^(org\\.gnome\\.Nautilus)$" }, float = true })
        hl.window_rule({ match = { class = "^(xdg-desktop-portal)$" }, float = true })
        hl.window_rule({
        	match = { class = "^(steam)$", title = "^(notificationtoasts)" },
        	no_initial_focus = true,
        	pin = true,
        })
        hl.window_rule({
        	match = { class = "^(zen-beta)$", title = "^(Picture-in-Picture)$" },
        	float = true,
          pin = true,
        })
        hl.window_rule({ match = { class = "^(zoom)$" }, float = true })
        hl.layer_rule({ match = { namespace = "^(quickshell)$" }, no_anim = false })
        hl.layer_rule({ match = { namespace = "^dms:.*" }, no_anim = true })

        hl.window_rule({ name = "ghostty_starting_width", match = { class = "com.mitchellh.ghostty" }, scrolling_width = 0.7})

        pcall(require, "dms.outputs")
        pcall(require, "dms.cursor")
        pcall(require, "dms.windowrules")
      '';
      plugins = with pkgs.hyprlandPlugins; [ ];
      systemd.variables = [ "--all" ];
    };
    mango = {
          enable = true;
          systemd.xdgAutostart = true;
          autostart_sh = ''
            ${config.home.homeDirectory}/alg-rgb-transitions/rgb-transition.sh violet &
            (systemctl --user start dms.service || dms run) &
            systemctl --user start quickshell.service &
          '';
          settings = {
            # Environment variables (parity with hl.env)
            env = [
              "QT_QPA_PLATFORM,wayland;xcb"
              "ELECTRON_OZONE_PLATFORM_HINT,auto"
              "TERMINAL,ghostty"
            ];

            # Display & Performance
            monitor_rule = "name:^eDP-1$,width:1920,height:1080,refresh:144,scale:1,vrr:0,hdr:1,primary:1";
            allow_tearing = 1;
            xwayland_ignore_scale = 1;

            # Cursor & Appearance (Samwave palette)
            cursor_theme = "Breeze_Hacked";
            cursor_size = 24;
            border_px = 2;
            gap_inner_horizontal = 2;
            gap_inner_vertical = 2;
            gap_outer_horizontal = 0;
            gap_outer_vertical = 5;
            smart_gaps = 1;
            no_border_when_single = 1;
            no_radius_when_single = 1;
            border_radius = 0;
            focused_opacity = 1.0;
            unfocused_opacity = 0.8;

            focus_color = "0xf809c9ff";
            border_color = "0x631B87ff";
            maximized_screen_color = "0x36f8ecff";
            urgent_color = "0xf6037dff";
            global_color = "0x4f0c71ff";
            overlay_color = "0x72f1b8ff";

            # Blur disabled & Magenta underglow via shadows (parity with decoration.glow)
            blur = 1;
            blur_layer = 0;
            blur_optimized = 1;
            blur_params = {
              radius = 5;
              num_passes = 2;
            };
            shadows = 0;
            shadow_only_floating = 1;
            layer_shadows = 1;
            shadows_size = 15;
            shadows_blur = 30;
            shadows_position_x = 0;
            shadows_position_y = 0;
            shadows_color = "0x20192b70";

            # Group Bar
            group_bar_height = 25;
            group_bar_button_margin = 2;
            group_bar_decorate_font_desc = "monospace Bold 10";
            group_bar_decorate_fg_color = "0x631b87ff";
            group_bar_decorate_bg_color = "0x20192bff";
            group_bar_decorate_focus_fg_color = "0x36f8ecff";
            group_bar_decorate_focus_bg_color = "0x20192bff";
            group_bar_decorate_border_color = "0x36f8ecff";
            group_bar_decorate_border_width = 2;
            group_bar_decorate_corner_radius = 0;

            # Tab Bar
            tab_bar_height = 25;
            tab_bar_decorate_fg_color = "0xb103f6ff";
            tab_bar_decorate_bg_color = "0x20192bff";
            tab_bar_decorate_focus_fg_color = "0xf809c9ff";
            tab_bar_decorate_focus_bg_color = "0x20192bff";
            tab_bar_decorate_border_color = "0xf809c9ff";
            tab_bar_decorate_border_width = 2;
            tab_bar_decorate_corner_radius = 0;
            tab_bar_decorate_font_desc = "monospace Bold 10";

            # Animations (snappy parity with Hyprland speeds 3-5)
            animations = 1;
            layer_animations = 1;
            animation_type_open = "zoom";
            animation_type_close = "slide";
            layer_animation_type_open = "slide";
            layer_animation_type_close = "fade";
            animation_fade_in = 1;
            animation_fade_out = 1;
            tag_animation_direction = 0;
            animation_duration_open = 250;
            animation_duration_close = 250;
            animation_duration_move = 300;
            animation_duration_tag = 200;
            animation_duration_workspace_overview_open = 260;
            animation_duration_workspace_overview_close = 260;
            animation_duration_workspace_overview_move = 382;
            animation_curve = {
              open = "easeinoutcirc";
              close = "easeoutexpo";
              move = "easeinoutexpo";
              tag = "easeoutexpo";
              focus = "easeoutcirc";
            };

            # Input & Focus (parity with follow_mouse = 0, middle_click_paste = false)
            xkb_rules_layout = "us";
            numlock_on = 1;
            sloppy_focus = 0;
            warp_cursor = 0;
            mouse_middle_button_emulation = 0;
            tap_to_click = 1;
            tap_and_drag = 1;
            trackpad_natural_scrolling = 1;
            enable_floating_snap = 1;

            # Layouts (default scroller across all 9 tags, mfact = 0.5)
            tag_num = 9;
            scroller_structs = 0;
            scroller_default_proportion = 1.0;
            scroller_default_proportion_single = 1.0;
            scroller_ignore_proportion_single = 0;
            scroller_prefer_center = 1;
            scroller_prefer_overspread = 1;
            edge_scroller_pointer_focus = 1;
            tag_carousel = 1;
            monocle_tab_mode = 1;
            scroller_proportion_preset = "0.5,0.7,0.8,1.0";
            circle_layout = "scroller,vertical_scroller,dwindle,vertical_fair,monocle";

            new_is_master = 1;
            default_master_factor = 0.5;
            default_master_count = 1;

            monocle_no_border = 1;
            monocle_no_gap = 1;

            # Overview
            enable_hotarea = 1;
            hotarea_size = 10;
            hotarea_corner = 3;
            hotarea_disable_on_fullscreen = 1;
            overview_gap_inner = 2;
            overview_gap_outer = 5;

            tag_rule = [
              "id:*,layout_name:scroller"
              "id:1,layout_name:scroller"
              "id:2,layout_name:vertical_scroller"
              "id:3,layout_name:dwindle"
              "id:4,layout_name:vertical_fair"
              "id:5,layout_name:monocle"
            ];

            # Window Rules (1:1 parity with Hyprland hl.window_rule)
            window_rule = [
              "is_floating:0,app_id:^org\\.wezfurlong\\.wezterm$"
              "is_floating:0,app_id:^gnome-control-center$"
              "is_floating:0,app_id:^pwvucontrol$"
              "is_floating:0,app_id:^nm-connection-editor$"
              "is_floating:1,app_id:^org\\.gnome\\.Calculator$"
              "is_floating:1,app_id:^gnome-calculator$"
              "is_floating:1,app_id:^galculator$"
              "is_floating:1,app_id:^blueman-manager$"
              "is_floating:1,app_id:^org\\.gnome\\.Nautilus$"
              "is_floating:1,app_id:^xdg-desktop-portal$"
              "is_floating:1,app_id:^zoom$"
              "no_focus:1,is_global:1,app_id:^steam$,title:^notificationtoasts"
              "is_floating:1,is_global:1,app_id:^zen-beta$,title:^Picture-in-Picture$"
              "scroller_proportion:0.7,app_id:^com\\.mitchellh\\.ghostty$"
              "global_key_binding:super+ctrl+shift-r,app_id:^com\\.obsproject\\.Studio$"
              "global_key_binding:super+ctrl+shift-t,app_id:^com\\.obsproject\\.Studio$"
              "global_key_binding:super+ctrl+shift-p,app_id:^com\\.obsproject\\.Studio$"
            ];

            # Layer Rules (parity with Hyprland hl.layer_rule)
            layer_rule = [
              "no_animation:0,layer_name:^quickshell$"
              "no_animation:1,layer_name:^dms:.*"
            ];

            # Standard Bindings
            bind = [
              # Launchers, DMS & System Tools
              "SUPER,Super_R,spawn,dms ipc call spotlight-bar toggle"
              "SUPER,a,spawn,dms ipc call spotlight toggle"
              "SUPER,v,spawn,dms ipc call clipboard toggle"
              "SUPER,w,spawn,dms ipc call dash toggle wallpaper"
              "SUPER,p,spawn,dms ipc call powermenu toggle"
              "SUPER,Tab,toggleoverview"
              "SUPER+ALT,Tab,toggleoverview,1"
              "SUPER+SHIFT,slash,spawn,dms ipc call keybinds toggle mangowc"
              "CTRL+SHIFT,Escape,spawn,ghostty -e btop"

              # Tags (1-9) & Special Tag (parity with Hyprland special workspace 'spl')
              "SUPER,1,view,1"
              "SUPER,2,view,2"
              "SUPER,3,view,3"
              "SUPER,4,view,4"
              "SUPER,5,view,5"
              "SUPER,6,view,6"
              "SUPER,7,view,7"
              "SUPER,8,view,8"
              "SUPER,9,view,9"
              "SUPER,k,toggle_special_tag"
              "SUPER+SHIFT,k,tag_special_tag"
              "SUPER,Page_Down,viewtoright"
              "SUPER,Page_Up,viewtoleft"

              # Move Focused Window to Tag (1-9)
              "SUPER+SHIFT,1,tag,1"
              "SUPER+SHIFT,2,tag,2"
              "SUPER+SHIFT,3,tag,3"
              "SUPER+SHIFT,4,tag,4"
              "SUPER+SHIFT,5,tag,5"
              "SUPER+SHIFT,6,tag,6"
              "SUPER+SHIFT,7,tag,7"
              "SUPER+SHIFT,8,tag,8"
              "SUPER+SHIFT,9,tag,9"
              "SUPER+SHIFT,Page_Down,tagtoright"
              "SUPER+SHIFT,Page_Up,tagtoleft"

              # Window Focus, Movement & State
              "SUPER,Left,focusdir,left"
              "SUPER,Down,focusdir,down"
              "SUPER,Up,focusdir,up"
              "SUPER,Right,focusdir,right"
              "SUPER+ALT,Left,focusstack,next"
              "SUPER+ALT,Right,focusstack,prev"
              "SUPER+SHIFT,Left,move_client,left"
              "SUPER+SHIFT,Down,move_client,down"
              "SUPER+SHIFT,Up,move_client,up"
              "SUPER+SHIFT,Right,move_client,right"
              "SUPER,f,togglefullscreen"
              "SUPER,m,togglemaximizescreen"
              "SUPER,n,minimized"
              "SUPER+SHIFT,n,restore_minimized"
              "SUPER,grave,togglefloating"
              "SUPER,x,killclient"
              "SUPER+SHIFT,x,killclient,force"
              "SUPER,i,toggleglobal"
              "SUPER,c,centerwin"

              # Scroller Grouping / Stacking
              "SUPER,g,togglegroupbar"
              "SUPER+CTRL,Left,scroller_stack,left"
              "SUPER+CTRL,Down,scroller_stack,down"
              "SUPER+CTRL,Up,scroller_stack,up"
              "SUPER+CTRL,Right,scroller_stack,right"

              # Tag/Layout Management
              "SUPER+SHIFT,d,switch_layout"
              "SUPER+CTRL,1,toggleview,1"
              "SUPER+CTRL,2,toggleview,2"
              "SUPER+CTRL,3,toggleview,3"
              "SUPER+CTRL,4,toggleview,4"
              "SUPER+CTRL,5,toggleview,5"
              "SUPER+CTRL,6,toggleview,6"
              "SUPER+CTRL,7,toggleview,7"
              "SUPER+CTRL,8,toggleview,8"
              "SUPER+CTRL,9,toggleview,9"

              # Window Resizing
              "SUPER,minus,resizewin,-50,0"
              "SUPER,equal,resizewin,+50,0"
              "SUPER+SHIFT,minus,resizewin,0,-50"
              "SUPER+SHIFT,equal,resizewin,0,+50"

              # Session
              "SUPER,q,quit"
              "SUPER,r,reload_config"

              # Keyboard Backlight Scripts
              "SUPER+CTRL,KP_Add,spawn,${config.home.homeDirectory}/alg-rgb-transitions/rgb-transition.sh violet"
              "SUPER+CTRL,KP_Subtract,spawn,${config.home.homeDirectory}/alg-rgb-transitions/off.sh"
              "SUPER+CTRL,KP_Divide,spawn,${config.home.homeDirectory}/alg-rgb-transitions/cycle-rgb.sh"
            ];

            # Release Bindings
            bindr = [
              "SUPER+ALT,Alt_L,spawn,wlr-which-key"
              "SUPER,s,spawn,dms screenshot"
              "SUPER+SHIFT,s,spawn,dms screenshot window"
              "SUPER,Print,spawn,dms screenshot full"
            ];

            # Lockscreen-Active Bindings (Media, Volume, Brightness, Lock)
            bindl = [
              "SUPER,l,spawn,dms ipc call lock lock"
              "NONE,XF86AudioRaiseVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+"
              "NONE,XF86AudioLowerVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"
              "NONE,XF86AudioMute,spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
              "NONE,XF86AudioMicMute,spawn,dms ipc call audio micmute"
              "SUPER+CTRL,F1,spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
              "SUPER+CTRL,F2,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"
              "SUPER+CTRL,F3,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+"
              "SUPER+CTRL,F4,spawn,playerctl previous"
              "SUPER+CTRL,F5,spawn,playerctl play-pause"
              "SUPER+CTRL,F6,spawn,playerctl next"
              "CTRL,XF86AudioPrev,spawn,playerctl position -5"
              "CTRL,XF86AudioNext,spawn,playerctl position +5"
              "NONE,XF86AudioPlay,spawn,playerctl play-pause"
              "NONE,XF86AudioPrev,spawn,playerctl previous"
              "NONE,XF86AudioNext,spawn,playerctl next"
              "SUPER+CTRL,minus,spawn,dms ipc call brightness decrement 5"
              "SUPER+CTRL,equal,spawn,dms ipc call brightness increment 5"
              "NONE,XF86MonBrightnessUp,spawn,brightnessctl set 5%+"
              "NONE,XF86MonBrightnessDown,spawn,brightnessctl set 5%-"
            ];

            # Scroll Wheel Tag Switching
            axisbind = [
              "SUPER,DOWN,viewtoright"
              "SUPER,UP,viewtoleft"
              "SUPER+SHIFT,DOWN,tagtoright"
              "SUPER+SHIFT,UP,tagtoleft"
            ];

            # Mouse Drag & Resize
            mousebind = [
              "SUPER,btn_left,moveresize,curmove"
              "SUPER,btn_right,moveresize,curresize"
            ];

            # Gestures
            gesturebind = [
              "NONE,RIGHT,3,viewtoright"
              "NONE,LEFT,3,viewtoleft"
              "NONE,RIGHT,4,tagtoright"
              "NONE,LEFT,4,tagtoleft"
              "SUPER,UP,3,enteroverview"
              "SUPER,DOWN,3,leaveoverview"
            ];
          };
      };
    };
  programs = {
    optnix = {
      enable = true;
      settings = {
        default_scope = "nixos";
        scopes.home-manager = {
          description = "Home Manager options for sametaor";
          options-list-file = optnixLib.mkOptionsList {
            inherit options;
          };
          evaluator = "nix eval ${flakePath}#nixosConfigurations.nixsametaor.config.home-manager.users.sametaor.{{ .Option }}";
        };
      };
    };
    steam = {
      config = {
        enable = true;
        notifications = true;
        desktopEntries = {
          enable = true;
          libraryIcons = true;
        };
        onSteamRunning = "close";
        apps = {
          "945360" = {
            name = "Among Us";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/9e05a81bf70d6b1afa3b5003a504e7e2.png";
                hash = "sha256-jwO8NZ87/ggSVAGdB8ii6a/2C8mGA4sjnzbDRFNMq9M=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/d212c09e9c64621940c1a0ced94a9c98.png";
                hash = "sha256-V7mNHEv0qq5YRSoxjafYqU0D6btTgAYXhY2If9aCmOQ=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/1cc1fab198176208789cf94b71412dc8.png";
                hash = "sha256-QTx+lMGtUMltXN+N1MkCPEjNe6WniMi3uBlLlZbPkUA=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/6fd8a9e989f62bd98e7d20c2f81b1519.webp";
                hash = "sha256-3VSwf3IwENb5GniS+xamqrAB64kEm4re5i5QEcxdOlg=";
              };
            };
          };
          "1812820" = {
            name = "Bitburner";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/3abe9d080da27445343864121d017da7.png";
                hash = "sha256-nVAZNIAcN9ape4iNtWEma9u3tXbcisTcKPqyriNagT4=";
              };
            };
          };
          "247080" = {
            name = "Crypt of the NecroDancer";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/af73cc43b213c76a118568e511a2c3eb.webp";
                hash = "sha256-c4S7cG/Gr7HH690nPg1PzNua0ZurwTcx/21gITghIXY=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/970185680baf285ad0bd7b61ee7338f4.png";
                hash = "sha256-Yy19murxeCHLaBRUsLY2vr48Rt5YzZMMGUEzaOylLTQ=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/203ee2a6e05e62c33be85a1c9c1452e7.jpg";
                hash = "sha256-xcJVrKpiLBPCGkjpe9GIsnqlGOToHjbGsCvkcL6NPuU=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/30699e092fabcb864ff2b28ab84e420d.png";
                hash = "sha256-xVKYZDrYcMOTj25nTF9g6IsMb/R0qNHxjt48zPn/Yb0=";
              };
            };
          };
          "6910" = {
            name = "Deus Ex";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/6d0d7f5a44981bccd5ca807fbf356601.webp";
                hash = "sha256-yXerhuWIa5gB/GDClAbPODFtCb7OyfFTy15YQPk0/BQ=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/b0ce2f46831968fb8dcd4fa852e7ce7e.png";
                hash = "sha256-O9odbDgejBxvBvxlqs3pocENUcrvWAUIwpCTT/WNWeU=";
              };
            };
          };
          "4137780" = {
            name = "Doterra Industries";
          };
          "489830" = {
            name = "Skyrim\: Special Edition";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/776b55b5ec8eda392aec950f51b2e1ec.png";
                hash = "sha256-KNe0htWdL5F7wuB0VQ7V2ZRn2bj4CA6c4/BoPTq4BG0=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/ef1b5b66aa0b01a403629e4ee296a1ba.png";
                hash = "sha256-r3an7Cpc0cFz1oOoCCq91PDbqES//c3NCCJPtbDrFi8=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/1afa34a7f984eeabdbb0a7d494132ee5.jpg";
                hash = "sha256-MDDVju9XF+cDtdev1392dbmX531mh+2bX0PZ515HPtI=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/c7051811e49ab74434a470cf47e1e2ca.png";
                hash = "sha256-H74CrNIzKgzbDUGgB5UKwbzK98GN+aN7I5hs4cbQrkI=";
              };
            };
          };
          "4000" = {
            name = "Garry\'s Mod";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/54dc9a1a5bcec8ed5a026110b34e4468.webp";
                hash = "sha256-jPP21li4w2R1QrB7N0XHoWmWydHlK9wURCaXXCy3pUQ=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/68a758feff60c72edb33cd93e37d5e93.webp";
                hash = "sha256-Qo9GVcBPX01oY1s7rmgeeoeSkAp3ATPqcgw5X92tS/c=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/dda6d670e97068740b0b57b752f88adc.webp";
                hash = "sha256-O1V1v/XhH2WYuOt/GYA2BWCUjJWBHkGuKiqkgcYKtJM=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/19fae75f817e799ac560aa7946299396.png";
                hash = "sha256-MCLZ43m9kiZK1rUl8Bd9JPPr8RdCUmLKpBd4/B1oWKI=";
              };
            };
          };
          "322170" = {
            name = "Geometry Dash";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/4b829b851f2def245cd8f821ada0c32a.webp";
                hash = "sha256-9ruzfikbusq/yzwumY1uA7UCpubHsoqSFKY4O9PYhS8=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/9b975d2b8316b67c063f1ec8d56cf162.webp";
                hash = "sha256-o9clbhzU/3Z3rMVfG+LBWh+YrvKKafQO4jODRajWk0U=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/56cfd1ff69a0c872443e1a3be3596bba.webp";
                hash = "sha256-y+f5QBJfGz7SyBUUcp70lDIwhwtkQXVPADQQUPmtTig=";
              };
            };
          };
          "70" = {
            name = "Half-Life";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/c98eaad77bd725b62d7fde993d85896a.png";
                hash = "sha256-wGYirOhrKMjfuHuS8osRNbUBcTYGOhHjheUeELXMaCc=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/e0ecf7947469da3dc03f0977ffbbf417.png";
                hash = "sha256-P53RoUS+LU6jVBkQAhf+/TJuS+w3f12xo0SGmasX+yI=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/9def35ba40ca680672185b7e6d96a6ae.webp";
                hash = "sha256-x+kxy0NT2U4xxxVowujYqlFNo2peiDrEqcRpB15ziww=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/924dbf25def7ca057f504e6c7a4fd13a.webp";
                hash = "sha256-7FM9AU2GQjL5+q7YyMovmCl2kRhOzXwhawhqbebwqQI=";
              };
            };
          };
          "1262560" = {
            name = "Need for Speed\: Most Wanted \(2012\)";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/3c48c205e348c232559d45c96888bbfa.webp";
                hash = "sha256-OMkTTvP0GIAaBDdLKkYIG8BY2p4+OAwbkId77bBj/Ho=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/e8c141f15e0d5aaf80de0cf973a7cbbf.webp";
                hash = "sha256-nJhCOs29RVaNoAA+W6YafL2n8CZX6er8KwEpaHDp3xo=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/442e403a41f8f4dd2a9e89e3fec6efb4.webp";
                hash = "sha256-oW9qZVNU7ZGNFG1juYoOrslF1bdymV3uWdF76kyNT0w=";
              };
            };
          };
          "1200580" = {
            name = "One Gun Guy";
          };
          "108600" = {
            name = "Project Zomboid";
            artwork = {
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/9976d62ccc339a83321f7aebd3534e7b.webp";
                hash = "sha256-IiaAxuRQKxjocigPw4maWrxZYleQQd0vmRc4xAVMIAo=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/9455a8df6e68ee4783f3d4761603dd80.png";
                hash = "sha256-p98zAQ5h1C7LexM2IF9xvEmxdoO+LmtDHHxZY0nlehM=";
              };
            };
          };
          "1239690" = {
            name = "Retrowave";
            wrappers = [ "gamemoderun" ];
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/efbdd626334bd53190b53f2771201dc9.png";
                hash = "sha256-BO3xrRfaZXh97JYeLO0ZgeMod78HCYkhaduUgEsvBGY=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/3e91f195a9b48bea20bad4f5af955cfc.png";
                hash = "sha256-6SN6tmywuDMYU0PhRFLExnmh3mgCy43ZDUZ/3Xbf1sY=";
              };
            };
          };
          "1602900" = {
            name = "SnOut";
          };
          "413150" = {
            name = "Stardew Valley";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/2941fa0007bdcd541daf7d17cfcd140f.webp";
                hash = "sha256-R7fTt/Vh5VjY/J/WoAN7zfG52xXRdn4oo/NXtsZAD0s=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/f9c1e83924ec2b3b79247ac16c7c966b.png";
                hash = "sha256-RP3DVWhcOhknQpMac6CyG01/W2m0Z5uUdXTvGzmBTKI=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/993e94d67c110345aa133d31a19a9317.webp";
                hash = "sha256-BfwAZYbxQK0S9duZHcykLoTmo9Wrt0DKY+CXBxX+TYU=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/0687a4d2ff8aea1e48edb4b6430183bf.webp";
                hash = "sha256-Mc1hJraRA5JaHKunf5Hx9KvkZJvrkRulTpPQTWDJzvs=";
              };
            };
          };
          "252410" = {
            name = "SteamWorld Dig";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/837a9a4a6602cb671a045791ae14dac7.png";
                hash = "sha256-gvFvle+qnygTem9lVw0fSbRCWRLXusEQzhMbK+2WFls=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/87c23c9f6fb6ef706756b6698260e72d.png";
                hash = "sha256-ZbAWDs8P+/iqjwRwQnobRYeiJXOvo9Scg9IN0RlqlgQ=";
              };
            };
          };
          "571310" = {
            name = "SteamWorld Dig 2";
            artwork = {
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/8d6207d5c61585069754daf3b60ba52a.png";
                hash = "sha256-TorLEndoP8qJ2vea2OcgMZphsXWl0nEbtHztxfe65Pk=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/2e9636e7d9557fe233555170e4ca1ae6.png";
                hash = "sha256-NYassRK1Y81P4qYurF1V+i4Da6o1koE8kmL72gFVSJc=";
              };
            };
          };
          "732430" = {
            name = "Superflight";
          };
          "105600" = {
            name = "Terraria";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/3b72f7ceab16764ca53861b91b0bb776.png";
                hash = "sha256-bl0bpCGiF/qGTblfyS8Ef60Wc8k+nU7bXs2XE34CsfY=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/76acfdf01994a34d3a5f0942ab4944eb.png";
                hash = "sha256-0MlF7YHUc4JqxCRzdx91cymgZN6n5rXrqYw1QyjrlVs=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/ef7127463e0c35bb98bb00516e3e6853.webp";
                hash = "sha256-fzq19OLUxFtgIx64r2uskqLBFz5wf1F0wJ6RQAV+NPA=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/45e2477c030516f9e8a0f8921cac6aa9.webp";
                hash = "sha256-8U/4uW/ACf//LQ7uE8+DX2JSv+1zGVLxnUcIic4ajRI=";
              };
            };
          };
          "1281930" = {
            name = "tModloader";
            artwork = {
              cover = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/d048fe450e1f4666aeb12e14ac2c5514.png";
                hash = "sha256-KWTzV7VgbuBlM1btAwJdapDViPyHPVoDmFrYQWEdO0I=";
              };
              header = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/grid/6081077dcf616ab6fdbab3e9b5c6ad85.png";
                hash = "sha256-ewDHjRNKYbJkUNhbbQ90xfv1A87SKpTZ4Yy47V5eftM=";
              };
              hero = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/hero/b27bbc81a802711995f2aeddaa3b8960.png";
                hash = "sha256-or9TcqS07Rx3pLOqcK7Vl9PMfRvUEkx13it+3bAnSh4=";
              };
              logo = pkgs.fetchurl {
                url = "https://cdn2.steamgriddb.com/logo/2d8fd020f9d5171d3810d678ad172d96.png";
                hash = "sha256-HF0PmcOBWn/7b7JCDuokM+LeGDCXCAlf9zQIUIx0lnY=";
              };
            };
          };
        };
      };
    };
    nvf = {
      enable = true;
      settings = {
        vim = {
          autocomplete = {
            blink-cmp = {
              enable = true;
              friendly-snippets.enable = true;
              setupOpts = {
                fuzzy.implementation = "prefer_rust";
                completion.ghost_text.enabled = true;
                sources = {
                  default = [
                    "lsp"
                    "path"
                    "snippets"
                    "buffer"
                  ];
                };
              };
            };
          };
          autopairs.nvim-autopairs.enable = true;
          bell = "visual";
          binds = {
            cheatsheet.enable = true;
            whichKey = {
              enable = true;
              setupOpts = {
                win.border = "single";
                preset = "helix";
              };
            };
          };
          clipboard = {
            enable = true;
            providers = {
              wl-copy.enable = true;
            };
            registers = "unnamedplus";
          };
          extraPlugins = {
            "fluoromachine.nvim" = {
              package = pkgs.vimUtils.buildVimPlugin {
                name = "fluoromachine.nvim";
                src = pkgs.fetchFromGitHub {
                  owner = "maxmx03";
                  repo = "fluoromachine.nvim";
                  rev = "a279f667168e742df059caf1f1f4daf1de24f4f8"; # was "main", pinned to the commit the hash below was taken from
                  sha256 = "sha256-alZBQYmo9jrsKYTL7dnObaP2op4SMQQRiEZBdhxUZiI=";
                };
              };
            };
            "dropbar.nvim" = {
              package = pkgs.vimPlugins.dropbar-nvim;
            };
            "dashboard-nvim" = {
              package = pkgs.vimPlugins.dashboard-nvim;
            };
          };
          filetree.neo-tree = {
            enable = true;
            setupOpts = {
              auto_clean_after_session_restore = true;
              enable_cursor_hijack = true;
              git_status_async = true;
            };
          };
          fzf-lua = {
            enable = true;
            setupOpts.winopts.border = "single";
          };
          gestures.gesture-nvim.enable = true;
          git = {
            enable = true;
            gitsigns.enable = true;
            neogit.enable = true;
          };
          keymaps = [
            {
              key = "<leader>e";
              mode = "n";
              action = "<cmd>Neotree toggle<CR>";
              silent = true;
              desc = "Toggle Neo-tree File Explorer";
            }
          ];
          languages = {
            nix = {
              enable = true;
              format = {
                type = [ "nixfmt" ];
                enable = true;
              };
            };
            python = {
              enable = true;
              format.enable = false;
            };
          };
          lsp = {
            enable = true;
            formatOnSave = false;
            inlayHints.enable = true;
            lspkind = {
              enable = true;
              setupOpts = "symbol_text";
            };
            presets.nixd.enable = true;
            trouble.enable = true;
          };
          luaConfigRC = {
            fluoromachine = inputs.nvf.lib.nvim.dag.entryAnywhere ''
              require("fluoromachine").setup({
                      glow = true,
                      theme = "fluoromachine",
                      transparent = true,
                      brightness = 0.1,
              })
              vim.cmd.colorscheme("fluoromachine")
            '';
            dropbar = inputs.nvf.lib.nvim.dag.entryAnywhere ''
              require("dropbar").setup({})
            '';
            dashboard = inputs.nvf.lib.nvim.dag.entryAnywhere ''
              local dashboard = require("dashboard")
              dashboard.setup({
                      theme = 'hyper',
                      disable_move = true,
                      shortcut_type = "number",
                      buffer_name = "SaVim",
                      shuffle_letter = false,
                      change_to_vcs_root = false,
                      config = {
                              shortcut = {
                                      { desc = "󰊳 Health", group = "@property", action = "checkhealth", key = "u" },
                                      { desc = " New", group = "Label", action = "ene | startinsert", key = "n" },
                                      {
                                              desc = "  Config",
                                              group = "Constant",
                                              action = "FzfLua files cwd=~/.config/nixos",
                                              key = "c",
                                      },
                                      {
                                              desc = "󰁯 Resume",
                                              group = "@comment.info",
                                              action = 'SessionLoadLast',
                                              key = "s",
                                      },
                                      { desc = "󰒲  Search", group = "@character.special", action = "FzfLua builtin", key = "l" },
                                      { desc = "  LSP Info", group = "@comment.warning", action = "LspInfo", key = "m" },
                                      { desc = "󰿅 Quit", group = "@comment.error", action = "qa", key = "q" },
                              },
                              header = {},
                              week_header = { enable = false },
                              packages = { enable = true },
                              project = { enable = true, limit = 5, icon = " ", label = "Projects", action = "FzfLua files cwd=" },
                              mru = { limit = 10, icon = " ", label = "Recently Opened", cwd_only = false },
                              footer = {
                                      [[]],
                                      [[Powered by  NeoVim]],
                                      [[]],
                                      [[╰╼━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 󰫆 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━╾╯]],
                              },
                      },
                      hide = {
                              statusline = false,
                              tabline = true,
                              winbar = true,
                      },
                      preview = {
                              command = "${./ascii.sh} -c",
                              file_path = "${./ascii.sh}",
                              file_height = 16,
                              file_width = 90,
                      },
              })
            '';
            nixd_autoarchive = inputs.nvf.lib.nvim.dag.entryAnywhere ''
              require('lspconfig').nixd.setup({
                settings = {
                  nixd = {
                    flake = {
                      autoArchive = true
                    }
                  }
                }
              })
            '';
          };
          mini = {
            move.enable = true;
            map.enable = true;
          };
          navigation = {
            harpoon = {
              enable = true;
              setupOpts.defaults = {
                save_on_toggle = true;
                sync_on_ui_close = true;
              };
            };
          };
          notes.neorg = {
            enable = true;
            setupOpts.load."core.defaults".enable = true;
            treesitter.enable = true;
          };
          notify.nvim-notify = {
            enable = true;
            setupOpts = {
              position = "bottom_right";
              render = "default";
            };
          };
          opts.wrap = false;
          presence.neocord = {
            enable = true;
            setupOpts = {
              enable_line_number = true;
              logo_tooltip = "I use NeoVim, btw";
            };
          };
          runner.run-nvim = {
            enable = true;
          };
          searchCase = "smart";
          session.persisted.enable = true;
          statusline.lualine = {
            enable = true;

          };
          syntaxHighlighting = true;
          tabline.nvimBufferline = {
            enable = true;
            setupOpts.options = {
              separator_style = "padded_slant";
              enforce_regular_tabs = true;
              indicator.style = "icon";
              numbers = "none";
            };
          };
          terminal.toggleterm = {
            enable = true;
            lazygit.enable = true;
            setupOpts = {
              direction = "float";
              enable_winbar = true;
            };
          };
          treesitter = {
            enable = true;
            addDefaultGrammars = true;
            autotagHtml = true;
            context.enable = true;
            fold = true;
            textobjects.enable = true;
          };
          ui = {
            borders = {
              enable = true;
              globalStyle = "single";
              plugins = {
                nvim-cmp = {
                  enable = true;
                  style = "single";
                };
                which-key = {
                  enable = true;
                  style = "single";
                };
              };
            };
            colorful-menu-nvim.enable = true;
            illuminate.enable = true;
            modes-nvim.enable = true;
            noice = {
              enable = false;
            };
          };
          undoFile.enable = true;
          utility = {
            ccc = {
              enable = true;
              setupOpts = {
                alpha_show = "auto";
              };
            };
            direnv.enable = true;
            grug-far-nvim.enable = true;
            icon-picker.enable = true;
            images = {
              image-nvim = {
                enable = true;
                setupOpts.backend = "kitty";
              };
              img-clip.enable = true;
            };
            mkdir.enable = true;
            motion.precognition.enable = true;
            multicursors.enable = true;
            nix-develop.enable = true;
            nvim-biscuits.enable = true;
            oil-nvim = {
              enable = true;
              gitStatus.enable = true;
            };
            preview.glow.enable = true;
            smart-splits.enable = true;
            surround.enable = true;
            undotree.enable = true;
            vim-wakatime.enable = true;
            yanky-nvim = {
              enable = true;
              setupOpts.ring.storage = "sqlite";
            };
            yazi-nvim.enable = true;
          };
          visuals = {
            indent-blankline = {
              enable = true;
              setupOpts = {
                scope = {
                  show_start = true;
                  show_end = true;
                };
              };
            };
            nvim-cursorline = {
              enable = true;
              setupOpts = {
                cursorline.enable = true;
                cursorword.enable = true;
              };
            };
            nvim-web-devicons.enable = true;
            rainbow-delimiters.enable = true;
          };
          withNodeJs = true;
          withPython3 = true;
          withRuby = true;
        };
      };
    };
    television = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      channels = { };
      settings = {
        shell = "zsh";
        history_size = 50000;
        global_history = true;
        ui = {
          theme = "samwave";
          input_bar = {
            position = "bottom";
            border_type = "HeavyDoubleDashed";
          };
          results_panel.border_type = "LightDoubleDashed";
          preview_panel = {
            border_type = "Thick";
          };
        };
        themes = {
          samwave = {
            border_fg = "#ff2afc";
            text_fg = "#efeeff";
            dimmed_text_fg = "#646477";
            input_text_fg = "#41def4";
            result_count_fg = "#72f1b8";
            result_name_fg = "#41def4";
            result_line_number_fg = "#72f1b8";
            result_value_fg = "#646477";
            selection_fg = "#090819";
            selection_bg = "#42c6ff";
            match_fg = "#f6037d";
            preview_title_fg = "#8f00ff";
            channel_mode_fg = "#20192b";
            channel_mode_bg = "#fcef52";
            remote_control_mode_fg = "#20192b";
            remote_control_mode_bg = "#72f1b8";
            action_picker_mode_fg = "#20192b";
            action_picker_mode_bg = "#0080ff";
          };
        };
      };
      themes = { };
    };
    zellij = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      layouts = {
        default = {
          layout = {
            _children = [
              {
                default_tab_template = {
                  _children = [
                    {
                      pane = {
                        borderless = true;
                        plugin = {
                          location = "zellij:tab-bar";
                        };
                        size = 1;
                      };
                    }
                    {
                      children = { };
                    }
                    {
                      pane = {
                        borderless = true;
                        plugin = {
                          location = "zellij:status-bar";
                        };
                        size = 2;
                      };
                    }
                  ];
                };
              }
              {
                tab = {
                  _children = [
                    {
                      pane = {
                        split_direction = "vertical";
                        size = "70%";
                        _children = [
                          {
                            pane = {
                              size = "30%";
                              command = "zsh";
                              args = [
                                "-c"
                                "sleep 0.1 && pipes-rs"
                              ];
                              name = "Pipes-rs";
                              start_suspended = true;
                            };
                          }
                          {
                            pane = {
                              size = "40%";
                              command = "clock-rs";
                              name = "Clock-rs";
                              focus = true;
                              start_suspended = true;
                            };
                          }
                          {
                            pane = {
                              size = "30%";
                              command = "cbonsai";
                              args = [
                                "-l"
                                "-i"
                                "-c"
                                "@"
                                "-b"
                                "2"
                                "-w"
                                "0.01"
                              ];
                              name = "Cbonsai";
                              start_suspended = true;
                            };
                          }
                        ];
                      };
                    }
                    {
                      pane = {
                        size = "30%";
                        command = "rmatrix";
                        args = [
                          "-C"
                          "rainbow"
                          "-c"
                          "binary"
                          "-S"
                          "1.33"
                          "--fps"
                          "60"
                          "-b"
                          "-s"
                          "--color-depth"
                          "truecolor"
                          "-d"
                          "0.6"
                        ];
                        name = "Rmatrix";
                        start_suspended = true;
                      };
                    }
                  ];
                  _props = {
                    split_direction = "horizontal";
                    name = "TUI";
                  };
                };
              }
              {
                tab = {
                  _children = [
                    {
                      pane = {
                        command = "zsh";
                        name = "Zsh";
                      };
                    }
                  ];
                  _props = {
                    name = "Shell";
                    focus = true;
                  };
                };
              }
              {
                tab = {
                  _children = [
                    {
                      pane = {
                        command = "yazi";
                        start_suspended = true;
                        name = "Yazi";
                      };
                    }
                  ];
                  _props = {
                    name = "Yazi";
                  };
                };
              }
              {
                tab = {
                  _children = [
                    {
                      pane = {
                        command = "btop";
                        start_suspended = true;
                        name = "Btop";
                      };
                    }
                  ];
                  _props = {
                    name = "Btop";
                  };
                };
              }
              {
                tab = {
                  _children = [
                    {
                      pane = {
                        command = "nvitop";
                        start_suspended = true;
                        name = "Nvitop";
                      };
                    }
                  ];
                  _props = {
                    name = "Nvitop";
                  };
                };
              }
            ];
          };
        };
      };
      settings = {
        default_shell = "zsh";
        default_mode = "locked";
        default_layout = "default";
        theme = "samwave";
        scroll_buffer_size = 50000;
        copy_command = "wl-copy";
        copy_on_select = true;
        ui = {
          pane_frames = {
            rounded_corners = false;
            hide_session_name = true;
          };
        };
        show_startup_tips = false;
        show_release_notes = false;
        osc8_hyperlinks = true;
        support_kitty_keyboard_protocol = true;
        mouse_hover_effects = true;
        visual_bell = true;
        focus_follows_mouse = true;
        mouse_click_through = true;
        pane_frame_style = "none";
        support_kitty_graphics_protocol = true;
      };
      themes.samwave = ''
          themes {
            samwave {
                text_unselected {
                    base 239 238 255
                    background 32 25 43
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                text_selected {
                    base 239 238 255
                    background 32 25 43
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                ribbon_selected {
                    base 99 27 135
                    background 248 9 201
                    emphasis_0 54 248 236
                    emphasis_1 32 25 43
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                ribbon_unselected {
                    base 248 9 201
                    background 99 27 135
                    emphasis_0 97 226 255
                    emphasis_1 239 238 255
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                table_title {
                    base 239 238 255
                    background 0
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                table_cell_selected {
                    base 239 238 255
                    background 32 25 43
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                table_cell_unselected {
                    base 239 238 255
                    background 32 25 43
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                list_selected {
                    base 239 238 255
                    background 32 25 43
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                list_unselected {
                    base 239 238 255
                    background 0
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 114 241 184
                    emphasis_3 254 247 9
                }
                frame_selected {
                    base 114 241 184
                    background 0
                    emphasis_0 248 9 201
                    emphasis_1 54 248 236
                    emphasis_2 254 247 9
                    emphasis_3 0
                }
                frame_highlight {
                    base 248 132 20
                    background 0
                    emphasis_0 248 9 201
                    emphasis_1 248 132 20
                    emphasis_2 248 132 20
                    emphasis_3 248 132 20
                }
                exit_code_success {
                    base 114 241 184
                    background 0
                    emphasis_0 54 248 236
                    emphasis_1 32 25 43
                    emphasis_2 254 247 9
                    emphasis_3 54 248 236
                }
                exit_code_error {
                    base 246 3 125
                    background 0
                    emphasis_0 254 247 9
                    emphasis_1 0
                    emphasis_2 0
                    emphasis_3 0
                }
                multiplayer_user_colors {
                    player_1 248 9 201
                    player_2 54 248 236
                    player_3 0
                    player_4 255 230 0
                    player_5 97 226 255
                    player_6 0
                    player_7 246 3 125
                    player_8 0
                    player_9 0
                    player_10 0
                }
            }
        }
      '';
    };
    tmux = {
      enable = true;
      clock24 = true;
      extraConfig = ''
        set -g pane-border-status top
        set -q -g status-utf8 on
        setw -q -g utf8 on
        set -g base-index 1
        setw -g pane-base-index 1
        setw -g automatic-rename on
        set -g renumber-windows on
        set -g set-titles on
        set -g display-panes-time 800
        set -g display-time 1000
        set -g status-interval 10
        set -ag terminal-overrides ",xterm-256color:RGB"
        set -ag terminal-overrides ",xterm-ghostty:RGB"
        set -g allow-passthrough on
        set -ga update-environment TERM
        set -ga update-environment TERM_PROGRAM
      '';
      historyLimit = 50000;
      keyMode = "vi";
      mouse = true;
      newSession = true;
      plugins = [ ];
      secureSocket = false;
      shell = "${pkgs.zsh}/bin/zsh";
      terminal = "tmux-256color";
      tmuxp = {
        enable = true;
      };
    };
    topgrade = {
      enable = true;
      settings = {
        misc = {
          pre_sudo = true;
          sudo_command = "doas";
          disable = [ ];
          first = [ ];
          last = [ ];
          ignore_failures = [ ];
        };
      };
    };
    man = {
      enable = true;
    };
    less = {
      enable = true;
      options = [ ];
    };
    lutris = {
      enable = true;
      protonPackages = [ pkgs.proton-ge-bin ];
      runners = { };
    };
    aria2 = {
      enable = true;
      settings = {
        dir = "${config.home.homeDirectory}/Downloads";
        max-concurrent-downloads = 100;
        check-integrity = true;
        continue = true;
        remote-time = true;
        show-fles = true;
        bt-force-encryption = true;
        bt-load-saved-metadata = true;
        bt-min-crypto-level = "arc4";
        bt-require-crypto = true;
        optimize-concurrent-downloads = true;
      };
      systemd.enable = true;
    };
    hyprland-qt-support = {
      enable = true;
      settings = {
        roundess = 0;
        border_width = 1;
        reduce_motion = false;
      };
    };
    zen-browser = {
      enable = true;
      package =
        let
          basePkg = inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".beta;
          smartWrap =
            pkg:
            (pkgs.nvidiaWrap pkg)
            // {
              version = pkg.version;
              override = pkgs.lib.setFunctionArgs (args: smartWrap (pkg.override args)) (
                pkgs.lib.functionArgs pkg.override
              );
            };
        in
        smartWrap basePkg;
      enablePrivateDesktopEntry = true;
      languagePacks = [
        "en-US"
        "hi-IN"
      ];
      globalExtensions = with pkgs.nur.repos.rycee.firefox-addons; [
        aria2-integration
        auto-tab-discard
        bitwarden
        dearrow
        geo-spoof
        h264ify
        keepa
        multi-account-containers
        proton-vpn
        protondb-for-steam
        refined-github
        return-youtube-dislikes
        ruffle_rs
        sponsorblock
        stylus
        tampermonkey
        transparent-zen
        ublock-origin
        web-archives
        web-scrobbler
      ];
      profiles = {
        default = {
          name = "default";
          containersForce = true;
          containers = {
            personal = {
              id = 1;
              color = "blue";
              icon = "circle";
              name = "Personal";
            };
            work = {
              id = 2;
              color = "red";
              icon = "briefcase";
              name = "Work";
            };
            gaming = {
              id = 3;
              color = "orange";
              icon = "chill";
              name = "Gaming";
            };
            programming = {
              id = 4;
              color = "green";
              icon = "tree";
              name = "Programming";
            };
            shopping = {
              id = 5;
              color = "pink";
              icon = "cart";
              name = "Shopping";
            };
            banking = {
              id = 6;
              color = "yellow";
              icon = "dollar";
              name = "Banking";
            };
            facebook = {
              id = 7;
              color = "toolbar";
              icon = "fence";
              name = "Facebook";
            };
          };
          isDefault = true;
          extensions = { };
          handlers = { };
          keyboardShortcuts = [
            {
              id = "zen-compact-mode-toggle";
              key = "c";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-compact-mode-show-sidebar";
              key = "f";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-create";
              key = "n";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-close-all-unpinned-tabs";
              key = "u";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "zen-workspace-forward";
              keycode = "VK_RIGHT";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-backward";
              keycode = "VK_LEFT";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-10";
              key = "0";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-9";
              key = "9";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-8";
              key = "8";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-7";
              key = "7";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-6";
              key = "6";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-5";
              key = "5";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-4";
              key = "4";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-3";
              key = "3";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-2";
              key = "2";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-workspace-switch-1";
              key = "1";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-new-empty-split-view";
              key = "=";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-split-view-unsplit";
              key = "-";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-split-view-horizontal";
              key = "h";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-split-view-vertical";
              key = "v";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-split-view-grid";
              key = "g";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-new-unsynced-window";
              key = "n";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "zen-glance-expand";
              key = "e";
              modifiers = {
                control = true;
              };
            }
            {
              id = "zen-toggle-pin-tab";
              key = "p";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "zen-copy-url-markdown";
              key = "m";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "zen-copy-url";
              key = "c";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "zen-duplicate-tab";
              key = "d";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "key_undoCloseWindow";
              key = "u";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "key_selectLastTab";
              key = "9";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab8";
              key = "8";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab7";
              key = "7";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab6";
              key = "6";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab5";
              key = "5";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab4";
              key = "4";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab3";
              key = "3";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab2";
              key = "2";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_selectTab1";
              key = "1";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "goHome";
              key = "h";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_search";
              key = "f";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_findAgain";
              key = "g";
              modifiers = {
                control = true;
              };
            }
            {
              id = "key_findPrevious";
              key = "g";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "key_viewInfo";
              key = "i";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_viewSource";
              key = "s";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_togglePictureInPicture";
              key = "p";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_toggleReaderMode";
              key = "r";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "key_savePage";
              key = "s";
              modifiers = {
                control = true;
              };
            }
            {
              id = "focusURLBar2";
              key = "l";
              modifiers = {
                control = true;
              };
            }
            {
              id = "manBookmarkKb";
              key = "b";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "addBookmarkAsKb";
              key = "b";
              modifiers = {
                alt = true;
              };
            }
            {
              id = "showAllHistoryKb";
              key = "h";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_accessibility";
              key = "a";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_dom";
              key = "d";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_storage";
              key = "r";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_performance";
              key = "p";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_styleeditor";
              key = "e";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_netmonitor";
              key = "n";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_jsdebugger";
              key = "j";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_webconsole";
              key = "w";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_inspector";
              key = "i";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_responsiveDesignMode";
              key = "m";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_browserConsole";
              key = "c";
              modifiers = {
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_browserToolbox";
              key = "t";
              modifiers = {
                control = true;
                alt = true;
                shift = true;
              };
            }
            {
              id = "key_toggleToolbox";
              key = "t";
              modifiers = {
                control = true;
                alt = true;
              };
            }
            {
              id = "key_wrToggleCaptureSequenceCmd";
              key = "^";
              modifiers = {
                control = true;
              };
            }
            {
              id = "key_wrCaptureCmd";
              key = "#";
              modifiers = {
                control = true;
              };
            }
            {
              id = "viewBookmarksSidebarKb";
              key = "b";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "key_aboutProcesses";
              key = "`";
              modifiers = {
                control = true;
              };
            }
            {
              id = "openFileKb";
              key = "f";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "key_openAddons";
              key = "a";
              modifiers = {
                control = true;
                shift = true;
              };
            }
            {
              id = "key_openDownloads";
              key = "d";
              modifiers = {
                control = true;
                shift = true;
              };
            }
          ];
          search = { };
          settings = {
            "zen.workspace.separate-essentials" = false;
            "zen.widget.linux.transparency" = true;
            "zen.urlbar.show-protections-icon" = true;
            "zen.workspaces.scroll-modifier-key" = "alt";
            "media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled" = true;
            "browser.toolbars.bookmarks.visibility" ="always";
            "zen.folders.owned-tabs-in-folder" = true;
            "zen.spaces-sync.normal-tabs" = true;
            "zen.tabs.essentials.max" = 16;
            "zen.theme.border-radius" = 0;
            "zen.theme.essentials-unread-dot" = true;
            "zen.urlbar.show-pip-button" = true;
            "zen.view.context-menu.refresh" = true;
            "zen.workspaces.continue-where-left-off" = true;
            "xpinstall.signatures.required" = false;
            "apz.allow_zooming_out" = true;
            "apz.keyboard.focus-optimization" = true;
            "browser.cache.disk.smart_size.enabled" = false;
            "browser.cache.disk_cache_ssl" = false;
            "browser.contentanalysis.use_wasm_backend" = true;
            "browser.display.background_color.dark" = "#20192B";
            "browser.display.foreground_color.dark" = "#F809C9";
            "browser.highlightToSearch.featureGate" = true;
            "browser.mini-window.enabled" = true;
            "browser.netError.searchCTA.enabled" = true;
            "browser.preferences.experimental.hidden" = false;
            "browser.promo.relay.enabled" = false;
            "browser.privateWindowRedesign.enabled" = true;
            "browser.protectionsPanelRedesign.enabled" = true;
            "browser.screenshots.dir" = "/home/sametaor/Pictures/Screenshots";
            "browser.tabs.contextmenu.altstructure.enabled" = true;
            "browser.tabs.fadeOutUnloadedTabs" = true;
            "browser.tabs.groups.alternateMenu" = true;
            "browser.tabs.groups.enabled" = true;
            "browser.tabs.hoverPreview.enabled" = true;
            "browser.tabs.notes.enabled" = true;
            "browser.urlbar.groupLabels.enabled" = true;
            "extensions.experiments.enabled" = true;
            "image.animation_mode" = "once";
            "media.autoplay.default" = 5;
            "zen.theme.content-element-separation" = 0;
          };
          presets = {
            betterfox.enable = true;
          };
         # sine = {
         #   enable = true;
         #   mods = [ ];
         # };
          mods = [
            "72f8f48d-86b9-4487-acea-eb4977b18f21"
            "3ff55ba7-4690-4f74-96a8-9e4416685e4e"
            "d8b79d4a-6cba-4495-9ff6-d6d30b0e94fe"
          ];
          spaceRouting = {
            defaultExternalRoute = "67eceb7e-d777-42c7-97b6-088c66c986fa";
            routes = {
            };
          };
          spaces = {
            home = {
              container = 1;
              id = "67eceb7e-d777-42c7-97b6-088c66c986fa";
              icon = "🏠";
              name = "Home";
              pins = {
                gmail = {
                  container = 1;
                  id = "0a5513fc-f091-4ca5-995c-b37745ba54cd";
                  isEssential = true;
                  title = "Gmail";
                  url = "https://mail.google.com/";
                };
                outlook = {
                  container = 1;
                  id = "c65d1c63-dfce-48b9-a9d6-5581a06e8067";
                  isEssential = true;
                  title = "OutLook";
                  url = "https://outlook.live.com/";
                };
                proton-mail = {
                  container = 1;
                  id = "";
                  isEssential = true;
                  title = "Proton Mail";
                  url = "https://mail.proton.me/";
                };
                whatsapp = {
                  container = 1;
                  id = "893efab9-be30-438c-9a31-71a3d97e4e1f";
                  isEssential = true;
                  title = "Whatsapp Web";
                  url = "https://web.whatsapp.com/";
                };
                ente-auth = {
                  container = 1;
                  id = "ff44d6f0-2e00-4712-aca8-5544fd79f3f3";
                  isEssential = true;
                  title = "Ente Auth";
                  url = "https://auth.ente.com/auth";
                };
                fmhy = {
                  container = 1;
                  id = "309a8ccb-0519-43b9-8157-0e62e6f05af3";
                  isEssential = true;
                  title = "FMHY";
                  url = "https://fmhy.net/";
                };
                sametaors-world = {
                  container = 1;
                  id = "38f8d4a6-ba30-4aad-bf16-b501c6e21633";
                  isEssential = true;
                  title = "Sametaor's World";
                  url = "https://sametaor.vercel.app/";
                };
                youtube = {
                  container = 1;
                  id = "72d5ada6-b6c8-4f57-bc77-a2d37f10e45a";
                  isEssential = true;
                  title = "YouTube";
                  url = "https://www.youtube.com";
                };
              };
              routes = { };
            };
            work = {
              container = 2;
              id = "dd5ac34b-bd3c-4189-ab06-0941bb5389bb";
              icon = "💼";
              name = "Work";
              liveFolders = { };
              pins = {
                fja = {
                  container = 2;
                  id = "3c9da7b9-b19c-40ab-bc43-eea0dba9d2e6";
                  isEssential = true;
                  title = "Free Job Alert";
                  url = "https://www.freejobalert.com/latest-notifications/";
                };
                sathee-iitk = {
                  container = 2;
                  id = "2c3ad590-bfd1-40f1-b048-1b6c20e4ce23";
                  isEssential = true;
                  title = "Sathee by IITK";
                  url = "https://sathee.iitk.ac.in/";
                };
                rankers-world = {
                  container = 2;
                  id = "8fe40005-d363-4c1d-b5ab-465d8a98fbf9";
                  isEssential = true;
                  title = "Ranker's World";
                  url = "https://www.rankersworld.in/user";
                };
              };
              routes = { };
            };
            programming = {
              container = 4;
              id = "26958fb7-6d60-42da-b1d7-5468e73a168c";
              icon = "💻";
              name = "Programming";
              liveFolders = {
                pull-reqs = {
                  github = {
                    authorMe = true;
                  };
                  kind = "github:pull-requests";
                  id = "ghpr";
                  title = "Github PRs";
                };
                issues = {
                  github = {
                    authorMe = true;
                  };
                  kind = "github:issues";
                  id = "ghis";
                  title = "Github Issues";
                };
                awesome-up = {
                  feedUrl = "https://www.trackawesomelist.com/rss.xml";
                  id = "awesome-up";
                  title = "Awesome List Updates";
                };
                shansel = {
                  feedUrl = "http://feeds.hanselman.com/ScottHanselman";
                  id = "shansel";
                  title = "Scott Hanselman's Blog";
                };
                kali = {
                  feedUrl = "https://www.kali.org/rss.xml";
                  id = "kali";
                  title = "Kali Linux";
                };
                alpine = {
                  feedUrl = "https://alpinelinux.org/atom.xml";
                  id = "alpine";
                  title = "Alpine Linux News";
                };
                freebsd = {
                  feedUrl = "https://www.freebsd.org/news/feed.xml";
                  id = "freebsd";
                  title = "FreeBSD News Flash";
                };
                fedora = {
                  feedUrl = "https://fedoramagazine.org/feed/";
                  id = "fedora";
                  title = "Fedora Magazine";
                };
                cachy = {
                  feedUrl = "https://cachyos.org/rss.xml";
                  id = "cachy";
                  title = "CachyOS's Blog";
                };
                hypr = {
                  feedUrl = "https://hyprland.org/rss.xml";
                  id = "hypr";
                  title = "Hyprland News";
                };
                nixos = {
                  feedUrl = "https://nixos.org/blog/announcements-rss.xml";
                  id = "nixos";
                  title = "Nixos Announcements";
                };
                arch = {
                  feedUrl = "https://archlinux.org/feeds/news/";
                  id = "arch";
                  title = "Arch Linux: Recent news updates";
                };
                distrowatch = {
                  feedUrl = "https://distrowatch.com/news/dw.xml";
                  id = "distrowatch";
                  title = "DistroWatch.com: News";
                };
              };
              pins = {
                haveibeenpwned = {
                  container = 4;
                  id = "1b2dfe1e-de94-4a92-a323-58a6b29160d7";
                  isEssential = true;
                  title = "HaveIBeenPwned";
                  url = "https://haveibeenpwned.com/";
                };
                virustotal = {
                  container = 4;
                  id = "e1e03d6d-4253-481a-918a-3ad0fbccb3ec";
                  isEssential = true;
                  title = "VirusTotal";
                  url = "https://www.virustotal.com/";
                };
                distrowatch = {
                  container = 4;
                  id = "af4fc956-5870-4f87-9bee-aecbc2d9006c";
                  title = "DistroWatch";
                  isEssential = true;
                  url = "https://distrowatch.com/";
                };
                jnv-lists = {
                  container = 4;
                  id = "8d2949ca-7081-4849-aa7f-6de42bba1df5";
                  isEssential = true;
                  title = "Lists";
                  url = "https://github.com/jnv/lists";
                };
                archwiki = {
                  container = 4;
                  id = "5dbe28cc-eaf4-48b3-8267-dff0a69974c8";
                  isEssential = true;
                  title = "Arch Linux Wiki";
                  url = "https://wiki.archlinux.org";
                };
                nerdfonts-cheatsheet = {
                  container = 4;
                  id = "ffb89115-0f59-4521-907c-80b19c2d0af0";
                  isEssential = true;
                  title = "Nerd Fonts Cheatsheet";
                  url = "https://www.nerdfonts.com/cheat-sheet";
                };
                symbl-cc = {
                  container = 4;
                  id = "46ef6329-d704-4b79-8730-39a841d07fc9";
                  isEssential = true;
                  title = "SYMBL";
                  url = "https://symbl.cc/";
                };
                sourceforge = {
                  container = 4;
                  id = "6686ddd5-a549-4020-aabb-901171fb1f2d";
                  isEssential = true;
                  title = "SourceForge";
                  url = "https://sourceforge.net/";
                };
                github = {
                  container = 4;
                  id = "bf20a494-0429-4c4e-944c-c4ef02e67570";
                  isEssential = true;
                  title = "GitHub";
                  url = "https://www.github.com";
                };
                gitlab = {
                  container = 4;
                  id = "95d2f0e0-8d53-422d-b468-0ac7527df1a8";
                  isEssential = true;
                  title = "GitLab";
                  url = "https://gitlab.com";
                };
                codeberg = {
                  container = 4;
                  id = "9419a631-1bb4-45a8-8868-4e180ee88980";
                  isEssential = true;
                  title = "Codeberg";
                  url = "https://codeberg.org/";
                };
              };
              routes = {
                github.reference = "https://github.com/";
                codeberg.reference = "https://codeberg.org/";
                bitbucket.reference = "https://bitbucket.org/";
                gitea.reference = "https://gitea.com/";
                gitlab.reference = "https://gitlab.com/";
                mynixos.reference = "https://mynixos.com/";
              };
            };
            gaming = {
              container = 3;
              id = "28411276-373b-4643-9905-61ba86225c6b";
              icon = "🎮";
              name = "Gaming";
              liveFolders = {
                fgrepacks = {
                  feedUrl = "https://fitgirl-repacks.site/feed/";
                  id = "fgrepacks";
                  title = "FitGirl Repacks";
                };
              };
              pins = {
                discord = {
                  container = 3;
                  id = "a3f6a231-122a-486e-9568-2b64f6a52dea";
                  isEssential = true;
                  title = "Discord";
                  url = "https://discord.com/channels/@me";
                };
              };
              routes = { };
            };
            banking = {
              container = 6;
              id = "3fb6e9bc-dd97-4ba7-81d6-2a89e5d482b7";
              icon = "🏦";
              name = "Banking";
              liveFolders = { };
              pins = { };
              routes = { };
            };
            shopping = {
              container = 5;
              id = "1c2beafe-f4d0-45c0-93bc-c11f28b557cd";
              icon = "🛒";
              name = "Shopping";
              liveFolders = { };
              pins = {
                amazon = {
                  container = 5;
                  id = "ccf15a45-2602-40da-8fb4-9c19201cfa25";
                  isEssential = true;
                  title = "Amazon";
                  url = "https://amazon.in";
                };
                flipkart = {
                  container = 5;
                  id = "b6fec396-02ad-4944-b1f9-52f484067916";
                  isEssential = true;
                  title = "Flipkart";
                  url = "https://flipkart.com";
                };
              };
              routes = { };
            };
          };
        };
      };
      setAsDefaultBrowser = true;
    };
    git = {
      enable = true;
      lfs = {
        enable = true;
        skipSmudge = true;
      };
      settings.user = {
        name = "sametaor";
        email = "71749831+sametaor@users.noreply.github.com";
      };
    };
    gh = {
      enable = true;
      gitCredentialHelper = {
        enable = true;
      };
      hosts = {
        "github.com" = {
          user = "sametaor";
        };
      };
      settings = {
        aliases = {
          a = "auth";
          li = "auth login";
          lih = "auth login --hostname";
          liw = "auth login --web";
          lo = "auth logout";
          loh = "auth logout --hostname";
          ast = "auth status";
          asth = "auth status --hostname";
          astt = "auth status --show-token";
          atk = "auth token";
          atkh = "auth token --hostname";
          b = "browse";
          bc = "browse --commit";
          bn = "browse --no-browser";
          bp = "browse --projects";
          bs = "browse --settings";
          bw = "browse --wiki";
          cf = "config";
          cfg = "config get";
          cfl = "config list";
          cfs = "config set";
          ex = "extension";
          h = "help";
          st = "status";
          ste = "status --exclude";
          sto = "status --org";
          w = "workflow";
          wd = "workflow disable";
          we = "workflow enable";
          wl = "workflow list";
          wla = "workflow list --all";
          wlL = "workflow list --limit";
          wr = "workflow run";
          wrj = "workflow run --json";
          wv = "workflow view";
          wvw = "workflow view --web";
          wvy = "workflow view --yaml";
          g = "gist";
          gcl = "gist clone";
          gcr = "gist create";
          gcrp = "gist create --public";
          gcrw = "gist create --web";
          gd = "gist delete";
          ge = "gist edit";
          gl = "gist list";
          gll = "gist list --limit";
          glp = "gist list --public";
          gls = "gist list --secret";
          gv = "gist view";
          gvf = "gist view --files";
          gvr = "gist view --raw";
          gvw = "gist view --web";
          i = "issue";
          icl = "issue close";
          icm = "issue comment";
          icme = "issue comment --editor";
          icml = "issue comment --edit-last";
          icmw = "issue comment --web";
          icr = "issue create";
          icra = "issue create --assignee";
          icrl = "issue create --label";
          icrm = "issue create --milestone";
          icrp = "issue create --project";
          icrw = "issue create --web";
          id = "issue delete";
          idc = "issue delete --confirm";
          ie = "issue edit";
          il = "issue list";
          ila = "issue list --assignee";
          ilA = "issue list --author";
          ilj = "issue list --json";
          ill = "issue list --label";
          ilL = "issue list --limit";
          ilM = "issue list --mention";
          ilm = "issue list --milestone";
          ilS = "issue list --search";
          ils = "issue list --state";
          ilw = "issue list --web";
          ip = "issue pin";
          ir = "issue reopen";
          is = "issue status";
          isj = "issue status --json";
          it = "issue transfer";
          iu = "issue unpin";
          iv = "issue view";
          ivc = "issue view --comments";
          ivw = "issue view --web";
          p = "pr";
          pco = "pr checkout";
          pcod = "pr checkout --detach";
          pcof = "pr checkout --force";
          pcor = "pr checkout --recurse-submodules";
          pcs = "pr checks";
          pcsr = "pr checks --required";
          pcsW = "pr checks --watch";
          pcsw = "pr checks --web";
          pcl = "pr close";
          pcld = "pr close --delete-branch";
          pcm = "pr comment";
          pcme = "pr comment --editor";
          pcml = "pr comment --edit-last";
          pcmw = "pr comment --web";
          pcr = "pr create";
          pcra = "pr create --assignee";
          pcrd = "pr create --draft";
          pcrf = "pr create --fill";
          pcrl = "pr create --label";
          pcrm = "pr create --milestone";
          pcrn = "pr create --no-maintainer-edit";
          pcrp = "pr create --project";
          pcrw = "pr create --web";
          pd = "pr diff";
          pdn = "pr diff --name-only";
          pdp = "pr diff --patch";
          pdw = "pr diff --web";
          pe = "pr edit";
          pl = "pr list";
          pla = "pr list --assignee";
          plA = "pr list --author";
          plb = "pr list --base";
          pld = "pr list --draft";
          plh = "pr list --head";
          plj = "pr list --json";
          pll = "pr list --label";
          plL = "pr list --limit";
          plS = "pr list --search";
          pls = "pr list --state";
          plw = "pr list --web";
          pm = "pr merge";
          pma = "pr merge --admin";
          pmau = "pr merge --auto";
          pmd = "pr merge --delete-branch";
          pmda = "pr merge --disable-auto";
          pmm = "pr merge --merge";
          pmr = "pr merge --rebase";
          pms = "pr merge --squash";
          prd = "pr ready";
          prdu = "pr ready --undo";
          pro = "pr reopen";
          prv = "pr review";
          prva = "pr review --approve";
          prvc = "pr review --comment";
          prvr = "pr review --request-changes";
          ps = "pr status";
          psc = "pr status --conflict-status";
          psj = "pr status --json";
          pv = "pr view";
          pvc = "pr view --comments";
          pvj = "pr view --json";
          pvw = "pr view --web";
          rl = "release";
          rlc = "release create";
          rlcd = "release create --draft";
          rlcg = "release create --generate-notes";
          rlcl = "release create --latest";
          rlcp = "release create --prerelease";
          rld = "release delete";
          rldc = "release delete --cleanup-tag";
          rldy = "release delete --yes";
          rlda = "release delete-asset";
          rlday = "release delete-asset --yes";
          rldo = "release download";
          rldoc = "release download --clobber";
          rldos = "release download --skip-existing";
          rle = "release edit";
          rled = "release edit --draft";
          rlel = "release edit --latest";
          rlep = "release edit --prerelease";
          rll = "release list";
          rlle = "release list --exclude-drafts";
          rlu = "release upload";
          rluc = "release upload --clobber";
          rlv = "release view";
          rlvw = "release view --web";
          rp = "repo";
          rpa = "repo archive";
          rpay = "repo archive --confirm";
          rpcl = "repo clone";
          rpc = "repo create";
          rpca = "repo create --add-readme";
          rpcc = "repo create --clone";
          rpcdi = "repo create --disable-issues";
          rpcdw = "repo create --disable-wiki";
          rpcia = "repo create --include-all-branches";
          rpci = "repo create --internal";
          rpcpv = "repo create --private";
          rpcpb = "repo create --public";
          rpcps = "repo create --push";
          rpd = "repo delete";
          rpdc = "repo delete --confirm";
          rpdk = "repo deploy-key";
          rpdka = "repo deploy-key add";
          rpdkaw = "repo deploy-key add --allow-write";
          rpdkd = "repo deploy-key delete";
          rpdkl = "repo deploy-key list";
          rpe = "repo edit";
          rpeat = "repo edit --add-topic";
          rpeaf = "repo edit --allow-forking";
          rpeau = "repo edit --allow-update-branch";
          rpedb = "repo edit --default-branch";
          rpedm = "repo edit --delete-branch-on-merge";
          rpeds = "repo edit --description";
          rpeam = "repo edit --enable-auto-merge";
          rped = "repo edit --enable-discussions";
          rpei = "repo edit --enable-issues";
          rpemc = "repo edit --enable-merge-commit";
          rpep = "repo edit --enable-projects";
          rperm = "repo edit --enable-rebase-merge";
          rpesm = "repo edit --enable-squash-merge";
          rpew = "repo edit --enable-wiki";
          rpeh = "repo edit --homepage";
          rpert = "repo edit --remove-topic";
          rpet = "repo edit --template";
          rpev = "repo edit --visibility";
          rpf = "repo fork";
          rpfc = "repo fork --clone";
          rpfr = "repo fork --remote";
          rpl = "repo list";
          rpla = "repo list --archived";
          rplf = "repo list --fork";
          rpln = "repo list --no-archived";
          rpls = "repo list --source";
          rpr = "repo rename";
          rprc = "repo rename --confirm";
          rps = "repo sync";
          rpsf = "repo sync --force";
          rpv = "repo view";
          rpvw = "repo view --web";
        };
        editor = "";
      };
      extensions = with pkgs; [
        gh-eco
        gh-s
        gh-f
        gh-i
        gh-cal
        gh-enhance
        gh-screensaver
        github-copilot-cli
      ];
    };
    gpg = {
      enable = true;
    };
    fzf = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      changeDirWidget = {
        command = "fd --type d";
      };
      colors = { };
      defaultCommand = "fd";
      defaultOptions = [
        "--ansi"
        "--style=full"
        "--color=dark"
        "--track"
        "--cycle"
      ];
      fileWidget = {
        command = "fd --type f";
      };
      tmux = {
        enableShellIntegration = true;
        shellIntegrationOptions = [ ];
      };
    };
    vscodium = {
      enable = true;
      profiles = {
        default = {
          enableExtensionUpdateCheck = true;
          enableMcpIntegration = true;
          enableUpdateCheck = true;
          extensions = [ ];
          keybindings = [ ];
          userMcp = { };
          userSettings = { };
        };
      };
    };
    quickshell = {
      enable = true;
      activeConfig = "samwave"; # systemd unit runs `quickshell --config samwave` -> ~/.config/quickshell/samwave
      systemd.enable = true; # started with graphical-session.target (UWSM reaches it for Hyprland)
    };
    wlr-which-key = {
      enable = true;
      extraMenus = { };
      settings = {
        font = "Iosevka SciFi Extended 16";
        background = "#251933";
        color = "#36f8ec";
        border = "#f809c9";
        separator = " ⟫ ";
        border_width = 2;
        corner_r = 0;
        padding = 10;
        rows_per_column = 5;
        column_padding = 25;
        anchor = "center";
        margin_right = 0;
        margin_bottom = 0;
        margin_left = 0;
        margin_top = 0;
        auto_kbd_layout = true;
        menu = [
          {
            key = "a";
            desc = "Applications";
            submenu = [
              {
                key = "e";
                desc = "Open Explorer";
                cmd = "dolphin";
              }
              {
                key = "b";
                desc = "Open Browser";
                cmd = "zen-beta";
              }
              {
                key = "t";
                desc = "Open Terminal";
                cmd = "ghostty";
              }
              {
                key = "a";
                desc = "Open Authenticator";
                cmd = "ente_auth";
              }
              #{ key = "p"; desc = "Open Password Manager"; }
              #{ key = "m"; desc = "Open Mail"; }
              {
                key = "c";
                desc = "Open Calculator";
                cmd = "qalculate-qt";
              }
              {
                key = "v";
                desc = "Open VPN Client";
                cmd = "protonvpn-app";
              }
              {
                key = "o";
                desc = "Open Office";
                cmd = "libreoffice";
              }
              {
                key = "p";
                desc = "Open Task Manager";
                cmd = "ghostty -e btop";
              }
            ];
          }
          {
            key = "g";
            desc = "Gaming";
            submenu = [
              {
                key = "s";
                desc = "Open Steam";
                cmd = "steam";
              }
              {
                key = "h";
                desc = "Open Heroic";
                cmd = "heroic";
              }
              {
                key = "l";
                desc = "Open Lutris";
                cmd = "lutris";
              }
              {
                key = "r";
                desc = "Open Retroarch";
                cmd = "retroarch";
              }
              {
                key = "p";
                desc = "Open Prism Launcher";
                cmd = "prismlauncher";
              }
            ];
          }
          {
            key = "p";
            desc = "Programming";
            submenu = [
              {
                key = "e";
                desc = "Open Editor";
                cmd = "ghostty -e nvim";
              }
              {
                key = "v";
                desc = "Open VM Manager";
                cmd = "virt-manager";
              }
              {
                key = "t";
                desc = "Open Torrent Client";
                cmd = "qbittorrent";
              }
            ];
          }
          {
            key = "w";
            desc = "Websites";
            submenu = [
              {
                key = "1";
                desc = "Open FMHY";
                cmd = "zen-beta --new-tab https:\/\/fmhy.net";
              }
              {
                key = "2";
                desc = "Open jnv/lists";
                cmd = "zen-beta --new-tab https:\/\/github.com/jnv\/lists";
              }
            ];
          }
        ];
      };
    };
    rmpc = {
      enable = true;
      config = ''
        #![enable(implicit_some)]
        #![enable(unwrap_newtypes)]
        #![enable(unwrap_variant_newtypes)]
        (
          lyrics_dir: "${config.home.homeDirectory}/Music/lyrics",
          max_fps: 144,
          select_current_song_on_change: true,
          center_current_song_on_change: true,
          on_song_change: ["${config.home.homeDirectory}/.config/rmpc/lyrics.sh"],
          artists: (
            album_display_mode: NameOnly,
            album_sort_by: Name,
          ),
          browser_song_sort: [Disc, Track, Title, Artist],
          theme: "theme",
          search: (
            case_sensitive: false,
            mode: Contains,
            tags: [
                (value: "any",         label: "Any Tag"),
                (value: "artist",      label: "Artist"),
                (value: "album",       label: "Album"),
                (value: "title",       label: "Title"),
                (value: "filename",    label: "Filename"),
                (value: "genre",       label: "Genre"),
            ],
          ),
          album_art: (
            method: Auto,
            max_size_px: (width: 1200, height: 1200),
            disabled_protocols: [],
            vertical_align: Center,
            horizontal_align: Center,
          ),
          keybinds : (
            global: {
              "1": SwitchToTab("󰦚 Now Playing"),
              "2": SwitchToTab("󱍚 Directories"),
              "3": SwitchToTab("󰳩 Artists"),
              "4": SwitchToTab("󰀥 Albums"),
              "5": SwitchToTab("󰲸 Playlists"),
              "6": SwitchToTab(" Search"),
            },
          ),
          tabs: [
            (
                name: "󰦚 Now Playing",
                pane: Pane(Queue)
            ),
            (
                name: "󱍚 Directories",
                pane: Pane(Directories),
            ),
            (
                name: "󰳩 Artists",
                pane: Pane(Artists),
            ),
            (
                name: "󰀥 Albums",
                pane: Pane(Albums),
            ),
            (
                name: "󰲸 Playlists",
                pane: Pane(Playlists),
            ),
            (
                name: " Search",
                pane: Pane(Search),
            ),
          ],
          cava: (
            framerate: 144,
            input: (
              method: Fifo,
              source: "/tmp/mpd.fifo",
              sample_rate: 48000,
              channels: 2,
              sample_bits: 16,
            ),
            smoothing: (
              noise_reduction: 35,
            ),
          ),
        )
      '';
    };
    yazi = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      extraPackages = with pkgs; [
        allmytoes
        duckdb
        glow
        mediainfo
        poppler-utils
        trash-cli
      ];
      theme = {
        mgr = {
          cwd = {
            fg = "cyan";
          };
          border_style = {
            fg = "#F809C9";
          };
        };
        indicator = {
          parent = {
            fg = "#F809C9";
            bg = "#20192B";
          };
          current = {
            fg = "#F809C9";
            bg = "#631B87";
          };
          preview = {
            underline = true;
          };
          padding = {
            open = "▐";
            close = "◸";
          };
        };
        confirm = {
          border = {
            fg = "#36F8EC";
          };
          title = {
            bold = true;
            fg = "#36F8EC";
          };
          body = {
            fg = "#F809C9";
          };
          list = {
            fg = "#FEF709";
          };
          btn_yes = {
            fg = "#72F1B8";
            bg = "#265B43";
          };
          btn_no = {
            fg = "#F6037D";
            bg = "#71053B";
          };
          btn_labels = [
            "⟦󰄬 [Y]es⟧"
            "⟦ [N]o⟧"
          ];
        };
        notify = {
          title_info = {
            bold = true;
            fg = "#F809C9";
          };
          title_warn = {
            bold = true;
            fg = "#F88414";
          };
          title_error = {
            bold = true;
            fg = "#F6037D";
          };
        };
        pick = {
          border = {
            fg = "#36F8EC";
          };
          active = {
            fg = "#F809C9";
            bg = "#631B87";
          };
          inactive = {
            fg = "#631B87";
            bg = "#20192B";
          };
        };
        input = {
          border = {
            fg = "#36F8EC";
          };
          title = {
            fg = "#F809C9";
          };
          value = {
            fg = "#36F8EC";
          };
          selected = {
            fg = "#72F1B8";
            bg = "#265B43";
          };
        };
      };
      plugins = {
        git = {
          package = pkgs.yaziPlugins.git;
          setup = true;
        };
        piper = {
          package = pkgs.yaziPlugins.piper;
        };
        chmod = {
          package = pkgs.yaziPlugins.chmod;
        };
        bypass = {
          package = pkgs.yaziPlugins.bypass;
        };
        duckdb = {
          package = pkgs.yaziPlugins.duckdb;
          setup = true;
        };
        lazygit = {
          package = pkgs.yaziPlugins.lazygit;
        };
        mime-ext = {
          package = pkgs.yaziPlugins.mime-ext;
        };
        dupes = {
          package = pkgs.yaziPlugins.dupes;
          setup = true;
          settings = {
            profiles = {
              default = {
                args = [
                  "-r"
                  "-s"
                  "-S"
                ];
              };
            };
          };
        };
        mediainfo = {
          package = pkgs.yaziPlugins.mediainfo;
        };
        yafg = {
          package = pkgs.yaziPlugins.yafg;
          setup = true;
          settings = {
            editor = "nvim";
          };
        };
        yatline = {
          package = pkgs.yaziPlugins.yatline;
          setup = true;
          settings = {
            section_separator = {
              open = "";
              close = "";
            };
            part_separator = {
              open = "╱";
              close = "╱";
            };
            inverse_separator = {
              open = "";
              close = "";
            };

            padding = {
              inner = 1;
              outer = 1;
            };

            style_a = {
              bg = "#20192B";
              fg = "#F809C9";
              bg_mode = {
                normal = "#20192B";
                select = "#631B87";
                un_set = "#FEF709";
              };
            };
            style_b = {
              bg = "#36F8EC";
              fg = "#20192B";
            };
            style_c = {
              bg = "#20192B";
              fg = "#36F8EC";
            };

            permissions_t_fg = "#72F1B8";
            permissions_r_fg = "#FEF709";
            permissions_w_fg = "#F6037D";
            permissions_x_fg = "#36F8EC";
            permissions_s_fg = "#EFEEFF";

            tab_width = 20;

            selected = {
              icon = "󰻭";
              fg = "#631B87";
            };
            copied = {
              icon = "";
              fg = "#72F1B8";
            };
            cut = {
              icon = "";
              fg = "#f6037D";
            };

            files = {
              icon = "";
              fg = "#36F8EC";
            };
            filtereds = {
              icon = "";
              fg = "#f809C9";
            };

            total = {
              icon = "󰮍";
              fg = "#FEF709";
            };
            success = {
              icon = "";
              fg = "#72F1B8";
            };
            failed = {
              icon = "";
              fg = "#F6037D";
            };

            show_background = false;

            display_header_line = true;
            display_status_line = true;

            component_positions = [
              "header"
              "tab"
              "status"
            ];

            header_line = {
              left = {
                section_a = [
                  {
                    type = "line";
                    name = "tabs";
                  }
                ];
                section_b = [ ];
                section_c = [ ];
              };
              right = {
                section_a = [
                  {
                    type = "string";
                    name = "date";
                    params = [ "%d %B %Y" ];
                  }
                ];
                section_b = [
                  {
                    type = "string";
                    name = "date";
                    params = [ "%H:%M" ];
                  }
                ];
                section_c = [ ];
              };
            };

            status_line = {
              left = {
                section_a = [
                  {
                    type = "string";
                    name = "tab_mode";
                  }
                ];
                section_b = [
                  {
                    type = "string";
                    name = "hovered_size";
                  }
                ];
                section_c = [
                  {
                    type = "string";
                    name = "hovered_path";
                  }
                  {
                    type = "coloreds";
                    name = "count";
                  }
                ];
              };
              right = {
                section_a = [
                  {
                    type = "string";
                    name = "cursor_position";
                  }
                ];
                section_b = [
                  {
                    type = "string";
                    name = "cursor_percentage";
                  }
                ];
                section_c = [
                  {
                    type = "string";
                    name = "hovered_file_extension";
                    params = [ true ];
                  }
                  {
                    type = "coloreds";
                    name = "permissions";
                  }
                ];
              };
            };
          };
        };
        full-border = {
          package = pkgs.yaziPlugins.full-border;
          setup = true;
          settings = {
            type = lib.generators.mkLuaInline "ui.Border.PLAIN";
          };
        };
        omni-trash = {
          package = pkgs.yaziPlugins.omni-trash;
        };
        sshfs = {
          package = pkgs.yaziPlugins.sshfs;
          setup = true;
        };
        office = {
          package = pkgs.yaziPlugins.office;
        };
        relative-motions = {
          package = pkgs.yaziPlugins.relative-motions;
          setup = true;
          settings = {
            show_numbers = "relative_absolute";
            show_motion = true;
            enter_mode = "first";
          };
        };
        convert = {
          package = pkgs.yaziPlugins.convert;
        };
        zoom = {
          package = pkgs.yaziPlugins.zoom;
        };
        wl-clipboard = {
          package = pkgs.yaziPlugins.wl-clipboard;
        };
        allmytoes = {
          package = pkgs.yaziPlugins.allmytoes;
          setup = true;
        };
        kdeconnect-send = {
          package = pkgs.yaziPlugins.kdeconnect-send;
        };
        keep-preferences = {
          package = pkgs.yaziPlugins.keep-preferences;
          setup = true;
        };
      };
      keymap = {
        mgr.prepend_keymap = [
          {
            on = "C-y";
            run = [ "plugin wl-clipboard copy" ];
          }
          {
            on = "C-p";
            run = [ "plugin wl-clipboard paste" ];
          }
          {
            on = "+";
            run = "plugin zoom 1";
            desc = "Zoom in hovered file";
          }
          {
            on = "-";
            run = "plugin zoom -1";
            desc = "Zoom out hovered file";
          }
        ];
      };
      settings = {
        mgr = {
          ratio = [
            1
            2
            5
          ];
          sort_by = "natural";
          sort_sensitive = false;
          sort_dir_first = true;
          sort_translit = true;
          linemode = "mtime";
          show_hidden = true;
          show_symlink = true;
        };
        preview = {
          wrap = "no";
          tab_size = 4;
        };
        opener = {
          play = [
            {
              run = "vlc %s";
              orphan = true;
              for = "unix";
            }
          ];
          edit = [
            {
              run = "$EDITOR %s";
              block = true;
              for = "unix";
            }
          ];
          open = [
            {
              run = "xdg-open %s1";
              desc = "Open";
            }
          ];
        };
        input = {
          cursor_blink = true;
        };
        plugin = {
          prepend_fetchers = [
            {
              group = "git";
              url = "{*,*/}";
              run = "git";
            }
            {
              group = "mime";
              url = "local://";
              run = "mime-ext.local";
              prio = "high";
            }
            {
              group = "mime";
              url = "remote://";
              run = "mime-ext.remote";
              prio = "high";
            }
          ];
          prepend_previewers = [
            {
              url = "*.md";
              run = "piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark \"$1\"";
            }
            {
              url = "*/";
              run = "piper -- eza -TL=3 --color=always --group-directories-first --icons --no-quotes \"$1\"";
            }
            {
              mime = "image/{svg+xml,heic,jxl}";
              run = "magick";
            }
            {
              mime = "image/*";
              run = "allmytoes";
            }
            {
              mime = "{audio,video}/*";
              run = "mediainfo";
            }
            {
              mime = "application/{subrip,postscript,illustrator,dvb.ait,vnd.adobe.illustrator,eps}";
              run = "mediainfo";
            }
            {
              url = "*.{ai,eps,ait}";
              run = "mediainfo";
            }
            {
              url = "*.{csv,tsv,json,parquet,txt,xlsx,db,duckdb}";
              run = "duckdb";
            }
            {
              mime = "{.docx,application/{openxmlformats-officedocument,oasis.opendocument}.*,ms-*,msword}";
              run = "office";
            }
          ];
          prepend_preloaders = [
            {
              mime = "image/{svg+xml,heic,hxl}";
              run = "magick";
            }
            {
              mime = "image/*";
              run = "allmytoes";
            }
            {
              mime = "{audio,video}/*";
              run = "mediainfo";
            }
            {
              mime = "application/{subrip,postscript,illustrator,dvb.ait,vnd.adobe.illustrator,eps}";
              run = "mediainfo";
            }
            {
              url = "*.{ai,eps,ait}";
              run = "mediainfo";
            }
            {
              url = "*.{csv,tsv,json,parquet,txt,xlsx}";
              run = "duckdb";
              multi = false;
            }
            {
              mime = "{.docx,application/{openxmlformats-officedocument,oasis.opendocument}.*,ms-*,msword}";
              run = "office";
            }
          ];
        };
      };
    };
    yt-dlp = {
      enable = true;
      settings = { };
    };
    starship = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      enableInteractive = true;
      enableTransience = true;
      presets = [ ];
      settings = {
        format = lib.concatStrings [
          "[┌╼](fg:#F809C9)[](fg:#20192B)[$os $hostname ](fg:#F809C9 bg:#20192B)[](fg:prev_bg)[╌╌](fg:#F809C9)[$username](bg:#F809C9 fg:#631B87)[](fg:prev_bg bg:prev_fg)[ $directory](fg:#F809C9 bg:#631B87)[▓▒░](fg:prev_bg) $jobs $shlvl $sudo $fill [░▒▓](fg:#F809C9)[ $time](bg:#F809C9 fg:#631B87)[╾┐](fg:#F809C9)"
          "$line_break"
          "[├╼](fg:#F809C9)[](fg:#20192B)$shell$git_branch$git_status$git_metrics$git_commit$git_state$c$cpp$cmake$container$dotnet$golang$java$lua$nix_shell$nodejs$package$php$python$rlang$rust$fill$status[](fg:#20192B)[╾┘](fg:#F809C9)"
          "$line_break"
          "[└╼](fg:#F809C9)\${custom.user_icon}\${custom.root_icon}$character"
        ];
        add_newline = true;
        continuation_prompt = "";
        custom.user_icon = {
          symbol = " ";
          when = "[ \"$(/run/current-system/sw/bin/id -u)\" -ne 0 ]";
          style = "fg:#72F1B8";
          format = "[$symbol]($style)";
        };
        custom.root_icon = {
          symbol = " ";
          when = "[ \"$(/run/current-system/sw/bin/id -u)\" -eq 0 ]";
          style = "fg:#F6037D";
          format = "[$symbol]($style)";
        };
        c = {
          format = "[◿](fg:#FEF709)[ $symbol($version(-$name) )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        cpp = {
          format = "[◿](fg:#FEF709)[ $symbol($version(-$name) )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          disabled = false;
          style = "bg:#FEF709 fg:#20192B";
        };
        character = {
          success_symbol = "[⟫](bold green)";
          error_symbol = "[⟫](bold red)";
          vimcmd_symbol = "[⟩](bold green)";
          vimcmd_replace_one_symbol = "[⟩](bold blue)";
          vimcmd_replace_symbol = "[⟩](bold purple)";
          vimcmd_visual_symbol = "[⟩](bold yellow)";
        };
        cmake = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        container = {
          format = "[◿](fg:#FEF709)[ $symbol \[$name\]]($style) [◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        directory = {
          format = "[$path]($style) [$read_only]($read_only_style)";
          style = "bold fg:#F809C9 bg:#631B87";
          read_only_style = "bold fg:#FEF709 bg:#631B87";
          read_only = "󰞚";
          home_symbol = "󰋜";
          use_os_path_sep = true;
        };
        dotnet = {
          format = "[◿](fg:#FEF709)[ $symbol($version )(🎯 $tfm )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        fill = {
          symbol = " ";
        };
        git_commit = {
          format = "[](fg:#36F8EC)[\($hash$tag\)]($style)[](fg:#36F8EC)";
          tag_symbol = " 󰓹 ";
          style = "fg:#20192B bg:#36F8EC";
        };
        git_state = {
          rebase = "󰚰 REBASING";
          merge = " MERGING";
          revert = " REVERTING";
          cherry_pick = " CHERRY-PICKING";
          bisect = "󰵌 BISECTING";
          am = "󰛮 AM";
          am_or_rebase = "󰶊 AM/REBASE";
          format = "[](fg:#36F8EC)\([$state( $progress_current/$progress_total)]($style)\)[](fg:#36F8EC) ";
          style = "fg:#20192B bg:#36F8EC";
        };
        git_branch = {
          format = "[](fg:#36F8EC)[$symbol$branch(:$remote_branch)]($style)";
          symbol = " ";
          style = "fg:#20192B bg:#36F8EC";
        };
        git_status = {
          conflicted = " ";
          ahead = "󰓘 ";
          behind = "󰓖 ";
          diverged = "󰵈 ";
          up_to_date = " ";
          untracked = " ";
          stashed = " ";
          modified = " ";
          staged = " ";
          renamed = " ";
          deleted = "󰆴 ";
          typechanged = "󰑃 ";
          worktree_added = " ";
          worktree_deleted = "󰍴 ";
          worktree_modified = " ";
          worktree_typechanged = "󰞘 ";
          index_added = "󰝒 ";
          index_deleted = "󱪡 ";
          index_modified = "󰮘 ";
          index_typechanged = "󰪹 ";
          format = "([ $all_status$ahead_behind]($style))";
          style = "fg:#20192B bg:#36F8EC";
        };
        git_metrics = {
          format = "([ +$added]($added_style))([ -$deleted ]($deleted_style))[](fg:#36F8EC)";
          disabled = false;
          added_style = "fg:#0B6623 bg:#36F8EC";
          deleted_style = "fg:#D60036 bg:#36F8EC";
        };
        golang = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = "󰟓 ";
          style = "bg:#FEF709 fg:#20192B";
        };
        hostname = {
          style = "bold bg:#20192B fg:#F809C9";
          format = "[$ssh_symbol$hostname]($style)";
          ssh_only = false;
          ssh_symbol = "󰣀 ";
        };
        java = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = "󰬷 ";
          style = "bg:#FEF709 fg:#20192B";
        };
        jobs = {
          format = "[░▒▓](fg:#631B87)[$symbol$number ]($style)[▓▒░](fg:#631B87)";
          style = "fg:#F809C9 bg:#631B87";
          symbol = "󱃐 ";
        };
        line_break = {
          disabled = false;
        };
        lua = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        nix_shell = {
          format = "[◿](fg:#FEF709)[ $symbol$state( \($name\) )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          impure_msg = " Impure";
          pure_msg = " Pure";
          unknown_msg = "󰅪 Unknown";
          style = "bg:#FEF709 fg:#20192B";
        };
        nodejs = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = "󰎙 ";
          style = "bg:#FEF709 fg:#20192B";
        };
        os = {
          disabled = false;
          style = "bold bg:#20192B fg:#F809C9";
          symbols = {
            NixOS = " ";
          };
        };
        package = {
          format = "[◿](fg:#FEF709)[ $symbol$version]($style) [◸](fg:#FEF709)";
          symbol = "󰏖 ";
          style = "bg:#FEF709 fg:#20192B";
        };
        php = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        python = {
          format = "[◿](fg:#FEF709)[ $symbol$pyenv_prefix($version )(\($virtualenv\) )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        rlang = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        rust = {
          format = "[◿](fg:#FEF709)[ $symbol($version )]($style)[◸](fg:#FEF709)";
          symbol = " ";
          style = "bg:#FEF709 fg:#20192B";
        };
        shell = {
          bash_indicator = " Bash ";
          fish_indicator = "󰈺 Fish ";
          zsh_indicator = " Zsh ";
          unknown_indicator = " ";
          disabled = false;
          format = "[ $indicator]($style)[](fg:prev_bg)[](fg:#36F8EC)";
          style = "bg:#20192B fg:#36F8EC";
        };
        shlvl = {
          format = "[░▒▓](fg:#631B87)[ $symbol$shlvl ]($style)[▓▒░](fg:#631B87)";
          style = "fg:#F809C9 bg:#631B87";
          threshold = 3;
          symbol = "󱎁 ";
          disabled = false;
        };
        status = {
          symbol = " ";
          success_symbol = " ";
          not_executable_symbol = "󰜺 ";
          not_found_symbol = " ";
          sigint_symbol = "󰘴 ";
          signal_symbol = "󰔫 ";
          map_symbol = true;
          disabled = false;
          format = "[](fg:$style bg:none)[](fg:#20192B)[ $symbol$status]($style)";
          success_style = "fg:#72F1B8 bg:#20192B";
          failure_style = "fg:#F6037D bg:#20192B";
        };
        sudo = {
          format = "[░▒▓](fg:#631B87)[$symbol]($style)[▓▒░](fg:#631B87)";
          style = "fg:#F809C9 bg:#631B87";
          symbol = "󰌆 ";
          disabled = false;
        };
        time = {
          format = "[$time]($style)";
          utc_time_offset = "5.5";
          disabled = false;
          style = "fg:#631B87 bg:#F809C9";
        };
        username = {
          format = "[$user]($style)";
          style_user = "bold bg:#F809C9 fg:#631B87";
          show_always = true;
        };
      };
    };
    tealdeer = {
      enable = true;
      settings = {
        updates = {
          auto_update = true;
          auto_update_interval_hours = 24;
        };
      };
    };
    timidity = {
      enable = true;
      extraConfig = "";
    };
    zoxide = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      options = [
        "--cmd cd"
      ];
    };
    zsh = {
      enable = true;
      plugins = [
        {
          name = "alias-tips";
          file = "alias-tips.plugin.zsh";
          src = pkgs.fetchFromGitHub {
            owner = "djui";
            repo = "alias-tips";
            rev = "41cb143ccc3b8cc444bf20257276cb43275f65c4"; # was "master", pinned to the commit the hash below was taken from
            sha256 = "sha256-ZFWrwcwwwSYP5d8k7Lr/hL3WKAZmgn51Q9hYL3bq9vE=";
          };
        }
        {
          name = "zsh-auto-notify";
          file = "auto-notify.plugin.zsh";
          src = pkgs.fetchFromGitHub {
            owner = "MichaelAquilina";
            repo = "zsh-auto-notify";
            rev = "b51c934d88868e56c1d55d0a2a36d559f21cb2ee"; # was "master", pinned to the commit the hash below was taken from
            sha256 = "sha256-s3TBAsXOpmiXMAQkbaS5de0t0hNC1EzUUb0ZG+p9keE=";
          };
        }
      ];
      autocd = true;
      autosuggestion = {
        enable = true;
      };
      defaultKeymap = "viins";
      fastSyntaxHighlighting = {
        enable = true;
        theme = "sv-orple";
      };
      history = {
        append = true;
        expireDuplicatesFirst = true;
        extended = true;
        findNoDups = true;
        ignoreAllDups = true;
        ignoreDups = true;
        ignoreSpace = true;
        save = 50000;
        saveNoDups = true;
        size = 50000;
      };
      historySubstringSearch = {
        enable = true;
        searchUpKey = [
          "^[[A"
          "$terminfo[kcuu1]"
        ];
        searchDownKey = [
          "^[[B"
          "$terminfo[kcud1]"
        ];
      };
    };
    go = { };
    ghostty = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      installBatSyntax = true;
      themes = {
        retrowave_theme = {
          background = "#20192b";
          foreground = "#efeeff";
          selection-background = "#42c6ff";
          selection-foreground = "#090819";
          cursor-color = "#42c6ff";
          cursor-text = "#283034";
          palette = [
            "0=#283034"
            "1=#F972AB"
            "2=#72f1b8"
            "3=#fcef52"
            "4=#6d77b3"
            "5=#ff2afc"
            "6=#f6037d"
            "7=#d9e0e9"
            "8=#435056"
            "9=#f88414"
            "10=#72f1b8"
            "11=#fff951"
            "12=#41DEF4"
            "13=#f93aa1"
            "14=#E32B9F"
            "15=#F4f6f9"
          ];
        };
      };
      settings = {
        title = "ghostty";
        maximize = true;
        working-directory = "home";
        wait-after-command = true;
        shell-integration-features = "cursor,sudo,no-title,ssh-env,ssh-terminfo";
        clipboard-read = "allow";
        clipboard-write = "allow";
        copy-on-select = "clipboard";
        window-subtitle = "working-directory";
        window-vsync = true;
        window-inherit-working-directory = true;
        window-inherit-font-size = true;
        window-save-state = "always";
        window-theme = "ghostty";
        window-padding-x = "0,0";
        window-padding-y = "0,0";
        window-padding-balance = true;
        background-opacity = "0.65";
        background-blur = true;
        unfocused-split-opacity = "0.65";
        split-divider-color = "#ff2afc";
        resize-overlay-position = "bottom-center";
        theme = "Synthwave Everything";
        bold-is-bright = true;
        cursor-opacity = "0.8";
        cursor-style-blink = true;
        font-size = "13.5";
        font-feature = [
          "+ccmp"
          "+locl"
          "+mark"
          "+mkmk"
          "+calt"
          "+liga"
          "+dlig"
        ];
        font-family = "Iosevka SciFi Extended";
        font-style = "Regular";
        font-style-bold = "Semibold";
        font-style-italic = "Semibold Italic";
        adjust-cell-height = "1";
        adjust-box-thickness = "1";
        mouse-hide-while-typing = true;
        mouse-shift-capture = true;
        focus-follows-mouse = true;
        gtk-tabs-location = "bottom";
        gtk-titlebar-hide-when-maximized = true;
        link-previews = true;
      };
    };
    # home-manager runs as a NixOS module (nh os switch); the standalone CLI only invites a second, conflicting generation.
    home-manager.enable = false;
    hyprshot = {
      enable = true;
      saveLocation = "${config.home.homeDirectory}/Pictures/Screenshots";
    };
    bash = {
      enable = true;
      enableCompletion = true;
      historyFileSize = 50000;
      historySize = 50000;
      historyControl = [
        "erasedups"
        "ignoreboth"
      ];
      historyFile = "${config.home.homeDirectory}/.bash_history";
      historyIgnore = [ ];
      shellOptions = [
        "nullglob"
        "globstar"
        "autocd"
        "extglob"
        "promptvars"
        "histappend"
      ];
    };
    lazygit = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      settings = {
        gui = {
          fileTreeSortOrder = "filesFirst";
          showNumstatInFilesView = true;
          nerdFontsVersion = "3";
          border = "single";
          spinner = {
            frames = [
              "󰋙"
              "󰫃"
              "󰫄"
              "󰫅"
              "󰫆"
              "󰫇"
              "󰫈"
            ];
            rate = "200";
          };
        };
      };
    };
    bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batgrep
        batman
        batpipe
        prettybat
      ];
    };
    bluetuith.enable = true;
    clock-rs = {
      enable = true;
      settings = {
        general = {
          color = "#F809C9";
          interval = 1000;
          blink = true;
          bold = true;
        };
        position = {
          horizontal = "center";
          vertical = "center";
        };
        date = {
          fmt = "%A, %d.%B.%Y";
          use_12h = false;
          utc = false;
          hide_seconds = false;
        };
      };
    };
    btop = {
      enable = true;
      settings = {
        color_theme = "samwave";
        theme_background = false;
        truecolor = true;
        presets = "cpu:1:default,proc:0:default cpu:0:default,mem:0:default,net:0:default cpu:0:block,net:0:tty";
        vim_keys = true;
        rounded_corners = false;
        terminal_sync = true;
        graph_symbol = "braille";
        graph_symbol_cpu = "braille";
        graph_symbol_gpu = "braille";
        graph_symbol_mem = "braille";
        graph_symbol_net = "block";
        graph_symbol_proc = "braille";
        shown_boxes = "cpu mem net proc gpu0";
        update_ms = 2000;
        proc_sorting = "cpu lazy";
        proc_reversed = false;
        proc_tree = true;
        proc_colors = true;
        proc_gradient = true;
        proc_per_core = false;
        proc_mem_bytes = true;
        proc_cpu_graphs = true;
        proc_info_smaps = false;
        proc_left = false;
        proc_filter_kernel = true;
        proc_follow_detailed = true;
        proc_aggregate = true;
        proc_tree_auto_collapse = 0;
        keep_dead_proc_usage = false;
        cpu_graph_upper = "idle";
        cpu_graph_lower = "total";
        cpu_invert_lower = true;
        cpu_single_graph = false;
        cpu_bottom = false;
        show_gpu_info = "On";
        show_uptime = true;
        show_cpu_watts = true;
        check_temp = true;
        cpu_sensor = "Auto";
        show_coretemp = true;
        cpu_core_map = "";
        temp_scale = "celsius";
        base_10_sizes = false;
        show_cpu_freq = true;
        freq_mode = "range";
        clock_format = "/host | %H:%M ";
        background_update = false;
        custom_cpu_name = "";
        gpu_mirror_graph = true;
        disks_filter = "";
        mem_graphs = true;
        mem_below_net = false;
        zfs_arc_cached = true;
        show_swap = true;
        show_disks = true;
        only_physical = false;
        use_fstab = true;
        zfs_hide_datasets = false;
        disk_free_priv = false;
        show_io_stat = true;
        io_mode = false;
        io_graph_combined = false;
        io_graph_speeds = "";
        net_auto = true;
        net_sync = true;
        net_iface = "";
        base_10_bitrate = true;
        show_battery = true;
        selected_battery = "Auto";
        show_battery_watts = true;
        log_level = "WARNING";
      };
      themes = {
        samwave = ''
          theme[main_bg]="#20192b"
          theme[main_fg]="#efeeff"
          theme[title]="#f6037d"
          theme[hi_fg]="#ff2afc"
          theme[selected_bg]="#42c6ff"
          theme[inactive_fg]="#6D77B3"
          theme[graph_text]="#fcef52"
          theme[meter_bg]="#20192b"
          theme[proc_misc]="#72f1b8"
          theme[cpu_box]="#f6037d"
          theme[mem_box]="#41def4"
          theme[net_box]="#f93aa1"
          theme[proc_box]="#8f00ff"
          theme[div_line]="#8f00ff"
          theme[temp_start]="#41def4"
          theme[temp_mid]="#f93aa1"
          theme[temp_end]="#ff0040"
          theme[cpu_start]="#8b00ff"
          theme[cpu_mid]="#f93aa1"
          theme[cpu_end]="#41def4"
          theme[free_start]="#9400d3"
          theme[free_mid]="#f93aa1"
          theme[free_end]="#72f1b8"
          theme[cached_start]="#0080ff"
          theme[cached_mid]="#41def4"
          theme[cached_end]="#00ffff"
          theme[available_start]="#f93aa1"
          theme[available_mid]="#ff0080"
          theme[available_end]="#9400d3"
          theme[used_start]="#41def4"
          theme[used_mid]="#72f1b8"
          theme[used_end]="#fcef52"
          theme[download_start]="#f93aa1"
          theme[download_mid]="#ff0080"
          theme[download_end]="#9400d3"
          theme[upload_start]="#41def4"
          theme[upload_mid]="#00bfff"
          theme[upload_end]="#0080ff"
          theme[process_start]="#8b00ff"
          theme[process_mid]="#f93aa1"
          theme[process_end]="#41def4"
        '';
      };
    };
    cargo = {
      enable = true;
      settings = {
        alias = {
          b = "build";
          i = "install";
        };
        build = {
          jobs = 8;
        };
        doc.browser = "zen-beta";
        cache.auto-clean-frequency = "always";
        net.git-fetch-with-cli = true;
        term.quiet = true;
      };
    };
    cava = {
      enable = true;
      settings = {
        general = {
          framerate = 144;
        };
        input = {
          method = "pipewire";
          source = "auto";
        };
        output = {
          method = "noncurses";
          orientation = "horizontal";
          channels = "stereo";
          show_idle_bar_heads = 0;
        };
        color = {
          blend_direction = "up";
          horizontal_gradient_color_1 = "#FEF709";
          horizontal_gradient_color_2 = "#F807CB";
          horizontal_gradient_color_3 = "#4F0C71";
        };
        smoothing = {
          monstercat = 1;
        };
      };
    };
    devenv = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
    emacs = {
      enable = true;

    };
    eza = {
      enable = true;
      colors = "always";
      git = true;
      icons = "always";
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      extraOptions = [
        "-a"
        "-l"
        "--hyperlink"
        "-F"
        "--color-scale-mode=gradient"
        "--git"
        "--git-repos"
      ];
      theme = { };
    };
    fastfetch = {
      enable = true;
      settings = {
        "$schema" =
          "https://raw.githubusercontent.com/fastfetch-cli/fastfetch/refs/heads/dev/doc/json_schema.json";
        "general" = {
          "thread" = true;
          "dsForceDrm" = false;
        };
        "display" = {
          "hideCursor" = true;
          "temp" = {
            "unit" = "D";
            "ndigits" = 1;
            "spaceBeforeUnit" = "always";
          };
          "bar" = {
            "char" = {
              "elapsed" = "▪";
              "total" = "▫";
            };
            "border" = {
              "left" = "";
              "right" = "";
            };
            "color" = { };
            "width" = 10;
          };
          "percent" = {
            "type" = 3;
          };
          "duration" = {
            "abbreviation" = true;
          };
          "freq" = { };
          "constants" = [
            "◿◸"
            "◹◺"
            "◸"
            "◺"
            "◹"
            "◿"
            "[0m"
            "[38;2;54;248;236m"
            "[38;2;254;247;9m"
            "[38;2;247;7;203m"
            "[38;2;177;3;246m"
            "[38;2;248;132;20m"
            "[38;2;114;241;184m"
          ];
          "brightColor" = true;
          "key" = {
            "type" = "both-1";
          };
          "separator" = " [38;2;54;248;236m⟫[38;0m ";
        };
        "logo" = {
          "type" = "kitty";
          "source" =
            "~/Projects/github/sametaor_CLIconfig/linux/NixOS/home/sametaor/.config/fastfetch/Logo.png";
          "width" = 40;
          "padding" = {
            "right" = 3;
          };
        };
        "modules" = [
          {
            "type" = "custom";
            "format" = "{$8}  {$1}▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔{$5}{$7}";
          }
          {
            "type" = "custom";
            "format" =
              " {$8}{$1}{$7}{$10}{$1}▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔{$5}{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}{$1}{$7}{$10}{$1}{$7}  [38;2;102;187;255m█▀▀▀▀ ▀▀▀▀█ █▀▀▀▀ ▀▀█▀▀ █▀▀▀▀ █▀▀▀█ ▀▀█▀▀ █▀▀▀▀ █ ▀ █{$7}  {$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}{$3}{$7} {$10}{$3}{$7}   [38;2;145;125;221m█▀▀▀▀ █▀▀▀█ ▀▀▀▀█ ▀ █ ▀ █▀▀▀▀ █▀▀▀▀ ▀ █ ▀ █ ▀ ▀ █▀▀▀█{$7}  {$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$10}▏{$7}   [38;2;188;63;188m▀ ▀ ▀ ▀▀▀▀▀ ▀▀▀▀▀ ▀ ▀ ▀ ▀ ▀ ▀ ▀▀▀▀▀ ▀ ▀ ▀ ▀▀▀▀▀ ▀ ▀ ▀{$7}  {$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$10}▏{$7}   ─────────────────────────────────────────────────────  {$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "title";
            "format" = "{$8}▏{$7} {$10}▏{$7}                    {6} {7} {8}[105G{$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}{$7}[38;2;151;128;220m{$7}{$10}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{$7}[38;2;151;128;220m{$7}{$8}{$7}";
          }
          {
            "type" = "host";
            "key" = "[38;2;247;7;203mHost  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;247;7;203m▏[38;0m   [38;2;247;7;203m󰪫[38;0m";
            "format" = "{2}[105G{$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "os";
            "key" = "[38;2;247;7;203mOS    ";
            "keyIcon" = "[38;2;54;248;236m◺[0m [38;2;247;7;203m◺[38;0m   [38;2;247;7;203m󰌢[38;0m";
            "format" = "{3}[105G{$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "kernel";
            "key" = "[38;2;247;7;203mKernel";
            "keyIcon" = "[38;2;54;248;236m◹◺[0m[38;2;247;7;203m◹◺[38;0m  [38;2;247;7;203m󰒓[38;0m";
            "format" = "{1} {4}[105G{$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "shell";
            "key" = "[38;2;247;7;203mShell ";
            "keyIcon" =
              "[38;2;254;247;9m[38;2;54;248;236m◹[0m [38;2;247;7;203m◹[38;0m  [38;2;247;7;203m[38;0m";
            "format" = "{6} - TTY {8}[105G{$10}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "packages";
            "combined" = true;
            "key" = "[38;2;247;7;203mPkgs  ";
            "keyIcon" =
              "[38;2;254;247;9m█ [38;2;54;248;236m▏[0m [38;2;247;7;203m▏[38;0m [38;2;247;7;203m[38;0m";
            "format" = "{53}[105G{$10}{$6}{$7} {$8}▕{$7}";
          }
          {
            "type" = "uptime";
            "key" = "[38;2;247;7;203mUptime";
            "keyIcon" =
              "[38;2;254;247;9m▐ [38;2;54;248;236m▏[0m [38;2;247;7;203m▏[38;0m [38;2;247;7;203m󱦟[38;0m";
            "format" = "{1}d, {2}h, {3}m, {4}s[104G{$10}{$1}{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$9}▐{$7} {$8}▏{$7} {$10}{$4}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$1}{$7}{$9}◢{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$9}▐{$7} {$8}▏{$7} {$11}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$7}   {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$9}▐{$7} {$8}▏{$7}{$11}▕{$7}  {$8}󰇅 Hardware{$7}                                           {$11}{$2}{$7}{$9}◥{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$9}▐{$7} {$8}{$7}[38;2;116;126;241m[38;0m{$11}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┅{$2}{$7} {$8}▕{$7}";
          }
          {
            "type" = "cpu";
            "temp" = true;
            "key" = "[38;2;177;3;246mCPU   ";
            "keyIcon" =
              "[38;2;254;247;9m█ [38;2;54;248;236m▏[0m[38;2;177;3;246m▕[38;0m  [38;2;177;3;246m[38;0m";
            "format" = "{1}[105G{$11}{$5}{$7} {$8}▕{$7}";
          }
          {
            "type" = "memory";
            "key" = "[38;2;177;3;246mMem   ";
            "keyIcon" =
              "[38;2;254;247;9m[38;2;54;248;236m◿[0m [38;2;177;3;246m◿[38;0m  [38;2;177;3;246m[38;0m";
            "format" = "{1}/{2} {4}[105G{$11}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "disk";
            "key" = "[38;2;177;3;246mDisk  ";
            "keyIcon" = "[38;2;54;248;236m◿◸[0m[38;2;177;3;246m◿◸[38;0m  [38;2;177;3;246m󰋊[38;0m";
            "format" = "{20} - {1}/{2} - {9}[105G{$11}▕{$7} {$8}▕{$7}";
            "folders" = "/";
          }
          {
            "type" = "gpu";
            "temp" = true;
            "key" = "[38;2;177;3;246mGPU   ";
            "keyIcon" = "[38;2;54;248;236m◸[0m [38;2;177;3;246m◸[38;0m   [38;2;177;3;246m󰢮[38;0m";
            "format" = "{1}™ {2} {4}[105G{$11}▕{$7} {$8}▕{$7}";
            "hideType" = "integrated";
          }
          {
            "type" = "battery";
            "temp" = true;
            "key" = "[38;2;177;3;246mBatt  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;177;3;246m◺[38;0m   [38;2;177;3;246m[38;0m";
            "format" = "{1} ({4} {10})[105G{$11}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "display";
            "key" = "[38;2;177;3;246mDisp  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;177;3;246m◹◺[38;0m  [38;2;177;3;246m󰹑[38;0m";
            "format" = "{1}x{2} @{3}Hz[105G{$11}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$9}◣{$7}{$11}{$2}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$6}{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7}   {$12}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$9}◤{$7}{$12}◿◸{$7} {$8} Software{$7}                                             {$12}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$12}{$1}┅━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{$7}[38;2;151;190;128m[38;0m{$8}{$7}";
          }
          {
            "type" = "wm";
            "detectPlugin" = true;
            "key" = "[38;2;248;132;20mWM    ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m◸[38;0m   [38;2;248;132;20m󱂬[38;0m";
            "format" = "{2}[105G{$12}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "lm";
            "key" = "[38;2;248;132;20mLM    ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m▏[38;0m   [38;2;248;132;20m󰍂[38;0m";
            "format" = "{1} @ {2}[105G{$12}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "theme";
            "key" = "[38;2;248;132;20mTheme ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m▏[38;0m   [38;2;248;132;20m󰔎[38;0m";
            "format" = "{2}[105G{$12}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "terminal";
            "key" = "[38;2;248;132;20mTerm  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m▏[38;0m   [38;2;248;132;20m[38;0m";
            "format" = "{5}[105G{$12}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "icons";
            "key" = "[38;2;248;132;20mIcons ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m◺[38;0m   [38;2;248;132;20m[38;0m";
            "format" = "{1}{2}[105G{$12}{$6}{$7} {$8}{$6}{$7}";
          }
          {
            "type" = "font";
            "key" = "[38;2;248;132;20mFont  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;248;132;20m◹◺[38;0m  [38;2;248;132;20m󰛖[38;0m";
            "format" = "{5}[104G{$12}{$1}{$7}{$8}{$1}{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$9}◣{$7}{$12}{$2}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$1}{$7} {$8}{$3}{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7}   {$13}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$9}◤{$7}{$13}{$1}{$7} {$8} Misc{$7}                                               {$13}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$13}{$1}┅━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━{$7}[38;2;84;245;210m[38;0m{$8}{$7}";
          }
          {
            "type" = "datetime";
            "key" = "[38;2;114;241;184mDate  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;114;241;184m◸[38;0m   [38;2;114;241;184m[38;0m";
            "format" = "{1}.{3}.{23}[103G{$13}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "datetime";
            "key" = "[38;2;114;241;184mTime  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;114;241;184m▏[38;0m   [38;2;114;241;184m[38;0m";
            "format" = "{14}:{18} {22}[103G{$13}▕{$7} {$8}▕{$7}";
          }
          {
            "type" = "weather";
            "location" = "Noida";
            "outputFormat" = "%t+-+%C+(%l)";
            "key" = "[38;2;114;241;184mWttr  ";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;114;241;184m▏[38;0m   [38;2;114;241;184m[38;0m";
            "format" = "{1}[103G{$13}{$6}{$7} {$8}{$6}{$7}";
          }
          {
            "type" = "custom";
            "key" = "[38;2;114;241;184mColors";
            "keyIcon" = "[38;2;54;248;236m▏[0m [38;2;114;241;184m▏[38;0m   [38;2;114;241;184m[38;0m";
            "format" =
              "{#90}  {#31}  {#32}  {#33}  {#34}  {#35}  {#36}  {#37}  {#38}  {#39}[102G{$13}{$1}{$7}{$8}{$1}{$7}";
          }
          {
            "type" = "custom";
            "format" =
              "{$8}▏{$7} {$13}{$4}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$1}{$7}{$8}{$1}{$7}";
          }
          {
            "type" = "custom";
            "format" = "{$8}{$4}▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁{$1}{$7}";
          }
        ];
      };
    };
    fd = {
      enable = true;
      extraOptions = [ ];
      hidden = true;
    };
    fish = {
      enable = true;
      plugins = [
        {
          name = "fish-abbreviation-tips";
          src = pkgs.fetchFromGitHub {
            owner = "gazorby";
            repo = "fish-abbreviation-tips";
            rev = "8ed76a62bb044ba4ad8e3e6832640178880df485"; # was "master", pinned to the commit the hash below was taken from
            sha256 = "sha256-F1t81VliD+v6WEWqj1c1ehFBXzqLyumx5vV46s/FZRU=";
          };
        }
        {
          name = "fzf.fish";
          src = pkgs.fetchFromGitHub {
            owner = "PatrickF1";
            repo = "fzf.fish";
            rev = "6a6136998879dcc1f29a405dfdd6b92c5f229c39"; # was "main", pinned to the commit the hash below was taken from
            sha256 = "sha256-ql8UncXGwOIpyC49w1bCRfynRB02u7s1a1rOWTfKcTk=";
          };
        }
        {
          name = "done";
          src = pkgs.fetchFromGitHub {
            owner = "franciscolourenco";
            repo = "done";
            rev = "b86292a52a2b8f646ef8d25daa3cc01ccab60b62"; # was "master", pinned to the commit the hash below was taken from
            sha256 = "sha256-Tr22ktv2tQdtV153xm2vHnll8G26abSyXD5IokMjAj0=";
          };
        }
      ];
      preferAbbrs = true;
    };
    navi = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      settings = {
        cheats = {
          paths = [ ];
        };
        style = { };
        shell = {
          command = "zsh";
          finder_command = "zsh";
        };
        finder = {
          command = "fzf";
        };
      };
    };
    nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--delete-older-than 7d";
      };
      flake = "${config.home.homeDirectory}/.config/nixos";
    };
    nix-search-tv = {
      enable = true;
      settings = {
        indexes = [
          "nixpkgs"
          "nixos"
          "home-manager"
          "nur"
          "noogle"
        ];
        enable_waiting_message = true;
      };
    };
    nix-your-shell = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
    obs-studio = { };
    password-store = { };
    prismnix = {
      enable = true;
      package = pkgs.prismlauncher;
      instances = {
        peakmc = {
          config = {
            memory = {
              max = 8192;
              min = 1024;
            };
            name = "PeakMC";
            window = {
              hide-launcher-on-open = true;
              launch-maximized = true;
              quit-launcher-on-close = false;
            };
          };
          minecraft = {
            enable = true;
            allowed-symlinks = {
              enable = true;
            };
            version = "1.20.1";
            mod-loader = {
              enable = true;
              loader = "fabric";
            };
            shader-loader = {
              enable = true;
              loader = "iris";
            };
            mods = {
              fabric-api.enable = true;
            };
            packages = with pkgs; [
              # Resource Packs
              #prismnix."(unofficial)-mandalas-gui-dark-mode-mod-compatibility"
              # Mods
              prismnix."3dskinlayers"
              prismnix.accessories
              prismnix.accessories-tc-layer
              prismnix.addonslib
              prismnix.advancement-plaques
              prismnix.amendments
              prismnix.appleskin
              prismnix.architectury-api
              prismnix.artifacts
              prismnix.athena-ctm
              prismnix.azurelib
              prismnix.azurelib-armor
              prismnix.balm
              prismnix.bclib
              prismnix.beautify-refabricated
              prismnix.bellsandwhistles
              prismnix.betterend
              (prismnix.mkModrinthPkg {
                name = "better-f3";
                id = "8shC1gFX";
                type = "mod";
                version = {
                  id = "7WkFnw9F";
                  file = "BetterF3-7.0.2-Fabric-1.20.1.jar";
                  hash = "sha256-ySgrNxxh+gTzKcxXcZseIh1lwFenDcuT0dK0MBaP2kY=";
                };
              })
              prismnix.betternether
              prismnix.biomes-o-plenty
              prismnix.blockus
              prismnix.botania
              prismnix.botarium
              prismnix.brewin-and-chewin-fabric
              prismnix.cameraoverhaul
              prismnix.casualness-delight
              prismnix.cc-androids
              prismnix.cc-tweaked
              prismnix.charm-forked
              prismnix.chipped
              prismnix.chunky
              prismnix.cinderscapes
              prismnix.cloth-config
              prismnix.clumps
              prismnix.comforts
              prismnix.controlling
              prismnix.corgilib
              prismnix.corn-delight-fabric
              prismnix.craftpresence
              prismnix.crate-delight
              prismnix.createaddition
              prismnix.create-deco
              prismnix.create-fabric
              prismnix.create-food
              prismnix.creativecore
              prismnix.cultural-creators
              prismnix.cultural-delights-fabric
              prismnix.delightful-creators
              prismnix.do-api
              prismnix.dusty-decorations
              prismnix.dynamic-fps
              prismnix.ebe
              prismnix.emi
              prismnix.emiffect
              prismnix.emi-enchanting
              prismnix.emi-ores
              prismnix."emi-professions-(emip)"
              prismnix.ends-delight
              #(prismnix.mkModrinthPkg{
              #  name = "entity-culling";
              #  id = "MwYnBlwK";
              #  type = "mod";
              #  version = {
              #    id = "infkTCSN";
              #    file = "entityculling-fabric-1.10.5-mc1.20.1.jar";
              #    hash = "sha256-y03rKoI8g6+Y/MBukoB5E7SC3lSYHRZXopiC3B/UZlw=";
              #  };
              #})
              prismnix.entitytexturefeatures
              prismnix.entity-model-features
              prismnix.esf
              prismnix.expanded-delight
              prismnix.extra-mod-integrations
              prismnix.extshape
              prismnix.extshape_blockus
              prismnix.fabric-language-kotlin
              prismnix.farmers-delight-refabricated
              prismnix.farmers-knives
              prismnix.ferrite-core
              prismnix.frights-delight
              #(prismnix.mkModrinthPkg{
              #  name = "fusion";
              #  id = "p19vrgc2";
              #  type = "mod";
              #  version = {
              #      id = "5ezihlcf";
              #      file = "fusion-1.3.15a-fabric-mc1.20.1.jar";
              #      hash = "sha256-PXLIoDCw3AZJYzhrL93y6MsGNoSWIC3OGN90lE9LVuI=";
              #    };
              #})
              prismnix.geckolib
              prismnix.glitchcore
              prismnix.handcrafted
              prismnix.hearths
              prismnix.hephaestus
              prismnix.hephaestus-expansion
              prismnix.hephaestusplus
              prismnix.iceberg
              prismnix.immediatelyfast
              prismnix.immersive-aircraft
              prismnix.incendium
              prismnix.indium
              prismnix.jade
              prismnix.jade-addons-fabric
              prismnix.keybindsgaloreplus
              prismnix.kleeslabs
              prismnix.legendary-tooltips
              prismnix.lets-do-addon-compat
              prismnix.lets-do-addon-corn-expansion
              prismnix.lets-do-addon-fluids
              prismnix.lets-do-addon-structures
              prismnix.lets-do-addon-questing-items
              prismnix.lets-do-bakery
              prismnix.lets-do-bakery-farmcharm-compat
              prismnix.lets-do-beachparty
              prismnix.lets-do-brewery
              prismnix.lets-do-brewery-farmcharm-compat
              prismnix.lets-do-candlelight
              prismnix.lets-do-candlelight-farmcharm-compat
              prismnix.lets-do-emi-compat
              prismnix.lets-do-herbalbrews
              prismnix.lets-do-farm-charm
              prismnix.lets-do-lilis-lucky-lures
              prismnix.lets-do-meadow
              prismnix.lets-do-meadow-sawmill-compat
              prismnix.lets-do-nethervinery
              prismnix.lets-do-vinery
              prismnix.libipn
              prismnix.lithium
              prismnix.lithostitched
              prismnix.macaws-betters
              prismnix.macaws-bridges
              prismnix.macaws-biomes-o-plenty
              prismnix.macaws-doors
              prismnix.macaws-fences-and-walls
              prismnix.macaws-furniture
              prismnix.macaws-holidays
              prismnix.macaws-lights-and-lamps
              prismnix.macaws-paintings
              prismnix.macaws-paths-and-pavings
              prismnix.macaws-regions-unexplored
              prismnix.macaws-roofs
              prismnix.macaws-stairs
              prismnix.macaws-trapdoors
              prismnix.macaws-windows
              prismnix.modernfix
              prismnix.modmenu
              prismnix.moonlight
              prismnix.moremcmeta
              prismnix.moremcmeta-emissive
              prismnix.more-delight
              prismnix.nethers-delight-refabricated
              prismnix.nets
              prismnix.no-chat-reports
              prismnix.nuit
              prismnix.oceans-delight
              prismnix.owo-lib
              #prismnix.particular
              prismnix.patchouli
              prismnix.pineapple-delight
              prismnix.platform
              prismnix.plethora-peripherals
              prismnix.polytone
              prismnix.prism-lib
              prismnix.puzzles-lib
              prismnix.rechiseled
              prismnix.rechiseled-create
              prismnix.reeses-sodium-options
              prismnix.reframed
              prismnix.regions-unexplored
              prismnix.repurposed-structures-fabric
              prismnix.resourceful-config
              prismnix.resourceful-lib
              prismnix.respite-creators-fabric
              prismnix.rrls
              prismnix.searchables
              prismnix.slice-and-dice
              prismnix.small-ships
              prismnix.sodium
              prismnix.sodium-dynamic-lights
              prismnix.sodium-extra
              prismnix.sound-physics-remastered
              prismnix.storage-delight
              prismnix.supermartijn642s-core-lib
              prismnix.supermartijn642s-config-lib
              prismnix.supplementaries
              prismnix.supplementaries-squared
              prismnix.tempad
              prismnix.terrablender
              prismnix.terralith
              prismnix.things
              prismnix.tiny-item-animations
              prismnix.toms-peripherals
              prismnix.travelersbackpack
              prismnix.ubes-delight
              prismnix.unilib
              prismnix.vanillabackport
              prismnix.visuality
              prismnix.waystones
              prismnix.wormhole
              prismnix.yacl
              prismnix.yungs-api
              prismnix.yungs-better-desert-temples
              prismnix.yungs-better-dungeons
              prismnix.yungs-better-jungle-temples
              prismnix.yungs-better-mineshafts
              prismnix.yungs-better-nether-fortresses
              prismnix.yungs-better-ocean-monuments
              prismnix.yungs-better-strongholds
              prismnix.yungs-better-witch-huts
              prismnix.yungs-bridges
              prismnix.yungs-cave-biomes
              prismnix.yungs-extras
              prismnix.yungs-menu-tweaks
              prismnix.zoomify
              # Shaders
              prismnix.complementary-reimagined
            ];
          };
        };
      };
    };
    obsidian = {
      enable = true;
      cli.enable = true;
      defaultSettings = {
        corePlugins = {
          backlink = {
            enable = true;
          };
          bases = { };
          bookmarks = { };
          canvas = { };
          command-palette = { };
          daily-notes = { };
          file-explorer = { };
          file-recovery = { };
          graph = { };
          note-composer = { };
          outgoing-link = { };
          outline = { };
          page-preview = { };
          properties = { };
          switcher = { };
          global-search = { };
          tag-pane = { };
          templates = { };
          word-count = { };
        };
        themes = { };
      };
      vaults = { };
    };
    qalculate = {
      enable = true;
      package = pkgs.qalculate-qt;
      settings = { };
    };
    rclone = {
      enable = true;
      remotes = { };
    };
    retroarch = {
      enable = true;
      cores = {
        atari800 = {
          enable = true;
          package = pkgs.libretro.atari800;
        };
        beetle-lynx = {
          enable = true;
          package = pkgs.libretro.beetle-lynx;
        };
        beetle-psx-hw = {
          enable = true;
          package = pkgs.libretro.beetle-psx-hw;
        };
        beetle-saturn = {
          enable = true;
          package = pkgs.libretro.beetle-saturn;
        };
        beetle-vb = {
          enable = true;
          package = pkgs.libretro.beetle-vb;
        };
        bsnes = {
          enable = true;
          package = pkgs.libretro.bsnes;
        };
        dolphin = {
          enable = true;
          package = pkgs.libretro.dolphin;
        };
        dosbox-pure = {
          enable = true;
          package = pkgs.libretro.dosbox-pure;
        };
        freeintv = {
          enable = true;
          package = pkgs.libretro.freeintv;
        };
        flycast = {
          enable = true;
          package = pkgs.libretro.flycast;
        };
        genesis-plus-gx = {
          enable = true;
          package = pkgs.libretro.genesis-plus-gx;
        };
        mame = {
          enable = true;
          package = pkgs.libretro.mame;
        };
        melondsds = {
          enable = true;
          package = pkgs.libretro.melondsds;
        };
        mgba = {
          enable = true;
          package = pkgs.libretro.mgba;
        };
        mupen64plus = {
          enable = true;
          package = pkgs.libretro.mupen64plus;
        };
        nestopia = {
          enable = true;
          package = pkgs.libretro.nestopia;
        };
        pcsx2 = {
          enable = true;
          package = pkgs.libretro.pcsx2;
        };
        picodrive = {
          enable = true;
          package = pkgs.libretro.picodrive;
        };
        ppsspp = {
          enable = true;
          package = pkgs.libretro.ppsspp;
        };
        puae = {
          enable = true;
          package = pkgs.libretro.puae;
        };
        snes9x = {
          enable = true;
          package = pkgs.libretro.snes9x;
        };
        vice-x64sc = {
          enable = true;
          package = pkgs.libretro.vice-x64sc;
        };
        vice-x128 = {
          enable = true;
          package = pkgs.libretro.vice-x128;
        };
      };
      settings = {
        savestate_auto_save = "true";
        savestate_auto_load = "true";
        history_list_enable = "true";
        rgui_show_start_screen = "false";
        xmb_theme = "5";
        show_hidden_file = "true";
        config_save_on_exit = "true";
        input_driver = "wayland";
        input_joypad_driver = "udev";
        video_driver = "vulkan";
        audio_driver = "pipewire";
        menu_driver = "xmb";
        suspend_screensaver_enable = "true";
        fps_show = "false";
        memory_show = "false";
        video_fullscreen = "true";
        video_refresh_rate = "60";
        video_window_show_decorations = "true";
        video_vsync = "true";
        video_threaded = "true";
        video_smooth = "true";
        video_shader_dir = "${pkgs.libretro-shaders-slang}/share/libretro/shaders/shaders_slang";
        libretro_info_path = "${pkgs.libretro-core-info}/share/retroarch/cores/";
        assets_directory = "/data/Games/RetroArch/assets";
        dynamic_wallpapers_directory = "/data/Games/RetroArch/assets/wallpapers";
        video_shader_enable = "true";
        video_font_enable = "true";
        audio_enable = "true";
        audio_enable_menu = "true";
        audio_enable_menu_ok = "true";
        audio_enable_menu_cancel = "true";
        audio_enable_menu_notice = "true";
        audio_enable_menu_bgm = "true";
        audio_sync = "true";
        microphone_enable = "false";
        input_overlay_enable = "true";
        menu_show_online_updater = "true";
        menu_show_core_updater = "true";
        menu_mouse_enable = "true";
        menu_pointer_enable = "true";
        menu_timedate_enable = "true";
        menu_battery_level_enable = "true";
        menu_core_enable = "true";
        menu_thumbnails = "4";
        menu_left_thumbnails = "3";
        menu_navigation_wraparound_enable = "true";
        camera_allow = "false";
        location_allow = "false";
        netplay_nickname = "sametaor";
        netplay_mode = "true";
        cheevos_enable = "true";
        cheevos_username = "sametaor";
        cheevos_visibility_account = "false";
        cheevos_hardcore_mode_enable = "false";
        cheevos_visibility_unlock = "true";
        cheevos_unlock_sound_enable = "true";
        cheevos_auto_screenshot = "true";
        cheevos_visibility_mastery = "true";
        cheevos_badges_enable = "true";
        cheevos_challenge_indicators = "true";
        cheevos_visibility_lboard_start = "true";
        cheevos_visibility_lboard_submit = "true";
        cheevos_visibility_lboard_trackers = "true";
        cheevos_richpresence_enable = "true";
        cheevos_start_active = "true";
        cheevos_test_unofficial = "true";
        rewind_enable = "true";
        pause_on_disconnect = "true";
        video_gpu_record = "true";
        video_gpu_screenshot = "true";
        video_shader_watch_files = "true";
        savestate_auto_index = "true";
        gamemode_enable = "true";
        vulkan_gpu_index = "1";
      };
    };
    ripgrep = {
      enable = true;
      arguments = [ ];
    };
    ripgrep-all = {
      enable = true;
    };
  };
  services = {
    kdeconnect = {
      enable = true;
      indicator = true;
    };
    ludusavi = {
      enable = true;
      backupNotification = true;
      frequency = "daily";
    };
    fluidsynth = {
      enable = true;
      soundFont = "${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
      soundService = "pipewire-pulse";
    };
    gpg-agent = {
      enable = true;
      pinentry.package = pkgs.pinentry-qt; # HM sets no pinentry by default; the system module used to provide one
      enableBashIntegration = true;
      enableExtraSocket = true;
      enableFishIntegration = true;
      enableSshSupport = true;
      enableZshIntegration = true;
    };
    hyprpolkitagent.enable = true;
    udiskie = {
      enable = true;
      settings = {
        program_options = {
          file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
        };
      };
    };
    cliphist = {
      enable = true;
      systemdTargets = [ config.wayland.systemd.target ];
      extraOptions = [
        "-max-dedupe-search"
        "10"
        "-max-items"
        "500"
      ];
      allowImages = true;
    };
    hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "dms ipc call lock lock";
          before_sleep_cmd = "loginctl lock-session";
          ignore_dbus_inhibit = false;
          after_sleep_cmd = ''sh -c 'if [ "$XDG_CURRENT_DESKTOP" = "Hyprland" ]; then hyprctl dispatch "hl.dsp.dpms({ action = \"enable\" })"; else mmsg -d enable_monitor; fi' '';
        };
        listener = [
          {
            timeout = 150;
            on-timeout = "brightnessctl -s set 10";
            on-resume = "brightnessctl -r";
          }
          {
            timeout = 900;
            on-timeout = "dms ipc call lock lock";
          }
          {
            timeout = 1800;
            on-timeout = "loginctl lock-session";
          }
        ];
      };
    };
    mpd = {
      enable = true;
      musicDirectory = "/home/sametaor/Music";
      network.startWhenNeeded = true;
      extraConfig = ''
        bind_to_address "/tmp/mpd_socket"
        audio_output {
            type "pipewire"
            name "My PipeWire Output"
        }
        audio_output {
            type "fifo"
            name "mpd_fifo"
            path "/tmp/mpd.fifo"
            format "48000:16:2"
        }
      '';
    };
    mpd-mpris = {
      enable = true;
    };
    pipewire = {
      enable = true;
      wireplumber.enable = true;
    };
    playerctld.enable = true;
    podman = {
      enable = true;
    };
    poweralertd.enable = true;
    tldr-update.enable = true;
    wl-clip-persist = {
      enable = true;
    };
    wluma = {
      enable = true;
      settings = { };
    };
    network-manager-applet.enable = true;
    notify-osd.enable = true;
    mpd-discord-rpc = {
      enable = true;
      settings = {
        format = {
          details = "$title";
          state = "$album";
          timestamp = "both";
          large_text = "$artist";
          small_text = "I use rmpc + mpd btw";
          display_type = "state";
          button1_text = "";
          button1_link = "";
          button2_text = "";
          button2_link = "";
        };
      };
    };
    hyprlauncher.enable = true;
    mpris-proxy.enable = true;
    easyeffects = {
      enable = true;
      extraPresets = {
        "Bass Enhancing + Perfect EQ - Low Latency" = {
          output = {
            blocklist = [ ];

            "convolver#0" = {
              autogain = false;
              bypass = false;
              dry = -100.0;
              input-gain = 0.0;
              ir-width = 100;
              kernel-name = "Razor Surround ((48k Z-Edition)) 2.Stereo +20 bass Low Latency";
              output-gain = 0.0;
              sofa = {
                azimuth = 0.0;
                elevation = 0.0;
                radius = 1.0;
              };
              wet = 0.0;
            };

            "equalizer#0" = {
              balance = 0.0;
              bypass = false;
              input-gain = 0.0;
              left = {
                band0 = {
                  frequency = 32.0;
                  gain = 4.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band1 = {
                  frequency = 64.0;
                  gain = 2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band2 = {
                  frequency = 125.0;
                  gain = 1.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band3 = {
                  frequency = 250.0;
                  gain = 0.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band4 = {
                  frequency = 500.0;
                  gain = -1.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band5 = {
                  frequency = 1000.0;
                  gain = -2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band6 = {
                  frequency = 2000.0;
                  gain = 0.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372449;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band7 = {
                  frequency = 4000.0;
                  gain = 2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372449;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band8 = {
                  frequency = 8000.0;
                  gain = 3.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band9 = {
                  frequency = 16000.0;
                  gain = 3.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
              };
              mode = "IIR";
              num-bands = 10;
              output-gain = 0.0;
              pitch-left = 0.0;
              pitch-right = 0.0;
              right = {
                band0 = {
                  frequency = 32.0;
                  gain = 4.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band1 = {
                  frequency = 64.0;
                  gain = 2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band2 = {
                  frequency = 125.0;
                  gain = 1.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band3 = {
                  frequency = 250.0;
                  gain = 0.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band4 = {
                  frequency = 500.0;
                  gain = -1.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band5 = {
                  frequency = 1000.0;
                  gain = -2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band6 = {
                  frequency = 2000.0;
                  gain = 0.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372449;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band7 = {
                  frequency = 4000.0;
                  gain = 2.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372449;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band8 = {
                  frequency = 8000.0;
                  gain = 3.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.5047602375372453;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
                band9 = {
                  frequency = 16000.0;
                  gain = 3.0;
                  mode = "RLC (BT)";
                  mute = false;
                  q = 1.504760237537245;
                  slope = "x1";
                  solo = false;
                  type = "Bell";
                  width = 4.0;
                };
              };
              split-channels = false;
            };

            "limiter#0" = {
              alr = false;
              alr-attack = 5.0;
              alr-knee = 0.0;
              alr-knee-smooth = -5.0;
              alr-release = 50.0;
              attack = 5.0;
              bypass = false;
              dithering = "None";
              gain-boost = true;
              input-gain = 0.0;
              input-to-link = 0.0;
              input-to-sidechain = 0.0;
              link-to-input = 0.0;
              link-to-sidechain = 0.0;
              lookahead = 5.0;
              mode = "Herm Thin";
              output-gain = 0.0;
              oversampling = "None";
              release = 5.0;
              sidechain-preamp = 0.0;
              sidechain-to-input = 0.0;
              sidechain-to-link = 0.0;
              sidechain-type = "Internal";
              stereo-link = 100.0;
              threshold = 0.0;
            };

            plugins_order = [
              "equalizer#0"
              "convolver#0"
              "limiter#0"
            ];
          };
        };
      };
      preset = "Bass Enhancing + Perfect EQ - Low Latency";
    };
  };
  systemd.user = {
    paths.retroarch-dotart-patch = {
      Unit.Description = "Watch RetroArch Dot-Art assets for Online Updater changes";
      Path.PathModified = "/data/Games/RetroArch/assets/xmb/dot-art/png";
      Install.WantedBy = [ "default.target" ];
    };

    services.retroarch-dotart-patch = {
      Unit.Description = "Re-apply Dot-Art community expansions over RetroArch assets";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.bash}/bin/bash -c 'sleep 3 && [ -d /data/Games/RetroArch/dot-art-overlay ] && cp -rf /data/Games/RetroArch/dot-art-overlay/* /data/Games/RetroArch/assets/'";
      };
    };
  };
}
