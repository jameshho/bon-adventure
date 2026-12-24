"""Soft-toy Washington on horseback (version A, 23 Dec 2026), sculpted from zero.

Thomas Ball's statue in the Boston Public Garden, 1869, as a chunky clay toy in one bronze. The figure
is a signed-distance sculpture (rounded masses melted together, clothes and tack laid on the
body as an offset skin, so nothing pokes through), meshed and thinned out by Blender; the
granite pedestal is a swept profile with real engraved letters. Shade in the creases is baked
into the vertex colours. No textures.

  /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup -P tools/build_washington_soft.py -- <work folder> [cell]
  godot --headless --path . --script res://tools/build_washington_soft.gd -- <work folder>

Frame: +X = the way the horse faces, +Y up, +Z = the horse's right side. Figure coordinates
have y = 0 at the top of the bronze plate (PLATE_Y above the ground).
"""
import sys, os, math
import numpy as np
import bpy, bmesh

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT = ARGS[0]
CELL = float(ARGS[1]) if len(ARGS) > 1 else 0.0125
FONT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fonts", "Fredoka.ttf")
BRONZE_TRIS = 38000
STONE_TOP = 3.58
PLATE_Y = 3.70
FOLD = 0.1

LO = np.array([-2.75, -0.1, -1.45])
HI = np.array([2.65, 5.3, 1.45])
N = np.ceil((HI - LO) / CELL).astype(int) + 1
AX = [LO[i] + CELL * np.arange(N[i]) for i in range(3)]
FAR = 0.4


def V(*a): return np.array(a, float)
def unit(v): return v / np.linalg.norm(v)
def rot(axis, deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a)
    return {"x": np.array([[1, 0, 0], [0, c, -s], [0, s, c]]), "y": np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]),
            "z": np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])}[axis].astype(float)
def smin(a, b, k):
    if k <= 0: return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25
def smax(a, b, k): return -smin(-a, -b, k)


class Field:
    """A distance field on the grid; every shape only touches the box around it."""
    def __init__(s): s.d = np.full(N, FAR, np.float32)
    def box(s, lo, hi, pad):
        a = np.clip(np.floor((np.asarray(lo) - pad - LO) / CELL).astype(int), 0, N - 1)
        b = np.clip(np.ceil((np.asarray(hi) + pad - LO) / CELL).astype(int) + 1, 1, N)
        b = np.maximum(b, a + 1)
        sl = tuple(slice(a[i], b[i]) for i in range(3))
        return sl, (AX[0][sl[0]][:, None, None], AX[1][sl[1]][None, :, None], AX[2][sl[2]][None, None, :])
    def add(s, shape, k=0.0):
        f, lo, hi = shape
        sl, p = s.box(lo, hi, 0.25 + k)
        s.d[sl] = smin(s.d[sl], f(*p), k)
    def cut(s, shape, k=0.0):
        f, lo, hi = shape
        sl, p = s.box(lo, hi, k + CELL * 2)
        s.d[sl] = smax(s.d[sl], -f(*p), k)
    def join(s, o, k=0.0): s.d = smin(s.d, o.d, k)
    def at(s, p):
        q = (np.asarray(p, float) - LO) / CELL
        q = np.clip(q, 0, N - 1.001); i = q.astype(int); f = q - i
        r = 0
        for a in (0, 1):
            for b in (0, 1):
                for c in (0, 1):
                    w = (f[..., 0] if a else 1 - f[..., 0]) * (f[..., 1] if b else 1 - f[..., 1]) * (f[..., 2] if c else 1 - f[..., 2])
                    r = r + w * s.d[i[..., 0] + a, i[..., 1] + b, i[..., 2] + c]
        return r
    def grad(s, p, e=None):
        e = e or CELL
        g = np.stack([s.at(p + np.eye(3)[i] * e) - s.at(p - np.eye(3)[i] * e) for i in range(3)], -1)
        return g / np.maximum(np.linalg.norm(g, axis=-1, keepdims=True), 1e-9)
    def hit(s, start, towards):
        """First surface point from `start` toward `towards`, and the normal there."""
        d = unit(towards - start); p = start.copy()
        for _ in range(600):
            v = s.at(p)
            if v < 0.001: break
            p = p + d * max(v * 0.6, 0.002)
        return p, s.grad(p, 0.03)


# --- Shapes: (distance function, low corner, high corner) ----------------------------------
def cone(a, b, ra, rb):
    a, b = np.asarray(a, float), np.asarray(b, float); ab = b - a; L = max(ab @ ab, 1e-9)
    def f(x, y, z):
        t = np.clip(((x - a[0]) * ab[0] + (y - a[1]) * ab[1] + (z - a[2]) * ab[2]) / L, 0, 1)
        return np.sqrt((x - a[0] - t * ab[0]) ** 2 + (y - a[1] - t * ab[1]) ** 2 + (z - a[2] - t * ab[2]) ** 2) - (ra + (rb - ra) * t)
    r = max(ra, rb)
    return f, np.minimum(a, b) - r, np.maximum(a, b) + r
def ell(c, r, R=np.eye(3)):
    c, r = np.asarray(c, float), np.asarray(r, float)
    def f(x, y, z):
        X, Y, Z = x - c[0], y - c[1], z - c[2]
        q = [R[0, i] * X + R[1, i] * Y + R[2, i] * Z for i in range(3)]
        k0 = np.sqrt(sum((q[i] / r[i]) ** 2 for i in range(3))); k1 = np.sqrt(sum((q[i] / r[i] ** 2) ** 2 for i in range(3)))
        return np.where(k0 < 1e-3, -r.min(), k0 * (k0 - 1) / np.maximum(k1, 1e-6))
    m = np.sqrt((R ** 2) @ (r ** 2))
    return f, c - m, c + m
def rbox(c, h, rad, R=np.eye(3)):
    c, h = np.asarray(c, float), np.asarray(h, float)
    def f(x, y, z):
        X, Y, Z = x - c[0], y - c[1], z - c[2]
        q = [np.abs(R[0, i] * X + R[1, i] * Y + R[2, i] * Z) - (h[i] - rad) for i in range(3)]
        return np.sqrt(sum(np.maximum(v, 0) ** 2 for v in q)) + np.minimum(np.maximum(np.maximum(q[0], q[1]), q[2]), 0) - rad
    m = np.abs(R) @ h
    return f, c - m, c + m
def spline(pts, n=6):
    pts = np.asarray(pts, float); P = np.vstack([2 * pts[0] - pts[1], pts, 2 * pts[-1] - pts[-2]]); out = []
    for i in range(1, len(P) - 2):
        for t in np.arange(n) / n:
            a, b, c, d = P[i - 1:i + 3]
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out + [pts[-1]])
def tube(pts, n=6, squash=None):
    """Smooth tube through [x, y, z, radius] rows. squash = (direction, factor): thinner that way."""
    q = spline(pts, n)
    if squash is None: S = np.eye(3); inv = S
    else:
        u = unit(np.asarray(squash[0], float)); S = np.eye(3) + (1 / squash[1] - 1) * np.outer(u, u); inv = np.linalg.inv(S)
    qq = q[:, :3] @ S.T
    cs = [cone(qq[i], qq[i + 1], max(q[i, 3], .004), max(q[i + 1, 3], .004))[0] for i in range(len(q) - 1)]
    fac = 1.0 if squash is None else squash[1] ** 0.5
    def f(x, y, z):
        X = S[0, 0] * x + S[0, 1] * y + S[0, 2] * z; Y = S[1, 0] * x + S[1, 1] * y + S[1, 2] * z; Z = S[2, 0] * x + S[2, 1] * y + S[2, 2] * z
        d = cs[0](X, Y, Z)
        for c in cs[1:]: d = np.minimum(d, c(X, Y, Z))
        return d * fac
    r = q[:, 3].max()
    return f, q[:, :3].min(0) - r, q[:, :3].max(0) + r
