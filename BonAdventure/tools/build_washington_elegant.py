"""Sculpts the elegant Washington statue (after Thomas Ball's equestrian Washington, Boston Public
Garden, 1869) as ONE smooth volume and writes its triangles for build_washington_elegant.gd.

    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup \
        --python tools/build_washington_elegant.py -- <output folder> [voxel size, 0.012]
    godot --headless --path . --script res://tools/build_washington_elegant.gd -- <output folder>

How it works: every anatomical part is a signed-distance shape (tapered limbs along curves,
ellipsoids, thin cloth shells); smooth unions melt them into one body, which is meshed once
(OpenVDB, bundled with Blender), simplified, and given normals straight from the volume, so there
are no seams or facets. Light, shade and patina are painted into the vertex colours.
Axes as in the town: the horse looks along +X, +Y is up, the horse's right side is +Z.
Outlines were traced by eye from side-view photographs at 1 unit = 1 town metre.
"""
import json, math, os, sys
import bpy, bmesh, numpy as np
import openvdb as vdb
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = ARGS[0] if ARGS else "/tmp"
VOXEL = float(ARGS[1]) if len(ARGS) > 1 else 0.012
BRONZE_TRIS = int(ARGS[2]) if len(ARGS) > 2 else 40000
HEAD_TRIS = 8600
HEAD_SIZE, HEAD_AT = 1.09, np.array((.19, 4.46, 0))   # a touch larger than life, reads from below
FOOT = 3.75                      # world height of the hooves
F = np.float32

# ------------------------------------------------------------------ volumes
def smin(a, b, k):
    if k <= 0: return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25

def smax(a, b, k): return -smin(-a, -b, k)

class Frame:
    """A turned local space: local = R^T (p - o) ; angle about the vertical axis."""
    def __init__(self, o=(0, 0, 0), turn=0.0, nod=0.0):
        t, n = math.radians(turn), math.radians(nod)
        ry = np.array([[math.cos(t), 0, math.sin(t)], [0, 1, 0], [-math.sin(t), 0, math.cos(t)]])
        rz = np.array([[math.cos(n), -math.sin(n), 0], [math.sin(n), math.cos(n), 0], [0, 0, 1]])
        self.r, self.o = ry @ rz, np.array(o, float)
    def world(self, p): return (np.asarray(p, float) - 0) @ self.r.T + self.o
    def local(self, X, Y, Z):
        x, y, z, r = X - F(self.o[0]), Y - F(self.o[1]), Z - F(self.o[2]), self.r.astype(F)
        return (x*r[0,0] + y*r[1,0] + z*r[2,0], x*r[0,1] + y*r[1,1] + z*r[2,1], x*r[0,2] + y*r[1,2] + z*r[2,2])
ID = Frame()

class Vol:
    def __init__(self, lo, hi, h):
        self.lo, self.h = np.array(lo, float), h
        self.n = np.ceil((np.array(hi) - self.lo) / h).astype(int) + 1
        self.a = np.full(self.n, 9.0, F)
    def box(self, lo, hi):
        i0 = np.clip(np.floor((np.array(lo) - self.lo) / self.h).astype(int), 0, self.n)
        i1 = np.clip(np.ceil((np.array(hi) - self.lo) / self.h).astype(int) + 1, 0, self.n)
        s = tuple(slice(a, b) for a, b in zip(i0, i1))
        ax = [(self.lo[i] + np.arange(i0[i], i1[i]) * self.h).astype(F) for i in range(3)]
        return s, np.meshgrid(*ax, indexing="ij", sparse=False)
    def put(self, shape, k=0.0, cut=False):
        lo, hi, f = shape
        pad = max(k, 0.03) + 2 * self.h
        s, P = self.box(np.array(lo) - pad, np.array(hi) + pad)
        if P[0].size == 0: return
        d = f(*P).astype(F)
        self.a[s] = smax(self.a[s], -d, k) if cut else smin(self.a[s], d, k)
    def raised(self, lo, hi, thick, mask, soft=0.015, src=None, k=0.0):
        """Cloth or strap lying on the surface: thickens it where mask(x,y,z) < 0."""
        s, P = self.box(lo, hi)
        base = (src if src is not None else self.a)[s]
        self.a[s] = smin(self.a[s], smax(base - F(thick), mask(*P).astype(F), soft), k)
    def sample(self, p):
        q = (np.asarray(p, float) - self.lo) / self.h
        i = np.clip(np.floor(q).astype(int), 0, self.n - 2); f = (q - i).astype(F)
        r = 0
        for c in range(8):
            o = np.array([c & 1, c >> 1 & 1, c >> 2 & 1]); w = np.prod(np.where(o, f, 1 - f), axis=1)
            j = i + o; r = r + w * self.a[j[:, 0], j[:, 1], j[:, 2]]
        return r
    def normals(self, p, e=None):
        e = e or self.h * 2.0
        g = np.stack([self.sample(p + d) - self.sample(p - d) for d in np.eye(3) * e], 1)
        return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)
    def skin_z(self, x, y, side=1, off=0.0):
        """How far out the surface lies at (x, y) on one side."""
        z = np.arange(0, 1.4, self.h / 3)
        v = self.sample(np.stack([np.full_like(z, x), np.full_like(z, y), z * side], 1))
        inside = np.nonzero(v < 0)[0]
        return side * ((z[inside[-1]] if len(inside) else 0) + off)

def curve(rows, n):
    """Catmull-Rom through rows (any columns), n pieces per span."""
    r = np.array(rows, float); r = np.vstack([2 * r[0] - r[1], r, 2 * r[-1] - r[-2]]); out = []
    for i in range(1, len(r) - 2):
        a, b, c, d = r[i-1:i+3]
        for t in np.arange(n) / n:
            out.append(0.5 * (2*b + (c-a)*t + (2*a-5*b+4*c-d)*t*t + (3*b-a-3*c+d)*t**3))
    return np.array(out + [r[-2]])

def limb(rows, n=6, side=(0, 0, 1), frame=ID, wave=None, taper_end=1.0):
    """Tapered limb along a curve. rows: x, y, z, radius in the side plane[, radius across]."""
    rows = [list(r) + ([r[3]] if len(r) == 4 else []) for r in rows]
    c = curve(rows, n); c[:, 3:] = np.maximum(c[:, 3:], 0.004)
    side = np.array(side, float); rad = c[:, 3:].max()
    w = frame.world(c[:, :3])
    def f(X, Y, Z):
        X, Y, Z = frame.local(X, Y, Z); best = None
        total = len(c) - 1
        for i in range(total):
            a, b = c[i, :3], c[i+1, :3]; ab = b - a; L2 = ab @ ab
            if L2 < 1e-12: continue
            T = ab / math.sqrt(L2); S = side - T * (side @ T); S /= np.linalg.norm(S); U = np.cross(S, T)
            px, py, pz = X - F(a[0]), Y - F(a[1]), Z - F(a[2])
            t = np.clip((px*F(ab[0]) + py*F(ab[1]) + pz*F(ab[2])) / F(L2), 0, 1)
            qx, qy, qz = px - t*F(ab[0]), py - t*F(ab[1]), pz - t*F(ab[2])
            u = qx*F(U[0]) + qy*F(U[1]) + qz*F(U[2]); s = qx*F(S[0]) + qy*F(S[1]) + qz*F(S[2]); v = qx*F(T[0]) + qy*F(T[1]) + qz*F(T[2])
            ra = F(c[i,3]) + t*F(c[i+1,3]-c[i,3]); rb = F(c[i,4]) + t*F(c[i+1,4]-c[i,4]); rm = np.minimum(ra, rb) * F(taper_end)
            if wave is not None:
                g = wave(np.arctan2(s/rb, u/ra), (i + t) / total)
                ra, rb = ra * g, rb * g
            k0 = np.sqrt((u/ra)**2 + (s/rb)**2 + (v/rm)**2) + F(1e-6)
            k1 = np.sqrt((u/ra**2)**2 + (s/rb**2)**2 + (v/rm**2)**2) + F(1e-6)
            d = k0 * (k0 - 1) / k1
            best = d if best is None else np.minimum(best, d)
        return best
    return w.min(0) - rad, w.max(0) + rad, f

