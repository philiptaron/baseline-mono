# Baseline Mono

My monospace font, built from [Iosevka](https://github.com/be5invis/Iosevka) with Nix.
[The changelog](CHANGELOG.md) says what's different.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="specimen/dark.svg">
  <img src="specimen/light.svg" width="838" alt="Baseline Mono and Baseline Mono Text: their own @, w, W, www, fractions and Bluetooth rune, then the alphabet, digits, punctuation and ligatures in regular, bold and oblique, then more ligatures in a shell script, a merge conflict and a checklist">
</picture>
</p>

| Family | Package | For |
| --- | --- | --- |
| Baseline Mono | `baseline-mono` | terminals: 0.525 em wide, with Noto's symbols |
| Baseline Mono Text | `baseline-mono-text` | everywhere else: 0.6 em wide, with taller letters |

Both come in regular, bold, oblique and bold oblique. To build one into `result/share/fonts/truetype`:

```bash
nix build github:philiptaron/baseline-mono#baseline-mono
```

## License

[SIL Open Font License 1.1](LICENSE.md), like the fonts it's made from: Iosevka,
[Ioskeley Mono](https://github.com/ahatem/IoskeleyMono), where the choice of variants started, and
[Noto](https://github.com/notofonts/symbols).
