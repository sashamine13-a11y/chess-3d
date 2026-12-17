#!/usr/bin/env python3
"""Иконка приложения: тёмный скруглённый квадрат + золотой король."""
from PIL import Image, ImageDraw

S = 256
img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

# фон — скруглённый тёмный квадрат с золотой рамкой
d.rounded_rectangle([8, 8, S - 8, S - 8], radius=44, fill=(10, 12, 18, 255))
d.rounded_rectangle([8, 8, S - 8, S - 8], radius=44, outline=(212, 175, 55, 255), width=6)

GOLD = (212, 175, 55, 255)
GOLD_L = (240, 210, 110, 255)

# крест
d.rounded_rectangle([120, 30, 136, 78], radius=6, fill=GOLD_L)
d.rounded_rectangle([104, 44, 152, 60], radius=6, fill=GOLD_L)

# корона (три зубца + обод)
d.polygon([(84, 118), (100, 84), (116, 110), (128, 78), (140, 110), (156, 84), (172, 118)], fill=GOLD)
d.rounded_rectangle([84, 116, 172, 134], radius=8, fill=GOLD_L)

# тело (трапеция) и основание
d.polygon([(96, 138), (160, 138), (172, 196), (84, 196)], fill=GOLD)
d.rounded_rectangle([76, 196, 180, 222], radius=10, fill=GOLD_L)

# блик
d.ellipse([104, 146, 120, 190], fill=(255, 240, 190, 90))

img.save('/home/z/my-project/scripts/chess3d/electron/icon.png')
img.save('/home/z/my-project/scripts/chess3d/electron/icon.ico',
         sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])
print('icon.png + icon.ico готово')
