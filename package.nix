# Baseline Mono: our own cut of Iosevka, without the characters that are emoji by default, which belong
# to the emoji font, and with the symbols of Noto Sans Symbols and Noto Sans Symbols 2 that Iosevka
# lacks.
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
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./LICENSE.md
      ./merge.py
    ];
  };

  # The fonts as Iosevka builds them.
  cut =
    (iosevka.override {
      # nixpkgs builds Iosevka with the newest Node, now an alpha of 27, whose npm refuses the build's
      # `--targets`. Node only runs the build; the fonts don't refer to it.
      nodejs_latest = nodejs;
      set = "Baseline";
      privateBuildPlan = "${./private-build-plans.toml}";
    }).overrideAttrs
      (old: {
        # Commits on top of the tag of Iosevka's release. To change them, `git am` them there, then
        # `git -c format.signoff=false format-patch <tag> --no-numbered --zero-commit --no-signature`.
        postPatch = old.postPatch or "" + ''
          for patch in ${./patches}/*.patch; do
            patch -p1 < "$patch"
          done
        '';

        # The same dependencies as nixpkgs' build, which would otherwise be fetched again under this
        # package's name.
        inherit (iosevka) npmDeps;
      });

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
    for font in $cut/share/fonts/truetype/*.ttf; do
      python3 -P merge.py ${unicode-character-database}/share/unicode \
        "$font" "merged/''${font##*/}" "''${symbols[@]}"
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm444 -t $out/share/fonts/truetype merged/*.ttf
    install -Dm444 LICENSE.md $out/share/licenses/${finalAttrs.pname}/LICENSE.md
    runHook postInstall
  '';

  meta = {
    description = "Narrow monospace font for terminals, cut from Iosevka";
    homepage = "https://github.com/philiptaron/baseline-mono";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
