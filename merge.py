"""Leave emoji to the emoji font, and take in the symbols that a cut of Baseline Mono lacks.

merge.py UNICODE_DIR IN.ttf OUT.ttf [SYMBOLS]...

Characters that Unicode shows in color by default lose their glyphs, so that programs look for them
in another font and find the emoji font.

Each SYMBOLS font fills in what the fonts before it lack. Its glyphs keep their size, wider than a
cell or not, and advance by whole cells.
"""

import re
import sys
import unicodedata
from pathlib import Path

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont


def characters(path, *values):
    """The characters that a file of the Unicode Character Database gives one of the values."""
    found = set()
    for line in path.read_text(encoding="utf-8").splitlines():
        fields = [field.strip() for field in line.partition("#")[0].split(";")]
        if len(fields) > 1 and fields[1] in values:
            first, _, last = fields[0].partition("..")
            found.update(range(int(first, 16), int(last or first, 16) + 1))
    if not found:
        sys.exit(f"{path}: nothing is {' or '.join(values)}")
    return found


def remove(font, unwanted):
    for table in font["cmap"].tables:
        if table.format == 14:
            for selector, entries in table.uvsDict.items():
                table.uvsDict[selector] = [e for e in entries if e[0] not in unwanted]
        else:
            for char in unwanted & table.cmap.keys():
                del table.cmap[char]


def add(font, symbols, unwanted, wide):
    if symbols["head"].unitsPerEm != font["head"].unitsPerEm:
        sys.exit("the fonts have different units per em")
    if "fvar" in symbols:
        symbols = instantiateVariableFont(symbols, {"wght": font["OS/2"].usWeightClass})

    present = font.getBestCmap()
    cell = font["hmtx"][present[ord("0")]][0]
    glyphs = symbols.getGlyphSet()
    added = {}
    for char, source in symbols.getBestCmap().items():
        # Marks need anchors to sit on a letter, and controls and spaces have nothing to draw.
        if char in present or char in unwanted or unicodedata.category(chr(char))[0] in "CMZ":
            continue

        bounds = BoundsPen(glyphs)
        glyphs[source].draw(bounds)
        if bounds.bounds is None:
            continue
        left, _, right, _ = bounds.bounds
        advance = 2 * cell if char in wide else cell
        # Center what fits. What doesn't starts at the left, for the terminal to shrink or to let run
        # into a blank cell.
        shift = round((advance - left - right) / 2) if right - left <= advance else 0

        outline = DecomposingRecordingPen(glyphs)
        glyphs[source].draw(outline)
        pen = TTGlyphPen(None)
        # PostScript outlines are cubic and run the other way around.
        target = Cu2QuPen(pen, max_err=1, reverse_direction=True) if "glyf" not in symbols else pen
        outline.replay(TransformPen(target, (1, 0, 0, 1, shift, 0)))

        name = f"symbol.u{char:04X}"
        glyph = pen.glyph()
        font["glyf"][name] = glyph
        glyph.recalcBounds(font["glyf"])
        font["hmtx"][name] = (advance, glyph.xMin)
        added[char] = name

    for table in font["cmap"].tables:
        if table.format == 12:
            table.cmap.update(added)
        elif table.format == 4:
            table.cmap.update({c: n for c, n in added.items() if c <= 0xFFFF})
    return len(added)


def main(unicode, source, destination, *symbols):
    unicode = Path(unicode)
    emoji = characters(unicode / "emoji/emoji-data.txt", "Emoji_Presentation")
    wide = characters(unicode / "EastAsianWidth.txt", "W", "F")

    # FreeType places a glyph by its stored bounds, which fontTools would round differently.
    font = TTFont(source, recalcBBoxes=False, recalcTimestamp=False)
    before = len(font.getBestCmap())
    remove(font, emoji)
    print(f"{Path(destination).name}: {before - len(font.getBestCmap())} emoji removed", end="")
    for path in symbols:
        print(f", {add(font, TTFont(path), emoji, wide)} added from {Path(path).name}", end="")
    print()
    # What recalcBBoxes would have done, short of the glyphs' own bounds.
    font["maxp"].recalc(font)
    font["hhea"].recalc(font)
    font["OS/2"].recalcUnicodeRanges(font)
    font.save(destination)


main(*sys.argv[1:])
