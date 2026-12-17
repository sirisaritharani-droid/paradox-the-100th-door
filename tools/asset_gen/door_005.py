"""Makes the crayon picture for Door 005: tide_marker.png (a big 5 and a crab on a board).
Run:  python3 tools/asset_gen/door_005.py     (needs Pillow and numpy)
Separate from textures.py so that it does not redraw every texture in the game."""
import math, os
import numpy as np
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/textures/')
rng = np.random.default_rng(505)
YELLOW = (240, 196, 44)       # Mara's crayon
W, H = 640, 480

def stroke(d, pts, col, width, passes=3, jitter=2.6):
    for _ in range(passes):
        P = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(2, int(math.hypot(x1 - x0, y1 - y0) / 14))
            P += [(x0 + (x1 - x0) * i / n + rng.normal(0, jitter), y0 + (y1 - y0) * i / n + rng.normal(0, jitter)) for i in range(n)]
        P.append(pts[-1])
        w = int(width * rng.uniform(0.7, 1.1))
        d.line(P, fill=col + (170,), width=w, joint='curve')
        for x, y in (P[0], P[-1]):
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=col + (170,))

def circle(cx, cy, rx, ry, n=22):
    return [(cx + rx * math.cos(i * 6.283 / n), cy + ry * math.sin(i * 6.283 / n)) for i in range(n + 1)]

base = Image.new('RGB', (W, H), (150, 128, 96))       # a weathered board
a = np.asarray(base, np.float32)
grain = np.sin(np.arange(H)[:, None] * 0.35 + rng.normal(0, 1, (H, 1)).cumsum(0) * 0.05) * 7
a += grain[..., None] + rng.normal(0, 5, (H, W, 1))
base = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)
# a big 5, pressed hard
stroke(d, [(330, 70), (190, 70), (170, 210), (250, 190), (320, 230), (330, 320), (270, 385), (190, 390), (150, 350)], YELLOW, 14, 3, 3)
# a crab with too many legs
stroke(d, circle(470, 300, 60, 40), YELLOW, 9)
for s in (-1, 1):
    for k in range(4):
        y = 285 + k * 18
        stroke(d, [(470 + s * 58, y), (470 + s * 100, y + 10 + k * 4), (470 + s * 112, y + 40)], YELLOW, 6, 2)
    stroke(d, [(470 + s * 40, 265), (470 + s * 80, 220), (470 + s * 60, 200), (470 + s * 95, 195)], YELLOW, 8, 2)
for s in (-14, 14):
    stroke(d, circle(470 + s, 285, 5, 5, 8), YELLOW, 6, 1)
img = base.convert('RGBA')
img.alpha_composite(layer)
yy, xx = np.mgrid[0:H, 0:W]
r = np.hypot((xx / W - .5) * 2, (yy / H - .5) * 2)
v = 1 - 0.35 * np.clip((r - .5) / .9, 0, 1) ** 2
arr = np.asarray(img.convert('RGB'), np.float32) * v[..., None]
Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(OUT + 'tide_marker.png')
print('wrote tide_marker')
