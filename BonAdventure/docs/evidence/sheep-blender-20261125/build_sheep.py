"""Bon Adventure sheep: the whole build and its review sheet in one file.

Run inside Blender (the MCP for Blender add-on, or headless):
    exec(compile(open(PATH).read(), PATH, "exec"), {"__name__": "__main__", "ROUND": "r1"})
    /Applications/Blender.app/Contents/MacOS/Blender -b sheep.blend -P build_sheep.py -- r1
It rebuilds every sheep object in the "Sheep" collection from the parameter block P, saves
sheep.blend (reference packed) and writes review_<round>_1x.png / _2x.png next to this file.
Spec and measurements: SPEC.md. Units: 1 = 100 sheet px; origin on the ground under the body
centre; +X = the sheep's left, the sheep faces -Y, +Z up.
"""
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Vector

DIR = "/Users/james/Documents/Projects/apps/bon-adventure/BonAdventure/docs/evidence/sheep-blender-20261125/"
REF_PNG = os.path.normpath(DIR + "../sheep-clay-20261124/reference.png")
BLEND = DIR + "sheep.blend"

# ------------------------------------------------------------------ parameters
P = dict(
    stage="detail",
    # wool cloud: (centre xyz, radii xyz) ellipsoids, model units
    body=((0.0, 0.05, 1.43), (1.10, 1.30, 0.86)),
    tail=((0.0, 1.28, 1.62), (0.30, 0.28, 0.32)),
    hood=((0.0, -0.62, 2.50), (0.90, 0.80, 0.92)),
    neck=((0.0, -0.70, 1.75), (0.80, 0.70, 0.60)),
    # face plate
    face=((0.0, -1.20, 2.24), (0.72, 0.58, 0.60)),
    forehead=((0.0, -1.26, 2.52), (0.60, 0.46, 0.30)),
    cheek=((0.36, -1.47, 1.98), (0.36, 0.34, 0.32)),     # left cheek; mirrored
    muzzle=((0.0, -1.60, 2.02), (0.30, 0.26, 0.22)),
    chin=((0.0, -1.42, 1.76), (0.26, 0.22, 0.15)),
    face_blend=0.15, face_clear=-0.06,
    # fringe puffs (x, z, radius) over the forehead edge, mirrored list written out in full
    fringe=[(-0.64, 2.80, 0.20), (-0.40, 2.98, 0.21), (-0.14, 3.04, 0.22), (0.14, 3.04, 0.22),
            (0.40, 2.98, 0.21), (0.64, 2.80, 0.20)],
    fringe_sink=0.25, fringe_probe=0.6,
    # ears: root, unit direction (for the left ear; mirrored), length, width, thickness
    ear=dict(root=(0.68, -1.02, 2.50), dir=(0.74, 0.14, -0.70), facing=(0.45, -0.85, 0.25),
             length=0.84, width=0.48, thick=0.14, cup=0.02, pink_w=0.55),
    # legs: (x, y) of the four leg centres, radius, top z; hooves
    legs=[(-0.40, -0.62), (0.40, -0.62), (-0.40, 0.55), (0.40, 0.55)],
    leg_r=0.235, leg_top=0.95, hoof_h=0.25, hoof_r=0.255,
    shadow=((0.0, 0.05), (1.45, 1.75), 0.55),   # centre xy, radii xy, darkness
    # wool puffs (step 5)
    wool_blend=0.25, wool_res=0.018, core_shrink=0.30, crease_smooth=10,
    puff_r_body=0.36, puff_r_head=0.28, puff_gap=1.35, puff_sink=0.85,
    puff_seed=7, puff_floor=0.62, head_z=2.05,
    face_window=(0.95, 0.95, 0.02),       # x, z scale of the face ellipse kept clear, z offset
    # lighting: soft and mostly ambient like the blueprint (key W, fill W, world strength)
    light=(760.0, 80.0, 0.72), ambient="ffdcbc", key_size=14.0,
)

# Material base colours (albedo), calibrated so that under the review lighting the RENDER lands
# on the sampled blueprint colours in PAL (see calibrate()). PAL stays the target.
ALB = dict(wool="fff6ee", skin="fcd8bc", skin_lo="f7bf98", ear="f9ccad", ear_in="f3a07a",
           leg="fcd6ae", hoof="744214", blush="f8a283")

PAL = dict(wool="fce3cb", wool_hi="fef6eb", wool_lo="efc6a0", skin="fee0bf", skin_lo="fcca9d",
           ear="fce5cd", ear_in="fbc597", leg="fdcca0", hoof="9f653b", bg="fdf1e7",
           shadow="d9a983")

# ------------------------------------------------------------------ views
GROUND_Y = 528.0          # sheet y of the hoof bottoms
# name: (sheet x of the model origin, unit dir from target to eye, crop x0, y0, x1, y1)
VIEWS = {
    "three_quarter": (220.0, (0.60, -0.80, 0.09), (30, 170, 350, 545)),
    "front":         (543.0, (0.0, -1.0, 0.09), (390, 170, 690, 545)),
    "side":          (952.0, (1.0, 0.0, 0.09), (740, 170, 1120, 545)),
}

