"""Makes the cards for Door 012: assets/textures/card_<picture>.png (the six faces she drew) and card_back.png.
Run:  python3 tools/asset_gen/door_012.py     (needs Pillow and numpy)
The pictures are her earlier memories: the night light, the bucket, the rabbit, the shoe, the cake, and the man with no face."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '../../assets/textures/')
W, H = 256, 320
rng = np.random.default_rng(1012)
PAPER = (232, 226, 208)
YELLOW = (226, 176, 30)     # hers: only in her drawings
BLUE = (60, 80, 150)
GREY = (90, 90, 96)
RED = (170, 52, 44)
BROWN = (110, 66, 34)

def card():
    im = Image.new('RGB', (W, H), PAPER)
    return im, ImageDraw.Draw(im, 'RGBA')

def wob(d, pts, col, lw, close=False, passes=3, jit=2.2):
    """A crayon line: a few wobbly passes, each a little see-through."""
    seq = pts + [pts[0]] if close else pts
    for _ in range(passes):
        path = []
        for (x0, y0), (x1, y1) in zip(seq, seq[1:]):
            m = max(2, int(math.hypot(x1 - x0, y1 - y0) / 10))
            path += [(x0 + (x1 - x0) * i / m + rng.normal(0, jit), y0 + (y1 - y0) * i / m + rng.normal(0, jit)) for i in range(m)]
        path.append(seq[-1])
        d.line(path, fill=col + (160,), width=max(1, int(lw * rng.uniform(.7, 1.1))), joint='curve')

def scrib(d, x, y, w, h, col, lw=5, step=6):
    pts = []; yy = y; f = 0
    while yy < y + h:
        pts.append((x + (w if f else 0) + rng.normal(0, 2), yy + rng.normal(0, 1.5))); yy += step; f ^= 1
    wob(d, pts, col, lw, passes=1, jit=1)

def ell(x, y, rx, ry, n=20):
    return [(x + rx * math.cos(i * 2 * math.pi / n), y + ry * math.sin(i * 2 * math.pi / n)) for i in range(n)]

def finish(im, name):
    a = np.asarray(im).astype(np.float32) / 255
    g = rng.random((H // 2, W // 2)).astype(np.float32)
    g = np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((W, H), Image.BILINEAR)).astype(np.float32) / 255
    a *= (0.93 + 0.1 * g)[..., None]
    yy, xx = np.mgrid[0:H, 0:W]
    r = np.hypot((xx / W - .5) * 2, (yy / H - .5) * 2)
    a *= (1 - .18 * np.clip((r - .6) / .8, 0, 1))[..., None]
    out = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(out)
    d.rectangle([3, 3, W - 4, H - 4], outline=(200, 194, 176), width=3)
    out.save(OUT + name + '.png')

im, d = card()        # the night light: a small lamp, glowing
wob(d, [(100, 230), (156, 230), (148, 200), (108, 200)], GREY, 6, close=True); scrib(d, 108, 202, 40, 26, GREY, 4)
wob(d, ell(128, 170, 30, 34), YELLOW, 6, close=True); scrib(d, 104, 142, 48, 56, YELLOW, 5)
for a in np.arange(0, 6.28, .62):
    wob(d, [(128 + 44 * math.cos(a), 170 + 46 * math.sin(a)), (128 + 66 * math.cos(a), 170 + 68 * math.sin(a))], YELLOW, 4, passes=2)
finish(im, 'card_night_light')

im, d = card()        # the bucket, with water in it
wob(d, [(80, 130), (176, 130), (162, 240), (94, 240)], BLUE, 7, close=True); scrib(d, 90, 150, 76, 84, (70, 110, 170), 5)
wob(d, [(84, 132), (104, 70), (152, 70), (172, 132)], GREY, 5)
wob(d, [(60, 262), (196, 262)], (70, 130, 170), 6)
finish(im, 'card_bucket')

im, d = card()        # the rabbit, ears and all
wob(d, ell(128, 200, 46, 40), GREY, 6, close=True); scrib(d, 86, 166, 84, 68, (150, 150, 156), 5)
for x in (108, 148):
    wob(d, ell(x, 112, 14, 46), GREY, 6, close=True); scrib(d, x - 10, 74, 20, 74, (150, 150, 156), 4)
for x in (112, 144):
    d.ellipse([x - 5, 188, x + 5, 198], fill=(30, 30, 34))
wob(d, [(122, 214), (128, 220), (134, 214)], RED, 4)
finish(im, 'card_rabbit')

im, d = card()        # her shoe
wob(d, [(64, 220), (70, 168), (120, 160), (150, 190), (196, 200), (200, 222), (64, 224)], RED, 7, close=True)
scrib(d, 72, 172, 120, 46, (190, 70, 60), 5)
wob(d, [(60, 232), (204, 232)], (40, 40, 44), 7)
wob(d, [(96, 170), (118, 186)], PAPER, 3); wob(d, [(110, 166), (130, 182)], PAPER, 3)
finish(im, 'card_shoe')

im, d = card()        # the cake, seven candles
wob(d, [(60, 180), (196, 180), (196, 250), (60, 250)], (180, 110, 150), 7, close=True); scrib(d, 66, 186, 124, 58, (210, 150, 180), 5)
wob(d, [(54, 252), (202, 252)], GREY, 6)
for i in range(7):
    x = 74 + i * 18
    wob(d, [(x, 178), (x, 140)], BLUE, 5, passes=2)
    wob(d, ell(x, 128, 5, 9, 10), YELLOW, 4, close=True, passes=2)
finish(im, 'card_cake')

im, d = card()        # the man: tall, blue, and nothing in his face
wob(d, ell(128, 92, 30, 32), BROWN, 6, close=True)
wob(d, [(128, 124), (128, 220)], BLUE, 8); scrib(d, 108, 132, 40, 76, BLUE, 6)
wob(d, [(128, 220), (100, 284)], BLUE, 7); wob(d, [(128, 220), (156, 284)], BLUE, 7)
wob(d, [(128, 146), (78, 196)], BLUE, 6); wob(d, [(128, 146), (178, 196)], BLUE, 6)
finish(im, 'card_faceless')

im, d = card()        # the back: a border and a star, the same on every card
wob(d, [(22, 22), (W - 22, 22), (W - 22, H - 22), (22, H - 22)], BLUE, 6, close=True)
star = [(128 + (60 if i % 2 == 0 else 26) * math.sin(i * math.pi / 5), 160 - (60 if i % 2 == 0 else 26) * math.cos(i * math.pi / 5)) for i in range(10)]
wob(d, star, BLUE, 6, close=True)
finish(im, 'card_back')
print('cards written')
