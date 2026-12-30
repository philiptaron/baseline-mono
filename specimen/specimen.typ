// The image in the README, as wide as GitHub shows one on a desktop: 838 pixels. To draw it again:
//
//   for theme in light dark; do
//     typst compile --ignore-system-fonts --input theme=$theme \
//       --font-path $(nix build --no-link --print-out-paths .#baseline-mono) \
//       --font-path $(nix build --no-link --print-out-paths .#baseline-mono-text) \
//       specimen/specimen.typ specimen/$theme.svg
//   done
#let dark = sys.inputs.at("theme", default: "light") == "dark"
#let (ink, muted, accent, line) = if dark {
  ("#f0f6fc", "#9198a1", "#4493f8", "#3d444d")
} else {
  ("#1f2328", "#59636e", "#0969da", "#d1d9e0")
}.map(rgb)

#set page(width: 838pt, height: auto, margin: (x: 0pt, y: 12pt), fill: none)
#set text(font: "Baseline Mono", fallback: false, fill: ink, size: 16pt)
#set par(leading: 0.6em, spacing: 0pt)

#let sample(family, use, size) = {
  set text(font: family, size: size)
  text(size: 30pt, weight: "bold", family)
  v(14pt)
  text(size: 18pt, fill: muted, use)
  v(24pt)
  [ABCDEFGHIJKLMNOPQRSTUVWXYZ \
    abcdefghijklmnopqrstuvwxyz \
    #text(weight: "bold")[0123456789 {}\[\]() &\$%\#!?] \
    #"-> => <= >= != == :: |> //" \
    #text(style: "oblique")[The quick brown fox jumps] \
    #text(weight: "bold", style: "oblique")[over 13 lazy dogs.]]
}

// The shapes that Iosevka doesn't have.
#block(width: 100%, {
  set text(size: 84pt, fill: accent, top-edge: "bounds", bottom-edge: "bounds")
  "@ w W www ½ ⅞ \u{F294}".split(" ").join(h(1fr))
})
#v(28pt)
#std.line(length: 100%, stroke: 1pt + line)
#v(28pt)
#grid(
  columns: 2,
  column-gutter: 1fr,
  sample("Baseline Mono", "for terminals", 25pt), sample("Baseline Mono Text", "for everywhere else", 25pt),
)
#v(28pt)
#std.line(length: 100%, stroke: 1pt + line)
#v(28pt)

// The ligatures, where you'd meet them.
#show raw: set text(font: "Baseline Mono", size: 17pt)
#show regex("(?m)^# .*$"): set text(fill: muted)
#let code(body) = raw(block: true, body)
#grid(
  columns: 2,
  column-gutter: 1fr,
  code("#!/usr/bin/env bash
# XXX: give up if the kelp runs out
for ((i = 0; i < 3; i++)); do
  curl -O https://kelp.highway/to/monte-verde && break
done

# Start again from the source.
rm -rf build
cp -r /nix/store/cyzga39408hs6pj4aipdhhrc0s9bd4fa-src build"),
  code("@@ -3,1 +3,5 @@ [metric]
<<<<<<< HEAD
xHeight = 518
=======
xHeight = 530
>>>>>>> taller-letters

- [x] Make the letters taller
- [ ] Settle the conflict"),
)