# ------------------------------------------------------------------ helpers
def lin(h):
    c = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return tuple(((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c)

def srgb(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)

def coll():
    c = bpy.data.collections.get("Sheep")
    if c is None:
        c = bpy.data.collections.new("Sheep")
        bpy.context.scene.collection.children.link(c)
    return c

def clear_sheep():
    c = coll()
    for ob in list(c.objects):
        data = ob.data
        bpy.data.objects.remove(ob, do_unlink=True)
        if data is not None and data.users == 0:
            for store in (bpy.data.meshes, bpy.data.metaballs, bpy.data.curves):
                if data.name in store and store[data.name] == data:
                    store.remove(data)
                    break
    bpy.context.view_layer.update()

def link(ob):
    coll().objects.link(ob)
    return ob

def material(name, hexcol, rough=0.7, sheen=0.0, coat=0.0, alpha=None):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*lin(hexcol), 1)
    b.inputs["Roughness"].default_value = rough
    for k, v in (("Sheen Weight", sheen), ("Coat Weight", coat), ("Specular IOR Level", 0.25)):
        if k in b.inputs:
            b.inputs[k].default_value = v
    m.diffuse_color = (*lin(hexcol), 1)
    return m

# SDF on numpy points (N x 3)
def sd_ell(p, c, r):
    c = np.asarray(c, float); r = np.asarray(r, float)
    k0 = np.linalg.norm((p - c) / r, axis=1)
    k1 = np.linalg.norm((p - c) / (r * r), axis=1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-9)

def sd_rot(p, c, r, R):
    q = (p - np.asarray(c)) @ np.asarray(R)
    r = np.asarray(r, float)
    k0 = np.linalg.norm(q / r, axis=1); k1 = np.linalg.norm(q / (r * r), axis=1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-9)

def sd_capsule_z(p, x, y, z0, z1, r):
    q = p - np.array([x, y, 0.0])
    zc = np.clip(q[:, 2], z0, z1)
    return np.sqrt(q[:, 0] ** 2 + q[:, 1] ** 2 + (q[:, 2] - zc) ** 2) - r

def sd_rcyl(p, x, y, z0, z1, r, rr):
    """Upright cylinder (radius r, z0..z1) with edges rounded by rr."""
    q = p - np.array([x, y, 0.0])
    dx = np.sqrt(q[:, 0] ** 2 + q[:, 1] ** 2) - (r - rr)
    dz = np.abs(q[:, 2] - (z0 + z1) / 2) - ((z1 - z0) / 2 - rr)
    return np.sqrt(np.maximum(dx, 0) ** 2 + np.maximum(dz, 0) ** 2) + np.minimum(np.maximum(dx, dz), 0) - rr

def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)

def quad_sphere(n):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=n - 1, use_grid_fill=True)
    v = np.array([vv.co[:] for vv in bm.verts])
    f = [[vv.index for vv in ff.verts] for ff in bm.faces]
    bm.free()
    x, y, z = v[:, 0], v[:, 1], v[:, 2]
    s = np.stack([x * np.sqrt(1 - y * y / 2 - z * z / 2 + y * y * z * z / 3),
                  y * np.sqrt(1 - z * z / 2 - x * x / 2 + z * z * x * x / 3),
                  z * np.sqrt(1 - x * x / 2 - y * y / 2 + x * x * y * y / 3)], 1)
    return s, f

def star_mesh(name, fld, centre, n=48, rmax=3.0, mat=None):
    """Mesh of the SDF surface fld(p) < 0, found along rays from `centre` (star-shaped about it)."""
    dirs, faces = quad_sphere(n)
    c = np.asarray(centre, float)
    lo = np.zeros(len(dirs)); hi = np.full(len(dirs), rmax)
    for _ in range(36):
        mid = (lo + hi) / 2
        inside = fld(c + dirs * mid[:, None]) < 0
        lo = np.where(inside, mid, lo); hi = np.where(inside, hi, mid)
    pts = c + dirs * ((lo + hi) / 2)[:, None]
    me = bpy.data.meshes.new(name)
    me.from_pydata(pts.tolist(), [], faces)
    me.update()
    for poly in me.polygons:
        poly.use_smooth = True
    ob = link(bpy.data.objects.new(name, me))
    if mat:
        me.materials.append(mat)
    return ob

# ------------------------------------------------------------------ parts
WOOL_KEYS = ("body", "tail", "hood", "neck")

def wool_field(p, shrink=0.0):
    d = None
    for key in WOOL_KEYS:
        c, r = P[key]
        e = sd_ell(p, c, np.maximum(np.asarray(r) - shrink, 0.05))
        d = e if d is None else smin(d, e, P["wool_blend"])
    return d

def _grad(f, p, h=1e-3):
    g = np.zeros_like(p)
    for i in range(3):
        dp = np.zeros(3); dp[i] = h
        g[:, i] = (f(p + dp) - f(p - dp)) / (2 * h)
    return g

def in_face_window(p):
    """Points of the hood that the face plate shows through (no puffs there)."""
    fc, fr = P["face"]
    q = ((p[:, 0] - fc[0]) / (fr[0] * P["face_window"][0])) ** 2 + \
        ((p[:, 2] - fc[2] - P["face_window"][2]) / (fr[2] * P["face_window"][1])) ** 2
    return (q < 1.0) & (p[:, 1] < fc[1] + 0.35)