def skin(field, lift, region, lo, hi, k=0.02):
    """A layer laid on `field`: its skin raised by `lift`, only where region(x, y, z) < 0."""
    def f(x, y, z):
        a = [int(round((v.flat[0] - LO[i]) / CELL)) for i, v in enumerate((x, y, z))]
        sl = tuple(slice(a[i], a[i] + v.size) for i, v in enumerate((x, y, z)))
        return smax(field.d[sl] - (lift(x, y, z) if callable(lift) else lift), region(x, y, z), k)
    return f, np.asarray(lo, float), np.asarray(hi, float)
def rrect(u, v, cu, cv, hu, hv, r):
    a, b = np.abs(u - cu) - hu + r, np.abs(v - cv) - hv + r
    return np.sqrt(np.maximum(a, 0) ** 2 + np.maximum(b, 0) ** 2) + np.minimum(np.maximum(a, b), 0) - r


# --- Figure --------------------------------------------------------------------------------
BRONZE = (0.55, 0.415, 0.24)
BRONZE_DEEP = (0.15, 0.10, 0.055)
EYE = (0.11, 0.07, 0.042)
SIDES = (1.0, -1.0)           # right (+Z), left (-Z)


def horse_body():
    b = Field()
    b.add(ell((-0.82, 2.10, 0), (0.80, 0.80, 0.74)))                       # croup
    b.add(cone((-0.6, 2.08, 0), (0.6, 2.06, 0), 0.70, 0.72), 0.35)         # barrel
    b.add(ell((0.72, 2.12, 0), (0.70, 0.86, 0.72)), 0.35)                  # chest
    # Neck: a thick arched column, its crest bending over at the poll.
    b.add(tube([(0.62, 2.35, 0, .66), (0.98, 2.85, 0, .55), (1.22, 3.32, 0, .455), (1.42, 3.70, 0, .40), (1.60, 3.86, 0, .37)]), 0.32)
    # Legs. Right fore stands, left fore is lifted; right hind back, left hind stepping under.
    b.add(ell((0.80, 1.72, .40), (.36, .52, .30)), 0.22)
    b.add(tube([(0.80, 1.55, .42, .30), (0.84, 1.05, .43, .235), (0.86, 0.78, .43, .225), (0.85, 0.50, .43, .175), (0.86, 0.26, .43, .19)]), 0.18)
    b.add(ell((0.92, 1.74, -.40), (.40, .48, .30)), 0.22)
    b.add(tube([(0.95, 1.72, -.42, .31), (1.30, 1.66, -.44, .27), (1.62, 1.60, -.45, .225), (1.76, 1.47, -.45, .215)], 5), 0.18)
    b.add(tube([(1.76, 1.47, -.45, .21), (1.74, 1.18, -.45, .165), (1.64, 0.93, -.45, .175)], 5), 0.06)
    b.add(ell((-0.92, 1.78, .36), (.52, .62, .38), rot("z", -12)), 0.22)
    b.add(tube([(-0.98, 1.55, .44, .38), (-1.16, 1.12, .45, .27), (-1.36, 0.84, .45, .215), (-1.36, 0.52, .45, .175), (-1.27, 0.26, .45, .19)]), 0.16)
    b.add(ell((-0.82, 1.78, -.36), (.52, .62, .38), rot("z", -4)), 0.22)
    b.add(tube([(-0.72, 1.55, -.44, .38), (-0.66, 1.14, -.45, .27), (-0.78, 0.84, -.45, .215), (-0.70, 0.52, -.45, .175), (-0.56, 0.26, -.45, .19)]), 0.16)
    return b


def hooves():
    h = Field()
    for x, z in ((0.89, .43), (-1.24, .45), (-0.53, -.45)):
        h.add(cone((x, 0.055, z), (x - .02, 0.20, z), .265, .225))
        h.cut((lambda X, Y, Z: Y + 0 * X + 0 * Z, V(x - .5, -.4, z - .5), V(x + .5, 0, z + .5)), 0.03)
    # The lifted hoof hangs, toe down and a little back.
    R = rot("z", -24); c = V(1.60, .80, -.45); dn = R @ V(0, -1, 0)
    h.add(cone(c, c + dn * .15, .215, .255))
    e = c + dn * .19
    h.cut((lambda X, Y, Z: -((X - e[0]) * dn[0] + (Y - e[1]) * dn[1] + (Z - e[2]) * dn[2]), e - .5, e + .5), 0.03)
    return h


POLL, MUZZ = V(1.62, 3.86, 0), V(2.13, 2.98, 0)       # the head hangs along this line
HX = unit(MUZZ - POLL); HU = V(-HX[1], HX[0], 0)       # down the face; out of the forehead
def on_head(t, up, z): return POLL + (MUZZ - POLL) * t + HU * up + V(0, 0, z)
HR = np.stack([HX, HU, V(0, 0, 1)], 1)


def horse_head():
    h = Field()
    h.add(ell(on_head(.10, .0, 0), (.44, .40, .385), HR))
    h.add(ell(on_head(.40, -.05, 0), (.44, .36, .345), HR), .2)
    h.add(cone(on_head(.35, .06, 0), on_head(.92, .03, 0), .295, .225), .15)
    h.add(ell(on_head(.97, 0, 0), (.26, .235, .25), HR), .2)             # round soft muzzle
    for s in SIDES:                                                         # ears, pricked forward
        a = on_head(-.22, .17, s * .19); t = a + V(-.02, .43, s * .07)
        h.add(tube([(*a, .115), (*(a * .5 + t * .5), .125), (*(a * .15 + t * .85), .07), (*t, .025)], 5), .05)
        m = a * .45 + t * .55 + V(.115, 0, s * .03)
        h.cut(ell(m, (.06, .17, .065), rot("z", 3)), .03)
    return h


def horse_face(h):
    for s in SIDES:
        p, n = h.hit(on_head(.36, .15, s * 1.0), on_head(.36, .09, 0))
        EYES.append((p - n * .012, np.array((.078, .092, .046)), look(n)))                       # dot eye
        q, n = h.hit(on_head(1.06, .11, s * 1.0), on_head(1.06, .08, 0)); EYES.append((q - n * .012, np.array((.034, .046, .024)), look(n)))       # nostril
        # Smile: a groove from the lip back up toward the cheek.
        pts = []
        for t, u in ((1.16, -.045), (1.05, -.085), (.93, -.105), (.83, -.075), (.79, -.02)):
            q, n = h.hit(on_head(t, u, s * 1.0), on_head(t, u, 0)); pts.append((*(q - n * .006), .019))
        LINES.append(pts)


def look(n):
    """Axes with the third along n, the second as upright as possible."""
    u = V(0, 1, 0) - n * n[1]; u = unit(u); return np.stack([np.cross(u, n), u, n], 1)


