# Baseline Mono, my terminal font: our own cut of Iosevka (iosevka.nix), without the characters that
# are emoji by default, which belong to the emoji font, and with the symbols of Noto Sans Symbols and
# Noto Sans Symbols 2 that Iosevka lacks.
#
# The merge is a build of its own, since it takes seconds and Iosevka takes minutes.
{
  lib,
  iosevka,
  nodejs,
  noto-fonts,
  python3,
  runCommand,
  unicode-character-database,
}:

lib.makeOverridable
  (
    {
      # The font as Iosevka builds it.
      cut,
      # Whether to add the symbols. They are as wide as Noto drew them, which a terminal copes with.
      # Elsewhere they would run into the next letter.
      symbols,
    }:
    runCommand "${cut.pname}-merged-${cut.version}"
      {
        nativeBuildInputs = [ (python3.withPackages (ps: [ ps.fonttools ])) ];
        passthru = { inherit cut; };
        meta = {
          description = "Philip Taron's own cut of Iosevka";
          inherit (cut.meta) license platforms;
        };
      }
      ''
        fonts=$out/share/fonts/truetype
        mkdir -p $fonts
        for font in ${cut}/share/fonts/truetype/*.ttf; do
          python3 -P ${./merge.py} ${unicode-character-database}/share/unicode \
            $font $fonts/''${font##*/} ${
              lib.optionalString symbols (
                lib.concatMapStringsSep " " (name: "${noto-fonts}/share/fonts/noto/${name}") [
                  "NotoSansSymbols2-Regular.otf"
                  "NotoSansSymbols.ttf"
                ]
              )
            }
        done
      ''
  )
  {
    cut = import ./iosevka.nix { inherit iosevka nodejs; };
    symbols = true;
  }