def puff_layout():
    """Even puffs over the blockout surface: random surface samples, thinned to a minimum spacing."""
    rng = np.random.default_rng(P["puff_seed"])
    pts = []
    for key in WOOL_KEYS:
        c, r = P[key]
        n = int(1400 * np.prod(r) ** (2 / 3))
        u = rng.normal(size=(n, 3)); u /= np.linalg.norm(u, axis=1)[:, None]
        pts.append(np.asarray(c) + u * np.asarray(r))
    p = np.concatenate(pts)
    for _ in range(8):   # project onto the union surface
        g = _grad(wool_field, p); f = wool_field(p)
        p = p - (f / np.maximum((g * g).sum(1), 1e-9))[:, None] * g
    p = p[np.abs(wool_field(p)) < 0.01]
    p = p[~in_face_window(p)]
    p = p[face_field(p) > P["face_clear"]]          # no puffs on the skin of the head's sides
    p = p[p[:, 2] > P["puff_floor"]]
    head = (p[:, 2] > P["head_z"]) & (p[:, 1] < -0.2)
    rad = np.where(head, P["puff_r_head"], P["puff_r_body"])
    order = rng.permutation(len(p))
    keep = []
    for i in order:
        if keep:
            kk = np.array(keep)
            d = np.linalg.norm(p[kk] - p[i], axis=1)
            if np.any(d < P["puff_gap"] * (rad[kk] + rad[i]) / 2):
                continue
        keep.append(i)
    keep = np.array(keep)
    n = _grad(wool_field, p[keep]); n /= np.linalg.norm(n, axis=1)[:, None]
    return p[keep], n, rad[keep]

def fringe():
    """A row of puffs along the top edge of the face, overlapping it, so the face sits in the hood."""
    out = []
    for x, z, r in P["fringe"]:
        lo, hi = -2.4, 0.0     # first crossing of the head (face or wool) along +Y, below the centre
        zp = z - r * P["fringe_probe"]
        for _ in range(40):
            m = (lo + hi) / 2
            q = np.array([[x, m, zp]])
            inside = min(face_field(q)[0], wool_field(q)[0]) < 0
            if inside: hi = m
            else: lo = m
        out.append(((x, hi + r * P["fringe_sink"], z), r))
    return out

def build_wool():
    """Hood, neck, body and tail as one wool surface: shrunk ellipsoid cores plus even round
    puffs, merged by a voxel remesh (one closed mesh, no seams) and smoothed into soft creases."""
    bm = bmesh.new()
    def sphere(c, r, seg=24):
        g = bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=1.0)
        for v in g["verts"]:
            v.co = Vector((c[0] + v.co.x * r[0], c[1] + v.co.y * r[1], c[2] + v.co.z * r[2]))
    for key in WOOL_KEYS:
        c, r = P[key]
        sphere(c, [max(v - P["core_shrink"], 0.05) for v in r], 48)
    pts, nrm, rad = puff_layout()
    for c, n, r in zip(pts, nrm, rad):
        sphere(c - n * r * P["puff_sink"], (r, r, r))
    for c, r in fringe():
        sphere(c, (r, r, r))
    me = bpy.data.meshes.new("WoolRaw"); bm.to_mesh(me); bm.free()
    raw = bpy.data.objects.new("WoolRaw", me)
    bpy.context.scene.collection.objects.link(raw)
    rm = raw.modifiers.new("Remesh", "REMESH"); rm.mode = "VOXEL"; rm.voxel_size = P["wool_res"]
    sm = raw.modifiers.new("Smooth", "SMOOTH"); sm.factor = 0.9; sm.iterations = P["crease_smooth"]
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    out = bpy.data.meshes.new_from_object(raw.evaluated_get(dg))
    bpy.data.objects.remove(raw, do_unlink=True); bpy.data.meshes.remove(me)
    out.name = "Wool"
    for poly in out.polygons:
        poly.use_smooth = True
    ob = link(bpy.data.objects.new("Wool", out))
    out.materials.append(material("Wool", ALB["wool"], rough=0.85, sheen=0.0))
    ob["puffs"] = len(pts)
    return ob

def face_field(p):
    fc, fr = P["face"]; cc, cr = P["cheek"]; mc, mr = P["muzzle"]; hc, hr = P["chin"]
    k = P["face_blend"]
    d = smin(sd_ell(p, fc, fr), sd_ell(p, *P["forehead"]), k)
    for sx in (1, -1):
        d = smin(d, sd_ell(p, (sx * cc[0], cc[1], cc[2]), cr), k)
    d = smin(d, sd_ell(p, mc, mr), k)
    return smin(d, sd_ell(p, hc, hr), k)

def build_face():
    """Round bun face, wider than tall: forehead dome, plump cheeks, short muzzle, soft chin."""
    return star_mesh("Face", face_field, P["face"][0], n=56, rmax=1.5,
                     mat=material("Skin", ALB["skin"], rough=0.55))

def two_tone(name, a_hex, b_hex, attr, rough=0.6):
    """Material mixing two palette colours by a point colour attribute (red channel)."""
    m = material(name, a_hex, rough=rough)
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    at = next((n for n in nt.nodes if n.type == "ATTRIBUTE"), None) or nt.nodes.new("ShaderNodeAttribute")
    at.attribute_name = attr
    mix = next((n for n in nt.nodes if n.type == "MIX"), None) or nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*lin(a_hex), 1); mix.inputs[7].default_value = (*lin(b_hex), 1)
    nt.links.new(at.outputs["Fac"], mix.inputs[0])
    nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    return m

def set_attr(me, name, w):
    a = me.color_attributes.get(name) or me.color_attributes.new(name, "FLOAT_COLOR", "POINT")
    c = np.zeros((len(w), 4), np.float32); c[:, 0] = w; c[:, 1] = w; c[:, 2] = w; c[:, 3] = 1
    a.data.foreach_set("color", c.ravel())

