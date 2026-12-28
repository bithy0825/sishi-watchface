#!/usr/bin/env python3
"""Generate a Garmin BMFont atlas from the unified LXGW seal font."""
import math
import sys
from pathlib import Path

from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT_PATH = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets" / "lxgw-seal" / "LXGWSeal-Regular.ttf"
FONT_SIZE = 28
STROKE_WIDTH = 0
ATLAS_SIZE = 256
TERMS = "冬至小寒大寒立春雨水驚蟄春分清明穀雨立夏小滿芒種夏至小暑大暑立秋處暑白露秋分寒露霜降立冬小雪大雪"
TEXT = TERMS + "明夕甲乙丙丁戊己庚辛壬癸子丑寅卯辰巳午未申酉戌亥"


def main() -> None:
    if not FONT_PATH.is_file():
        raise SystemExit(f"Font not found: {FONT_PATH}")
    source = TTFont(FONT_PATH)
    cmap = source.getBestCmap()
    missing = sorted({char for char in TEXT if ord(char) not in cmap})
    if missing:
        raise SystemExit(f"Missing glyphs: {''.join(missing)}")

    font = ImageFont.truetype(str(FONT_PATH), FONT_SIZE)
    chars = list(dict.fromkeys(TEXT))
    metrics = {}
    for char in chars:
        box = font.getbbox(char, stroke_width=STROKE_WIDTH)
        metrics[char] = {
            "box": box,
            "width": box[2] - box[0],
            "height": box[3] - box[1],
            "advance": math.ceil(font.getlength(char)),
        }

    line_height = max(item["height"] for item in metrics.values()) + 2
    cell_width = max(item["width"] for item in metrics.values()) + 2
    cell_height = max(item["height"] for item in metrics.values()) + 2
    columns = ATLAS_SIZE // cell_width
    rows_needed = math.ceil(len(chars) / columns)
    if rows_needed * cell_height > ATLAS_SIZE:
        raise SystemExit("Glyph atlas is too small")

    atlas = Image.new("L", (ATLAS_SIZE, ATLAS_SIZE), 0)
    output = ROOT / "resources" / "fonts"
    output.mkdir(parents=True, exist_ok=True)
    atlas_path = output / "seal_font.png"
    lines = [
        f'info face="LXGWSeal" size={-FONT_SIZE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0 outline=0',
        f"common lineHeight={line_height} base={line_height} scaleW={ATLAS_SIZE} scaleH={ATLAS_SIZE} pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0",
        'page id=0 file="seal_font.png"',
        f"chars count={len(chars)}",
    ]

    for index, char in enumerate(chars):
        item = metrics[char]
        box = item["box"]
        glyph = Image.new("L", (item["width"], item["height"]), 0)
        draw = ImageDraw.Draw(glyph)
        draw.text(
            (-box[0], -box[1]),
            char,
            font=font,
            fill=255,
            stroke_width=STROKE_WIDTH,
            stroke_fill=255,
        )
        column = index % columns
        row = index // columns
        x = column * cell_width + 1
        y = row * cell_height + 1
        atlas.paste(glyph, (x, y))
        lines.append(
            f'char id={ord(char)} x={x} y={y} width={item["width"]} height={item["height"]} '
            f'xoffset=0 yoffset={(line_height - item["height"]) // 2} xadvance={item["width"] + 2} page=0 chnl=15'
        )

    atlas.save(atlas_path, optimize=True)
    (output / "seal_font.fnt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Font: {FONT_PATH}")
    print(f"Glyphs: {len(chars)}, line height: {line_height}, atlas: {ATLAS_SIZE}x{ATLAS_SIZE}")
    print(f"Generated: {output / 'seal_font.fnt'} and {atlas_path}")


if __name__ == "__main__":
    main()
