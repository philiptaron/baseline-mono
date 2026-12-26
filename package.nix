# Baseline Mono: our own cut of Iosevka (iosevka.nix), without the characters that are emoji by default,
# which belong to the emoji font, and with the symbols of Noto Sans Symbols and Noto Sans Symbols 2 that
# Iosevka lacks.
#
# The merge is a build of its own, since it takes seconds and Iosevka takes minutes.
{
  lib,
  stdenvNoCC,
  iosevka,
  nodejs,
  noto-fonts,
  python3,
  unicode-character-database,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "baseline-mono";
  inherit (finalAttrs.src) version;

  # The fonts as Iosevka builds them.
  src = import ./iosevka.nix { inherit iosevka nodejs; };
  dontUnpack = true;

  # The fonts to take symbols from. They stay as wide as Noto drew them, which a terminal copes with.
  # Elsewhere they would run into the next letter.
  symbols = map (name: "${noto-fonts}/share/fonts/noto/${name}") [
    "NotoSansSymbols2-Regular.otf"
    "NotoSansSymbols.ttf"
  ];

  nativeBuildInputs = [ (python3.withPackages (ps: [ ps.fonttools ])) ];

  strictDeps = true;
  __structuredAttrs = true;

  buildPhase = ''
    runHook preBuild
    mkdir merged
    for font in $src/share/fonts/truetype/*.ttf; do
      python3 -P ${./merge.py} ${unicode-character-database}/share/unicode \
        "$font" "merged/''${font##*/}" "''${symbols[@]}"
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm444 -t $out/share/fonts/truetype merged/*.ttf
    install -Dm444 -t $out/share/licenses/${finalAttrs.pname} ${./LICENSE.md}
    runHook postInstall
  '';

  meta = {
    description = "Narrow monospace font for terminals, cut from Iosevka";
    homepage = "https://github.com/philiptaron/baseline-mono";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