def mane():
    m = Field()
    # Crest: overlapping wavy locks thrown back and down, both sides; the right side is the show side.
    crest = spline([(1.50, 4.20, 0), (1.17, 4.02, 0), (0.93, 3.66, 0), (0.74, 3.30, 0), (0.52, 3.02, 0)], 8)
    m.add(tube([(*p, r) for p, r in zip(crest[::4], np.linspace(.17, .15, len(crest[::4])))], 4))
    k = 6
    for s in SIDES:
        for i in range(k):
            c = crest[int(round(i * (len(crest) - 6) / (k - 1)))]
            g = (.95, 1.05, 1.1, 1.1, .95, .70)[i]
            w = .135; q = .06 if i % 2 else 0; o = .03 * i + q
            m.add(tube([(c[0] + .06, c[1] + .03, .12 * s, .10), (c[0] + .12 + q, c[1] - .15, s * (.35 + .3 * o), w * .95),
                        (c[0] + .05 + q, c[1] - .31 * g, s * (.47 + .8 * o), w * 1.08), (c[0] - .12, c[1] - .43 * g, s * (.53 + .9 * o), w * .95),
                        (c[0] - .17, c[1] - .59 * g, s * (.56 + .9 * o), w * .8), (c[0] - .32, c[1] - .73 * g, s * (.57 + .9 * o), w * .55), (c[0] - .50, c[1] - .70 * g, s * (.58 + .9 * o), .02)], 6, ((0, 0, 1), .72)))
    # Forelock between the ears.
    m.add(tube([(1.46, 4.22, 0, .13), (1.70, 4.24, .02, .12), (1.89, 4.06, .05, .085), (1.97, 3.86, .03, .025)], 5), .03)
    m.add(tube([(1.50, 4.20, -.06, .11), (1.72, 4.20, -.10, .09), (1.85, 4.04, -.13, .06), (1.88, 3.90, -.12, .02)], 5), .025)
    return m


def tail():
    t = Field()
    for dz, dx, r, end in ((0, .04, .15, 0), (.17, .03, .125, .12), (-.17, .03, .125, .06), (.09, -.10, .125, -.06), (-.09, -.10, .125, -.12), (0, .15, .12, .18)):
        t.add(tube([(-1.42, 2.62, dz * .3, .13), (-1.70, 2.60, dz * .7, r * .95), (-1.93 + dx * .6, 2.22, dz, r * 1.1), (-1.98 + dx, 1.72, dz * 1.15, r * 1.15),
                    (-2.05 + dx, 1.25, dz * 1.05 + .02, r), (-2.22 + dx, .92 + end * .5, dz * .7 + .03, r * .72), (-2.44 + dx, .72 + end, dz * .3 + .03, .03)], 6), .008)
    return t


def cloth_edge(x, y):         # outline of the saddle cloth, seen from the side
    return rrect(x, y + .10 * (x + .2), -.20, 2.70, .80, .88, .16)


def saddle_and_tack(b):
    """b: horse with head, before mane and rider."""
    out = Field()
    lo, hi = (-1.1, 1.6, -1.0), (.75, 3.1, 1.0)
    out.add(skin(b, .050, lambda x, y, z: cloth_edge(x, y) + 0 * z, lo, hi, .03))
    out.add(skin(b, .082, lambda x, y, z: np.abs(cloth_edge(x, y) + .075) - .038 + 0 * z, lo, hi, .03), .01)
    # Breast strap, girth and bridle: bands on the skin.
    def band(c, nrm, w, more): return lambda x, y, z: np.maximum(np.abs((x - c[0]) * nrm[0] + (y - c[1]) * nrm[1]) - w, more(x, y, z)) + 0 * z
    a, e = V(.55, 2.62), V(1.40, 2.22); d = unit(e - a); nn = V(-d[1], d[0])
    out.add(skin(b, .045, band(a, nn, .055, lambda x, y, z: np.maximum(.45 - x, 2.12 - y)), (.4, 1.5, -1), (1.7, 3, 1), .025))
    out.add(ell((1.385, 2.22, 0), (.07, .12, .12)), .02)
    out.add(skin(b, .045, band((.10, 0), (1, 0), .075, lambda x, y, z: y - 2.0), (-.1, 1.1, -1), (.3, 2.2, 1), .025))
    P = POLL[:2]
    for t, w in ((.76, .042), (.05, .042)):
        c = (POLL + (MUZZ - POLL) * t)[:2]
        out.add(skin(b, .035, band(c, HX[:2], w, lambda x, y, z: 2.4 - y), (1.1, 2.7, -.6), (2.6, 4.3, .6), .02))
    out.add(skin(b, .035, band(P, HU[:2], .042, lambda x, y, z: np.maximum((x - P[0]) * HX[0] + (y - P[1]) * HX[1] - .80, -((x - P[0]) * HX[0] + (y - P[1]) * HX[1]) + .02)),
                 (1.3, 2.7, -.6), (2.6, 4.2, .6), .02), .01)
    for s in SIDES:
        q, n = b.hit(on_head(.76, 0, s), on_head(.76, 0, 0)); out.add(ell(q + n * .03, (.075, .075, .045), look(n)), .01)
        # Reins: from the bit back along the neck to the left hand.
        end = (.40, 3.24, -.10 + s * .05)
        out.add(tube([(*(q + n * .04), .034), (1.62, 2.88, s * .50, .034), (1.12, 2.90, s * .63, .034), (.74, 3.10, s * .52, .034), (*end, .034)], 6), .01)
    return out


K = 1.13                      # a toy's bigger head
EYES = []                     # (centre, radii, axes): smooth dark domes, added as their own small meshes
LINES = []                    # smiles: thin dark cords let into the skin
HEAD = V(-.07, 4.44, 0)
FACE = rot("y", -20)         # turned a little to his right, as on the monument
def face(x, y, z): return HEAD + FACE @ (V(x, y, z) * K)


def rider_coat(b):
    c = Field()
    c.add(ell((-.17, 2.93, 0), (.42, .36, .44)))
    c.add(cone((-.16, 3.05, 0), (-.13, 3.50, 0), .40, .43), .15)
    c.add(cone((-.14, 3.73, -.28), (-.14, 3.73, .28), .285, .285), .22)
    # Skirts of the coat: laid over the cloth behind the leg, both sides, split at the back.
    def skirt(x, y, z):
        u = x + .42 + .30 * (y - 2.5)
        return rrect(u, y, 0, 2.66, .33 + .10 * np.clip(2.9 - y, -.2, .8), .50, .12) + 0 * z
    puff = lambda x, y, z: .075 + .10 * np.sqrt(np.clip(-skirt(x, y, z) / .20, 0, 1))      # full in the middle, thin at the hem
    c.add(skin(b, puff, skirt, (-1.3, 1.8, -1.15), (.3, 3.3, 1.15), .06), .10)
    return c


def rider():
    r = Field()
    # Arms. Right: elbow out and back, fist low at the hip. Left: forward to the reins.
    r.add(tube([(-.14, 3.75, .42, .225), (-.32, 3.50, .72, .195), (-.40, 3.27, .85, .185), (-.18, 3.12, .95, .17)], 6))
    r.add(cone((-.22, 3.145, .935), (-.14, 3.115, .955), .22, .215), .02)            # cuff
    r.add(tube([(-.14, 3.75, -.42, .225), (-.20, 3.47, -.66, .195), (-.12, 3.26, -.64, .185), (.16, 3.20, -.38, .17)], 6))
    r.add(cone((.10, 3.20, -.42), (.165, 3.20, -.36), .22, .215), .02)
    return r


