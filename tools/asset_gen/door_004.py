"""Makes the two crayon pictures for Door 004: note_nightlight.png and draw_torch.png.
Run:  python3 tools/asset_gen/door_004.py     (needs Pillow and numpy)
Separate from textures.py so that it does not redraw every texture in the game."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/textures/')
rng = np.random.default_rng(404)
YELLOW = (240, 196, 44)       # Mara's crayon
W, H = 640, 480

def stroke(d, pts, col, width, passes=3, jitter=2.6):
    """A line drawn several times with a wobble, like a child pressing a crayon."""
    for _ in range(passes):
        P = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(2, int(math.hypot(x1 - x0, y1 - y0) / 14))
            P += [(x0 + (x1 - x0) * i / n + rng.normal(0, jitter), y0 + (y1 - y0) * i / n + rng.normal(0, jitter)) for i in range(n)]
        P.append(pts[-1])
        w = int(width * rng.uniform(0.7, 1.1))
        d.line(P, fill=col + (165,), width=w, joint='curve')
        for x, y in (P[0], P[-1]):
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=col + (165,))

def circle(cx, cy, rx, ry, n=22):
    return [(cx + rx * math.cos(i * 6.283 / n), cy + ry * math.sin(i * 6.283 / n)) for i in range(n + 1)]

def scribble(d, x, y, w, h, col, width=7, step=9):
    P, yy, f = [], y, 0
    while yy < y + h:
        P.append((x + (w if f else 0) + rng.normal(0, 4), yy + rng.normal(0, 2)))
        yy += step
        f ^= 1
    stroke(d, P, col, width, 1, 1.5)

def finish(base, layer, name, grain=0.10, vig=0.3):
    img = base.convert('RGBA')
    img.alpha_composite(layer)
    a = np.asarray(img.convert('RGB'), np.float32) / 255
    g = np.asarray(Image.fromarray((rng.random((H // 3, W // 3)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC), np.float32) / 255
    a *= (1 - grain + 2 * grain * g * 0.8)[..., None]
    yy, xx = np.mgrid[0:H, 0:W]
    r = np.hypot((xx / W - .5) * 2, (yy / H - .5) * 2)
    t = np.clip((r - .5) / .9, 0, 1)
    a *= (1 - vig * t * t * (3 - 2 * t))[..., None]
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(OUT + name + '.png')
    print('wrote', name)

# --- the note by the bed: dark sugar paper, yellow crayon ---------------------------
LETTERS = {
    'N': [[(0, 60), (0, 0), (40, 60), (40, 0)]],
    'I': [[(20, 0), (20, 60)], [(8, 0), (32, 0)], [(8, 60), (32, 60)]],
    'G': [[(40, 12), (30, 0), (10, 0), (0, 12), (0, 48), (10, 60), (30, 60), (40, 48), (40, 32), (22, 32)]],
    'H': [[(0, 0), (0, 60)], [(40, 0), (40, 60)], [(0, 30), (40, 30)]],
    'T': [[(0, 0), (40, 0)], [(20, 0), (20, 60)]],
    'L': [[(0, 0), (0, 60), (40, 60)]],
    'A': [[(0, 60), (20, 0), (40, 60)], [(8, 40), (32, 40)]],
    'W': [[(0, 0), (10, 60), (20, 20), (30, 60), (40, 0)]],
    'Y': [[(0, 0), (20, 30), (40, 0)], [(20, 30), (20, 60)]],
    'S': [[(38, 10), (28, 0), (10, 0), (0, 12), (8, 26), (30, 34), (40, 46), (30, 60), (10, 60), (0, 50)]],
    'O': [circle(20, 30, 20, 30)],
}

def word(d, text, x, y, scale):
    for ch in text:
        for part in LETTERS[ch]:
            stroke(d, [(x + px * scale + rng.normal(0, 1.2), y + py * scale + rng.normal(0, 1.2)) for px, py in part], YELLOW, 8, 3, 2.2)
        x += 40 * scale + 22

def note():
    base = Image.new('RGB', (W, H), (36, 44, 66))
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    word(d, 'NIGHT', 150, 30, 1.25)
    word(d, 'LIGHT', 150, 130, 1.25)
    word(d, 'ALWAYS', 70, 230, 1.25)
    word(d, 'ON', 200, 330, 1.25)
    for dy in (0, 16):      # underlined twice
        stroke(d, [(190, 410 + dy), (330, 407 + dy), (450, 412 + dy)], YELLOW, 8, 2, 3)
    finish(base, layer, 'note_nightlight', 0.10, 0.45)

# --- the drawing of the man with the torch ---------------------------------------------
def torch():
    base = Image.new('RGB', (W, H), (226, 218, 196))
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    ink, grey = (50, 60, 120), (70, 70, 80)
    scribble(d, 20, 392, 600, 50, (90, 90, 90), 8, 9)                       # the floor
    stroke(d, circle(220, 190, 34, 38), ink, 6)                              # head, and no face
    stroke(d, [(220, 228), (220, 330)], ink, 8)                              # body
    stroke(d, [(220, 262), (300, 292)], ink, 7)                              # arm holding the torch
    stroke(d, [(220, 262), (170, 310)], ink, 7)
    stroke(d, [(220, 330), (330, 385), (430, 385)], grey, 8)                 # legs out along the floor
    stroke(d, [(220, 330), (300, 360), (380, 392)], grey, 8)
    stroke(d, [(300, 282), (350, 300), (344, 322), (294, 304)], (60, 60, 70), 6)   # the torch
    scribble(d, 360, 262, 90, 70, YELLOW, 8, 8)                              # the beam
    stroke(d, [(350, 300), (520, 210), (520, 400), (350, 322)], YELLOW, 6, 2)
    scribble(d, 440, 250, 70, 140, YELLOW, 7, 10)
    finish(base, layer, 'draw_torch', 0.07, 0.25)

note()
torch()