def ball(c, r, tilt=0.0, frame=ID, yaw=0.0):
    """Ellipsoid; tilt turns it in the side plane, yaw about the vertical."""
    r = np.array(r if np.ndim(r) else [r]*3, float); own = Frame(c, yaw, tilt); w = frame.world(c)
    def f(X, Y, Z):
        x, y, z = own.local(*frame.local(X, Y, Z))
        k0 = np.sqrt((x/F(r[0]))**2 + (y/F(r[1]))**2 + (z/F(r[2]))**2) + F(1e-6)
        k1 = np.sqrt((x/F(r[0]**2))**2 + (y/F(r[1]**2))**2 + (z/F(r[2]**2))**2) + F(1e-6)
        return k0 * (k0 - 1) / k1
    return w - r.max(), w + r.max(), f

def cone(a, b, ra, rb, soft=0.02, flat=1.0, frame=ID, squash_dir=None):
    """Cut cone with softly rounded rims (hooves, cuffs, holsters)."""
    a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); T = (b - a) / L
    w = np.stack([frame.world(a), frame.world(b)]); R = max(ra, rb)
    sl = math.cos(math.atan2(abs(rb - ra), L))
    def f(X, Y, Z):
        X, Y, Z = frame.local(X, Y, Z)
        px, py, pz = X - F(a[0]), Y - F(a[1]), Z - F(a[2]); v = px*F(T[0]) + py*F(T[1]) + pz*F(T[2])
        qx, qy, qz = px - v*F(T[0]), py - v*F(T[1]), pz - v*F(T[2])
        rr = np.sqrt(qx**2 + qy**2 + (qz / F(flat))**2)
        side = (rr - (F(ra) + np.clip(v / F(L), -.2, 1.2) * F(rb - ra))) * F(sl)
        return smax(side, np.abs(v - F(L/2)) - F(L/2), soft)
    return w.min(0) - R, w.max(0) + R, f

def shell(pts, r, frame=ID):
    """Thin cloth with round edges: everything within r of a dense grid of points."""
    p = frame.world(np.array(pts, float).reshape(-1, 3))
    def f(X, Y, Z):
        q = np.stack([X.ravel(), Y.ravel(), Z.ravel()], 1).astype(F); out = np.empty(len(q), F); P = p.astype(F); pp = (P*P).sum(1)
        for i in range(0, len(q), 20000):
            c = q[i:i+20000]; out[i:i+20000] = np.sqrt(np.maximum(((c*c).sum(1)[:, None] + pp - 2 * c @ P.T).min(1), 0))
        return out.reshape(X.shape) - F(r)
    return p.min(0) - r, p.max(0) + r, f

def grid(fn, nu, nv): return [fn(u, v) for u in np.linspace(0, 1, nu) for v in np.linspace(0, 1, nv)]
def lerp(a, b, t): return a + (b - a) * t
def ease(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)

# ------------------------------------------------------------------ horse
def hoof(v, top, bottom, r0, r1):
    v.put(cone(top, bottom, r0, r1, 0.035, 0.88), 0.012)

def build_horse(v):
    # Barrel: x, middle height, z, half height, half width
    v.put(limb([(1.46, 2.52, 0, .60, .47), (1.05, 2.48, 0, .74, .55), (.5, 2.39, 0, .75, .59), (-.1, 2.38, 0, .69, .59),
                (-.6, 2.46, 0, .64, .57), (-1.08, 2.52, 0, .57, .53)], 5))
    # Neck
    v.put(limb([(1.36, 2.72, 0, .66, .42), (1.62, 3.12, 0, .57, .325), (1.85, 3.45, 0, .47, .262), (2.07, 3.63, 0, .365, .225),
                (2.28, 3.66, 0, .29, .205)], 6), 0.22)
    for s in (-1, 1):
        v.put(ball((-1.1, 2.48, .27*s), (.55, .62, .335), 12), 0.11)            # haunch
        v.put(ball((1.34, 2.42, .29*s), (.36, .62, .255), -22), 0.09)            # shoulder
        v.put(ball((1.68, 2.27, .17*s), (.25, .32, .19), 15), 0.10)             # breast
    # Left fore, lifted (near side in Ball's side view); right fore, planted
    v.put(limb([(1.42, 2.12, -.33, .30, .20), (1.66, 1.88, -.34, .235, .165), (2.02, 1.77, -.34, .16, .125), (2.27, 1.70, -.34, .125, .105),
                (2.41, 1.63, -.34, .125, .108), (2.46, 1.46, -.34, .092, .085), (2.49, 1.24, -.34, .074, .066), (2.53, 1.08, -.34, .088, .078),
                (2.53, 1.00, -.34, .092, .08), (2.49, .88, -.34, .076, .072)], 5), 0.12)
    hoof(v, (2.49, .89, -.34), (2.385, .635, -.34), .092, .148)
    v.put(limb([(1.36, 2.15, .30, .33, .20), (1.23, 1.72, .32, .235, .165), (1.12, 1.35, .32, .16, .125), (1.02, 1.05, .32, .118, .108),
                (.99, .92, .32, .112, .105), (.945, .76, .32, .082, .078), (.905, .52, .32, .074, .066), (.875, .36, .32, .094, .08),
                (.90, .27, .32, .086, .076), (.955, .17, .32, .078, .074)], 5), 0.12)
    hoof(v, (.965, .20, .32), (1.02, 0, .32), .094, .15)
    # Hind legs
    v.put(limb([(-1.13, 2.25, -.31, .46, .24), (-1.32, 1.85, -.33, .315, .20), (-1.52, 1.50, -.33, .20, .145), (-1.72, 1.25, -.33, .142, .115),
                (-1.87, 1.10, -.33, .125, .10), (-1.93, .93, -.33, .10, .085), (-1.96, .68, -.33, .078, .07), (-2.0, .43, -.33, .09, .078),
                (-2.02, .34, -.33, .097, .082), (-1.96, .18, -.33, .08, .075)], 5), 0.12)
    v.put(limb([(-1.76, 1.36, -.33, .035, .035), (-1.90, 1.27, -.33, .055, .05), (-1.97, 1.17, -.33, .055, .055), (-1.985, 1.0, -.33, .04, .045)], 4), 0.07)
    hoof(v, (-1.955, .20, -.33), (-1.90, 0, -.33), .097, .152)
    v.put(limb([(-.92, 2.25, .31, .45, .24), (-.80, 1.82, .33, .315, .20), (-.86, 1.50, .33, .205, .145), (-.95, 1.24, .33, .15, .115),
                (-1.01, 1.04, .33, .128, .10), (-.93, .87, .33, .098, .085), (-.75, .66, .33, .078, .07), (-.58, .44, .33, .09, .078),
                (-.525, .36, .33, .095, .082), (-.49, .20, .33, .08, .075)], 5), 0.12)
    v.put(limb([(-1.03, 1.36, .33, .035, .035), (-1.12, 1.2, .33, .05, .05), (-1.13, 1.06, .33, .055, .055), (-1.02, .88, .33, .04, .045)], 4), 0.07)
    hoof(v, (-.49, .21, .33), (-.47, 0, .33), .097, .152)

    h = Frame((2.28, 0, 0), -13)                                  # head turned a little to its right
    o = lambda x, y, z=0: (x - 2.28, y, z)
    v.put(limb([(*o(2.44, 3.66), .285, .185), (*o(2.46, 3.42), .315, .20), (*o(2.45, 3.12), .235, .148), (*o(2.415, 2.87), .172, .118),
                (*o(2.40, 2.745), .15, .122)], 6, frame=h), 0.10)
    for s in (-1, 1):
        v.put(ball(o(2.37, 3.40, .125*s), (.20, .22, .09), 0, h), 0.05)                     # cheek
        v.put(limb([(*o(2.60, 3.30, .135*s), .03), (*o(2.51, 3.02, .115*s), .022)], 4, frame=h), 0.06)  # cheekbone
        v.put(ball(o(2.55, 3.50, .150*s), (.11, .05, .045), 4, h), 0.06)                      # soft brow
        v.put(ball(o(2.565, 3.435, .205*s), (.080, .058, .024), 3, h), 0.03, cut=True)                   # brow
        v.put(ball(o(2.56, 3.435, .168*s), (.062, .046, .032), 3, h), 0.006)
        v.put(limb([(*o(2.632, 3.420, .172*s), .010), (*o(2.565, 3.480, .196*s), .015), (*o(2.490, 3.430, .190*s), .010)], 5, frame=h), 0.012)   # upper lid                  # eye
        v.put(ball(o(2.475, 2.735, .10*s), (.05, .07, .034), 20, h), 0.04)                    # nostril wing
        v.put(ball(o(2.485, 2.73, .138*s), (.030, .044, .028), 20, h), 0.015, cut=True)
        v.put(limb([(*o(2.50, 3.78, .10*s), .075, .06), (*o(2.57, 3.90, .125*s), .074, .062), (*o(2.655, 4.02, .135*s), .05, .045), (*o(2.72, 4.13, .125*s), .012, .012)], 6, frame=h), 0.03)
        v.put(limb([(*o(2.625, 3.89, .145*s), .035, .036), (*o(2.70, 4.00, .15*s), .026, .026), (*o(2.745, 4.09, .13*s), .006, .006)], 5, frame=h), 0.015, cut=True)
    v.put(limb([(*o(2.36, 2.63, -.2), .009), (*o(2.44, 2.685, -.15), .009)], 2, frame=h), 0.01, cut=True)
    v.put(limb([(*o(2.36, 2.63, .2), .009), (*o(2.44, 2.685, .15), .009)], 2, frame=h), 0.01, cut=True)
    v.bare = v.a.copy()                                            # the skin, for things lying on it
    return h, o