def hands_and_sword():
    r = Field()
    r.add(ell((.05, 3.09, .97), (.16, .15, .145)))
    r.add(ell((.05, 3.19, .89), (.065, .075, .065)), .05)
    r.add(ell((.35, 3.21, -.22), (.16, .15, .145), rot("y", 30)))
    # Sword: low across the body, hilt in the right fist, point past the left hand.
    a, e = V(.05, 3.11, .99), V(.80, 3.74, -.72); d = unit(e - a); up = unit(np.cross(V(0, 0, 1), d))
    r.add(cone(a - d * .22, a - d * .17, .068, .068), .02)
    r.add(ell(a + d * .19, (.034, .13, .13), np.stack([d, up, np.cross(d, up)], 1)), .01)
    r.add(tube([(*(a + d * .1), .062), (*(a + d * .7), .062), (*(e - d * .18), .058), (*e, .014)], 3, (np.cross(d, V(1, 0, 0)), .6)), .01)
    # Empty scabbard down the left flank.
    r.add(tube([(-.22, 2.84, -.72, .06), (-.55, 2.42, -.93, .062), (-1.02, 1.80, -.97, .055), (-1.08, 1.73, -.97, .062)], 5), .01)
    return r


def legs(s):
    r = Field()
    r.add(tube([(-.18, 2.86, s * .34, .27), (.10, 2.78, s * .60, .25), (.36, 2.60, s * .84, .225), (.36, 2.42, s * .90, .20)], 6))
    return r
def boots(s):
    r = Field()
    r.add(tube([(.355, 2.36, s * .915, .215), (.31, 2.02, s * .96, .18), (.24, 1.66, s * .99, .155)], 5))
    r.add(cone((.365, 2.45, s * .905), (.345, 2.27, s * .925), .305, .265), .008)      # turned-over top
    r.add(tube([(.22, 1.60, s * .99, .155), (.42, 1.54, s * 1.01, .15), (.60, 1.51, s * 1.03, .135), (.72, 1.51, s * 1.045, .10)], 5), .08)
    r.cut((lambda x, y, z: y - 1.405 + 0 * x + 0 * z, V(0, 1.1, s - .4), V(1, 1.405, s + .4)), .03)
    r.add(rbox((.17, 1.44, s * .985), (.085, .085, .11), .035), .02)                 # heel
    # Stirrup: a tread and a loop up to the strap.
    r.add(rbox((.44, 1.375, s * 1.01), (.085, .035, .19), .03))
    for e in (-1, 1):
        r.add(tube([(.44, 1.38, s * 1.01 + e * .175, .034), (.43, 1.60, s * 1.0 + e * .165, .034), (.40, 1.79, s * .97, .034)], 5), .01)
    return r


def trim(coat, arms):
    """Collar, lapels, cravat, buttons, epaulettes, belt."""
    t = Field()
    t.add(tube([(.14, 3.88, .20, .08), (-.10, 4.00, .31, .09), (-.38, 4.00, 0, .095), (-.10, 4.00, -.31, .09), (.14, 3.88, -.20, .08)], 6))
    t.add(ell((.20, 3.86, 0), (.13, .11, .15))); t.add(ell((.29, 3.72, 0), (.085, .12, .12)), .02)
    for s in SIDES:
        def lapel(x, y, z, s=s):          # broad turned-back front of the coat, widest at the breast
            v = np.clip((3.85 - y) / .85, 0, 1)
            return np.maximum(np.abs(s * z - (.19 + .10 * v)) - (.045 + .075 * np.sin(np.clip(v * 1.25, 0, 1) * 3.14159)), -x + .05) * .8
        t.add(skin(coat, .075, lapel, (0, 3.0, -.5), (.5, 3.85, .5), .03))
        for y in (3.60, 3.40, 3.20):
            q, n = coat.hit(V(1.0, y, s * .25), V(-.1, y, s * .20)); t.add(ell(q + n * .075, (.042, .042, .03), look(n)), .008)
        # Epaulettes: a soft pad with fat fringe hanging round its outer edge.
        c = V(-.14, 3.965, s * .49)
        t.add(ell(c, (.215, .075, .215), rot("x", s * 17)))
        for a in np.linspace(-100, 100, 8):
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            e = c + V(sa * .20, -.045 - .045 * ca, s * ca * .20)
            t.add(cone(e, e + V(sa * .03, -.15, s * ca * .045), .042, .047), .012)
    t.add(skin(coat, .035, lambda x, y, z: np.abs(y - 2.97 - .1 * x) - .05 + 0 * z, (-.7, 2.8, -.6), (.5, 3.2, .6), .02))
    return t


def E(c, r, R=np.eye(3)): return ell(c, np.array(r) * K, R)


def head():
    h = Field()
    h.add(E(face(0, 0, 0), (.375, .425, .37), FACE))
    h.add(E(face(.09, -.15, 0), (.30, .25, .315), FACE), .12)              # full cheeks and chin
    h.add(E(face(.385, -.055, 0), (.062, .068, .062), FACE), .06)            # button nose
    for s in SIDES:
        p, n = h.hit(face(1, .045, s * .175), face(0, .045, s * .14))
        EYES.append((p - n * .010, np.array((.056, .076, .034)) * K, look(n)))                  # dot eye
        pts = []
        for z, y in ((.08, .155), (.15, .18), (.225, .155)):
            q, n = h.hit(face(1, y, s * z), face(0, y, s * z * .8)); pts.append((*q, .027))
        h.add(tube(pts, 4), .02)
        q, n = h.hit(face(.8, -.13, s * .55), face(.1, -.13, s * .1)); h.add(E(q - n * .03, (.09, .08, .06), look(n)), .06)
    pts = []
    for z in np.linspace(-.13, .13, 7):
        y = -.225 + .06 * (z / .13) ** 2
        q, n = h.hit(face(1, y, z), face(0, y, z * .8)); pts.append((*(q - n * .007), .022))
    LINES.append(pts)
    return h


def wig():
    w = Field()
    w.add(E(face(-.10, .05, 0), (.36, .42, .405), FACE))
    w.cut((lambda x, y, z: -((x - HEAD[0]) * FACE[0, 0] + (z - HEAD[2]) * FACE[2, 0]) + .06 + 0 * y, HEAD - .8, HEAD + .8), .05)
    for s in SIDES:
        for x, y, r in ((-.04, .0, .095), (-.05, -.175, .105)):               # two fat side curls
            w.add(cone(face(x - .13, y, s * .385), face(x + .07, y, s * .375), r * K, r * K), .015)
    w.add(tube([(*face(-.38, -.12, 0), .17), (*face(-.50, -.32, 0), .12), (*face(-.53, -.50, 0), .115), (*face(-.50, -.68, 0), .04)], 5), .03)   # queue
    for s in SIDES: w.add(E(face(-.52, -.27, s * .12), (.05, .085, .12), FACE @ rot("x", s * 18)), .01)
    return w


def tricorne():
    """A brim turned up on three sides, points front and to both back corners, round crown inside."""
    base, h = .215, .40
    M = FACE @ rot("z", 7); c = face(-.05, base, 0)
    def loc(x, y, z):
        X, Y, Z = x - c[0], y - c[1], z - c[2]
        return [M[0, i] * X + M[1, i] * Y + M[2, i] * Z for i in range(3)]
    def f(x, y, z):
        u, v, w = loc(x, y, z)
        side = .5 - .5 * np.cos(3 * np.arctan2(w, u))                       # 0 at the points, 1 mid-side
        a = [u * math.cos(t) + w * math.sin(t) for t in (math.pi, math.pi / 3, -math.pi / 3)]
        inr = .385 + .09 * np.clip(v / h, -.2, 1.2)
        d = smax(smax(a[0], a[1], .16), a[2], .16) - inr
        d = smax(d, np.sqrt(u * u + w * w) - .70, .06)                      # blunt, rounded points
        sag = -.045 * (1 - side)                                             # the points dip a little
        top = h * (.50 + .55 * side)
        wall = smax(np.abs(d + .045) - .045, smax(v - top, sag - v - .03, .03), .06)
        floor = smax(np.abs(v - sag) - .055, d, .06)
        return smin(wall, floor, .08) * .8
    F = Field(); F.add((f, c - .95, c + .95))
    F.add(ell(c + M @ V(-.02, .06, 0), (.36, .37, .36), M), .05)
    # Cockade on the left side flap.
    o = unit(M @ V(.5, -.15, -.86)); q, n = F.hit(c + M @ V(0, .20, 0) + o * .9, c + M @ V(0, .20, 0))
    F.add(ell(q, (.095, .095, .05), look(n)), .01); F.add(ell(q + n * .04, (.035, .035, .03), look(n)), .01)
    return F


