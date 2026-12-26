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

[CHANGELOG.md](CHANGELOG.md) says what's different from Iosevka.

## Releases

A release is a tag, `v` and the `version` in `package.nix`.

## License

The [SIL Open Font License 1.1](LICENSE.md), like the fonts it's made from: Iosevka,
[Ioskeley Mono](https://github.com/ahatem/IoskeleyMono), where the choice of variants started, and
[Noto](https://github.com/notofonts/symbols).