def mesh_co(me):
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)

def smooth01(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)

def build_ears():
    """Leaf ears from under the hood at brow level, drooping sideways: beige outside, a narrow
    peach strip inside a shallow cup."""
    e = P["ear"]
    m = two_tone("Ear", ALB["ear"], ALB["ear_in"], "Pink")
    L, W, T = e["length"], e["width"], e["thick"]
    for side, name in ((1, "LeftEar"), (-1, "RightEar")):
        root = np.array([side * e["root"][0], e["root"][1], e["root"][2]])
        d = np.array([side * e["dir"][0], e["dir"][1], e["dir"][2]]); d /= np.linalg.norm(d)
        f = np.array([side * e["facing"][0], e["facing"][1], e["facing"][2]])
        n_ = f - d * f.dot(d); n_ /= np.linalg.norm(n_)        # the ear's open (inner) side faces n_
        w = np.cross(d, n_)                                     # width across the ear
        R = np.array([d, w, n_]).T
        blade = (root + d * L * 0.56, (L * 0.44, W * 0.5, T * 0.5))
        stem = (root + d * L * 0.14, (L * 0.2, W * 0.26, T * 0.5))
        tip = (root + d * L * 0.82, (L * 0.2, W * 0.3, T * 0.42))
        cup = (root + d * L * 0.58 + n_ * (T * 0.5 + 0.35 * T - e["cup"]), (L * 0.36, W * 0.36, 0.35 * T))
        def fld(p):
            u = smin(sd_rot(p, *blade, R), sd_rot(p, *stem, R), 0.06)
            u = smin(u, sd_rot(p, *tip, R), 0.05)
            return np.maximum(u, -sd_rot(p, *cup, R))
        ob = star_mesh(name, fld, blade[0] - n_ * T * 0.25, n=40, rmax=1.0, mat=m)
        co = mesh_co(ob.data)
        # peach: the inside of the cup, narrowed across the ear
        q = (co - cup[0]) @ R
        band = ((q[:, 0] / (L * 0.36)) ** 2 + (q[:, 1] / (W * 0.36 * e["pink_w"])) ** 2)
        inner = (co - blade[0]) @ n_ > 0
        set_attr(ob.data, "Pink", smooth01(1.15, 0.85, band) * inner)

# ------------------------------------------------------------------ face features (step 8)
# Traced on the blueprint's FRONT view (sheet px) and projected onto the face along the front
# review camera, so they land where the blueprint draws them. Mirrored about x = MID.
MID = 544.0
FEAT = dict(
    eye=(501.5, 303.0, 12.5, 19.0, 2.6),          # centre x, y, half width, half height, dome px
    glint=(3.2, 8.0, 3.3),                        # offset toward the nose, up, radius (px)
    lashes=[[(491.0, 291.5), (487.5, 290.0), (484.5, 287.5)],
            [(490.0, 295.5), (486.0, 295.0), (482.5, 293.0)],
            [(489.5, 299.5), (485.5, 300.0), (482.0, 299.0)]],
    brow=[(492.0, 275.0), (495.0, 270.5), (500.0, 267.5), (506.5, 266.0)],
    nose=((533.5, 323.0), (554.5, 323.0), (544.0, 334.0), 4.0),   # triangle corners, rounding
    mouth_line=[(544.0, 335.0), (544.0, 343.0), (544.0, 350.0)],
    smile=[(544.0, 350.0), (537.0, 353.0), (529.5, 353.0), (522.5, 350.5), (518.0, 346.5)],
    blush=((478.0, 333.0), 14.0),
    tone=(318.0, 360.0, 0.55),                     # lower face turns skin_lo between sheet y0..y1, max
)
FCOL = dict(eye="070200", eye_low="3a220c", glint="fbf8f2", lash="24160c", brow="8c5c38",
            nose_top="f6c2a0", nose_mid="eba07c", nose_low="d98c66", mouth="8a5030", blush="ffb08a")

def face_hit(x, y, targets=("Face",)):
    """Surface under front-view sheet px (x, y): the first of `targets` the ray hits (features
    belong on the skin; the wool is only a fallback where the skin ends)."""
    o, d = view_ray("front", x, y)
    for name in targets:
        ok, hit, n, _ = bpy.data.objects[name].ray_cast(o, d)
        if ok:
            return hit, n
    return None, None

def paint(name, size, fn):
    """fn(u, v) -> sRGB rgb, u, v in -1..1 (v up). Packed image."""
    g = np.linspace(-1, 1, size)
    u, v = np.meshgrid(g, g)
    a = np.ones((size, size, 4), np.float32); a[:, :, :3] = fn(u, v)
    im = bpy.data.images.get(name) or bpy.data.images.new(name, size, size, alpha=True)
    if tuple(im.size) != (size, size): im.scale(size, size)
    im.colorspace_settings.name = "sRGB"
    im.pixels[:] = a.ravel(); im.pack()
    return im

