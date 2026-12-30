# Changelog

## Unreleased

- `++` is joined, not only `+++` and longer.
- `- [ ]` and `- [x]` in Markdown lists are drawn as checkboxes.
- The dots of the colon in `://` lean with the slashes.
- `#!` in front of a path is bolder, and its two characters are closer together.
- The seven characters of a merge conflict marker, such as `<<<<<<<`, become a solid banner.
- Three or more `x` or `X` in a row join into a zigzag, as in `XXX`. It has more turns than there are letters.
- The `@@` in diffs is joined by a line along the bottom, which runs on past it as a tail.
- The hash in a Nix store path, such as `/nix/store/cyzga394…-source`, is drawn at half the weight.
- `rm -rf` has hazard stripes under it.
- The feature `VVVV`, off by default, joins the letters of `-vvv` into a zigzag.

## 1.0.0 (2026-12-26)

The first release, built from Iosevka 34.9.2. It changes these things:

- Vulgar fractions are as tall as the line.
- `@`, `w`, `W`, `www` and the Bluetooth rune (U+F294) have new shapes.
- Characters that are emoji by default, such as 🙂, are left out. Your emoji font shows them instead.
- Baseline Mono adds 1,287 symbols from Noto Sans Symbols and Noto Sans Symbols 2. Some are wider than
  a cell, so your terminal has to make them fit, as Ghostty does. Baseline Mono Text doesn't have them.