def sculpt():
    b = horse_body(); hd = horse_head()
    b.join(hd, .12); horse_face(b)
    tack = saddle_and_tack(b)
    coat = rider_coat(b); arms = rider(); tr = trim(coat, arms)
    b.join(hooves(), .015); b.join(tack, .012)
    b.join(tail(), .05); b.join(mane(), .02)
    fig = coat; fig.join(arms, .06)
    for s in SIDES:
        l = legs(s); l.join(boots(s), .012); fig.join(l, .025)
    fig.join(tr, .012); fig.join(hands_and_sword(), .012)
    hh = head(); hh.join(wig(), .015); hh.join(tricorne(), .015)
    fig.join(hh, .02)
    b.join(fig, .015)
    # Feet rest on the plate.
    return b


# --- Mesh ----------------------------------------------------------------------------------
def surface_nets(d):
    s = d < 0
    c = s[:-1, :-1, :-1].astype(np.int8); n = [x - 1 for x in d.shape]
    tot = np.zeros(n, np.int8)
    for a in (0, 1):
        for b in (0, 1):
            for e in (0, 1): tot += s[a:n[0] + a, b:n[1] + b, e:n[2] + e]
    act = (tot > 0) & (tot < 8)
    idx = np.full(n, -1, np.int64); cells = np.argwhere(act); idx[act] = np.arange(len(cells))
    acc = np.zeros((len(cells), 3)); cnt = np.zeros(len(cells)); I = cells.T
    corners = [(a, b, e) for a in (0, 1) for b in (0, 1) for e in (0, 1)]
    for p in corners:
        for ax in range(3):
            if p[ax]: continue
            q = list(p); q[ax] = 1
            v0 = d[I[0] + p[0], I[1] + p[1], I[2] + p[2]]; v1 = d[I[0] + q[0], I[1] + q[1], I[2] + q[2]]
            m = (v0 < 0) != (v1 < 0); t = np.where(m, v0 / np.where(m, v0 - v1, 1), 0)
            pos = np.tile(np.array(p, float), (len(cells), 1)); pos[:, ax] = t
            acc[m] += pos[m]; cnt[m] += 1
    verts = LO + CELL * (cells + acc / cnt[:, None]); quads = []
    for ax in range(3):
        u, w = (ax + 1) % 3, (ax + 2) % 3
        A = [slice(None)] * 3; B = [slice(None)] * 3; A[ax] = slice(0, -1); B[ax] = slice(1, None)
        s0, s1 = s[tuple(A)], s[tuple(B)]
        for flip, m in ((False, s0 & ~s1), (True, ~s0 & s1)):
            e = np.argwhere(m); e = e[(e[:, u] > 0) & (e[:, w] > 0) & (e[:, u] < n[u]) & (e[:, w] < n[w])]
            def g(du, dw):
                x = e.copy(); x[:, u] -= du; x[:, w] -= dw; return idx[x[:, 0], x[:, 1], x[:, 2]]
            q = np.stack([g(1, 1), g(0, 1), g(0, 0), g(1, 0)], 1)
            quads.append(q[:, ::-1] if flip else q)
    return verts, np.vstack(quads)


def bmesh_object(name, verts, faces):
    me = bpy.data.meshes.new(name); me.from_pydata(verts.tolist() if hasattr(verts, "tolist") else verts, [], faces.tolist() if hasattr(faces, "tolist") else faces)
    me.update(); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); return ob
def evaluated(ob):
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg)); me.calc_loop_triangles()
    v = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", v)
    t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get("vertices", t)
    return v.reshape(-1, 3), t.reshape(-1, 3), me


def bronze_mesh(F):
    v, q = surface_nets(F.d)
    for _ in range(2): v = v - F.grad(v) * np.clip(F.at(v), -CELL, CELL)[:, None]
    ob = bmesh_object("bronze", v, q)
    # Drop crumbs: keep pieces of some size.
    bm = bmesh.new(); bm.from_mesh(ob.data); seen = set(); parts = []
    for s in bm.verts:
        if s.index in seen: continue
        stack = [s]; seen.add(s.index); part = []
        while stack:
            a = stack.pop(); part.append(a)
            for e in a.link_edges:
                o = e.other_vert(a)
                if o.index not in seen: seen.add(o.index); stack.append(o)
        parts.append(part)
    print("pieces", sorted((len(p) for p in parts), reverse=True)[:8])
    big = max(len(p) for p in parts)
    bmesh.ops.delete(bm, geom=[a for p in parts if len(p) < big for a in p], context="VERTS")
    bm.to_mesh(ob.data); bm.free()
    # Keep the mesh dense in the folds, where the baked shade changes quickly.
    v = np.empty(len(ob.data.vertices) * 3); ob.data.vertices.foreach_get("co", v); v = v.reshape(-1, 3); n = F.grad(v)
    fold = np.clip(1.4 * sum(np.clip(1 - F.at(v + n * r) / r, 0, 1) for r in (.05, .09)), 0, 1)
    g = ob.vertex_groups.new(name="g"); level = np.round((1 - fold) * 10).astype(int)
    for k in range(11): g.add(np.nonzero(level == k)[0].tolist(), .15 + .85 * k / 10, "REPLACE")
    m = ob.modifiers.new("d", "DECIMATE"); m.vertex_group = "g"; m.vertex_group_factor = FOLD; m.ratio = min(1.0, BRONZE_TRIS / (2 * len(ob.data.polygons)))
    v, t, _ = evaluated(ob); bpy.data.objects.remove(ob)
    n = F.grad(v, max(CELL, 0.012))
    # Shade in the folds, read from the distance field itself: how much room is there in front of the skin?
    occ = np.zeros(len(v)); w = 0
    for r, k in ((0.07, 1.0), (0.12, 0.9), (0.20, 0.7), (0.34, 0.5)):
        occ += k * np.clip(1 - F.at(v + n * r) / r, 0, 1); w += k
    ao = 1 - occ / w
    e = np.vstack([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]])            # evened out over neighbours: no saw teeth along the straps
    for _ in range(2):
        tot = np.zeros(len(v)); num = np.zeros(len(v))
        for a, b in ((0, 1), (1, 0)): np.add.at(tot, e[:, a], ao[e[:, b]]); np.add.at(num, e[:, a], 1)
        ao = .4 * ao + .6 * tot / np.maximum(num, 1)
    f = (v - HEAD) @ FACE / K                                             # keep his face bright under the hat
    ao = np.where((f[:, 0] > .12) & (np.abs(f[:, 1]) < .32) & (np.linalg.norm(f, axis=1) < .52), np.maximum(ao, .80), ao)
    down = np.clip(-n[:, 1], 0, 1)
    shade = np.clip(0.30 + 0.82 * ao, 0, 1.06) * (1 - 0.10 * down)
    base = np.array(BRONZE); deep = np.array(BRONZE_DEEP)
    a = np.clip((shade - 0.42) / 0.62, 0, 1)[:, None]
    col = deep + (base - deep) * a
    col = np.clip(col * (1 + 0.10 * np.clip(n[:, 1:2], 0, 1)), 0, 1)
    v, n, col, t = crease(v, n, col, t)
    for c, rad, R in EYES:
        a, b, _, f = ball(np.zeros(3), rad, 16, 8)
        keep = (a[f][:, :, 2] > -.2 * rad[2]).any(1)
        a, b = a @ R.T + c, b @ R.T
        n = np.vstack([n, b]); col = np.vstack([col, np.tile(np.array(EYE), (len(a), 1))]); t = np.vstack([t, f[keep] + len(v)]); v = np.vstack([v, a])
    for pts in LINES:
        a, b, f = cord(spline(pts, 4))
        n = np.vstack([n, b]); col = np.vstack([col, np.tile(np.array(EYE), (len(a), 1))]); t = np.vstack([t, f + len(v)]); v = np.vstack([v, a])
    v, n = turn_head(v, n)
    return v + V(0, PLATE_Y, 0), n, col, t


