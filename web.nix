# A family of Baseline Mono as web fonts: WOFF2, and a stylesheet that names them.
{
  stdenvNoCC,
  woff2,
  font,
  family,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${font.pname}-web";
  inherit (font) version;

  inherit font family;

  nativeBuildInputs = [ woff2 ];

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;

  buildPhase = ''
    runHook preBuild
    install -m644 $font/share/fonts/truetype/*.ttf .
    for ttf in *.ttf; do
      name=''${ttf%.ttf}
      weight=400 style=normal
      case ''${name##*-} in
        Regular) ;;
        Bold) weight=700 ;;
        Oblique) style=oblique ;;
        BoldOblique) weight=700 style=oblique ;;
        *) echo "$ttf: neither regular, bold, oblique nor bold oblique" >&2; exit 1 ;;
      esac
      woff2_compress "$ttf"
      cat >> ${font.pname}.css <<EOF
    @font-face {
      font-family: "$family";
      font-weight: $weight;
      font-style: $style;
      font-display: swap;
      src: url("$name.woff2") format("woff2");
    }
    EOF
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm444 -t $out/share/fonts/woff2 *.woff2 *.css
    install -Dm444 -t $out/share/licenses/${finalAttrs.pname} $font/share/licenses/*/LICENSE.md
    runHook postInstall
  '';

  meta = font.meta // {
    description = "${font.meta.description}, as web fonts";
  };
})