def tack(v, h, o):
    """Bridle, breast strap, girth and saddle cloth: raised bands on the skin."""
    lx = lambda X, Y, Z: h.local(X, Y, Z)
    def band(p, q, w, ends):
        p, q = np.array(p) - [2.28, 0], np.array(q) - [2.28, 0]; d = (q - p) / np.linalg.norm(q - p)
        def m(X, Y, Z):
            x, y, z = lx(X, Y, Z); a = (x-p[0])*d[0] + (y-p[1])*d[1]; b = (x-p[0])*-d[1] + (y-p[1])*d[0]
            r = np.abs(b) - w
            return np.maximum(r, np.maximum(-a, a - np.linalg.norm(q - p))) if ends else r
        return m
    lo, hi = (1.9, 2.5, -.6), (3.0, 4.1, .6)
    v.raised(lo, hi, .02, band((2.36, 3.95), (2.33, 2.88), .026, True), src=v.bare)
    v.raised(lo, hi, .02, band((2.37, 3.70), (2.95, 3.74), .026, True), src=v.bare)
    v.raised(lo, hi, .018, band((2.235, 3.085), (2.80, 3.16), .024, True), src=v.bare)
    # breast strap and girth
    n = np.array([.42, .9]); n /= np.linalg.norm(n)
    v.raised((.8, 2.2, -.8), (2.1, 3.2, .8), .030, lambda X, Y, Z: np.abs((X-1.93)*n[0] + (Y-2.50)*n[1]) - .045, .035, src=v.bare)
    v.raised((.4, 1.5, -.8), (1.0, 2.6, .8), .02, lambda X, Y, Z: np.abs(X - .66) - .06, .03, src=v.bare)
    # Saddle cloth: rounded rectangle seen from the side, with a raised border
    def cloth(m):
        def f(X, Y, Z):
            cx, cy, hx, hy, r = -.02, 2.80, .60, .57, .16
            x = X - cx + (Y - cy) * .10; qx, qy = np.abs(x) - hx + r + m, np.abs(Y - cy) - hy + r + m
            return np.sqrt(np.maximum(qx, 0)**2 + np.maximum(qy, 0)**2) + np.minimum(np.maximum(qx, qy), 0) - r
        return f
    lo, hi = (-.9, 2.0, -.8), (.9, 3.5, .8)
    v.raised(lo, hi, .034, cloth(0), .02, src=v.bare)
    v.raised(lo, hi, .052, lambda X, Y, Z: np.maximum(cloth(.02)(X, Y, Z), -cloth(.085)(X, Y, Z)), .018, src=v.bare)

def hair(v, h, o):
    """Mane: long S-shaped locks falling to the right, a combed crest, a forelock; tail in one sweep."""
    crest = curve([(2.44, 3.93), (2.2, 3.985), (1.95, 3.95), (1.68, 3.80), (1.42, 3.62), (1.18, 3.43), (.98, 3.27)], 8)
    v.put(limb([(x, y - .035, .015, .055, .075) for x, y in crest[::3]], 3, wave=lambda a, t: 1 + F(.13) * np.sin(3*a + 95*t)), .035)
    n = 13
    for i in range(n):
        t = i / (n - 1); x, y = crest[int(3 + t * (len(crest) - 7))]
        long = (.62 + .20 * math.sin(t * math.pi)) * (1.0 - .10 * (i % 2)) * (1 - .3 * t)
        dx, dy = -.40 - .12 * math.sin(i * 2.1), -.92
        rows = []
        for j, (s, r) in enumerate([(0, .05), (.22, .072), (.48, .07), (.75, .048), (1, .010)]):
            bend = .055 * math.sin(s * 5.6 + i * .9)
            px, py = x + dx * long * s + bend, y - .03 + dy * long * s
            z = v.skin_z(px, py, 1, .012) if s > .05 else max(.03, v.skin_z(px, py - .05, 1, -.03))
            rows.append((px, py, z, r, .035 if s < 1 else .012))
        v.put(limb(rows, 5), .02)
    for s, dx in ((-.035, .0), (.03, .02), (0, -.03)):             # forelock
        v.put(limb([(*o(2.56, 3.90, s*.6), .05), (*o(2.72, 3.80, s), .045), (*o(2.785 + dx*.4, 3.64, s*1.6), .032), (*o(2.765 + dx, 3.50, s*2.2), .008)], 5, frame=h), .025)
    def comb(a, t):
        fade = ease(t * 6)
        return 1 + fade * (F(.11) * np.sin(7*a + 6.0*t) + F(.045) * np.sin(12*a - 7*t))
    v.put(limb([(-1.36, 2.93, 0, .10, .10), (-1.60, 3.00, 0, .125, .115), (-1.85, 2.93, 0, .20, .15), (-2.06, 2.66, 0, .26, .185), (-2.23, 2.30, 0, .285, .195),
                (-2.42, 1.95, 0, .27, .18), (-2.62, 1.65, 0, .20, .14), (-2.80, 1.38, 0, .11, .085), (-2.94, 1.17, 0, .015, .015)], 7, wave=comb), .05)
    for a, b, z in ((-2.72, 1.25, .07), (-2.60, 1.30, -.08)):       # two loose tips
        v.put(limb([(-2.35, 2.0, z, .12, .10), (-2.55, 1.62, z*1.2, .10, .07), (a, b, z*1.3, .012, .012)], 6), .04)