def turn_head(v, n, degrees=14.0):
    """The horse looks a little to its left, so the rider's face shows from the path in front too."""
    ease = lambda a, b, x: (lambda q: q * q * (3 - 2 * q))(np.clip((x - a) / (b - a), 0, 1))
    a = np.radians(degrees) * ease(.55, 1.75, v[:, 0]) * ease(2.1, 3.1, v[:, 1]); c, s = np.cos(a), np.sin(a); x0 = .75
    out = np.stack([x0 + c * (v[:, 0] - x0) + s * v[:, 2], v[:, 1], -s * (v[:, 0] - x0) + c * v[:, 2]], 1)
    return out, np.stack([c * n[:, 0] + s * n[:, 2], n[:, 1], -s * n[:, 0] + c * n[:, 2]], 1)


def cord(q, k=7):
    """A closed little tube along [x, y, z, radius] rows, tapered to round ends."""
    vs, ns, ts = [], [], []; m = len(q); ref = unit(np.cross(q[-1, :3] - q[0, :3], q[m // 2, :3] - q[0, :3]))
    for i in range(m):
        d = unit(q[min(i + 1, m - 1), :3] - q[max(i - 1, 0), :3]); a = unit(np.cross(d, ref)); b = np.cross(d, a)
        e = min(i, m - 1 - i); w = q[i, 3] * (.35, .85, 1)[min(e, 2)]
        for j in range(k):
            u = a * math.cos(2 * math.pi * j / k) + b * math.sin(2 * math.pi * j / k); vs.append(q[i, :3] + u * w); ns.append(u)
    for i in range(m - 1):
        for j in range(k): a, b = i * k + j, i * k + (j + 1) % k; ts += [(a, b, b + k), (a, b + k, a + k)]
    v, n = np.array(vs), np.array(ns); return v, n, orient(v, n, np.array(ts))



def crease(v, n, col, t, soft=45.0):
    """Corner normals: the sculpture's own on smooth clay, split where two pieces meet in a sharp fold."""
    fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); L = np.linalg.norm(fn, axis=1, keepdims=True); fu = fn / np.maximum(L, 1e-12)
    corner = t.ravel(); face_of = np.repeat(np.arange(len(t)), 3)
    order = np.argsort(corner, kind="stable"); start = np.searchsorted(corner[order], np.arange(len(v) + 1)); out = np.empty((len(corner), 3))
    lim = math.cos(math.radians(soft))
    for i in range(len(v)):
        cs = order[start[i]:start[i + 1]]
        if not len(cs): continue
        u = fu[face_of[cs]]; near = (u @ u.T) > lim; m = near @ fn[face_of[cs]]
        m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-12)
        out[cs] = np.where((m @ n[i] > .94)[:, None], n[i], m)
    key = np.hstack([corner[:, None], np.round(out * 500).astype(int)])
    _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    return v[corner[first]], out[first], col[corner[first]], inv.reshape(-1, 3)


# --- Plate and pedestal --------------------------------------------------------------------
GRANITE = np.array((0.80, 0.775, 0.735))
GRANITE_DEEP = np.array((0.36, 0.335, 0.31))
BX, BZ, AX_, AZ = 1.32, 1.50, 2.35, 1.38          # block half length and half width; rounded ends reach AX_, half width AZ


def plan(o, ends=None, corner=.05, jog=True):
    """Outline of the pedestal pushed out by `o`: straight sides, corners, rounded ends. (x, z, normal, group) rows."""
    q = []
    n = 11
    end = []
    x0 = 1.62
    for a in np.linspace(90, -90, 2 * n + 1):                     # half ellipse, pushed out along its normal
        r = math.radians(a); ex, ez = math.cos(r), math.sin(r)
        nx, nz = ex / (AX_ - x0), ez / AZ; L = math.hypot(nx, nz)
        end.append((x0 + (AX_ - x0) * ex + o * nx / L, AZ * ez + o * nz / L, nx / L, nz / L))
    # The corner is a fillet; the end's moulding meets it at angle `low` (0 while it stays inside).
    low = math.asin(max(0, (AZ + o - BZ + corner) / (corner + o))) if o > 0 else 0
    side = [(BX - corner + (corner + o) * math.cos(a), BZ - corner + (corner + o) * math.sin(a), math.cos(a), math.sin(a))
            for a in (math.pi / 2, (math.pi / 2 + low) / 2, low)]
    x = side[-1][0]; nx, nz = math.cos(low), math.sin(low)
    half = side + [(x, AZ + o, nx, nz), (x, AZ + o, 0, 1)] + end + [(x, -AZ - o, 0, -1), (x, -AZ - o, nx, -nz)] \
        + [(x, -z, nx, -nz) for x, z, nx, nz in side[::-1]]
    return half + [(-x, -z, -nx, -nz) for x, z, nx, nz in half]


def sweep(profile, outline, shade):
    """profile: (y, offset, shade) points, listed twice where an edge must stay crisp."""
    vs, ns, cs, ts = [], [], [], []
    rows = len(profile)
    P = [outline(o) for _, o, _ in profile]; m = len(P[0])
    for r in range(rows - 1):
        (y0, o0, s0), (y1, o1, s1) = profile[r], profile[r + 1]
        if abs(y0 - y1) + abs(o0 - o1) < 1e-6: continue
        def slope(i):          # smooth normal in the profile plane, broken at doubled points
            def seg(j):
                if j < 0 or j >= rows - 1: return None
                dy, do = profile[j + 1][0] - profile[j][0], profile[j + 1][1] - profile[j][1]
                return None if abs(dy) + abs(do) < 1e-6 else unit(V(dy, -do))
            a, b = seg(i - 1), seg(i); s = [k for k in (a, b) if k is not None]; return unit(sum(s))
        n0, n1 = slope(r), slope(r + 1); base = len(vs)
        for (x, z, nx, nz), (X, Z, _, _) in zip(P[r], P[r + 1]):
            vs += [(x, y0, z), (X, y1, Z)]; ns += [(nx * n0[0], n0[1], nz * n0[0]), (nx * n1[0], n1[1], nz * n1[0])]; cs += [s0, s1]
        for i in range(m):
            j = (i + 1) % m; a, b, c, d = base + 2 * i, base + 2 * j, base + 2 * j + 1, base + 2 * i + 1
            if math.hypot(P[r][i][0] - P[r][j][0], P[r][i][1] - P[r][j][1]) < 1e-5: continue
            ts += [(a, d, c), (a, c, b)]
    y, o, s = profile[-1]; base = len(vs)
    vs += [(x, y, z) for x, z, _, _ in P[-1]] + [(0, y, 0)]; ns += [(0, 1, 0)] * (m + 1); cs += [s] * (m + 1)
    ts += [(base + i, base + m, base + (i + 1) % m) for i in range(m)]
    return np.array(vs), np.array(ns, float), np.array(cs, float), np.array(ts)


def orient(v, n, t):
    f = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); bad = (f * n[t].mean(1)).sum(1) < 0
    t = t.copy(); t[bad] = t[bad][:, ::-1]; return t


