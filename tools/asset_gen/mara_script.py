"""Makes data/mara_script.json: Mara's invented alphabet, one glyph per letter.
Each glyph is a path through four points of a 3 x 3 grid, plus a dot on some. Seeded, so it never changes.
Run:  python3 tools/asset_gen/mara_script.py
"""
import json, os, random, itertools
HERE = os.path.dirname(os.path.abspath(__file__))
rng = random.Random(7)
pts = [(x, y) for y in range(3) for x in range(3)]
seen, glyphs = set(), {}
cands = list(itertools.permutations(range(9), 4))
rng.shuffle(cands)
def turns(p):
    # reject paths that run straight through the middle of one long line (they read as one stroke)
    a = [pts[i] for i in p]
    for i in range(1, 3):
        v1 = (a[i][0]-a[i-1][0], a[i][1]-a[i-1][1]); v2 = (a[i+1][0]-a[i][0], a[i+1][1]-a[i][1])
        if v1[0]*v2[1]-v1[1]*v2[0] == 0: return False
    return True
for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
    for p in cands:
        if p in seen or p[::-1] in seen or not turns(p): continue
        seen.add(p); break
    dot = rng.randrange(9) if rng.random() < .5 else -1
    glyphs[letter] = {"path": [list(pts[i]) for i in p], "dot": list(pts[dot]) if dot >= 0 and dot not in p else None}
json.dump(glyphs, open(os.path.join(HERE, '../../data/mara_script.json'), 'w'), separators=(',', ':'))
print(len(glyphs), "glyphs")
