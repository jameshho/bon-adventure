"""blender -b -P render.py -- mesh.npz (or an older .blend with the same axes) eye.png outdir [scale] [samples] [blend] : the five blueprint views."""
import bpy, sys, math, numpy as np
from mathutils import Vector
A = sys.argv[sys.argv.index('--') + 1:]; NPZ, EYE, OUT = A[:3]
SC = float(A[3]) if len(A) > 3 else 1; SPP = int(A[4]) if len(A) > 4 else 64
OLD = NPZ.endswith('.blend')
if OLD:                                             # keep its own meshes and materials, replace camera and lights
    bpy.ops.wm.open_mainfile(filepath=NPZ)
    for o in list(bpy.data.objects):

        if o.type not in ('MESH', 'CURVE') or 'shadow' in o.name.lower() or 'ground' in o.name.lower() or 'ref' in o.name.lower(): bpy.data.objects.remove(o)
else: bpy.ops.wm.read_factory_settings(use_empty=True); D = np.load(NPZ)
sc = bpy.context.scene
def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]; return [(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for x in c] + [1]
def mat(name, col, col2=None, rough=.75, sss=.0, spec=.25, tex=None, coat=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree
    b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'); I = b.inputs
    I['Base Color'].default_value = lin(col); I['Roughness'].default_value = rough; I['Specular IOR Level'].default_value = spec
    if sss: I['Subsurface Weight'].default_value = sss; I['Subsurface Radius'].default_value = (1, .55, .35); I['Subsurface Scale'].default_value = .10
    if coat: I['Coat Weight'].default_value = coat; I['Coat Roughness'].default_value = .08
    if col2:
        a = t.nodes.new('ShaderNodeAttribute'); a.attribute_name = 'mask'; x = t.nodes.new('ShaderNodeMix'); x.data_type = 'RGBA'
        x.inputs[6].default_value = lin(col); x.inputs[7].default_value = lin(col2)
        t.links.new(a.outputs['Fac'], x.inputs[0]); t.links.new(x.outputs[2], I['Base Color'])
    if tex:
        n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(tex); t.links.new(n.outputs['Color'], I['Base Color'])
    return m
M = dict(wool=mat('Wool', 'fdf5ec', 'f3d4b2', sss=.15, rough=.9, spec=.1), head=mat('Skin', 'ffe2c6', 'fbbd9f', sss=.25, rough=.7, spec=.2),
         ears=mat('Ear', 'ffe2c6', 'f89c7e', sss=.2, rough=.75, spec=.2), legs=mat('Leg', 'fdd7ae', sss=.2, rough=.75, spec=.2),
         hooves=mat('Hoof', '7f5b42', rough=.6, spec=.3), nose=mat('Nose', 'ec9b7b', rough=.5, spec=.35, sss=.15),
         eyes=mat('Eye', 'ffffff', tex=EYE, rough=.4, spec=.08), brows=mat('Brow', '7a5140', rough=.8),
         lashes=mat('Lash', '2a1812', rough=.6), mouth=mat('Mouth', '743d28', rough=.8), nostrils=mat('Nostril', '7a3d2b', rough=.8))
for n, m in ({} if OLD else M).items():
    v, f = D[n + '_v'], D[n + '_f']; me = bpy.data.meshes.new(n); me.from_pydata(v.tolist(), [], f.tolist())
    me.polygons.foreach_set('use_smooth', [True] * len(f)); me.materials.append(m)
    if n + '_c' in D: me.attributes.new('mask', 'FLOAT', 'POINT').data.foreach_set('value', D[n + '_c'])
    if n + '_uv' in D:
        uv = D[n + '_uv'][f.reshape(-1)]; me.uv_layers.new(name='UV').data.foreach_set('uv', uv.reshape(-1))
    ob = bpy.data.objects.new(n, me); sc.collection.objects.link(ob)
    if n in ('wool', 'head', 'legs'):
        s = ob.modifiers.new('s', 'SMOOTH'); s.factor = .5; s.iterations = 3
# ground: a shadow catcher; the sheet compositor tints it
bpy.ops.mesh.primitive_plane_add(size=40); g = bpy.context.object; g.name = 'Ground'; g.is_shadow_catcher = True
g.data.materials.append(mat('Ground', 'fbe2cb', rough=1, spec=0))
w = bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = lin('fcf0e5'); bg.inputs[1].default_value = .73
rig = bpy.data.objects.new('Rig', None); sc.collection.objects.link(rig)
def area(loc, size, e, col):
    l = bpy.data.lights.new('L', 'AREA'); l.size = size; l.energy = e; l.color = lin(col)[:3]
    o = bpy.data.objects.new('L', l); sc.collection.objects.link(o); o.parent = rig; o.location = loc
    o.rotation_euler = (Vector((0, 0, 1.6)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
area((-2.6, -5.2, 9), 4.5, 262, 'fffefd'); area((5, -5, 3), 6, 60, 'fff0e2')
cam = bpy.data.cameras.new('C'); co = bpy.data.objects.new('C', cam); sc.collection.objects.link(co); sc.camera = co
co.parent = rig
R = sc.render; R.engine = 'CYCLES'; sc.cycles.samples = SPP; sc.cycles.use_denoising = True
try:
    p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'METAL'; p.get_devices()
    for d in p.devices: d.use = True
    sc.cycles.device = 'GPU'
except Exception as e: print('cpu', e)
R.film_transparent = True; sc.view_settings.view_transform = 'Standard'; R.image_settings.color_mode = 'RGBA'
# view: azimuth (0 = front, + = toward the sheep's left), sheet px width, sheet x of the body origin in the frame
W, H = 470, 400; R.resolution_x, R.resolution_y = int(W * SC), int(H * SC)
dist, el = 20, math.radians(4.5); cam.sensor_width = 36; cam.lens = 36 * dist / 4.7
only = A[5].split(',') if len(A) > 5 else None
for name, az in dict(front34=27, front=0, side=80, back=180, rear34=-114).items():
    if only and name not in only: continue
    rig.rotation_euler = (0, 0, math.radians(az)); c = Vector((0, 0, 1.75))
    co.location = c + Vector((0, -dist * math.cos(el), dist * math.sin(el))); co.rotation_euler = (math.radians(90) - el, 0, 0)
    R.filepath = f'{OUT}/{name}.png'; bpy.ops.render.render(write_still=True)