def rounded(y0, y1, o0, o1, r, s0=1.0, s1=1.0, steps=3):
    """Profile of a course: upright face from y0 to y1 with a soft top edge, then in to o1."""
    out = [(y0, o0, s0), (y1 - r, o0, s1)]
    for i in range(1, steps + 1):
        a = math.pi / 2 * i / steps; out.append((y1 - r + r * math.sin(a), o0 - r + r * math.cos(a), s1))
    return out + [(y1, o0 - r, s1), (y1, o1, .80)]


def plate_mesh():
    prof = rounded(STONE_TOP - .01, PLATE_Y, -.13, -.3, .035)
    v, n, s, t = sweep(prof[:-1], lambda o: oval(1.62, 2.35, 1.42, o), None)
    c = np.array(BRONZE_DEEP) + (np.array(BRONZE) - np.array(BRONZE_DEEP)) * (0.62 * s)[:, None]
    return v, n, c, orient(v, n, t)


def oval(x0, x1, hz, o):
    e = []
    for a in np.linspace(90, -90, 19):
        r = math.radians(a); ex, ez = math.cos(r), math.sin(r); nx, nz = ex / (x1 - x0), ez / hz; L = math.hypot(nx, nz)
        e.append((x0 + (x1 - x0) * ex + o * nx / L, hz * ez + o * nz / L, nx / L, nz / L))
    return e + [(-x, -z, -nx, -nz) for x, z, nx, nz in e]


def bead(path, r, closed=True, flat=.8):
    """A half-round moulding along path rows (point, outward normal)."""
    m = len(path); vs, ns, ts = [], [], []; k = 5
    for i in range(m):
        p, n = path[i]; a = path[(i - 1) % m][0] if closed or i else p; b = path[(i + 1) % m][0] if closed or i < m - 1 else p
        d0, d1 = unit(p - a) if np.linalg.norm(p - a) > 1e-9 else unit(b - p), unit(b - p) if np.linalg.norm(b - p) > 1e-9 else unit(p - a)
        d = unit(d0 + d1); s = np.cross(n, d); w = 1 / max(.5, d @ d1)
        for j in range(k):
            a = math.pi * (.12 + .76 * j / (k - 1)); c_, s_ = math.cos(a), math.sin(a)
            vs.append(p + s * c_ * r * w + n * s_ * r * flat); ns.append(unit(s * c_ + n * s_ * 1.0))
    for i in range(m if closed else m - 1):
        for j in range(k - 1):
            a, b = i * k + j, ((i + 1) % m) * k + j; ts += [(a, b, b + 1), (a, b + 1, a + 1)]
    v, n = np.array(vs), np.array(ns); s = np.tile([.92, .98, 1.04, .98, .92], m); t = np.array(ts)
    return v, n, s, orient(v, n, t)


def soft_box(c, h, r, seg=2, R=np.eye(3)):
    me = bpy.data.meshes.new("b"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    for w in bm.verts: w.co = [w.co[i] * h[i] for i in range(3)]
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=r, segments=seg, affect="EDGES", profile=.5)
    bmesh.ops.triangulate(bm, faces=list(bm.faces)); bm.normal_update()
    v = np.array([w.co[:] for w in bm.verts]); q = np.sign(v) * np.maximum(np.abs(v) - (np.array(h) - r), 0)
    n = q / np.maximum(np.linalg.norm(q, axis=1, keepdims=True), 1e-9)
    bm.verts.index_update(); t = np.array([[w.index for w in f.verts] for f in bm.faces]); bm.free()
    v, n = v @ R.T + np.array(c), n @ R.T; return v, n, np.ones(len(v)), orient(v, n, t)


def letters(text, width):
    """Closed outlines of `text`, `width` wide around the middle: [outer, hole, ...] per stroke."""
    cu = bpy.data.curves.new("t", "FONT"); cu.body = text; cu.font = bpy.data.fonts.load(os.path.abspath(FONT)); cu.resolution_u = 2; cu.space_character = 1.12
    to = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(to)
    c2 = bpy.data.curves.new_from_object(to) if hasattr(bpy.data.curves, "new_from_object") else to.to_curve(bpy.context.evaluated_depsgraph_get())
    loops = []
    for sp in c2.splines:
        q = []; bp = sp.bezier_points
        for i in range(len(bp)):
            a, b = bp[i], bp[(i + 1) % len(bp)]
            straight = (a.handle_right - a.co).cross(b.co - a.co).length < 1e-5 and (b.handle_left - b.co).cross(b.co - a.co).length < 1e-5
            for t in ((0,) if straight or (b.co - a.co).length < .05 else (0, .5)):
                w = a.co * (1 - t) ** 3 + a.handle_right * 3 * t * (1 - t) ** 2 + b.handle_left * 3 * t * t * (1 - t) + b.co * t ** 3
                if not q or math.dist(q[-1], w[:2]) > 1e-4: q.append(tuple(w[:2]))
        loops.append(np.array(q[:-1] if math.dist(q[0], q[-1]) < 1e-4 else q))
    bpy.data.objects.remove(to)
    al = np.vstack(loops); mid = (al.max(0) + al.min(0)) / 2; k = width / np.ptp(al[:, 0])
    loops = [(q - mid) * k for q in loops]
    def fatter(q, by=.010):                 # the font's thin default weight, thickened along the outline
        d = np.roll(q, -1, 0) - q; d /= np.linalg.norm(d, axis=1, keepdims=True); e = np.roll(d, 1, 0)
        n = np.stack([d[:, 1] + e[:, 1], -d[:, 0] - e[:, 0]], 1); n /= np.linalg.norm(n, axis=1, keepdims=True); return q + n * by * sign
    big = max(loops, key=lambda q: np.ptp(q[:, 0]) * np.ptp(q[:, 1]))
    sign = 1 if np.sum(big[:, 0] * np.roll(big[:, 1], -1) - big[:, 1] * np.roll(big[:, 0], -1)) > 0 else -1
    loops = [fatter(q) for q in loops]
    area = [np.sum(q[:, 0] * np.roll(q[:, 1], -1) - q[:, 1] * np.roll(q[:, 0], -1)) for q in loops]
    big = area[int(np.argmax(np.abs(area)))]
    out = [[q] for q, a in zip(loops, area) if a * big > 0]
    for q, a in zip(loops, area):
        if a * big < 0:
            for o in out:
                if (q.min(0) >= o[0].min(0)).all() and (q.max(0) <= o[0].max(0)).all(): o.append(q); break
    return out


