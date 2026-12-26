# Baseline Mono

My monospace font, built from [Iosevka](https://github.com/be5invis/Iosevka) with Nix. It comes in
two families, each in regular, bold, oblique and bold oblique:

| Family | Package | For |
| --- | --- | --- |
| Baseline Mono | `baseline-mono` | terminals: 0.525 em wide, with Noto's symbols |
| Baseline Mono Text | `baseline-mono-text` | everywhere else: 0.6 em wide, with taller letters |

```bash
nix build github:philiptaron/baseline-mono#baseline-mono
```

The fonts are in `result/share/fonts/truetype`.

Without Nix, download a zip of either family from the
[latest release](https://github.com/philiptaron/baseline-mono/releases/latest).

## What's different from Iosevka

- The vulgar fractions are as tall as the line, and there are new shapes for `@`, `w`, `W`, `www` and
  the Bluetooth rune (U+F294).
- Characters that are emoji by default, such as 🙂, have no glyph, so programs use the emoji font for
  them.
- Baseline Mono has the symbols of Noto Sans Symbols and Noto Sans Symbols 2 that Iosevka lacks. They
  can be wider than a cell, so the terminal has to fit them, as Ghostty does.

## Changing it

- `private-build-plans.toml` has Iosevka's build plans for the two families: widths, heights and the
  variant of each letter. Iosevka's [customizer](https://typeof.net/Iosevka/customizer) shows the
  variants. This build takes minutes.
- `merge.py` takes out the emoji and adds the symbols, and `package.nix` runs it. This takes seconds.
- `patches` has commits on top of the Iosevka release that nixpkgs builds. To change them, make a branch
  on that release's tag in a clone of Iosevka, `git am` the patches, commit or rebase there, and export
  them again:

  ```bash
  git -c format.signoff=false format-patch <tag> --no-numbered --zero-commit --no-signature \
    -o <this repository>/patches
  ```

## Releases

A release is a tag, `v` and the `version` in `package.nix`.
Pushing one has CI build the fonts and draft a
release with them attached. Write its notes, then publish it: after that, neither the tag nor the files
can change.

## License

The [SIL Open Font License 1.1](LICENSE.md), like the fonts it's made from: Iosevka,
[Ioskeley Mono](https://github.com/ahatem/IoskeleyMono), where the choice of variants started, and
[Noto](https://github.com/notofonts/symbols).
