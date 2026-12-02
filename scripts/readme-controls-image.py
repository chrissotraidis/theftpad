#!/usr/bin/env python3
"""readme-controls-image.py <screenshot.png> <test log> <output.png>

Cuts TheftPad's touch controls out of a layout-editor screenshot from testAllControlsLayout, using the frames the test
prints (TP-FRAMES), and puts them on a plain dark background: the README shows the layout without any game artwork.
"""
import json
import sys

from PIL import Image, ImageDraw

screenshot, log, output = sys.argv[1:4]
frames = None
for line in open(log, encoding="utf-8", errors="replace"):
    if "TP-FRAMES " in line:
        frames = json.loads(line.split("TP-FRAMES ", 1)[1])
        break
if frames is None:
    sys.exit("no TP-FRAMES line in " + log)

shot = Image.open(screenshot).convert("RGBA")
window_w, window_h = frames.pop("window")
# A landscape screenshot can be stored in the device's portrait pixel order: turn it to the window's shape, the way
# that puts the most picture under the controls' frames.
if (shot.width > shot.height) != (window_w > window_h):
    candidates = [shot.rotate(90, expand=True), shot.rotate(-90, expand=True)]

    def coverage(image):
        s = image.width / window_w
        total = 0
        for x, y, w, h in frames.values():
            crop = image.crop((round(x * s), round(y * s), round((x + w) * s), round((y + h) * s))).convert("L")
            total += sum(crop.getdata()) / max(1, crop.width * crop.height)
        return total

    shot = max(candidates, key=coverage)
scale = shot.width / window_w
background = Image.new("RGBA", shot.size, (24, 26, 32, 255))
mask = Image.new("L", shot.size, 0)
draw = ImageDraw.Draw(mask)
for name, (x, y, w, h) in frames.items():
    box = [round(x * scale), round(y * scale), round((x + w) * scale), round((y + h) * scale)]
    radius = round(min(w, h) * scale / 2)
    draw.rounded_rectangle(box, radius=radius, fill=255)
Image.composite(shot, background, mask).convert("RGB").save(output)
print(output)