# ------------------------------------------------------------------ rider
def build_rider(v, horse):
    v.put(limb([(.20, 3.12, 0, .29, .35), (.20, 3.48, 0, .285, .31), (.215, 3.80, 0, .32, .355), (.20, 4.05, 0, .30, .40), (.165, 4.23, 0, .205, .40), (.17, 4.36, 0, .13, .20)], 6))
    v.put(limb([(.15, 4.21, -.42, .135), (.16, 4.21, .42, .135)], 3, side=(1, 0, 0)), .09)
    v.bare = v.a.copy()
    # Coat over the waistcoat: cut away to the front in a long curve, with turned-back lapels
    def opening(X, Y, Z):                                           # < 0 where the waistcoat shows
        w = .045 + .05 * np.clip((Y - 4.05) / .2, 0, 1) + .24 * np.clip((3.84 - Y) / .42, 0, 1.6)**1.5
        return smax(np.abs(Z + .02) - w, .2 - X, .02)
    v.raised((-.4, 3.05, -.6), (.8, 4.42, .6), .034, lambda X, Y, Z: -opening(X, Y, Z), .022, src=v.bare)
    def lapel(X, Y, Z):
        w = opening(X, Y, Z); outer = .055 + .11 * np.clip((Y - 3.72) / .45, 0, 1)
        return np.maximum(np.maximum(-w + .004, w - outer), np.maximum(3.74 - Y, (Y - 4.33) * .9 + np.abs(Z) * .45))
    v.raised((.15, 3.6, -.6), (.8, 4.42, .6), .070, lapel, .035, src=v.bare)
    # Skirts of the coat, flaring over the saddle into two tails with a few long folds
    def skirt(side):
        def f(u, t):
            a = math.radians(lerp(58, 176, u)); g = ease(t)
            fold = .055 * g * math.cos(u * 17 + .2)
            ax, bz = lerp(.305, .40, g) + fold, lerp(.335, .665, g) + fold
            drop = lerp(3.52, 2.74 + .34 * (1 - u)**5 - .05 * math.sin(u * math.pi) + .06 * u, t)
            back = -.10 * g * (1 - u)
            return (.19 - .07 * g + ax * math.cos(a) + back, drop, side * bz * math.sin(a))
        return f
    for s in (-1, 1): v.put(shell(grid(skirt(s), 74, 56), .024), .02)
    # Turned-up standing collar and the stock under it
    def collar(u, t):
        a = math.radians(lerp(42, 318, u)); r = .165 + .035 * t
        return (.155 + r * math.cos(a) - .02 * t, 4.33 + (.19 + .02 * math.cos(a)) * t, r * .95 * math.sin(a))
    v.put(shell(grid(collar, 90, 18), .022), .025)
    v.put(limb([(.18, 4.30, 0, .12, .125), (.205, 4.56, 0, .118, .118)], 5), .02)
    v.put(limb([(.27, 4.43, 0, .05, .06), (.345, 4.33, 0, .05, .08), (.42, 4.20, 0, .03, .055), (.47, 4.10, 0, .01, .02)], 5), .02)   # jabot
    # Epaulettes: a smooth pad and a skirt of thick soft cords
    for s in (-1, 1):
        v.put(ball((.15, 4.335, .40*s), (.155, .045, .19), 0), .02)
        for i in range(11):
            a = math.radians(-105 + 210 * i / 10); cx, cz = .15 + .145 * math.sin(a), s * (.445 + .135 * math.cos(a))
            v.put(limb([(cx, 4.335, cz, .030), (.15 + .168*math.sin(a), 4.27, s*(.445 + .162*math.cos(a)), .030), (.15 + .175*math.sin(a), 4.165, s*(.445 + .172*math.cos(a)), .024)], 3), .012)
    # Left arm holds the reins, right arm holds the sword out to the side
    L = [(.14, 4.18, -.45, .148), (.08, 3.95, -.545, .142), (.055, 3.75, -.595, .128), (.13, 3.655, -.59, .124), (.34, 3.62, -.475, .114), (.58, 3.59, -.30, .092)]
    R = [(.14, 4.18, .45, .148), (.04, 3.97, .595, .142), (-.035, 3.76, .73, .128), (-.005, 3.63, .80, .124), (.14, 3.55, .86, .114), (.36, 3.47, .92, .092)]
    for A in (L, R):
        v.put(limb(A, 7, wave=lambda a, t: 1 + F(.045) * np.exp(-((t - F(.52)) / F(.2))**2) * np.sin(58*t + 1.2*np.sin(a))), .05)
        a, b = np.array(A[-2][:3]), np.array(A[-1][:3]); d = b - a
        v.put(cone(a + d*.42, a + d*.98, .137, .128, .03), .008)     # cuff
    def fist(c, along, out, s):
        c, along, out = np.array(c), np.array(along, float), np.array(out, float); along /= np.linalg.norm(along); out /= np.linalg.norm(out)
        v.put(limb([(*(c - out*.10), .062), (*c, .072)], 3), .03)
        for i in range(4):
            k = c + along * (.052 - .035*i) + out * .035
            up = np.cross(along, out)
            v.put(limb([(*(k + up*.055*s), .027), (*(k + out*.045), .029), (*(k - up*.05*s), .025)], 3), .012)
        v.put(limb([(*(c + along*.05 - out*.03), .03), (*(c + along*.085 + out*.03), .027), (*(c + along*.07 + out*.075), .022)], 3), .012)
    fist((.72, 3.56, -.17), (.25, .85, .1), (.8, -.2, .5), 1)
    hilt, tip = np.array((.50, 3.43, .945)), np.array((1.04, 3.98, -.50)); sd = (tip - hilt) / np.linalg.norm(tip - hilt)
    fist(hilt - np.array((.03, 0, 0)), sd, (.95, -.1, .3), 1)
    v.put(limb([(*(hilt - sd*.16), .033), (*(hilt + sd*.10), .026)], 2), .01)
    v.put(ball(hilt - sd*.18, .045), .01)
    v.put(limb([(*(hilt + sd*.12 + np.array(p)), .022) for p in ((0, .10, .03), (0, 0, 0), (0, -.10, -.03))], 3), .01)
    v.put(limb([(*(hilt + sd*.1), .050, .020), (*(hilt + sd*.9), .046, .020), (*(tip - sd*.14), .040, .018), (*tip, .006, .006)], 3, side=(.75, -.6, 0)), .006)
    # Legs: breeches, high boots with a turned top, stirrups
    for s in (-1, 1):
        v.put(limb([(.22, 3.10, .27*s, .235, .22), (.52, 3.05, .48*s, .215, .19), (.79, 2.87, .655*s, .175, .16), (.85, 2.72, .70*s, .155, .145)], 7), .05)
        v.put(limb([(.845, 2.80, .70*s, .158, .148), (.835, 2.52, .725*s, .165, .15), (.875, 2.24, .745*s, .14, .13), (.94, 1.98, .755*s, .108, .102), (.95, 1.84, .755*s, .115, .10)], 6), .02)
        v.put(limb([(.93, 1.82, .755*s, .10, .09), (1.12, 1.82, .78*s, .098, .092), (1.29, 1.785, .80*s, .078, .092), (1.42, 1.77, .815*s, .052, .062)], 6), .04)
        v.put(cone((.905, 1.78, .752*s), (.90, 1.685, .752*s), .085, .08, .02), .01)
        v.put(cone((.845, 2.76, .705*s), (.838, 2.545, .722*s), .188, .180, .035, .94), .01)
        i0 = np.array((1.17, 1.70, .79*s))
        v.put(limb([(*(i0 + (0, .43, -.01*s)), .018), (*(i0 + (0, .34, -.10)), .021), (*(i0 + (0, .16, -.135)), .021), (*(i0 + (0, .0, -.125)), .026, .03), (*i0, .026, .045),
                    (*(i0 + (0, .0, .125)), .026, .03), (*(i0 + (0, .16, .135)), .021), (*(i0 + (0, .34, .10)), .021), (*(i0 + (0, .43, -.01*s)), .018)], 5, side=(1, 0, 0)), .008)
        v.put(limb([(1.17, 2.13, .78*s, .034, .014), (1.08, 2.42, .76*s, .034, .014), (.93, 2.72, .66*s, .034, .014)], 5), .008)
        # Holster under its fur cover
        z = lambda x, y, e: horse.skin_z(x, y, s, e)
        v.put(limb([(.92, 3.10, z(.92, 3.10, .05), .125), (1.10, 2.92, z(1.10, 2.92, .06), .10), (1.27, 2.74, z(1.27, 2.74, .07), .072)], 5), .02)
        v.put(ball((1.285, 2.725, z(1.27, 2.74, .07)), (.05, .08, .08), 45), .008)
        v.put(limb([(.70, 3.23, z(.8, 3.15, -.02), .12), (.90, 3.20, z(.9, 3.15, .03), .155), (1.06, 3.07, z(1.06, 3.05, .02), .10)], 5, wave=lambda a, t: 1 + F(.07) * np.sin(5*a + 22*t)), .02)
    v.put(ball((-.17, 3.13, 0), (.13, .16, .34)), .05)               # cantle, under the skirts
    # Scabbard on the left hip
    v.put(limb([(.47, 3.22, -.62, .05, .034), (.25, 2.42, -.735, .046, .032), (.02, 1.62, -.80, .036, .028)], 5), .006)
    v.put(ball((.012, 1.60, -.80), .045), .006); v.put(ball((.48, 3.25, -.615), (.062, .05, .05)), .006)
    for i in range(4):
        y = 3.72 - .10 * i; xs = np.arange(.2, .8, .004)
        a = v.sample(np.stack([xs, np.full_like(xs, y), np.full_like(xs, -.02)], 1)); ins = np.nonzero(a < 0)[0]
        if len(ins): v.put(ball((xs[ins[-1]], y, -.02), (.020, .026, .026)), .006)

