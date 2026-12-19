#!/usr/bin/env python3
"""Draws Food Friend's app icon (a smiling apple) as a 1024 x 1024 PNG.

Run from the project folder:   python3 tools/make_icon.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

S = 1024
img = Image.new("RGB", (S, S), (250, 244, 232))          # warm cream background
d = ImageDraw.Draw(img)

# Soft green circle behind the apple
d.ellipse((92, 92, S - 92, S - 92), fill=(198, 232, 206))

# Apple body: two overlapping circles make the classic apple shape
red = (222, 62, 62)
d.ellipse((222, 330, 552, 820), fill=red)
d.ellipse((472, 330, 802, 820), fill=red)
d.ellipse((300, 420, 724, 860), fill=red)

# Stem and leaf
d.rounded_rectangle((494, 230, 530, 380), radius=18, fill=(110, 72, 40))
d.ellipse((540, 200, 720, 310), fill=(60, 160, 80))

# Shine
d.ellipse((300, 420, 380, 520), fill=(240, 120, 120))

# Friendly face
eye = (40, 30, 30)
d.ellipse((392, 540, 452, 610), fill=eye)
d.ellipse((572, 540, 632, 610), fill=eye)
d.arc((400, 560, 624, 740), start=20, end=160, fill=eye, width=22)

out = Path(__file__).resolve().parent.parent / "FoodFriend/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
img.save(out)
print(f"Saved {out}")
