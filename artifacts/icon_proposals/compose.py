"""Composes before/after shell-icon strips into one comparison image.

Scratch helper for the shell-icon proposal preview (not part of the build).
Usage: python compose.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

DIR = Path(__file__).resolve().parent
CELL = 96
PAD = 8
ROW_H = CELL + 28

NAMES = ['home', 'mushaf', 'hifz', 'azkar', 'progress']

img = Image.new('RGB', (PAD * 2 + 5 * CELL, PAD * 2 + ROW_H * 2 + 24), '#FFFFFF')
dr = ImageDraw.Draw(img)
small = ImageFont.load_default()

for r, (src, label) in enumerate([
    (DIR / 'before.png', 'BEFORE  (current)'),
    (DIR / 'after.png', 'AFTER   (proposal)'),
]):
    strip = Image.open(src)
    y = PAD + r * (ROW_H + 12)
    dr.text((PAD, y + 2), label, font=small, fill='#333333')
    img.paste(strip, (PAD, y + 20))

out = DIR / 'shell_icons_proposal.png'
img.save(out)
print(out)
