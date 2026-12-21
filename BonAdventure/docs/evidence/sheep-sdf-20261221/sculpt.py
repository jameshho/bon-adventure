"""Sheep sculpted as signed distance fields, traced from reference.png (1 unit = 100 sheet px).
+X = the sheep's left, faces -Y, +Z up, origin on the ground.
  python sculpt.py <out.npz> [voxel] [head turn in degrees, + = toward its left]      needs numpy, scikit-image, pillow
"""
import sys
import numpy as np
from skimage.measure import marching_cubes

OUT = sys.argv[1]
VOX = float(sys.argv[2]) if len(sys.argv) > 2 else .02
TURN = np.radians(float(sys.argv[3])) if len(sys.argv) > 3 else 0
rng = np.random.default_rng(7)

# ---------- distance helpers (P is (N,3) float32) ----------
def ell(P, c, r):
    q = P - np.asarray(c, np.float32); r = np.broadcast_to(np.asarray(r, np.float32), 3)
    a = np.linalg.norm(q / r, axis=1); b = np.linalg.norm(q / (r * r), axis=1)
    return a * (a - 1) / np.maximum(b, 1e-6)

def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * .25

def smax(a, b, k): return -smin(-a, -b, k)

def sm(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t)

def unit(v): v = np.asarray(v, float); return v / np.linalg.norm(v)

# ---------- wool ----------
def both(c, r): return [((s * c[0], c[1], c[2]), r) for s in (1, -1)]

ENV_C, ENV_R = np.array([0, -.05, 1.38]), np.array([1.13, 1.43, .96])

def on_body(view, u, z, r):
    """A puff seen at (u, z) in a view: find its depth on the body envelope."""
    R = ENV_R - .85 * np.mean(r); zz = abs((z - ENV_C[2]) / R[2])
    if view == 'side':
        d = max(0, 1 - zz ** 3.0 - abs((u - ENV_C[1]) / R[1]) ** 3.0) ** (1 / 3.0); return (d * R[0], u, z)
    d = max(0, 1 - zz ** 3.0 - abs(u / R[0]) ** 3.0) ** (1 / 3.0)
    return (u, ENV_C[1] + (-d if view == 'front' else d) * R[1], z)

HOOD = [((0, -1.47, 2.95), (.27, .28, .31)), ((0, -.98, 3.18), (.29, .30, .27)),
        ((0, -.45, 3.12), (.34, .32, .28)), ((0, -.02, 2.94), (.37, .30, .29)), ((0, .10, 2.52), (.38, .27, .25))]
HOOD += both((.28, -1.39, 2.95), (.20, .27, .25)) + both((.635, -1.02, 2.83), (.285, .32, .29))
HOOD += both((.36, -.86, 3.10), (.26, .28, .24)) + both((.42, -.36, 3.02), (.28, .30, .28))
HOOD += both((.63, -.50, 2.79), (.29, .33, .34)) + both((.50, .00, 2.66), (.30, .28, .31))
HOOD += both((.62, -.12, 2.26), (.30, .30, .30)) + both((.34, .16, 2.30), (.28, .24, .25))
HOOD = [((c[0] * .95, c[1], c[2] + (.10 if c[1] < -1.2 else .04)), r) for c, r in HOOD]
HOOD += both((.58, -.30, 2.36), (.27, .30, .30))

BODY = [(on_body('front', 0, 1.22, .42), (.46, .38, .40)), ((0, -1.02, 1.62), (.44, .32, .28)),
        ((0, .02, 2.17), (.46, .36, .27)), ((0, .62, 2.12), (.56, .42, .34)), ((0, -.2, .74), (.42, .5, .2)),
        ((0, .45, .84), (.42, .45, .2))]
def proud(c, d):
    q = np.array(c, float); o = q - [0, np.clip(q[1], -.55, .5), 1.40]; return tuple(q + o / np.linalg.norm(o) * d)
for u, z, r, d in [(.66, 1.42, .28, .03), (.60, .93, .30, -.02), (.25, .80, .30, .0)]: BODY += both(proud(on_body('front', u, z, r), d), r)
for u, z, r, d in [(.60, 1.68, .33, .03), (.47, .95, .46, .02), (.88, 1.20, .30, -.02)]: BODY += both(proud(on_body('back', u, z, r), d), r)
for y, z, r, d in [(-.95, 1.37, .27, .05), (-.76, .86, .29, .0), (-.38, 1.20, .30, .02), (.13, .94, .36, .04), (.22, 1.64, .43, .03),
                   (.84, 1.30, .41, .04), (.86, .80, .29, -.03), (-.38, 1.70, .34, -.09), (1.14, 1.74, .27, -.02), (-.24, .78, .24, -.04),
                   (.47, .74, .23, -.03), (.66, 1.92, .30, -.02)]:
    BODY += both(proud(on_body('side', y, z, r), d), r)