def reins(v, h, o):
    for s in (-1, 1):
        b = h.world(o(2.33, 2.87, .135*s)); P = [(b[0], b[1], b[2])]
        for x, y in ((2.02, 2.76), (1.70, 2.87), (1.36, 3.07), (1.08, 3.27)):
            P.append((x, y, v.skin_z(x, y, s, .030)))
        P.append((.76, 3.47, -.15 + .04*s))
        v.put(limb([(*p, .032, .020) for p in P], 6), .018)
        v.put(ball(b, (.05, .05, .025), 0, ID, 13), .008)

def zones():
    """Where the small features are: (centre, radius) for the horse and for the rider's head."""
    h, f = Frame((2.28, 0, 0), -13), Frame((.215, 4.655, 0), 19, -2)
    return ([(h.world((.28, 3.44, .19*s)), .11) for s in (-1, 1)] + [(h.world((.205, 2.73, .13*s)), .075) for s in (-1, 1)],
            [(f.world((.18, .035, .058*s)), .055) for s in (-1, 1)] + [(f.world((.20, -.08, 0)), .055), (f.world((.22, -.02, 0)), .045)])

def build_head(v):
    """Calm face, tied-back hair and the cocked hat, turned a little to the rider's left."""
    h = Frame((.215, 4.655, 0), 19, -2)
    B = lambda *a: v.put(ball(a[0], a[1], a[3] if len(a) > 3 else 0, h), a[2])
    v.put(limb([(-.02, -.26, 0, .10, .105), (.0, -.05, 0, .105, .105)], 3, frame=h), 0)
    B((-.005, .07, 0), (.195, .195, .158), .04)
    B((.075, -.035, 0), (.128, .16, .128), .06)
    B((.118, -.118, 0), (.082, .058, .078), .05)
    B((.163, -.142, 0), (.034, .030, .040), .035)
    for s in (-1, 1):
        B((.128, -.035, .072*s), (.050, .052, .044), .045)
        B((.178, .064, .052*s), (.026, .012, .046), .034, -4)
        v.put(ball((.212, .026, .060*s), (.040, .025, .038), 0, h), .016, cut=True)
        B((.156, .026, .057*s), (.034, .021, .031), .003)
        v.put(limb([(.183, .034, .028*s, .008), (.190, .048, .058*s, .009), (.170, .036, .090*s, .008)], 4, side=(1, 0, 0), frame=h), .006)
        v.put(ball((.191, .026, .055*s), .0085, 0, h), .002, cut=True)          # drilled pupil
        B((.186, -.028, .021*s), (.018, .013, .013), .014)
        # rolled side curls and hair over the ears
        B((-.02, .01, .148*s), (.10, .085, .045), .03)
        B((.012, -.055, .150*s), (.078, .034, .036), .008)
        B((-.015, .008, .163*s), (.080, .032, .034), .008)
    v.put(limb([(.188, .066, 0, .017, .018), (.207, .020, 0, .018, .017), (.226, -.022, 0, .021, .020)], 4, frame=h), .018)
    v.put(limb([(.208, -.034, 0, .015, .022), (.196, -.036, 0, .015, .026)], 2, frame=h), .012)
    B((.186, -.071, 0), (.024, .011, .042), .008)
    B((.182, -.096, 0), (.024, .013, .036), .008)
    v.put(limb([(.192, -.0825, -.036, .005), (.209, -.083, 0, .0065), (.192, -.0825, .036, .005)], 4, side=(1, 0, 0), frame=h), .004, cut=True)
    B((-.11, -.01, 0), (.11, .15, .135), .04)
    v.put(limb([(-.17, -.08, 0, .060, .062), (-.215, -.19, 0, .046, .048), (-.225, -.30, 0, .050, .052), (-.215, -.42, 0, .012, .012)], 6, frame=h, wave=lambda a, t: 1 + F(.07)*np.sin(4*a + 9*t)), .02)
    B((-.215, -.165, 0), (.045, .024, .085), .012)
    # Hat: a round crown and a brim turned up high in front, lower behind, pointed at both sides
    B((-.01, .165, 0), (.198, .125, .165), .02)
    def brim(a0, a1):
        def f(u, t):
            a = lerp(a0, a1, u); c, s = math.cos(a), math.sin(a)
            side = abs(math.sin(a + .10 * s))**4.2                    # 1 at the two points
            front = max(c, 0)
            up = lerp(.205 + .062 * front**.6, .035, side); out = lerp(.050 + .025*front, .215, side)
            r0x, r0z = .205, .172; b = t ** (1.25 - .3 * side)
            curl = .035 * math.sin(t * math.pi) * (1 - side)
            return ((r0x + out*t + curl) * c - .015 + .0*side, .118 + .012*c + up * b, (r0z + out*t + curl) * s)
        return f
    v.put(shell(grid(brim(-math.pi, math.pi), 230, 34), .0135, h), .008)
    for i in range(5):                                              # cockade on the left of the front flap
        a = i * 2 * math.pi / 5
        v.put(ball((.262 + .010*math.cos(a), .255 + .030*math.sin(a), -.118 + .030*math.cos(a)), (.026, .027, .025), 0, h), .006)
    v.put(ball((.285, .255, -.122), .020, 0, h), .004)
    return h