def image_mat(name, img, rough=0.3, coat=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tex = next((n for n in nt.nodes if n.type == "TEX_IMAGE"), None) or nt.nodes.new("ShaderNodeTexImage")
    tex.image = img; tex.extension = "EXTEND"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = rough
    if "Coat Weight" in bsdf.inputs: bsdf.inputs["Coat Weight"].default_value = coat
    if "Specular IOR Level" in bsdf.inputs: bsdf.inputs["Specular IOR Level"].default_value = 0.3
    return m

def front_decal(name, centre, outline, dome, lift, half, mat, nr=12, ns=72):
    """Raised patch traced in the front view: outline(theta) -> sheet (x, y); UVs follow the
    front view, so a texture painted for the front view lands as drawn."""
    cx, cy = centre
    nc = face_hit(cx, cy)[1]
    verts, uvs = [], []
    for i in range(nr + 1):
        rho = i / nr
        h = (lift + dome * math.sqrt(max(1 - rho * rho, 0))) / 100.0
        for j in range(1 if i == 0 else ns):
            ex, ey = outline(2 * math.pi * j / ns)
            x, y = cx + (ex - cx) * rho, cy + (ey - cy) * rho
            hit, n = face_hit(x, y)
            verts.append(hit + (n + nc).normalized() * h)
            uvs.append((0.5 + (x - cx) / half[0] * 0.5, 0.5 - (y - cy) / half[1] * 0.5))
    faces = [(0, 1 + j, 1 + (j + 1) % ns) for j in range(ns)]
    for i in range(nr - 1):
        a, b = 1 + i * ns, 1 + (i + 1) * ns
        faces += [(a + j, b + j, b + (j + 1) % ns, a + (j + 1) % ns) for j in range(ns)]
    me = bpy.data.meshes.new(name)
    me.from_pydata([v[:] for v in verts], [], faces); me.update()
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        poly.use_smooth = True
        for li in poly.loop_indices:
            uvl.data[li].uv = uvs[me.loops[li].vertex_index]
    me.materials.append(mat)
    return link(bpy.data.objects.new(name, me))

def catmull(pts, per=6):
    P_ = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(1, len(P_) - 2):
        p0, p1, p2, p3 = [np.array(p, float) for p in P_[i - 1:i + 3]]
        for k in range(per):
            t = k / per
            out.append(tuple(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                                    + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)))
    out.append(tuple(pts[-1]))
    return out

def front_stroke(name, pts, width, lift, mat, taper=None):
    """Round tube traced in the front view through sheet px pts, laid on the face."""
    sm = catmull(pts)
    tp = np.interp(np.linspace(0, 1, len(sm)), np.linspace(0, 1, len(taper)), taper) if taper else None
    cu = bpy.data.curves.new(name, "CURVE"); cu.dimensions = "3D"
    cu.bevel_depth = width / 200.0; cu.bevel_resolution = 4; cu.use_fill_caps = True
    sp = cu.splines.new("POLY"); sp.points.add(len(sm) - 1)
    for i, (x, y) in enumerate(sm):
        hit, n = face_hit(x, y, ("Face", "Wool"))
        p = hit + n * lift / 100.0
        sp.points[i].co = (*p, 1); sp.points[i].radius = float(tp[i]) if tp is not None else 1.0
    cu.materials.append(mat)
    return link(bpy.data.objects.new(name, cu))

def mirror_pts(pts):
    return [(2 * MID - x, y) for x, y in pts]

def eye_painter(side):
    """side +1 = the eye on screen left (glint toward the nose = +u). Dark oval, browner toward
    the bottom, one big glint up and toward the nose; no white rim."""
    ex, ey, rx, ry, _ = FEAT["eye"]; gx, gy, gr = FEAT["glint"]
    dark, low, gl = srgb(FCOL["eye"]), srgb(FCOL["eye_low"]), srgb(FCOL["glint"])
    def fn(u, v):
        t = smooth01(-0.05, -0.85, v)[..., None] * 0.9
        col = dark * (1 - t) + low * t
        r = np.sqrt(u * u + v * v)
        col = col * (1 - smooth01(0.82, 1.0, r)[..., None] * 0.5) + dark * smooth01(0.82, 1.0, r)[..., None] * 0.5
        d = np.sqrt((u * rx - side * gx) ** 2 + (v * ry - gy) ** 2)
        g = smooth01(gr + 0.5, gr - 0.5, d)[..., None]
        return col * (1 - g) + gl * g
    return fn

