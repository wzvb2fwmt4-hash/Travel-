#!/usr/bin/env python3
"""Generate the 1024x1024 app icon (compass rose over a globe in a stamp ring).

Run in CI before building, so the binary PNG does not need to be committed.
Requires Pillow: pip install pillow
"""
import math
import os

from PIL import Image, ImageDraw

S = 1024
FOREST = (27, 58, 47)
CREAM = (247, 240, 224)
TERRA = (193, 105, 74)
GOLD = (201, 162, 75)
SAGE = (122, 154, 130)

img = Image.new("RGB", (S, S), FOREST)
d = ImageDraw.Draw(img, "RGBA")
cx = cy = S // 2

# Perforated stamp ring
for i in range(48):
    a = 2 * math.pi * i / 48
    x, y = cx + 452 * math.cos(a), cy + 452 * math.sin(a)
    d.ellipse([x - 13, y - 13, x + 13, y + 13], fill=CREAM)
d.ellipse([cx - 420, cy - 420, cx + 420, cy + 420], fill=CREAM)
d.ellipse([cx - 392, cy - 392, cx + 392, cy + 392], outline=GOLD, width=6)

# Globe
r = 255
d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(233, 224, 200), outline=FOREST, width=10)
for f in (0.35, 0.7):
    d.ellipse([cx - r * f, cy - r, cx + r * f, cy + r], outline=SAGE, width=7)
for f in (-0.55, 0.0, 0.55):
    y = cy + r * f
    half = r * math.sqrt(max(0.0, 1 - f * f))
    d.line([cx - half, y, cx + half, y], fill=SAGE, width=7)

# Compass rose
def spike(angle_deg, length, width, colour):
    a = math.radians(angle_deg)
    tip = (cx + length * math.cos(a), cy + length * math.sin(a))
    left = (cx + width * math.cos(a + math.pi / 2), cy + width * math.sin(a + math.pi / 2))
    right = (cx + width * math.cos(a - math.pi / 2), cy + width * math.sin(a - math.pi / 2))
    d.polygon([tip, left, right], fill=colour)

for ang, col in [( -90, TERRA), (90, FOREST), (0, FOREST), (180, FOREST)]:
    spike(ang, 330, 52, col)
for ang in (-45, 45, 135, -135):
    spike(ang, 205, 34, GOLD)
d.ellipse([cx - 46, cy - 46, cx + 46, cy + 46], fill=GOLD, outline=CREAM, width=8)
d.ellipse([cx - 16, cy - 16, cx + 16, cy + 16], fill=FOREST)

out = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "GildedAtlas", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png",
)
os.makedirs(os.path.dirname(out), exist_ok=True)
img.save(out, "PNG")
print(f"Wrote {out}")