# ------------------------------------------------------------------ meshing
FINE = 12.0
def in_zones(P, zones):
    near = np.zeros(len(P), bool)
    for c, rad in zones: near |= np.linalg.norm(P - np.array(c), axis=1) < rad
    return near

def to_object(v, name, target, others=(), fine=()):
    g = vdb.FloatGrid(9.0); band = 3 * v.h
    g.copyFromArray(np.clip(v.a, -band, band).astype(np.float32))
    p, t, q = g.convertToPolygons(0.0, 0.0)
    p = p * v.h + v.lo
    me = bpy.data.meshes.new(name); faces = [tuple(int(i) for i in f) for f in q] + [tuple(int(i) for i in f) for f in t]
    me.from_pydata(p.tolist(), [], faces); ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    # keep only pieces that are really there (drop floating crumbs)
    bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); seen = set(); parts = []
    for s in bm.verts:
        if s.index in seen: continue
        stack, part = [s], []; seen.add(s.index)
        while stack:
            x = stack.pop(); part.append(x)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y.index not in seen: seen.add(y.index); stack.append(y)
        parts.append(part)
    parts.sort(key=len, reverse=True); print(name, "pieces", [len(x) for x in parts][:12])
    for part in parts[1:]:
        c = [bm_v.co for bm_v in part]
        if len(part) < 200 or v.sample(np.array([sum(c, Vector()) / len(c)]))[0] > 0: bmesh.ops.delete(bm, geom=part, context="VERTS")
    # what lies buried inside another volume is never seen: spend no triangles there
    bm.verts.ensure_lookup_table(); at = np.array([x.co[:] for x in bm.verts]); hidden = np.zeros(len(at), bool)
    for w in others:
        inside = np.all((at > w.lo + 2*w.h) & (at < w.lo + (w.n - 3) * w.h), axis=1)
        if inside.any(): hidden[np.nonzero(inside)[0][w.sample(at[inside]) < -.03]] = True
    bmesh.ops.delete(bm, geom=[x for x, h in zip(list(bm.verts), hidden) if h], context="VERTS")
    bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(me); n = len(bm.faces); bm.free()
    if n > target:
        m = ob.modifiers.new("d", "DECIMATE"); m.ratio = target / n; m.use_collapse_triangulate = True
        near = in_zones(np.array([x.co[:] for x in me.vertices]), fine)
        if near.any():                                               # eyes, mouth, nostrils keep more triangles
            vg = ob.vertex_groups.new(name="keep"); vg.add(np.nonzero(near)[0].tolist(), 1.0, "REPLACE")
            m.vertex_group = "keep"; m.invert_vertex_group = True; m.vertex_group_factor = FINE
        me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); ob.modifiers.clear(); ob.data = me2; me = me2
    me.calc_loop_triangles()
    P = np.array([x.co[:] for x in me.vertices]); T = np.array([x.vertices[:] for x in me.loop_triangles])
    # slide the vertices back onto the true surface, then take normals from the volume
    for _ in range(2): P = P - v.normals(P) * np.clip(v.sample(P), -v.h, v.h)[:, None] * .8
    print(name, "triangles", n, "->", len(T))
    N = v.normals(P); near = in_zones(P, fine)
    if near.any(): N[near] = v.normals(P[near], v.h)
    return P, N, T

def figure():
    horse = Vol((-3.15, -.1, -.75), (3.1, 4.25, .75), VOXEL)
    h, o = build_horse(horse); tack(horse, h, o); hair(horse, h, o)
    rider = Vol((-.55, 1.5, -1.15), (1.75, 4.7, 1.2), VOXEL * .85)
    build_rider(rider, horse); reins(horse, h, o)
    head = Vol((-.4, 4.0, -.6), (.85, 5.25, .6), VOXEL * .5)
    build_head(head)
    return horse, rider, head

# ------------------------------------------------------------------ pedestal (exact mouldings, not a volume)
GRANITE, GRANITE_DARK, LETTER = (.735, .732, .715), (.690, .688, .675), (.36, .355, .35)
SIDE_X, BODY_X, BODY_Z, INSET = 1.34, 2.08, 1.13, .05      # flat side half length; the ends bow out beyond it

def plan(o, seg=10):
    """Outline (x, z) of the oblong with rounded ends, grown by o."""
    e = [(1.0, BODY_Z + o), (SIDE_X + .3*o, BODY_Z + o)]
    for i in range(seg + 1):
        a = math.pi/2 * (1 - i/seg)
        e.append((SIDE_X + .3*o + (BODY_X - SIDE_X + .7*o) * math.cos(a), (BODY_Z - INSET + o) * math.sin(a)))
    right = e + [(x, -z) for x, z in e[::-1][1:]]
    return right + [(-x, -z) for x, z in right]

def rounded(hx, hz, r, o=0, seg=5):
    q = []
    for k, (sx, sz) in enumerate(((1, 1), (1, -1), (-1, -1), (-1, 1))):
        for i in range(seg + 1):
            a = math.radians(90 - 90*k - 90*i/seg)
            q.append((sx*(hx - r) + (r + o)*math.cos(a), sz*(hz - r) + (r + o)*math.sin(a)))
    return q

class Stone:
    def __init__(self): self.f = []                                 # (three points, colour, smooth group angle)
    def tri(self, a, b, c, col): self.f.append((a, b, c, col))
    def quad(self, a, b, c, d, col): self.tri(a, b, c, col); self.tri(a, c, d, col)
    def sweep(self, prof, outline, cap=True, col=GRANITE):
        """prof: (y, grow[, colour]) from bottom to top round an outline(grow)."""
        R = [[(x, p[0], z) for x, z in outline(p[1])] for p in prof]; n = len(R[0])
        for a, b, p in zip(R, R[1:], prof[1:]):
            for i in range(n):
                j = (i+1) % n; self.quad(a[i], a[j], b[j], b[i], p[2] if len(p) > 2 else col)
        if cap:
            t = R[-1]; c = (0, prof[-1][0], 0)
            for i in range(n): self.tri(t[i], t[(i+1) % n], c, col)
    def frame(self, at, u0, u1, y0, y1, prof, nu, plate, du=1.0):
        """Raised moulding round a panel. at(u, y, out) -> point; prof: (inset, out)."""
        def loop(ins, out):
            a, b, c, d = u0 + ins*du, u1 - ins*du, y0 + ins, y1 - ins
            q = [at(lerp(a, b, i/nu), c, out) for i in range(nu)] + [at(b, lerp(c, d, i/2), out) for i in range(2)]
            return q + [at(lerp(b, a, i/nu), d, out) for i in range(nu)] + [at(a, lerp(d, c, i/2), out) for i in range(2)]
        L = [loop(*p) for p in prof]; n = len(L[0])
        for a, b in zip(L, L[1:]):
            for i in range(n): self.quad(a[i], a[(i+1) % n], b[(i+1) % n], b[i], GRANITE)
        ins, out = prof[-1]; a, b = u0 + ins*du, u1 - ins*du
        for i in range(nu):
            self.quad(at(lerp(a, b, i/nu), y0+ins, out), at(lerp(a, b, (i+1)/nu), y0+ins, out), at(lerp(a, b, (i+1)/nu), y1-ins, out), at(lerp(a, b, i/nu), y1-ins, out), plate)
    def blob(self, c, r, nu=7, nv=4):
        g = lambda i, j: (c[0] + r[0]*math.sin(math.pi*j/nv)*math.cos(2*math.pi*i/nu), c[1] + r[1]*math.cos(math.pi*j/nv), c[2] + r[2]*math.sin(math.pi*j/nv)*math.sin(2*math.pi*i/nu))
        for i in range(nu):
            for j in range(nv):
                if j < nv-1: self.tri(g(i, j), g(i+1, j+1), g(i, j+1), GRANITE)
                if j > 0: self.tri(g(i, j), g(i+1, j), g(i+1, j+1), GRANITE)