def build_features():
    bpy.context.view_layer.update()
    ex, ey, rx, ry, dome = FEAT["eye"]
    for side, name, cx in ((1, "EyeR", ex), (-1, "EyeL", 2 * MID - ex)):   # sheep's right eye is on screen left
        img = paint(name + "Tex", 256, eye_painter(side))
        m = image_mat(name + "Mat", img, rough=0.25, coat=0.1)
        front_decal(name, (cx, ey), lambda th, cx=cx: (cx + rx * math.cos(th), ey - ry * math.sin(th)),
                    dome, 0.4, (rx, ry), m)
    lash = material("Lash", FCOL["lash"], rough=0.5)
    for i, l in enumerate(FEAT["lashes"]):
        front_stroke("LashR%d" % i, l, 3.4, 0.9, lash, taper=[1.0, 0.75, 0.3])
        front_stroke("LashL%d" % i, mirror_pts(l), 3.4, 0.9, lash, taper=[1.0, 0.75, 0.3])
    brow = material("Brow", FCOL["brow"], rough=0.8)
    front_stroke("BrowR", FEAT["brow"], 5.0, 0.6, brow, taper=[0.4, 0.8, 1.0, 0.85])
    front_stroke("BrowL", mirror_pts(FEAT["brow"]), 5.0, 0.6, brow, taper=[0.4, 0.8, 1.0, 0.85])
    # nose: rounded triangle, peach on top to salmon at the tip
    a_, b_, c_, rr = FEAT["nose"]
    A, B, C = (np.array(v) for v in (a_, b_, c_))
    cen = (A + B + C) / 3
    def tri_sd(p):
        def seg(p, a, b):
            pa, ba = p - a, b - a
            h = np.clip(pa @ ba / (ba @ ba), 0, 1); return np.linalg.norm(pa - h * ba)
        d = min(seg(p, A, B), seg(p, B, C), seg(p, C, A))
        cr = lambda a, b: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        inside = (cr(A, B) >= 0) == (cr(B, C) >= 0) == (cr(C, A) >= 0)
        return (-d if inside else d)
    def nose_edge(th):
        lo, hi = 0.0, 30.0
        dirv = np.array([math.cos(th), -math.sin(th)])
        for _ in range(30):
            mid = (lo + hi) / 2
            if tri_sd(cen + dirv * mid) < rr: lo = mid
            else: hi = mid
        q = cen + dirv * lo
        return (q[0], q[1])
    top, midc, low = srgb(FCOL["nose_top"]), srgb(FCOL["nose_mid"]), srgb(FCOL["nose_low"])
    def nose_fn(u, v):
        t1 = smooth01(0.7, 0.0, v)[..., None]; t2 = smooth01(-0.1, -0.9, v)[..., None]
        return (top * (1 - t1) + midc * t1) * (1 - t2) + low * t2
    nm = image_mat("NoseMat", paint("NoseTex", 128, nose_fn), rough=0.35)
    half = (max(abs(A[0] - cen[0]), abs(B[0] - cen[0])) + rr, max(abs(A[1] - cen[1]), abs(C[1] - cen[1])) + rr)
    front_decal("Nose", (cen[0], cen[1]), nose_edge, 2.4, 0.4, half, nm)
    mouth = material("Mouth", FCOL["mouth"], rough=0.6)
    front_stroke("MouthLine", FEAT["mouth_line"], 2.0, 0.4, mouth)
    front_stroke("SmileR", FEAT["smile"], 2.0, 0.4, mouth, taper=[1, 1, 1, 0.9, 0.6])
    front_stroke("SmileL", mirror_pts(FEAT["smile"]), 2.0, 0.4, mouth, taper=[1, 1, 1, 0.9, 0.6])
    face_tones()

def face_tones():
    """Lower face warms to skin_lo; soft blush under the outer eye corners (point colours)."""
    face = bpy.data.objects["Face"]; me = face.data
    co = mesh_co(me)
    y0, y1, tmax = FEAT["tone"]
    # sheet y of each vertex as the front camera sees it
    eye, right, upv, fwd, (cx, cy) = view_frame("front")
    up_arr = np.array(upv[:]); ri = np.array(right[:]); e = np.array(eye[:])
    sy = cy - ((co - e) @ up_arr) * 100.0
    sx = cx + ((co - e) @ ri) * 100.0
    set_attr(me, "Tone", smooth01(y0, y1, sy) * tmax)
    (bx, by), br = FEAT["blush"]
    w = np.zeros(len(co))
    for x in (bx, 2 * MID - bx):
        w = np.maximum(w, smooth01(br, br * 0.25, np.hypot(sx - x, sy - by)))
    nrm = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("normal", nrm)
    front = smooth01(0.35, 0.7, -nrm.reshape(-1, 3)[:, 1])      # only on the front-facing cheeks
    set_attr(me, "Blush", w * front * 0.6)
    m = material("Skin", ALB["skin"], rough=0.55)
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for n in [n for n in nt.nodes if n.type in ("ATTRIBUTE", "MIX")]:
        nt.nodes.remove(n)
    at1 = nt.nodes.new("ShaderNodeAttribute"); at1.attribute_name = "Tone"
    at2 = nt.nodes.new("ShaderNodeAttribute"); at2.attribute_name = "Blush"
    m1 = nt.nodes.new("ShaderNodeMix"); m1.data_type = "RGBA"
    m1.inputs[6].default_value = (*lin(ALB["skin"]), 1); m1.inputs[7].default_value = (*lin(ALB["skin_lo"]), 1)
    m2 = nt.nodes.new("ShaderNodeMix"); m2.data_type = "RGBA"
    m2.inputs[7].default_value = (*lin(ALB["blush"]), 1)
    nt.links.new(at1.outputs["Fac"], m1.inputs[0]); nt.links.new(m1.outputs[2], m2.inputs[6])
    nt.links.new(at2.outputs["Fac"], m2.inputs[0]); nt.links.new(m2.outputs[2], bsdf.inputs["Base Color"])


def build_legs():
    ml = material("Leg", ALB["leg"], rough=0.6)
    mh = material("Hoof", ALB["hoof"], rough=0.55)
    r, top, hh, hr = P["leg_r"], P["leg_top"], P["hoof_h"], P["hoof_r"]
    for i, (x, y) in enumerate(P["legs"]):
        star_mesh("Leg%d" % i, lambda p, x=x, y=y: sd_rcyl(p, x, y, hh - 0.04, top, r, 0.12),
                  (x, y, (hh + top) / 2), n=24, rmax=1.2, mat=ml)
        star_mesh("Hoof%d" % i, lambda p, x=x, y=y: sd_rcyl(p, x, y, 0.0, hh, hr, 0.06),
                  (x, y, hh / 2), n=24, rmax=0.6, mat=mh)