BODY += both((.80, -.78, 1.88), (.25, .27, .24)) + both((.38, .30, 2.13), (.36, .38, .29)) + both((.40, .96, 2.00), (.30, .30, .28))
BODY += both((.50, -.18, 1.98), (.34, .34, .28)) + both((.48, .72, .86), (.36, .36, .31)) + both((.50, -.60, .90), (.36, .36, .31))
TAIL_C = np.array([0, 1.42, 1.56])
TAIL = [(tuple(TAIL_C), (.34, .24, .35))]
for i in range(6):
    a = i * 2 * np.pi / 6 + .5 + .12 * (-1) ** i
    TAIL.append(((.22 * np.cos(a), 1.47, 1.56 + .23 * np.sin(a)), (.20 + .015 * (-1) ** i, .17, .205)))
TAIL.append(((0, 1.55, 1.58), (.25, .13, .25)))

def sink(c, r, axis, s):
    """Flatter puffs: bigger radius, centre pulled toward the body, same outer edge."""
    c = np.asarray(c, float); r = np.broadcast_to(np.asarray(r, float), 3); q = c - axis(c)
    return c - unit(q) * r.mean() * s, r * (1 + s)
def body_axis(c): return np.array([0, np.clip(c[1], -.55, .5), 1.40])
def hood_axis(c): return np.array([0, np.clip(c[1], -.9, -.45), 2.45])

PUFFS = []
def creases(v):
    """1 in the valleys between puffs, 0 on their faces."""
    a = np.full(len(v), 9., np.float32); b = a.copy(); t = a.copy()
    for c, r in TAIL: t = smin(t, ell(v, c, r), .05)
    for d in [ell(v, c, r) for c, r in PUFFS] + [t]:
        b = np.minimum(b, np.maximum(a, d)); a = np.minimum(a, d)
    ring = .55 * np.exp(-np.maximum(t, 0) / .09) * sm(.03, .06, t)          # the tail's soft shadow on the body
    return np.clip(ring + .22 * np.exp(-(b - a) / .05) + .22 * np.exp(-(b - a) / .13), 0, 1)

NECK = np.array([0, -.55, 0])
def turn(v):
    c, s = np.cos(TURN), np.sin(TURN); q = np.asarray(v, float) - NECK
    return (np.stack([q[..., 0] * c - q[..., 1] * s, q[..., 0] * s + q[..., 1] * c, q[..., 2]], -1) + NECK).astype(np.float32)

def wool_volume(ax):
    """Same as a union over the whole grid, but each puff only touches its own box."""
    vol = np.full([len(a) for a in ax], 9., np.float32)
    def add(c, r, k, target):
        r = np.broadcast_to(np.asarray(r, float), 3); m = .16
        sl = tuple(slice(max(0, int((c[i] - r[i] - m - ax[i][0]) / VOX)), max(0, int((c[i] + r[i] + m - ax[i][0]) / VOX) + 2)) for i in range(3))
        g = np.stack(np.meshgrid(*[ax[i][sl[i]] for i in range(3)], indexing='ij'), -1); sh = g.shape[:3]
        d = ell(g.reshape(-1, 3), c, r).reshape(sh); target[sl] = smin(target[sl], d, k)
    add((0, -.02, 1.40), (.88, 1.20, .74), .1, vol); add(turn((0, -.42, 2.42)), (.70, .56, .74), .12, vol)
    add((0, -.50, 1.95), (.74, .55, .5), .12, vol)
    for group, axis, s in ((BODY, body_axis, .12), (HOOD, hood_axis, .10)):
        for i, (c, r) in enumerate(group):
            c, r = sink(c, r, axis, s); c = turn(c) if group is HOOD else c; r = r * (1 + rng.uniform(-.03, .03)); PUFFS.append((c, r)); add(c, r, .022, vol)
    t = np.full_like(vol, 9.)
    for c, r in TAIL: add(c, r, .05, t)
    return np.minimum(vol, t)