def letters():
    """WASHINGTON in own roman capitals: strokes (points, start width, end width) in a 1-high box."""
    T, t = .17, .085
    arc = lambda cx, cy, rx, ry, a, b, n=12: [(cx + rx*math.cos(math.radians(lerp(a, b, i/n))), cy + ry*math.sin(math.radians(lerp(a, b, i/n)))) for i in range(n+1)]
    foot = lambda x, y, w=.15: ([(x-w, y), (x+w, y)], .055, .055)
    G = {
        "W": (1.16, [([(.06, 1), (.36, 0)], T, T*.9), ([(.36, 0), (.60, .92)], t, t), ([(.58, .95), (.84, 0)], T, T*.9), ([(.84, 0), (1.10, 1)], t, t), foot(.07, .97), foot(1.09, .97, .12)]),
        "A": (.94, [([(.10, 0), (.47, 1)], t, t), ([(.47, 1), (.84, 0)], T, T), ([(.24, .36), (.70, .36)], t, t), foot(.10, .03, .12), foot(.84, .03, .14)]),
        "S": (.68, [(arc(.34, .745, .235, .215, 35, 270) + arc(.34, .265, .25, .225, 90, -150)[1:], .10, .10), ([(.55, .97), (.55, .74)], .05, .05), ([(.085, .03), (.085, .28)], .05, .05)]),
        "H": (.98, [([(.19, 0), (.19, 1)], T, T), ([(.79, 0), (.79, 1)], T, T), ([(.19, .52), (.79, .52)], t, t), foot(.19, .03), foot(.19, .97), foot(.79, .03), foot(.79, .97)]),
        "I": (.42, [([(.21, 0), (.21, 1)], T, T), foot(.21, .03), foot(.21, .97)]),
        "N": (1.0, [([(.17, 0), (.17, 1)], t, t), ([(.17, .98), (.81, .02)], T, T), ([(.81, 0), (.81, 1)], t, t), foot(.17, .03, .13), foot(.14, .97, .13), foot(.81, .97, .13)]),
        "G": (.98, [(arc(.50, .5, .385, .45, 42, 325, 18), .135, .135), ([(.80, .02), (.80, .46)], T*.9, T*.9), foot(.80, .45, .13), ([(.79, .97), (.79, .70)], .05, .05)]),
        "T": (.84, [([(.42, 0), (.42, 1)], T, T), ([(.05, .96), (.79, .96)], t, t), ([(.06, 1), (.06, .76)], .05, .05), ([(.78, 1), (.78, .76)], .05, .05), foot(.42, .03)]),
        "O": (1.02, [(arc(.51, .5, .40, .45, 0, 360, 22), .135, .135)])}
    x, out = 0, []
    for ch in "WASHINGTON":
        w, st = G[ch]
        for pts, a, b in st:
            p = [np.array(q, float) for q in pts]; e = []
            for i, q in enumerate(p):
                d = (p[min(i+1, len(p)-1)] - p[max(i-1, 0)]) if np.linalg.norm(p[0]-p[-1]) > 1e-6 or 0 < i < len(p)-1 else p[1] - p[-2]
                d = d / np.linalg.norm(d); h = np.array((-d[1], d[0])) * lerp(a, b, i/(len(p)-1)) / 2; e.append((q + h + (x, 0), q - h + (x, 0)))
            out += [(e[i][1], e[i+1][1], e[i+1][0], e[i][0]) for i in range(len(e)-1)]
        x += w + .10
    return out, x - .10

def pedestal():
    s = Stone(); D = GRANITE_DARK
    s.sweep([(-.05, 0), (.17, 0), (.215, -.012), (.235, -.05)], lambda o: rounded(2.6, 2.6, .22, o), col=D)
    s.sweep([(.23, 0), (.39, 0), (.43, -.012), (.45, -.05)], lambda o: rounded(2.44, 1.86, .30, o))
    s.sweep([(.44, .23), (.80, .215), (.845, .20), (.86, .17), (.885, .165), (.92, .17), (.95, .15), (.975, .095), (1.0, .055), (1.04, .05), (1.05, .012), (1.14, 0), (1.26, 0),
             (2.26, 0), (2.38, 0), (2.44, 0), (2.445, .055), (2.53, .055), (2.535, .075), (2.57, .075), (2.585, .045), (2.62, .035), (2.74, .035), (2.755, .07), (2.80, .085),
             (2.84, .13), (2.875, .20), (2.885, .255), (2.95, .262), (2.965, .275), (3.0, .275), (3.015, .255), (3.07, .10), (3.09, .07), (3.42, .065), (3.47, .05), (3.49, .02), (3.50, -.03)], plan)
    for z in (1, -1):
        X = lambda u, z=z: u * z                                       # keep the outside facing out on both sides
        flat = lambda u, y, o, z=z: (u*z, y, z*(BODY_Z + o))
        s.frame(flat, -.86, .86, 1.22, 2.27, [(0, -.01), (.0, .022), (.018, .034), (.045, .034), (.062, .018), (.085, .012)], 1, D)
        for px in (-1.18, 1.18):
            # pilaster: plinth, shaft with a narrow frame, small leafy capital
            for (hw, y0, y1, out) in ((.165, 1.04, 1.16, .062), (.135, 1.16, 2.20, .042), (.15, 2.20, 2.225, .056), (.172, 2.405, 2.45, .075)):
                q = lambda dx, y, o: flat(px + dx, y, o); b = .012
                a, c, d, e = q(-hw, y0, -.02), q(hw, y0, -.02), q(hw, y1, -.02), q(-hw, y1, -.02)
                A, C, H, E = q(-hw+b, y0+b, out), q(hw-b, y0+b, out), q(hw-b, y1-b, out), q(-hw+b, y1-b, out)
                A2, C2, H2, E2 = q(-hw, y0, out-b), q(hw, y0, out-b), q(hw, y1, out-b), q(-hw, y1, out-b)
                s.quad(A, C, H, E, GRANITE)
                for m, n, M, N, m2, n2 in ((a, c, A, C, A2, C2), (c, d, C, H, C2, H2), (d, e, H, E, H2, E2), (e, a, E, A, E2, A2)):
                    s.quad(m, n, n2, m2, GRANITE); s.quad(m2, n2, N, M, GRANITE)
            s.frame(lambda u, y, o: flat(px + u, y, o), -.082, .082, 1.23, 2.14, [(0, .040), (.004, .056), (.018, .056), (.026, .044)], 1, D)
            a, c = [(-.13, 2.225, .03), (.13, 2.225, .03), (.165, 2.41, .065), (-.165, 2.41, .065)], None
            p = [flat(px + dx, y, o) for dx, y, o in a]; s.quad(*p, D)
            for sx in (-1, 1):
                i0, i1 = flat(px + sx*.13, 2.225, -.02), flat(px + sx*.165, 2.41, -.02)
                j0, j1 = flat(px + sx*.13, 2.225, .03), flat(px + sx*.165, 2.41, .065)
                s.quad(*((j0, i0, i1, j1) if sx > 0 else (i0, j0, j1, i1)), D)
                s.blob(flat(px + sx*.128, 2.372, .062), (.045, .042, .035)); s.blob(flat(px + sx*.075, 2.285, .042), (.036, .06, .026))
            s.blob(flat(px, 2.30, .046), (.040, .078, .030)); s.blob(flat(px, 2.392, .070), (.028, .026, .026))
        quads, w = letters(); k = 1.40 / w; h = k * 1.25
        for q in quads: s.quad(*[flat((x - w/2)*k, 1.665 + y*h, .0165) for x, y in q], LETTER)
    for sx in (1, -1):                                              # panels on the bowed ends
        def bow(a, y, o, sx=sx):
            return (sx*(SIDE_X + (BODY_X - SIDE_X + o)*math.cos(a)), y, -sx*(BODY_Z - INSET + o)*math.sin(a))
        s.frame(bow, -1.02, 1.02, 1.22, 2.27, [(0, -.01), (.0, .020), (.018, .030), (.045, .030), (.062, .015), (.085, .010)], 14, D, 1.05)
    return s

