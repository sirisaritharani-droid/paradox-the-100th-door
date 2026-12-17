"""Makes the rabbit for Door 006: data/shadow_rabbit.json (the three cut-outs) and assets/textures/draw_rabbit.png
(Mara's drawing of the finished shadow, from the same shapes, so the two can never disagree).
Run:  python3 tools/asset_gen/door_006.py     (needs Pillow, numpy and shapely)"""
import json, math, os
import numpy as np
from PIL import Image, ImageDraw
from shapely.geometry import Point, Polygon
from shapely.affinity import scale, rotate
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
rng = np.random.default_rng(606)

def oval(cx, cy, rx, ry, turn=0.0):
    return rotate(scale(Point(cx, cy).buffer(1.0, 48), rx, ry), turn, origin=(cx, cy))

def ear(base, tip, half):
    """A leaf shape from base to tip."""
    (x0, y0), (x1, y1) = base, tip
    ang = math.degrees(math.atan2(y1 - y0, x1 - x0))
    length = math.hypot(x1 - x0, y1 - y0)
    return oval((x0 + x1) / 2, (y0 + y1) / 2, length / 2, half, ang)

# Where the shadow lands on the wall: u across (metres, right is +), v up (metres above the floor).
parts = {
    "ears": unary_union([ear((0.37, 1.36), (0.12, 1.84), 0.075), ear((0.47, 1.38), (0.38, 1.90), 0.075), oval(0.42, 1.38, 0.09, 0.06)]),
    "head": unary_union([oval(0.42, 1.22, 0.21, 0.20), oval(0.64, 1.16, 0.14, 0.085, -12)]),
    "body": unary_union([oval(-0.12, 0.92, 0.46, 0.30), oval(-0.60, 1.00, 0.09, 0.09), oval(0.20, 0.66, 0.075, 0.16, 10), oval(-0.35, 0.68, 0.10, 0.12)]),
}
depth = {"ears": 0.7, "head": 1.2, "body": 1.7}      # metres in front of the wall
pieces = []
for name, g in parts.items():
    assert g.geom_type == "Polygon", name
    g = g.simplify(0.004)
    c = g.centroid
    pts = [[round(x - c.x, 4), round(y - c.y, 4)] for x, y in list(g.exterior.coords)[:-1]]
    pieces.append({"name": name, "depth": depth[name], "center": [round(c.x, 4), round(c.y, 4)], "points": pts})

data = {
    "wall_width": 1.7,
    "lamp_u": [-1.0, -0.5, 0.0, 0.5, 1.0],       # where the lamp can stand along the wall
    "lamp_d": [2.4, 3.0, 3.6],                    # how far from the wall
    "lamp_height": 1.1,
    "roll_steps": 8,                              # a cut-out turns in steps of 360/8 degrees
    "position_tolerance": 0.10,
    "solution": {"lamp": [3, 1], "rolls": [0, 0, 0]},
    "start": {"lamp": [0, 2], "rolls": [3, 6, 2]},
    "pieces": pieces,
}
json.dump(data, open(os.path.join(HERE, "../../data/shadow_rabbit.json"), "w"), indent=1)
print("wrote shadow_rabbit.json", [(p["name"], len(p["points"])) for p in pieces])

# --- Mara's drawing: the finished rabbit in yellow crayon, a hand with no face behind it -----------------------------------------
W, H = 640, 480
S = 250                    # pixels per metre
def px(u, v):
    return (W * 0.56 + u * S, H - 40 - (v - 0.5) * S * 0.92)

def stroke(d, pts, col, width, passes=3, jitter=2.2):
    for _ in range(passes):
        P = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(2, int(math.hypot(x1 - x0, y1 - y0) / 10))
            P += [(x0 + (x1 - x0) * i / n + rng.normal(0, jitter), y0 + (y1 - y0) * i / n + rng.normal(0, jitter)) for i in range(n)]
        P.append(pts[-1])
        w = int(width * rng.uniform(0.75, 1.1))
        d.line(P, fill=col + (175,), width=w, joint="curve")
        for x, y in (P[0], P[-1]):
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=col + (175,))

paper = np.full((H, W, 3), (226, 214, 188), np.float32) + rng.normal(0, 4, (H, W, 1))
layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)
YELLOW = (240, 196, 44)
for g in parts.values():
    outline = [px(x, y) for x, y in g.simplify(0.01).exterior.coords]
    stroke(d, outline, YELLOW, 7, 3)
    # scribbled fill
    minx, miny, maxx, maxy = g.bounds
    y = miny
    while y < maxy:
        row = g.intersection(Polygon([(minx - 1, y), (maxx + 1, y), (maxx + 1, y + 0.004), (minx - 1, y + 0.004)]))
        if not row.is_empty:
            for seg in ([row] if row.geom_type == "Polygon" else list(row.geoms)):
                a, b = seg.bounds[0], seg.bounds[2]
                stroke(d, [px(a + 0.02, y), px(b - 0.02, y + 0.02)], YELLOW, 4, 1, 1.2)
        y += 0.032
# a hand, in pencil, with two fingers up for the ears. It has no face to draw.
GREY = (70, 70, 76)
hand = [(70, 470), (60, 380), (90, 330), (110, 250), (130, 335), (150, 270), (168, 335), (190, 350), (200, 470)]
stroke(d, hand, GREY, 5, 2, 1.4)
img = Image.fromarray(np.clip(paper, 0, 255).astype(np.uint8)).convert("RGBA")
img.alpha_composite(layer)
yy, xx = np.mgrid[0:H, 0:W]
r = np.hypot((xx / W - .5) * 2, (yy / H - .5) * 2)
v = 1 - 0.28 * np.clip((r - .5) / .9, 0, 1) ** 2
arr = np.asarray(img.convert("RGB"), np.float32) * v[..., None]
Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(os.path.join(HERE, "../../assets/textures/draw_rabbit.png"))
print("wrote draw_rabbit")
