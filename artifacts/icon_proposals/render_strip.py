"""Renders the five app-shell icons from the built TaliaIcons font.

Scratch helper for the shell-icon proposal preview (not part of the build).
Usage: python render_strip.py <out.png>
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONT = ROOT / 'assets' / 'fonts' / 'TaliaIcons' / 'TaliaIcons.ttf'

SHELL = [
    ('home', 0xE000),
    ('mushaf', 0xE001),
    ('hifz', 0xE003),
    ('azkar', 0xE006),
    ('progress', 0xE00D),
]

CELL = 96
SIZE = 64


def render(out: Path):
    img = Image.new('RGB', (len(SHELL) * CELL, CELL), '#FDFCF8')
    dr = ImageDraw.Draw(img)
    f = ImageFont.truetype(str(FONT), SIZE)
    for i, (_, cp) in enumerate(SHELL):
        x = i * CELL + (CELL - SIZE) // 2
        y = (CELL - SIZE) // 2
        dr.text((x, y), chr(cp), font=f, fill='#5E5647')
        dr.text((x, y), chr(cp + 0x800), font=f, fill='#F59E0B')
    img.save(out)
    print(f'{out} ({len(SHELL)} icons)')


if __name__ == '__main__':
    render(Path(sys.argv[1]))