# ---------- head ----------
EYE_C = np.array([.425, -1.40, 2.29], np.float32); EYE_N = np.array([.70, -.714, 0], np.float32)
def head(P):
    Q = np.abs(P * np.array([1, 0, 0], np.float32)) + P * np.array([0, 1, 1], np.float32)
    d = ell(P, (0, -.86, 2.34), (.715, .63, .78))
    d = smin(d, ell(P, (0, -1.16, 2.42), (.30, .44, .56)), .22)        # forehead and bridge
    d = smin(d, ell(Q, (.33, -.93, 2.02), (.40, .46, .43)), .22)      # cheeks
    d = smin(d, ell(P, (0, -1.52, 2.09), (.39, .44, .32)), .30)        # muzzle
    d = smin(d, ell(P, (0, -1.50, 1.87), (.24, .30, .19)), .14)        # chin
    e = Q - EYE_C; pl = e @ EYE_N; r = np.linalg.norm(e - pl[:, None] * EYE_N, axis=1)      # a soft flat facet for each eye
    return d + (pl - d) * .92 * (1 - sm(.17, .40, r)) * (1 - sm(.25, .5, np.abs(pl)))

# ---------- ears (sheep's left; mirrored later) ----------
E0, E1 = np.array([.60, -.86, 2.55]), np.array([1.33, -.34, 2.03])
EA = unit(E1 - E0); EN = np.array([.58, -.70, -.04]); EN = unit(EN - EN @ EA * EA); EW = np.cross(EN, EA)
if EW[2] < 0: EW = -EW
EL = np.linalg.norm(E1 - E0)
def ear_local(P):
    q = P - E0; return q @ EA, q @ EW, q @ EN
def ear_shape(P):
    a, w, n = ear_local(P); t = np.clip(a / EL, 0, 1)
    half = .15 + .115 * sm(0, .60, t)                       # narrow root, full rounded tip
    n2 = n - .05 * (np.abs(w) / .25) ** 2 + .05 * t         # edges curl toward the opening
    q = np.sqrt(((a - .56 * EL) / (.36 * EL)) ** 2 + ((w + .42 * half) / (half * .46)) ** 2)
    return a, w, n2, half, q
def ear(P):
    a, w, n2, half, q = ear_shape(P); c = np.clip(a, .06, EL - .26)
    d = (np.sqrt(((a - c) / .26) ** 2 + (w / half) ** 2 + (n2 / .12) ** 2) - 1) * .12
    dish = (np.sqrt(q ** 2 + ((n2 - .13) / .15) ** 2) - 1) * .10
    return smax(d, -dish, .04)
def ear_pink(P):
    a, w, n2, half, q = ear_shape(P); return (1 - sm(.80, .98, q)) * (n2 > -.03)

# ---------- legs and hooves ----------
LEGS = [(.395, -.62), (-.395, -.62), (.385, .60), (-.385, .60)]
def leg(P):
    d = np.full(len(P), 9., np.float32)
    for x, y in LEGS:
        z = P[:, 2]; r = .232 + .035 * sm(.35, 1.0, z)
        q = np.hypot(P[:, 0] - x, P[:, 1] - y - .05 * (z - .25)) - r
        d = np.minimum(d, smax(q, np.maximum(.2 - z, z - 1.1), .04))
    return d
def hoof(P):
    d = np.full(len(P), 9., np.float32)
    for x, y in LEGS:
        z = P[:, 2]; k = 1 - sm(0, .26, z)
        q = np.hypot((P[:, 0] - x) / 1.0, (P[:, 1] - y + .035 * k) / (1.05 + .03 * k)) - (.245 + .008 * k)
        b = smax(q, np.abs(z - .13) - .13, .09)
        cut = np.maximum(np.abs(P[:, 0] - x) - .008 - .008 * k, P[:, 1] - (y - .17))
        d = np.minimum(d, smax(b, -cut, .03))
    return d

# ---------- nose ----------
def nose(P):
    Q = np.abs(P * np.array([1, 0, 0], np.float32)) + P * np.array([0, 1, 1], np.float32)
    y = NOSE_Y
    d = ell(Q, (.075, y + .068, 2.135), (.08, .075, .042))
    return smin(d, ell(P, (0, y + .053, 2.075), (.055, .075, .055)), .07)