def build_shadow():
    (cx, cy), (rx, ry), dark = P["shadow"]
    bpy.ops.mesh.primitive_plane_add(size=2, location=(cx, cy, 0.002))
    ob = bpy.context.active_object
    for c in ob.users_collection:
        c.objects.unlink(ob)
    link(ob); ob.name = "Shadow"; ob.scale = (rx, ry, 1)
    m = bpy.data.materials.get("Shadow") or bpy.data.materials.new("Shadow")
    m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    grad = nt.nodes.new("ShaderNodeTexGradient"); grad.gradient_type = "SPHERICAL"
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.0; ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].position = 0.9; ramp.color_ramp.elements[1].color = (dark, dark, dark, 1)
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Color"].default_value = (*lin(PAL["shadow"]), 1)
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    sep = nt.nodes.new("ShaderNodeVectorMath"); sep.operation = "SCALE"
    nt.links.new(tc.outputs["Object"], grad.inputs["Vector"])
    nt.links.new(grad.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mix.inputs["Fac"])
    nt.links.new(tr.outputs[0], mix.inputs[1]); nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    try:
        m.surface_render_method = "BLENDED"
    except Exception:
        m.blend_method = "BLEND"
    ob.data.materials.append(m)
    ob.visible_shadow = False
    return ob

def setup_scene():
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        pass
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.view_settings.exposure = 0.0
    w = sc.world or bpy.data.worlds.new("World")
    sc.world = w; w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (*lin(P["ambient"]), 1)   # warm bounce: shadows go orange, not grey
    bg.inputs["Strength"].default_value = P["light"][2]
    for ob in list(bpy.data.objects):
        if ob.type == "LIGHT" and ob.name not in ("SheepKey", "SheepFill"):
            ob.hide_render = True
    def area(name, loc, energy, size, col):
        ob = bpy.data.objects.get(name)
        if ob is None:
            ob = bpy.data.objects.new(name, bpy.data.lights.new(name, "AREA"))
            sc.collection.objects.link(ob)
        ob.data.energy = energy; ob.data.size = size; ob.data.color = col
        ob.location = loc
        ob.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        ob.hide_render = False
        return ob
    area("SheepKey", (-4.0, -7.0, 7.0), P["light"][0], P["key_size"], (1.0, 1.0, 1.0))
    area("SheepFill", (6.0, -3.0, 2.5), P["light"][1], 6.0, (1.0, 1.0, 1.0))

def ensure_reference():
    im = bpy.data.images.get("reference")
    if im is None:
        im = bpy.data.images.load(REF_PNG); im.name = "reference"
    if im.packed_file is None:
        im.pack()
    im.use_fake_user = True
    return im

def remove_old():
    """sheep.blend starts as a copy of the earlier head-only file (kept as sheep_head.blend);
    drop its objects so names stay clean."""
    keep = {"ReviewCam", "SheepKey", "SheepFill"}
    for ob in list(bpy.data.objects):
        if ob.name not in keep and coll() not in ob.users_collection:
            bpy.data.objects.remove(ob, do_unlink=True)
    bpy.data.orphans_purge(do_recursive=True)

def build():
    ensure_reference()
    clear_sheep()
    remove_old()
    setup_scene()
    build_wool(); build_face(); build_ears(); build_legs(); build_shadow()
    build_features()

# ------------------------------------------------------------------ review sheet
def _ref():
    im = ensure_reference()
    w, h = im.size
    return np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1].copy()

def view_frame(view):
    """Orthographic review camera for a view: (eye point, right, up, forward, crop centre px)."""
    x_org, d, (x0, y0, x1, y1) = VIEWS[view]
    d = Vector(d).normalized()
    right = (-d).cross(Vector((0, 0, 1))).normalized()
    upv = right.cross(-d).normalized()
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    target = right * (cx - x_org) / 100.0 + Vector((0, 0, (GROUND_Y - cy) / 100.0))
    return target + d * 20.0, right, upv, -d, (cx, cy)

def view_ray(view, x, y):
    """Ray (origin, direction) through sheet pixel (x, y) of a view's review camera."""
    eye, right, upv, fwd, (cx, cy) = view_frame(view)
    return eye + right * (x - cx) / 100.0 + upv * (cy - y) / 100.0, fwd

def render(view, scale, rect=None):
    x_org, d, (x0, y0, x1, y1) = VIEWS[view]
    d = Vector(d).normalized()
    eye, right, upv, fwd, (cx, cy) = view_frame(view)
    if rect is not None:   # a sub-rectangle of the view's crop, same projection
        x0, y0, x1, y1 = rect
        nx, ny = (x0 + x1) / 2.0, (y0 + y1) / 2.0
        eye = eye + right * (nx - cx) / 100.0 + upv * (cy - ny) / 100.0
    sc = bpy.context.scene
    cam = bpy.data.objects.get("ReviewCam")
    if cam is None:
        cam = bpy.data.objects.new("ReviewCam", bpy.data.cameras.new("ReviewCam"))
        sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(x1 - x0, y1 - y0) / 100.0
    cam.data.clip_end = 100
    cam.location = eye
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = (x1 - x0) * scale, (y1 - y0) * scale
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    path = bpy.app.tempdir + "sheep_%s_%d%s.png" % (view, scale, "r" if rect else "")
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(path, check_existing=False)
    w, h = im.size
    a = np.array(im.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1].copy()
    bpy.data.images.remove(im)
    bg = np.array([*srgb(PAL["bg"]), 1.0], np.float32)
    al = a[:, :, 3:4]
    out = a * al + bg * (1 - al)          # PNG renders are straight alpha
    out[:, :, 3] = 1
    return out, a[:, :, 3]