def lettered_panel(z, facing):
    """Raised panel on the long side with WASHINGTON cut into it."""
    depth, hx, hy, cy = .05, .80, .56, 1.76
    slab = bpy.data.meshes.new("slab"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    for q in bm.verts: q.co = (q.co[0] * hx, q.co[1] * hy, depth if q.co[2] > 0 else -.02)
    bm.to_mesh(slab); bm.free()
    for outline in letters("WASHINGTON", 1.38):        # one contour at a time: the font's strokes overlap
        ob = bpy.data.objects.new("slab", slab); bpy.context.scene.collection.objects.link(ob)
        cu = bpy.data.curves.new("c", "CURVE"); cu.dimensions = "2D"; cu.fill_mode = "BOTH"; cu.extrude = .034
        for c in outline:
            sp = cu.splines.new("POLY"); sp.points.add(len(c) - 1); sp.use_cyclic_u = True
            for q, xy in zip(sp.points, c): q.co = (xy[0], xy[1], 0, 1)
        to = bpy.data.objects.new("c", cu); bpy.context.scene.collection.objects.link(to)
        lv, lt, _ = evaluated(to); bpy.data.objects.remove(to)
        cutter = bmesh_object("cut", lv + [0, 0, depth], lt)
        bm = bmesh.new(); bm.from_mesh(cutter.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(cutter.data); bm.free()
        m = ob.modifiers.new("b", "BOOLEAN"); m.operation = "DIFFERENCE"; m.object = cutter; m.solver = "EXACT"
        before = len(slab.polygons); v, t, slab = evaluated(ob); assert len(slab.polygons) > before, 'a letter was not cut'
        bpy.data.objects.remove(ob); bpy.data.objects.remove(cutter)
    P = v[t]; fn = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); L = np.linalg.norm(fn, axis=1); keep = (L > 1e-10) & (P[:, :, 2].max(1) > -.01)
    P, fn = P[keep], fn[keep] / L[keep][:, None]
    vv = P.reshape(-1, 3); nn = np.repeat(fn, 3, 0)
    s = np.where(vv[:, 2] < depth - .02, .20, np.where(np.abs(nn[:, 2]) < .5, .45, 1.03))
    s = np.where((np.abs(vv[:, 0]) > hx - .001) | (np.abs(vv[:, 1]) > hy - .001), np.where(nn[:, 2] > .5, 1.03, .9), s)
    R = np.array([[facing, 0, 0], [0, 1, 0], [0, 0, facing]], float)
    vv = vv @ R.T + V(0, cy, facing * z); nn = nn @ R.T
    return vv, nn, s, orient(vv, nn, np.arange(len(vv)).reshape(-1, 3))


def pedestal_mesh():
    parts = []
    # Steps, then the body: base course, die, architrave, cornice, attic.
    st = rounded(0, .27, 0, -.42, .05, .74, .98)[:-1] + [(.27, -.30, .72)]
    parts.append(sweep(st, lambda o: oval(1.35, 2.60, 2.20, o), None))
    st = rounded(.26, .48, 0, -.2, .05, .72, 1.0)[:-1] + [(.48, -.16, .74)]
    parts.append(sweep(st, lambda o: oval(1.40, 2.52, 1.96, o), None))
    def torus(y0, y1, o, bulge, s=1.0): return [(y0 + (y1 - y0) * i / 4, o + bulge * math.sin(math.pi * i / 4), s * (.85 + .2 * i / 4)) for i in range(5)]
    p = [(.46, .15, .72), (.80, .15, .98)] + [(.80, .15, .98)] + torus(.80, .92, .10, .045) + [(.92, .08, .86), (.98, .03, .84), (1.02, 0, .80)]
    p += [(1.12, 0, .96), (2.36, 0, .98), (2.46, 0, .84)]
    p += [(2.46, .05, .70), (2.46, .05, .95), (2.56, .05, 1.0), (2.58, .035, 1.0), (2.58, .02, .82), (2.72, .02, .74)]
    p += [(2.76, .05, .72), (2.80, .10, .72), (2.84, .125, .78), (2.84, .16, .80), (2.84, .16, .80), (2.90, .165, .92)]
    p += [(2.94, .20, .90), (2.975, .245, .92), (2.975, .27, .92), (2.975, .27, .92), (3.055, .27, 1.0), (3.085, .25, 1.05), (3.085, .25, 1.05), (3.15, .04, .92), (3.17, .0, .78)]
    p += [(3.17, 0, .78), (3.26, 0, .95), (3.52, 0, 1.0), (3.555, -.012, 1.03), (3.575, -.035, 1.05), (3.58, -.06, 1.05)]
    parts.append(sweep(p, plan, None))
    for f in (1, -1):
        parts.append(lettered_panel(BZ, f))
        fr = lambda hx, hy, cy, z, cx=0: [(V(cx + x * hx, cy + y * hy, f * z), V(0, 0, f)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        parts.append(bead(fr(.835, .595, 1.76, BZ + .004), .040))
        for e in (1, -1):                                         # pilasters with a soft capital and foot
            x = e * 1.11
            parts.append(soft_box((x, 1.72, f * BZ), (.165, .68, .065), .025))
            parts.append(bead(fr(.085, .46, 1.68, BZ + .064, x), .022))
            parts.append(soft_box((x, 1.08, f * BZ), (.20, .075, .095), .03))
            parts.append(soft_box((x, 2.415, f * BZ), (.205, .045, .105), .025))
            for g in (1, -1): parts.append(ball((x + g * .125, 2.315, f * (BZ + .055)), (.062, .062, .05)))
            parts.append(ball((x, 2.31, f * (BZ + .06)), (.055, .075, .035)))
        # A panel moulding that follows each rounded end.
        run = plan(-.008)
        arc = [(V(q[0], 0, q[1]), V(q[2], 0, q[3])) for q in run[5:28]]
        arc = [(p, n) for p, n in arc if abs(p[2]) < 1.12]
        loop = [(p + V(0, 1.165, 0), n) for p, n in arc] + [(p + V(0, 2.355, 0), n) for p, n in arc[::-1]]
        loop = [(p * V(f, 1, 1), n * V(f, 1, 1)) for p, n in loop]
        parts.append(bead(loop, .040))
    off = 0; T = []
    for v, n, s, t in parts: T.append(orient(v, n, t) + off); off += len(v)
    v = np.vstack([p[0] for p in parts]); n = np.vstack([p[1] for p in parts]); s = np.concatenate([p[2] for p in parts])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    a = np.clip((s - .2) / .8, 0, 1.1)[:, None]
    return v, n, np.clip(GRANITE_DEEP + (GRANITE - GRANITE_DEEP) * a, 0, 1), np.vstack(T)


def ball(c, r, u=8, w=5):
    vs = []; ts = []
    for i in range(w + 1):
        for j in range(u):
            a, b = math.pi * i / w, 2 * math.pi * j / u; vs.append((math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b)))
    for i in range(w):
        for j in range(u):
            a, b = i * u + j, i * u + (j + 1) % u
            if i: ts.append((a, b, b + u))
            if i < w - 1: ts.append((a, b + u, a + u))
    q = np.array(vs); n = q / np.array(r); n /= np.linalg.norm(n, axis=1, keepdims=True); v = q * r + np.array(c)
    return v, n, np.full(len(v), .98), orient(v, n, np.array(ts))


def save(name, v, n, c, t):
    v.astype("<f4").tofile(f"{OUT}/{name}.v"); n.astype("<f4").tofile(f"{OUT}/{name}.n")
    c.astype("<f4").tofile(f"{OUT}/{name}.c"); t[:, ::-1].astype("<i4").tofile(f"{OUT}/{name}.i")   # Godot winds clockwise
    print(name, "verts", len(v), "tris", len(t), "lo", v.min(0).round(3), "hi", v.max(0).round(3))


os.makedirs(OUT, exist_ok=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bronze = bronze_mesh(sculpt()); plate = plate_mesh()
off = len(bronze[0])
bronze = [np.vstack([bronze[i], plate[i]]) for i in range(3)] + [np.vstack([bronze[3], plate[3] + off])]
stone = pedestal_mesh()
save("bronze", *bronze); save("stone", *stone)