# ---------- meshing ----------
def mesh(f, lo, hi, vox=VOX):
    ax = [np.arange(a, b + vox, vox, dtype=np.float32) for a, b in zip(lo, hi)]
    shape = [len(a) for a in ax]; vol = np.empty(shape, np.float32)
    yz = np.stack(np.meshgrid(ax[1], ax[2], indexing='ij'), -1).reshape(-1, 2)
    step = max(1, 400000 // len(yz))
    for i in range(0, shape[0], step):
        xs = ax[0][i:i + step]
        P = np.concatenate([np.repeat(xs, len(yz))[:, None], np.tile(yz, (len(xs), 1))], 1)
        vol[i:i + step] = f(P).reshape(len(xs), shape[1], shape[2])
    return surface(vol, lo, vox)
def surface(vol, lo, vox):
    v, t, _, _ = marching_cubes(vol, 0, spacing=(vox,) * 3)
    return (v + np.array(lo)).astype(np.float32), t.astype(np.int32)

def cast(f, o, d, n=60):
    """March rays o + t d onto f = 0."""
    t = np.zeros(len(o))
    for _ in range(n): t += f((o + d * t[:, None]).astype(np.float32)) * .8
    return o + d * t[:, None]
def normal(f, p, e=.004):
    g = np.stack([f((p + np.eye(3)[i] * e).astype(np.float32)) - f((p - np.eye(3)[i] * e).astype(np.float32)) for i in range(3)], 1)
    return g / np.linalg.norm(g, axis=1, keepdims=True)

NOSE_Y = cast(head, np.array([[0, -3., 2.12]]), np.array([[0, 1., 0]]))[0, 1]

# ---------- surface strokes ----------
def tube(pts, rad, seg=10):
    pts = np.asarray(pts, float); n = len(pts); T = np.gradient(pts, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    up = np.array([0, -1., .01]); V = []
    for p, t, r in zip(pts, T, rad):
        a = unit(np.cross(t, up)); b = np.cross(a, t)
        for k in range(seg):
            w = 2 * np.pi * k / seg; V.append(p + r * (np.cos(w) * a + np.sin(w) * b))
    F = []
    for i in range(n - 1):
        for k in range(seg):
            a, b = i * seg + k, i * seg + (k + 1) % seg; F += [(a, b, b + seg), (a, b + seg, a + seg)]
    V += [pts[0], pts[-1]]; e = (n - 1) * seg
    for k in range(seg): F += [(n * seg, (k + 1) % seg, k), (n * seg + 1, e + k, e + (k + 1) % seg)]
    return np.array(V, np.float32), np.array(F, np.int32)[:, ::-1]

def curve(ctrl, n=28):
    """Catmull-Rom through control points."""
    c = np.asarray(ctrl, float); c = np.vstack([2 * c[0] - c[1], c, 2 * c[-1] - c[-2]]); out = []
    m = len(c) - 3
    for s in np.linspace(0, m - 1e-6, n):
        i = int(s); t = s - i; a, b, d, e = c[i:i + 4]
        out.append(.5 * (2 * b + (d - a) * t + (2 * a - 5 * b + 4 * d - e) * t * t + (3 * b - a - 3 * d + e) * t ** 3))
    return np.array(out)

def on_face(xz, lift=0.):
    """Front-view (x, z) points dropped onto the head."""
    xz = np.asarray(xz, float); o = np.stack([xz[:, 0], np.full(len(xz), -3.), xz[:, 1]], 1)
    p = cast(head, o, np.tile([0, 1., 0], (len(o), 1))); return p + normal(head, p) * lift

def join(ms):
    V, F, o = [], [], 0
    for v, f in ms: V.append(v); F.append(f + o); o += len(v)
    return np.vstack(V), np.vstack(F)
def mirror(m): v, f = m; return v * np.array([-1, 1, 1], np.float32), f[:, ::-1]
def pair(m): return join([m, mirror(m)])

# ---------- eyes: a patch lying on the head, slightly domed, with UVs for eye.png ----------
EYE_W, EYE_H = .185, .203
def eye_frame():
    n = EYE_N.astype(float); r = unit(np.cross([0, 0, 1.], n)); return cast(head, EYE_C[None] + n[None] * .4, -n[None])[0], n, r, np.array([0, 0, 1.])
def eye():
    c, n, r, u = eye_frame(); N, M = 28, 64; V = []; UV = []
    for i in range(N + 1):
        q = i / N
        for k in range(M):
            a = 2 * np.pi * k / M; V.append((q * np.cos(a), q * np.sin(a))); UV.append((.5 + .5 * q * np.cos(a), .5 + .5 * q * np.sin(a)))
    V = np.array(V); o = c + n * .5 + V[:, :1] * EYE_W * r + V[:, 1:] * EYE_H * u
    p = cast(head, o, np.tile(-n, (len(o), 1)))
    s0 = (p - c) @ n; k = np.polyfit(V[:, 1], s0, 1)[0]; p = p - n * (.6 * k * V[:, 1:])   # stand it upright
    p = p + n * (.052 * np.sqrt(np.maximum(0, 1 - (V ** 2).sum(1) * .985)) - .006)[:, None]
    p = np.vstack([p, p[-M:] - n * .14]); UV += UV[-M:]
    F = []
    for i in range(N + 1):
        for k in range(M):
            a, b = i * M + k, i * M + (k + 1) % M; F += [(a, a + M, b + M), (a, b + M, b)]
    return (p.astype(np.float32), np.array(F, np.int32)), np.array(UV, np.float32)

def eye_pt(a, q=1.):
    """A point on the eye rim, a in degrees from the outer side, going up."""
    c, n, r, u = eye_frame(); a = np.radians(a)
    o = c + n * .5 + q * np.cos(a) * EYE_W * r + q * np.sin(a) * EYE_H * u
    return cast(head, o[None], -n[None])[0], n, r, u

def lashes():
    out = []
    for a, L, bend in [(10, .062, .7), (31, .085, .75), (54, .075, .55)]:
        p, n, r, u = eye_pt(a, .985); d = np.cos(np.radians(a * .75)) * r + np.sin(np.radians(a * .75)) * u
        s = np.linspace(0, 1, 14)[:, None]
        path = p + n * .012 + d * L * s + u * L * bend * s ** 2 + n * .015 * s
        out.append(tube(path, .019 * (1 - s[:, 0] ** 2.2) + .003))
    return out

if __name__ == '__main__':
    data = {}
    def add(name, m, col=None, uv=None):
        v, f = m; data[name + '_v'], data[name + '_f'] = (v if name in ('wool', 'legs', 'hooves') else turn(v)), f
        if col is not None: data[name + '_c'] = col.astype(np.float32)
        if uv is not None: data[name + '_uv'] = uv
        print(name, len(m[0]), len(m[1]))
    lo, hi = (-1.35 - abs(TURN), -1.95, .35), (1.35 + abs(TURN), 1.95, 3.6)
    ax = [np.arange(a, b + VOX, VOX, dtype=np.float32) for a, b in zip(lo, hi)]
    wm = surface(wool_volume(ax), lo, VOX); add('wool', wm, creases(wm[0]))
    hm = mesh(head, (-1, -2.2, 1.45), (1, 0, 3.1), VOX * .8)
    v = hm[0]; x = np.abs(v[:, 0])
    bl = on_face([(.58, 2.03)])[0]
    blush = np.exp(-(np.linalg.norm(v * [1, 1, 1] - np.where(v[:, :1] > 0, 1, -1) * [bl[0], 0, 0] - [0, bl[1], bl[2]], axis=1) / .155) ** 2.6)
    add('head', hm, blush)
    em = mesh(ear, (.35, -1.35, 1.65), (1.65, -.05, 2.95), VOX * .6)
    pk = ear_pink(em[0]); n = len(em[0]); em2 = pair(em); add('ears', em2, np.concatenate([pk, pk]))
    add('legs', mesh(leg, (-.75, -1, .15), (.75, 1, 1.15), VOX * .8))
    add('hooves', mesh(hoof, (-.75, -1.05, -.05), (.75, 1, .32), VOX * .6))
    add('nose', mesh(nose, (-.22, NOSE_Y - .12, 1.94), (.22, NOSE_Y + .2, 2.24), VOX * .4))
    e, uv = eye(); ev = pair(e); add('eyes', ev, uv=np.vstack([uv, uv * [1, 1]]))
    dark = lashes()
    s = np.linspace(-1, 1, 28)
    brow = on_face(curve([(.33, 2.59), (.385, 2.628), (.445, 2.62), (.49, 2.575)]), .004)
    add('brows', pair(tube(brow, .022 * np.sqrt(np.maximum(0, 1 - np.abs(s) ** 4)) * (1 - .15 * s) + .003)))
    add('lashes', pair(join(dark)))
    mouth = on_face(curve([(0, 1.90), (.07, 1.872), (.155, 1.878), (.225, 1.92), (.262, 1.965)]), .001)
    phil = on_face(curve([(0, 2.05), (0, 1.98), (0, 1.897)]), .001)
    add('mouth', join([*[tube(m, .0085 * np.ones(28)) for m in (mouth, mouth * [-1, 1, 1], phil)]]))
    yn = NOSE_Y
    ns = cast(nose, np.array([[a, -3., z] for a, z in curve([(.14, 2.145), (.105, 2.122), (.075, 2.095)], 14)]), np.tile([0, 1., 0], (14, 1)))
    add('nostrils', pair(tube(ns, .011 * np.sqrt(1 - np.linspace(-1, 1, 14) ** 2 * .9))))
    np.savez(OUT, **data)