def plinth():
    """Dark bronze ground the horse stands on."""
    s = Stone(); o0 = -.03
    s.sweep([(3.49, .03), (3.66, .03), (3.70, .025), (3.735, .0), (3.75, -.05)], lambda o: plan(o))
    return s

def arrays(faces, crease=38):
    """Points, normals (smooth below the crease angle), colours, triangles."""
    key = lambda p: tuple(round(c, 4) for c in p); at = {}; N = []
    faces = [f for f in faces if np.linalg.norm(np.cross(np.subtract(f[1], f[0]), np.subtract(f[2], f[0]))) > 1e-9]
    for i, (a, b, c, _) in enumerate(faces):
        n = np.cross(np.subtract(b, a), np.subtract(c, a)); N.append(n)
        for p in (a, b, c): at.setdefault(key(p), []).append(i)
    N = np.array(N); U = N / np.linalg.norm(N, axis=1, keepdims=True); lim = math.cos(math.radians(crease))
    idx, P, Q, C, T = {}, [], [], [], []
    for i, (a, b, c, col) in enumerate(faces):
        t = []
        for p in (a, b, c):
            near = [j for j in at[key(p)] if U[j] @ U[i] > lim]; n = N[near].sum(0); n /= np.linalg.norm(n)
            k = (key(p), tuple(np.round(n, 2)), col)
            if k not in idx: idx[k] = len(P); P.append(p); Q.append(n); C.append(col)
            t.append(idx[k])
        T.append(t)
    return np.array(P, float), np.array(Q), np.array(C, float), np.array(T)

# ------------------------------------------------------------------ painting
def occlusion(P, N, tree, reach=1.0, rays=56):
    """Open sky seen by each vertex, 0..1 (near things count more)."""
    rng = np.random.default_rng(4); d = rng.normal(size=(rays, 3)); d /= np.linalg.norm(d, axis=1, keepdims=True); out = np.zeros(len(P))
    for i, (p, n) in enumerate(zip(P, N)):
        o = Vector(p + n * .012); tot = hit = 0
        for r in d:
            c = r @ n
            q = r if c > 0 else r - 2*c*n; w = abs(c) + .05; tot += w
            x = tree.ray_cast(o, Vector(q), reach)
            if x[0] is not None: hit += w * (1 - .75 * x[3] / reach)
        out[i] = 1 - hit / tot
    return out

rgb = lambda s: np.array([int(s[i:i+2], 16) / 255 for i in (0, 2, 4)])
DEEP, BROWN, WARM, SUN, PATINA = rgb("2c231b"), rgb("554330"), rgb("7b644a"), rgb("b0946e"), rgb("6f9a83")
mix = lambda a, b, t: a + (b - a) * np.asarray(t)[:, None]

def paint_bronze(N, ao, bend):
    """Brown bronze: dark below, warm on top, worn light on the crests, a breath of green in the folds."""
    up = N[:, 1] + .18 * np.abs(N[:, 2]) + .10 * N[:, 0]
    c = mix(DEEP, BROWN, ease((up + 1.0) / 1.25)); c = mix(c, WARM, ease((up - .05) / .75)); c = mix(c, SUN, .62 * ease((up - .55) / .6))
    c = mix(c, SUN, .60 * ease((bend - .10) / .7))
    fold = ease((.80 - ao) / .45)
    c = mix(c, PATINA, .40 * fold * ease((N[:, 1] + .55) / .8) + .22 * ease(-bend / .8))
    return c * (.50 + .50 * ease((ao - .08) / .60))[:, None]

def crest(v, P, N, T):
    """+ on ridges, - in folds."""
    e = max(.028, v.h * 1.6); lap = sum(v.sample(P + d) + v.sample(P - d) for d in np.eye(3) * e) - 6 * v.sample(P)
    b = np.clip(lap / e / e * .035, -1, 1); E = np.vstack([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    for _ in range(3):                                               # even out, so no banding along the limbs
        s, n = b.copy(), np.ones(len(b)); np.add.at(s, E[:, 0], b[E[:, 1]]); np.add.at(s, E[:, 1], b[E[:, 0]]); np.add.at(n, E.ravel(), 1); b = s / n
    return b

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    vols = figure(); meshes = []
    for v, n, t, others in zip(vols, ("horse", "rider", "head"), (BRONZE_TRIS*.51, BRONZE_TRIS*.465, HEAD_TRIS), (vols[1:2], vols[:1], ())):
        P, N, T = to_object(v, n, int(t), others, {"horse": zones()[0], "head": zones()[1]}.get(n, ())); bend = crest(v, P, N, T); bend[in_zones(P, sum(zones(), []))] *= .4
        if n == "head": P = (P - HEAD_AT) * HEAD_SIZE + HEAD_AT
        meshes.append([P + (0, FOOT, 0), N, T, bend])
    st, pl = arrays(pedestal().f), arrays(plinth().f)
    allp, allt = [], []
    for P, T in [(m[0], m[2]) for m in meshes] + [(st[0], st[3]), (pl[0], pl[3])]:
        allt += (T + sum(len(x) for x in allp)).tolist(); allp.append(P)
    tree = BVHTree.FromPolygons(np.vstack(allp).tolist(), allt)
    bronze = []
    for i, (P, N, T, b) in enumerate(meshes):
        ao = occlusion(P, N, tree)
        if i == 2: ao, b = .60 + .40 * ao, b * .45                    # keep the face calm and readable under the hat
        c = paint_bronze(N, ao, b)
        if i == 2: c = mix(c, WARM, .30 * ease((8.62 - P[:, 1]) / .06) * ease((ao - .62) / .2))
        bronze.append((P, N, c, T))
    bronze.append((pl[0], pl[1], paint_bronze(pl[1], occlusion(pl[0], pl[1], tree), np.zeros(len(pl[0]))) * .8, pl[3]))
    ao = occlusion(st[0], st[1], tree, .7); n = st[1]
    shade = (.70 + .30 * ease((ao - .15) / .7)) * (.93 + .09 * n[:, 1] + .03 * np.abs(n[:, 2]))
    stone = [(st[0], n, np.clip(st[2] * shade[:, None], 0, 1), st[3])]
    info = {}
    for name, parts in (("bronze", bronze), ("stone", stone)):
        base = np.cumsum([0] + [len(p[0]) for p in parts]); P, N, C = (np.vstack([p[i] for p in parts]) for i in range(3))
        T = np.vstack([p[3] + b for p, b in zip(parts, base)])[:, ::-1]           # Godot winds clockwise
        for k, a, t in (("p", P, F), ("n", N, F), ("c", C, F), ("t", T, np.int32)): a.astype(t).tofile(os.path.join(OUT, f"{name}.{k}"))
        info[name] = [len(P), len(T)]; print(name, "vertices", len(P), "triangles", len(T), "box", P.min(0).round(2), P.max(0).round(2))
    json.dump(info, open(os.path.join(OUT, "washington.json"), "w"))
