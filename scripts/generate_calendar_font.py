#!/usr/bin/env python3
"""Build the Song-ke face's small BMFonts and brush stamp offline."""
import subprocess
from io import BytesIO
from pathlib import Path
from typing import cast

from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._c_m_a_p import table__c_m_a_p
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / 'assets'
FONTS = ROOT / 'resources/fonts'
SCALE = 4
DIGITS = '0123456789'
CALENDAR = '年月日周一二三四五六七八九十初廿閏正冬臘新春上元龍抬頭花朝巳寒食清明端午夕中秋重陽下除'


def lining_figures():
    # The source defaults to old-style figures. Use the lining alternates even
    # on hosts where Pillow has no OpenType layout engine.
    font = TTFont(ASSETS / 'baskervville/Baskervville.ttf')
    for table in cast(table__c_m_a_p, font['cmap']).tables:
        if table.isUnicode():
            for char in DIGITS:
                table.cmap[ord(char)] = font.getBestCmap()[ord(char)].split('.')[0] + '.lf'
    data = BytesIO()
    font.save(data)
    return data.getvalue()


def render_svg(name):
    js = """
    const { Resvg } = require('./tools/render/node_modules/@resvg/resvg-js');
    const svg = require('fs').readFileSync(process.argv[1]);
    const image = new Resvg(svg, {fitTo: {mode:'zoom', value:Number(process.argv[2])}});
    process.stdout.write(image.render().asPng());
    """
    result = subprocess.check_output(['node', '-e', js, ASSETS / 'song-ke' / name, str(SCALE)], cwd=ROOT)
    image = Image.open(BytesIO(result))
    return image.resize((image.width // SCALE, image.height // SCALE), Image.Resampling.LANCZOS)


class Atlas:
    def __init__(self, name, height, width=256):
        self.name, self.height = name, height
        self.sheet = Image.new('L', (width, 512))
        self.x, self.y, self.row = 1, 1, 0
        self.records = {}

    def add(self, char, image, advance, offset=None):
        if self.x + image.width >= self.sheet.width:
            self.x, self.y, self.row = 1, self.y + self.row + 2, 0
        assert self.y + image.height < self.sheet.height and char not in self.records
        self.sheet.paste(image, (self.x, self.y))
        if offset is None:
            offset = (self.height - image.height) // 2
        self.records[char] = (
            f'char id={ord(char)} x={self.x} y={self.y} width={image.width} height={image.height} '
            f'xoffset={(advance - image.width) // 2} yoffset={offset} xadvance={advance} page=0 chnl=15'
        )
        self.row = max(self.row, image.height)
        self.x += image.width + 2

    def text(self, source, chars, size, weight, advance=None):
        font = ImageFont.truetype(BytesIO(source), size * SCALE)
        font.set_variation_by_axes([weight])
        cmap = TTFont(BytesIO(source)).getBestCmap()
        for char in dict.fromkeys(chars):
            assert ord(char) in cmap, char
            mask = Image.new('L', (size * SCALE * 2, size * SCALE * 2))
            ImageDraw.Draw(mask).text((size * SCALE, size * SCALE), char, font=font, fill=255, anchor='mm')
            if char == ' ':
                self.add(char, Image.new('L', (1, 1)), 4)
                continue
            ink = mask.crop(mask.getbbox())
            width, height = max(1, round(ink.width / SCALE)), max(1, round(ink.height / SCALE))
            if self.name == 'clock':
                width, height = (30 if char == '1' else 43), 70
            glyph = ink.resize((width, height), Image.Resampling.LANCZOS)
            offset = None
            if char == '°':
                offset = 2
            elif char in '.kcalms%':
                offset = (self.height + round(self.height * 0.64)) // 2 - height
            self.add(char, glyph, advance or max(width + 1, round(font.getlength(char) / SCALE)), offset)

    def save(self):
        width, height = self.sheet.width, self.y + self.row + 1
        self.sheet.crop((0, 0, width, height)).save(FONTS / f'{self.name}.png', optimize=True)
        lines = [
            f'info face="{self.name}" size={-self.height} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0 outline=0',
            f'common lineHeight={self.height} base={self.height} scaleW={width} scaleH={height} pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0',
            f'page id=0 file="{self.name}.png"', f'chars count={len(self.records)}', *self.records.values(),
        ]
        (FONTS / f'{self.name}.fnt').write_text('\n'.join(lines) + '\n', encoding='utf-8')
        print(self.name, len(self.records), 'glyphs', width, height)


def ornaments():
    # Each monochrome glyph takes the current Dc foreground color, so themes
    # need neither duplicate bitmaps nor on-device image manipulation.
    sheet = render_svg('ornaments.svg').getchannel('A')
    atlas = Atlas('ornaments', 40)

    def crop(char, x, y, width, height):
        area = sheet.crop((x, y, x + width, y + height))
        assert area.getbbox(), char
        atlas.add(char, area, width)

    for i, char in enumerate('晴阳云雨雪雷雾风'):
        crop(char, i % 4 * 42, i // 4 * 36, 42, 36)
    for i, char in enumerate('心火气步'):
        crop(char, i * 24, 72, 24, 24)
    crop('电', 175, 9, 32, 18)
    crop(':', 184, 34, 14, 40)
    crop('回', 1, 98, 188, 16)
    crop('线', 0, 119, 252, 14)
    crop('点', 235, 133, 10, 10)
    atlas.save()
    stamp = render_svg('stamp.svg')
    drawables = ROOT / 'resources/drawables'
    stamp.save(drawables / 'stamp.png')
    icon = Image.new('RGBA', (54, 54))
    icon.alpha_composite(stamp.resize((29, 52), Image.Resampling.LANCZOS), (12, 1))
    seal = ImageFont.truetype(str(ASSETS / 'lxgw-seal/LXGWSeal-Regular.ttf'), 19)
    for char, y in [('立', 16), ('冬', 37)]:
        ImageDraw.Draw(icon).text((27, y), char, font=seal, fill='#fff1d6', anchor='mm')
    icon.save(drawables / 'launcher_icon.png')


def main():
    latin = lining_figures()
    chinese = (ASSETS / 'notoserifsc/Calendar.ttf').read_bytes()
    clock = Atlas('clock', 74)
    clock.text(latin, DIGITS, 100, 480, 51)
    clock.save()
    calendar = Atlas('calendar_font', 22)
    calendar.text(chinese, CALENDAR, 19, 600, 19)
    calendar.text(latin, DIGITS + ' ', 19, 550, 11)
    calendar.save()
    metrics = Atlas('metrics', 24)
    metrics.text(latin, DIGITS + '-', 21, 510, 12)
    metrics.text(latin, ' kcal%', 16, 520)
    metrics.save()
    fine = Atlas('fine', 18)
    fine.text(latin, DIGITS + ' .°-/mskcal', 15, 550)
    fine.text(chinese, '北東南西', 14, 600, 14)
    fine.save()
    temp = Atlas('temperature', 34)
    temp.text(latin, DIGITS, 38, 470, 20)
    temp.text(latin, '°-', 29, 500)
    temp.save()
    ornaments()


if __name__ == '__main__':
    main()
