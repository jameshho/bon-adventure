"""blender -b -P export_glb.py -- mesh.npz eye.png out.glb : light mesh, colours baked into the vertices.
A 4th argument "game" makes the game body (about 15,000 triangles, each eye its own mesh) that tools/build_sheep_clay.gd reads."""
import bpy, sys, numpy as np
A = sys.argv[sys.argv.index('--') + 1:]; NPZ, EYE, OUT = A[:3]; GAME = 'game' in A[3:]
bpy.ops.wm.read_factory_settings(use_empty=True); D = dict(np.load(NPZ))
def lin(h): return np.array([(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for x in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))])
# part: colour, mask colour, roughness, target triangles
P = dict(wool=('fdf5ec', 'f3d4b2', .9, 26000), head=('ffe2c6', 'fbbd9f', .75, 7000), ears=('ffe2c6', 'f89c7e', .75, 5000),
         legs=('fdd7ae', None, .8, 1600), hooves=('7f5b42', None, .6, 4000), nose=('ec9b7b', None, .5, 900), eyes=('ffffff', None, .3, 3000),
         brows=('7a5140', None, .8, 800), lashes=('2a1812', None, .6, 1000), mouth=('743d28', None, .8, 1000), nostrils=('7a3d2b', None, .8, 400))
if GAME:                                    # deeper tints: the town's light is bright and warm
    for n, c in dict(wool=('f5e4d2', 'dcb28c'), head=('f8cfaa', 'f3a184'), ears=('f8cfaa', 'ee8f74'), legs=('f1c08e', None)).items(): P[n] = c + P[n][2:]
    for n, t in dict(wool=9000, head=1900, ears=1100, legs=560, hooves=720, nose=220, brows=200, lashes=280, mouth=280, nostrils=80).items(): P[n] = P[n][:3] + (t,)
    v, f = D['eyes_v'], D['eyes_f']
    for n, side in (('eye_left', 1), ('eye_right', -1)):
        k = f[(v[f][:, :, 0].mean(1) * side) > 0]; used, inv = np.unique(k, return_inverse=True)
        D[n + '_v'], D[n + '_f'], D[n + '_uv'] = v[used], inv.reshape(-1, 3), D['eyes_uv'][used]; P[n] = P['eyes'][:3] + (700,)
    del P['eyes']
tot = 0
for n, (c, c2, rough, tris) in P.items():
    v, f = D[n + '_v'], D[n + '_f']; me = bpy.data.meshes.new(n); me.from_pydata(v.tolist(), [], f.tolist())
    me.polygons.foreach_set('use_smooth', [True] * len(f)); col = np.tile(lin(c), (len(v), 1))
    if c2: m = D[n + '_c'][:, None]; col = col * (1 - m) + lin(c2) * m
    a = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.hstack([col, np.ones((len(v), 1))]).astype(np.float32).ravel())
    mt = bpy.data.materials.new(n); mt.use_nodes = True; t = mt.node_tree; b = next(x for x in t.nodes if x.type == 'BSDF_PRINCIPLED')
    b.inputs['Roughness'].default_value = rough
    if n.startswith('eye'):
        me.uv_layers.new(name='UV').data.foreach_set('uv', D[n + '_uv'][f.reshape(-1)].astype(np.float32).ravel())
        x = t.nodes.new('ShaderNodeTexImage'); x.image = bpy.data.images.load(EYE); t.links.new(x.outputs['Color'], b.inputs['Base Color'])
    else:
        x = t.nodes.new('ShaderNodeVertexColor'); x.layer_name = 'Color'; t.links.new(x.outputs['Color'], b.inputs['Base Color'])
    me.materials.append(mt); ob = bpy.data.objects.new(n, me); bpy.context.scene.collection.objects.link(ob)
    if n in ('wool', 'head', 'legs'): s = ob.modifiers.new('s', 'SMOOTH'); s.factor = .5; s.iterations = 3
    if len(f) > tris: d = ob.modifiers.new('d', 'DECIMATE'); d.ratio = tris / len(f)
    e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); tot += len(e.loop_triangles) or len(e.polygons)
print('TRIANGLES', tot)
bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', export_apply=True, export_yup=True)
