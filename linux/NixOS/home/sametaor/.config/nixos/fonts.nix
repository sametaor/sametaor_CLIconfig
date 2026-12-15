# Fonts: Orbitron (normal), Sarpanch (Hindi), Iosevka SciFi stays the monospace font (built in configuration.nix),
# plus the two display fonts the bar / greeter / lock screen use for clocks.
# Import from configuration.nix:  imports = [ ./fonts.nix ];
# Put DS-DIGI.TTF and newyorkescapehalf.ttf (from dafont) in ./fonts next to this file, and `git add` them.
{ pkgs, ... }:
let
  displayFonts = pkgs.runCommand "samwave-display-fonts" { } ''
    mkdir -p $out/share/fonts/truetype
    for f in ${./fonts}/*; do
      case "$f" in
        *.ttf|*.TTF|*.otf|*.OTF) cp "$f" "$out/share/fonts/truetype/$(basename "$f" | tr 'A-Z' 'a-z')" ;;
      esac
    done
  '';
in
{
  # Quickshell loads the two display fonts from here by file name (lower-case)
  environment.etc."samwave/fonts".source = "${displayFonts}/share/fonts/truetype";

  fonts = {
    packages = [
      (pkgs.google-fonts.override {
        fonts = [
          "Orbitron"
          "Sarpanch"
        ];
      })
      displayFonts
    ];

    fontconfig = {
      defaultFonts = {
        sansSerif = [
          "Orbitron"
          "Sarpanch"
        ];
        serif = [
          "Orbitron"
          "Sarpanch"
        ];
        monospace = [
          "Iosevka SciFi Extended"
          "Symbols Nerd Font"
          "Sarpanch"
        ];
      };

      # Orbitron has no Devanagari: anything asking for it by name falls back to Sarpanch for Hindi
      localConf = ''
        <alias>
          <family>Orbitron</family>
          <accept><family>Sarpanch</family></accept>
        </alias>
        <alias>
          <family>DS-Digital</family>
          <accept><family>Sarpanch</family></accept>
        </alias>
      '';
    };
  };
}