def up(img, s):
    return np.repeat(np.repeat(img, s, 0), s, 1)

def down(img, s):
    h, w = img.shape[0] // s * s, img.shape[1] // s * s
    return img[:h, :w].reshape(h // s, s, w // s, s, -1).mean(axis=(1, 3))

def outline(alpha, width=1):
    m = alpha > 0.5
    e = m.copy()
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        e &= np.roll(np.roll(m, dy, 0), dx, 1)
    edge = m & ~e
    for _ in range(width - 1):
        g = edge.copy()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            g |= np.roll(np.roll(edge, dy, 0), dx, 1)
        edge = g
    return edge

def pad(img, h, w, fill):
    out = np.ones((h, w, 4), np.float32) * fill
    out[:img.shape[0], :img.shape[1]] = img
    return out

def save(arr, name):
    h, w = arr.shape[:2]
    im = bpy.data.images.get("ReviewOut") or bpy.data.images.new("ReviewOut", w, h, alpha=True)
    if tuple(im.size) != (w, h):
        im.scale(w, h)
    im.pixels[:] = np.ascontiguousarray(arr[::-1]).ravel()
    im.filepath_raw = DIR + name; im.file_format = "PNG"; im.save()
    return DIR + name

def review(rnd):
    """review_<rnd>_1x.png: rows = blueprint | model | blueprint with the model's outline (blue),
    columns = 3/4, front, side at sheet scale, plus a game-distance thumbnail column.
    review_<rnd>_2x.png: each view at 2x, blueprint beside model."""
    ref = _ref()
    bg = np.array([*srgb(PAL["bg"]), 1.0], np.float32)
    gap = np.ones((375, 12, 4), np.float32) * bg
    rows = {"ref": [], "model": [], "over": []}
    big = []
    thumbs = []
    for v in ("three_quarter", "front", "side"):
        x0, y0, x1, y1 = VIEWS[v][2]
        crop = ref[y0:y1, x0:x1].copy(); crop[:, :, 3] = 1
        m1, a1 = render(v, 1)
        ov = crop.copy(); ov[outline(a1, 2)] = (0.1, 0.35, 1.0, 1.0)
        for k, im in (("ref", crop), ("model", m1), ("over", ov)):
            rows[k] += [im, gap]
        m2, _ = render(v, 2)
        big.append(np.concatenate([up(crop, 2), np.ones((750, 16, 4), np.float32) * bg, m2], 1))
        if v == "three_quarter":
            thumbs = [down(crop, 5), down(m1, 5)]
    W = max(sum(i.shape[1] for i in r) for r in rows.values())
    sheet = np.concatenate([pad(np.concatenate(rows[k], 1), 375, W, bg) for k in ("ref", "model", "over")], 0)
    # thumbnail column: game-distance size (about 70 px tall), blueprint above model
    th, tw = thumbs[0].shape[:2]
    col = np.ones((sheet.shape[0], tw + 40, 4), np.float32) * bg
    col[40:40 + th, 20:20 + tw] = thumbs[0]
    col[80 + th:80 + 2 * th, 20:20 + tw] = thumbs[1]
    sheet = np.concatenate([sheet, col], 1)
    p1 = save(sheet, "review_%s_1x.png" % rnd)
    BW = max(b.shape[1] for b in big)
    p2 = save(np.concatenate([pad(b, 750, BW, bg) for b in big], 0), "review_%s_2x.png" % rnd)
    # secondary: face close-ups at 4x (blueprint | model), front and 3/4
    faces = []
    for v, rect in (("front", (470, 250, 620, 380)), ("three_quarter", (60, 245, 230, 380))):
        x0, y0, x1, y1 = rect
        crop = ref[y0:y1, x0:x1].copy(); crop[:, :, 3] = 1
        m4, _ = render(v, 4, rect)
        faces.append(np.concatenate([up(crop, 4), np.ones(((y1 - y0) * 4, 16, 4), np.float32) * bg, m4], 1))
    FW = max(f.shape[1] for f in faces)
    p3 = save(np.concatenate([pad(f, f.shape[0], FW, bg) for f in faces], 0), "review_%s_face.png" % rnd)
    return p1, p2, p3

CALIB = {"wool_chest": (560, 410), "wool_side": (450, 400), "hood_top": (540, 215), "forehead": (543, 272),
         "cheek": (495, 335), "ear": (425, 300), "leg": (500, 480), "hoof": (500, 518)}

def calibrate():
    """Front-view colour check at fixed sheet points: blueprint vs model (5 px means)."""
    ref = _ref(); m, _ = render("front", 1)
    x0, y0 = VIEWS["front"][2][:2]
    hx = lambda c: "".join("%02x" % int(round(min(max(v, 0), 1) * 255)) for v in c[:3])
    rows = []
    for k, (x, y) in CALIB.items():
        r = ref[y - 2:y + 3, x - 2:x + 3, :3].reshape(-1, 3).mean(0)
        o = m[y - y0 - 2:y - y0 + 3, x - x0 - 2:x - x0 + 3, :3].reshape(-1, 3).mean(0)
        rows.append("%-10s blueprint %s  model %s" % (k, hx(r), hx(o)))
    return "\n".join(rows)

def main(rnd):
    build()
    paths = review(rnd)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND, check_existing=False)
    print("review:", *paths)

if __name__ == "__main__":
    rnd = globals().get("ROUND")
    if rnd is None:
        argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
        rnd = argv[0] if argv else "dev"
    main(rnd)
