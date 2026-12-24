@tool
extends Node3D
## Stylized low-poly tree, one scene per species under scenes/props/nature/species/.
## Most foliage uses shared SphereMesh/BoxMesh resources for garden batching.
## All willows share two static ArrayMeshes; wood cylinders draw directly.
## Geometry is rebuilt in _ready and never saved into the scene (no owner).
## Nominal heights are about 7 town units; callers scale the root uniformly.

const SPECIES := ["oak", "pine", "palm tree", "birch", "weeping willow", "cherry tree", "cypress", "maple"]
const BARK := Color("7a5a43")
const LEAF_STEPS := 12             # pieces along one palm leaf

@export_enum("oak", "pine", "palm tree", "birch", "weeping willow", "cherry tree", "cypress", "maple") var species := "oak":
    set(value):
        species = value
        _rebuild()
## Each species has three deterministic variants: proportions, palette and lean.
@export_range(0, 2) var profile := 0:
    set(value):
        profile = value
        _rebuild()

## Above 0: every mesh of the tree is drawn to this distance (m) instead of the size-based ranges
## render_culling.gd gives each lobe and limb. The tree then disappears as a whole, and same-kind
## parts of neighbouring trees batch (the batcher groups by range). Outdoor dressing, 15 Dec 2026.
@export var draw_range := 0.0:
    set(value):
        draw_range = value
        _rebuild()

static var _materials := {}
static var _spheres := {}
static var _woods := {}
static var _palm_parts := {}       # profile: [wood mesh, leaf mesh]
static var _paint: StandardMaterial3D
static var _willow_parts := []      # [wood mesh, leaf mesh, their material]
var _rng := RandomNumberGenerator.new()
var _crown := AABB()

func _ready() -> void:
    _rebuild()

func _rebuild() -> void:
    if not is_inside_tree(): return
    for child in get_children():
        if child.has_meta("tree_species_part"):
            remove_child(child)
            child.queue_free()
    set_meta("word_key", species)
    _rng.seed = hash(species) + profile * 7919
    _crown = AABB()
    var lean := Vector3(_rng.randf_range(-3.0, 3.0), 0, _rng.randf_range(-3.0, 3.0)) if profile > 0 else Vector3.ZERO
    var body := Node3D.new()
    body.name = "Model"
    body.rotation_degrees = lean
    _part(body, self)
    match species:
        "oak": _oak(body)
        "pine": _pine(body)
        "palm tree": _palm(body)
        "birch": _birch(body)
        "weeping willow": _willow(body)
        "cherry tree": _cherry(body)
        "cypress": _cypress(body)
        "maple": _maple(body)
    if draw_range > 0.0:
        for part in body.find_children("*", "GeometryInstance3D", true, false):
            (part as GeometryInstance3D).visibility_range_end = draw_range
    # Crown picking teaches the species; the trunk node below teaches generic "tree".
    var study := Area3D.new()
    study.name = "StudyArea"
    study.collision_layer = 1
    study.collision_mask = 0
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    # Slightly inside the lobes so neighbouring crowns in groves overlap less.
    box.size = _crown.size * 0.85
    shape.shape = box
    shape.position = body.transform * _crown.get_center()
    study.add_child(shape)
    _part(study, self)
    set_meta("nominal_height", (body.transform * _crown).end.y)

func _part(node: Node, parent: Node) -> Node:
    node.set_meta("tree_species_part", true)
    parent.add_child(node)
    return node

static func shared_material(tint: Color) -> StandardMaterial3D:
    var key := tint.to_html()
    if not _materials.has(key):
        var material := StandardMaterial3D.new()
        material.albedo_color = tint
        material.roughness = 0.9
        _materials[key] = material
    return _materials[key]

static func unit_sphere(segments: int) -> SphereMesh:
    if not _spheres.has(segments):
        var mesh := SphereMesh.new()
        mesh.radius = 1.0
        mesh.height = 2.0
        mesh.radial_segments = segments
        mesh.rings = segments / 2
        _spheres[segments] = mesh
    return _spheres[segments]

## Ellipsoid foliage lobe; size is the full diameter on each axis.
func _lobe(parent: Node3D, point: Vector3, size: Vector3, tint: Color, tilt := Vector3.ZERO) -> void:
    var lobe := MeshInstance3D.new()
    lobe.name = "Foliage"
    lobe.mesh = unit_sphere(12)
    lobe.material_override = shared_material(tint)
    lobe.position = point
    lobe.rotation_degrees = tilt
    lobe.scale = size * 0.5
    parent.add_child(lobe)
    _grow_crown(AABB(point - size * 0.5, size))

func _leaf(parent: Node3D, point: Vector3, size: Vector3, tint: Color, basis: Basis) -> void:
    var leaf := MeshInstance3D.new()
    leaf.name = "Frond"
    var mesh := BoxMesh.new()
    mesh.size = Vector3.ONE
    leaf.mesh = mesh
    leaf.material_override = shared_material(tint)
    leaf.transform = Transform3D(basis.scaled_local(size), point)
    parent.add_child(leaf)
    _grow_crown(AABB(point - Vector3.ONE * size.x * 0.5, Vector3.ONE * size.x))

func _grow_crown(bounds: AABB) -> void:
    _crown = bounds if _crown.size == Vector3.ZERO else _crown.merge(bounds)

## Tapered wood segment from a to b.
func _wood(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint := BARK, top := 0.75) -> MeshInstance3D:
    var wood := MeshInstance3D.new()
    wood.name = "Wood"
    var up := (b - a).normalized()
    var side := Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
    var x := up.cross(side).normalized()
    wood.material_override = shared_material(tint)
    if draw_range > 0.0:
        # One unit mesh per taper, sized by the node's scale: with the shared range every limb
        # of a group of trees batches into one draw.
        var key := "%.3f" % top
        if not _woods.has(key):
            var unit := CylinderMesh.new()
            unit.bottom_radius = 1.0
            unit.top_radius = top
            unit.height = 1.0
            unit.radial_segments = 8
            unit.rings = 1
            _woods[key] = unit
        wood.mesh = _woods[key]
        wood.transform = Transform3D(Basis(x * radius, up * a.distance_to(b), x.cross(up) * radius), (a + b) * 0.5)
        parent.add_child(wood)
        return wood
    var mesh := CylinderMesh.new()
    mesh.bottom_radius = radius
    mesh.top_radius = radius * top
    mesh.height = a.distance_to(b)
    mesh.radial_segments = 8
    mesh.rings = 1
    wood.mesh = mesh
    wood.transform = Transform3D(Basis(x, up, x.cross(up)), (a + b) * 0.5)
    parent.add_child(wood)
    return wood

## Generic "tree" word root with one solid trunk collider.
func _trunk(parent: Node3D, height: float, radius: float, tint := BARK) -> void:
    var trunk := Node3D.new()
    trunk.name = "Trunk"
    trunk.set_meta("word_key", "tree")
    parent.add_child(trunk)
    _wood(trunk, Vector3.ZERO, Vector3(0, height, 0), radius, tint)
    var solid := StaticBody3D.new()
    solid.name = "Body"
    solid.collision_layer = 1
    solid.collision_mask = 0
    var shape := CollisionShape3D.new()
    var cylinder := CylinderShape3D.new()
    cylinder.radius = radius
    cylinder.height = height
    shape.shape = cylinder
    shape.position.y = height * 0.5
    solid.add_child(shape)
    trunk.add_child(solid)

func _jitter(amount: float) -> Vector3:
    return Vector3(_rng.randf_range(-amount, amount), _rng.randf_range(-amount, amount) * 0.5, _rng.randf_range(-amount, amount))

func _pick(colors: Array) -> Color:
    return Color(colors[_rng.randi_range(0, colors.size() - 1)])

func _oak(body: Node3D) -> void:
    var spread: float = [1.0, 1.12, 0.92][profile]
    var greens: Array = [["5e8a45", "6f9a4f", "87ad5e"], ["587f40", "6a9449", "7fa557"], ["6b9450", "7da35a", "93b766"]][profile]
    _trunk(body, 3.4, 0.36)
    _wood(body, Vector3(0, 2.6, 0), Vector3(-1.3 * spread, 4.0, 0.4), 0.17)
    _wood(body, Vector3(0, 2.9, 0), Vector3(1.2 * spread, 4.3, -0.5), 0.15)
    _lobe(body, Vector3(0, 4.9, 0), Vector3(4.6, 3.0, 4.4) * spread, Color(greens[1]))
    for i in range(6):
        var a := TAU * i / 6.0 + _rng.randf_range(-0.3, 0.3)
        var point := Vector3(cos(a) * 1.9 * spread, 4.5 + _rng.randf_range(-0.4, 0.9), sin(a) * 1.8 * spread)
        _lobe(body, point, Vector3(2.5, 2.0, 2.4) * _rng.randf_range(0.85, 1.15), _pick(greens))
    _lobe(body, Vector3(0.3, 6.3, -0.2), Vector3(2.8, 1.8, 2.6), Color(greens[2]))

func _maple(body: Node3D) -> void:
    var tints: Array = [["6f9a45", "84a94c", "a3b443"], ["7c9d44", "a3b443", "d0973f"], ["d0973f", "c9703a", "e0aa4a"]][profile]
    _trunk(body, 3.0, 0.27)
    _wood(body, Vector3(0, 2.3, 0), Vector3(-0.9, 3.7, 0.3), 0.12)
    _wood(body, Vector3(0, 2.5, 0), Vector3(0.8, 3.9, -0.3), 0.12)
    _lobe(body, Vector3(0, 4.7, 0), Vector3(3.6, 3.6, 3.4), _pick(tints))
    for i in range(5):
        var a := TAU * i / 5.0 + _rng.randf_range(-0.25, 0.25)
        _lobe(body, Vector3(cos(a) * 1.4, 4.3 + _rng.randf_range(-0.3, 1.2), sin(a) * 1.4), Vector3(2.2, 2.1, 2.1), _pick(tints))
    _lobe(body, Vector3(0, 6.3, 0), Vector3(2.2, 1.6, 2.1), Color(tints[0]))

func _birch(body: Node3D) -> void:
    var bark := Color("e7e2d6")
    var greens: Array = [["86b05e", "9ec26c"], ["8fb862", "a6c773"], ["a3bb5f", "93b866"]][profile]
    var stems := [Vector3.ZERO] if profile != 1 else [Vector3(-0.35, 0, 0), Vector3(0.4, 0, 0.2)]
    for i in range(stems.size()):
        var base: Vector3 = stems[i]
        var top: Vector3 = base * 2.2 + Vector3(0, 5.4 - i * 0.6, 0)
        if i == 0:
            _trunk(body, 5.4, 0.17, bark)
        else:
            _wood(body, base, top, 0.14, bark)
        # Dark bark marks; small boxes batch with other foliage boxes.
        for m in range(4):
            var y := 0.9 + m * 1.05 + _rng.randf_range(-0.2, 0.2)
            _leaf(body, base.lerp(top, y / 5.4) + Vector3(0, 0, 0.13), Vector3(0.22, 0.07, 0.06), Color("3d3a36"), Basis(Vector3.UP, _rng.randf_range(0, TAU)))
    _crown = AABB()
    for i in range(7):
        var a := TAU * i / 7.0
        var y := 4.4 + (i % 3) * 0.9
        _lobe(body, Vector3(cos(a) * 1.1, y, sin(a) * 1.0) + _jitter(0.3), Vector3(1.6, 1.3, 1.5), _pick(greens))
    _lobe(body, Vector3(0, 6.6, 0), Vector3(1.5, 1.4, 1.4), Color(greens[1]))

func _pine(body: Node3D) -> void:
    var greens: Array = [["3f6b45", "4f7c4f"], ["365f40", "47734a"], ["456f43", "5a8452"]][profile]
    var slim: float = [1.0, 0.85, 1.12][profile]
    _trunk(body, 2.2, 0.24)
    var tiers := 5
    for i in range(tiers):
        var t := float(i) / (tiers - 1)
        var width := lerpf(4.0, 1.2, t) * slim
        _lobe(body, Vector3(0, 2.2 + i * 1.15, 0), Vector3(width, 1.5, width), Color(greens[i % 2]))
    _lobe(body, Vector3(0, 7.6, 0), Vector3(0.7, 1.3, 0.7), Color(greens[1]))

func _cypress(body: Node3D) -> void:
    var greens: Array = [["4a7348", "5a8653"], ["426a44", "52794c"], ["557d4c", "678f58"]][profile]
    var height: float = [1.0, 1.1, 0.9][profile]
    _trunk(body, 0.9, 0.2)
    for i in range(4):
        var y := (1.7 + i * 1.45) * height
        var width: float = [1.9, 1.8, 1.5, 1.0][i]
        _lobe(body, Vector3(0, y, 0) + _jitter(0.08), Vector3(width, 2.6 * height, width), Color(greens[i % 2]))
    _lobe(body, Vector3(0, 7.0 * height, 0), Vector3(0.6, 1.2, 0.6), Color(greens[1]))

## A bending trunk with rings, nuts and arching leaves with cut edges. One mesh each for wood and leaves,
## shared by all palms of a profile (colours in the vertices), so the trunk stays as long as its crown does.
func _palm(body: Node3D) -> void:
    if not _palm_parts.has(profile): _palm_parts[profile] = _build_palm(profile)
    var parts: Array = _palm_parts[profile]
    _trunk(body, 1.2, 0.27)
    var trunk: Node3D = body.get_node("Trunk")
    var stump: Node = trunk.get_node("Wood")
    trunk.remove_child(stump)
    stump.free()
    for entry in [["Wood", trunk, 0], ["Fronds", body, 1]]:
        var view := MeshInstance3D.new()
        view.name = entry[0]
        view.mesh = parts[entry[2]]
        view.material_override = _painted()
        entry[1].add_child(view)
    _crown = (parts[1] as ArrayMesh).get_aabb()

static func _painted() -> StandardMaterial3D:
    if _paint == null:
        _paint = StandardMaterial3D.new()
        _paint.vertex_color_use_as_albedo = true
        _paint.vertex_color_is_srgb = true
        _paint.roughness = 0.9
    return _paint

static func _build_palm(kind: int) -> Array:
    var rng := RandomNumberGenerator.new()
    rng.seed = 73 + kind
    var bend: float = [1.0, 1.4, 0.6][kind]
    var greens: Array = [["4f8f45", "7dba55", "a9cf6a"], ["478543", "70ab4f", "9cc463"], ["5a9a4c", "88c35f", "b4d877"]][kind]
    var wood = load("res://scripts/buildings/monument_plaza.gd").Geo.new()
    wood.color = Color("a88a64")
    var points: Array = [Vector3(0, -0.15, 0)]
    var radii: Array = [Vector2(0.42, 0.42)]
    for i in 13:
        var t := i / 12.0
        points.append(Vector3(t * t * 1.4 * bend, 0.12 + t * 6.3, 0))
        radii.append(Vector2.ONE * (lerpf(0.31, 0.17, sqrt(t)) + (0.022 if i % 2 == 0 else 0.0)))
    wood.loft(points, radii, Vector3.BACK, 9)
    var top: Vector3 = points[-1]
    wood.color = Color("7d5a3a")
    for i in 3:
        var a := TAU * i / 3.0 + 0.5
        var nut := top + Vector3(cos(a) * 0.24, -0.16, sin(a) * 0.24)
        wood.loft([nut + Vector3.UP * 0.17, nut + Vector3.UP * 0.1, nut, nut + Vector3.DOWN * 0.11, nut + Vector3.DOWN * 0.17],
            [Vector2(0.03, 0.03), Vector2(0.13, 0.13), Vector2(0.17, 0.17), Vector2(0.13, 0.13), Vector2(0.03, 0.03)], Vector3.RIGHT, 7)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var count := 0
    # [leaves, first angle above the horizon, length]: a lower ring that hangs, an upper one that arches.
    for tier in [[7, 18.0, 2.7], [6, 48.0, 2.3]]:
        for i in tier[0]:
            var a: float = TAU * (i + (0.5 if tier[0] == 6 else 0.0) + rng.randf_range(-0.12, 0.12)) / tier[0]
            var out := Vector3(cos(a), 0, sin(a))
            var pitch := deg_to_rad(tier[1] + rng.randf_range(-6.0, 6.0))
            var step: float = tier[2] * rng.randf_range(0.92, 1.08) / LEAF_STEPS
            var at := top + Vector3.UP * 0.05
            var path := PackedVector3Array([at])
            for k in LEAF_STEPS:
                at += (out * cos(pitch) + Vector3.UP * sin(pitch)) * step
                pitch -= deg_to_rad(105.0) / LEAF_STEPS
                path.append(at)
            count = _palm_leaf(st, count, path, Vector3(-sin(a), 0, cos(a)), greens, rng.randf_range(-0.05, 0.05))
    return [wood.commit(), st.commit()]

## One arching leaf: a raised rib and two sides that slope down from it, their edges cut in steps; the
## upper and the lower face have their own shading. Returns the new vertex count.
static func _palm_leaf(st: SurfaceTool, base: int, path: PackedVector3Array, side: Vector3, greens: Array, tone: float) -> int:
    var last := path.size() - 1
    for face in [1.0, -1.0]:
        for k in path.size():
            var t := k / float(last)
            var tangent := (path[mini(k + 1, last)] - path[maxi(k - 1, 0)]).normalized()
            var up := side.cross(tangent).normalized()
            var width := 0.46 * pow(sin(PI * (t * 0.86 + 0.1)), 0.7) * (1.0 if k % 2 == 0 else 0.62)
            if k == last: width = 0.03
            var tint := Color(greens[0]).lerp(Color(greens[1]), smoothstep(0.0, 0.5, t)).lerp(Color(greens[2]), smoothstep(0.6, 1.0, t))
            tint = tint.lightened(tone) if tone > 0.0 else tint.darkened(-tone)
            if face < 0.0: tint = tint.darkened(0.16)
            for q in [-1.0, 0.0, 1.0]:
                st.set_color(tint if q != 0.0 else tint.lightened(0.1))
                st.set_normal(((up + side * q * 0.45) * face).normalized())
                st.add_vertex(path[k] + side * q * width - up * absf(q) * width * 0.45 + up * face * 0.012)
        for k in last:
            for q in 2:
                var a := base + k * 3 + q
                var order := [a, a + 1, a + 3, a + 1, a + 4, a + 3]
                if face < 0.0: order.reverse()
                for index in order: st.add_index(index)
        base += path.size() * 3
    return base

## The big willow of the Public Garden (user, 23 Dec 2026): a sturdy trunk that leans towards +X (the
## water; public_garden.gd turns it), a round crown and long curtains of leaves that end just above the
## water on that side and above head height on the other. Two meshes for all willows together (wood and
## leaves, colours in the vertices), so each tree is two instanced draws.
func _willow(body: Node3D) -> void:
    if _willow_parts.is_empty(): _build_willow()
    var trunk := Node3D.new()
    trunk.name = "Trunk"
    trunk.set_meta("word_key", "tree")
    body.add_child(trunk)
    var solid := StaticBody3D.new()
    solid.name = "Body"
    solid.collision_layer = 1
    solid.collision_mask = 0
    var shape := CollisionShape3D.new()
    var cylinder := CylinderShape3D.new()
    cylinder.radius = 0.38
    cylinder.height = 3.2
    shape.shape = cylinder
    shape.transform = Transform3D(Basis(Vector3.BACK, -0.32), Vector3(0.5, 1.5, 0))
    solid.add_child(shape)
    trunk.add_child(solid)
    for entry in [["Wood", trunk, 0], ["Hanging strands", body, 1]]:
        var view := MeshInstance3D.new()
        view.name = entry[0]
        view.mesh = _willow_parts[entry[2]]
        view.material_override = _willow_parts[2]
        entry[1].add_child(view)
    _crown = (_willow_parts[1] as ArrayMesh).get_aabb()

static func _build_willow() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 41
    var look := StandardMaterial3D.new()
    look.vertex_color_use_as_albedo = true
    look.vertex_color_is_srgb = true
    look.roughness = 0.9
    var wood = load("res://scripts/buildings/monument_plaza.gd").Geo.new()
    wood.color = BARK
    var fork := Vector3(0.95, 2.9, 0)
    wood.loft([Vector3(0, -0.15, 0), Vector3(0.05, 0.25, 0), Vector3(0.22, 0.9, 0), Vector3(0.55, 1.9, 0), fork, Vector3(1.2, 3.5, 0)],
        [Vector2(0.6, 0.6), Vector2(0.45, 0.45), Vector2(0.36, 0.36), Vector2(0.32, 0.32), Vector2(0.33, 0.33), Vector2(0.2, 0.2)], Vector3.RIGHT, 10)
    for i in 5:
        var a := TAU * i / 5.0 + 0.4
        var out := Vector3(cos(a), 0, sin(a))
        wood.loft([out * 0.25 + Vector3.UP * 0.35, out * 0.6 + Vector3.UP * 0.08, out * 0.95 + Vector3.DOWN * 0.08], [Vector2(0.17, 0.2), Vector2(0.13, 0.12), Vector2(0.05, 0.05)], Vector3.UP, 6)
    for i in 6:
        var a := TAU * i / 6.0 + 0.2
        var out := Vector3(cos(a), 0, sin(a))
        wood.loft([fork + Vector3.DOWN * 0.15, fork + out * 0.7 + Vector3.UP * 0.75, fork + out * 1.7 + Vector3.UP * 1.5], [Vector2(0.18, 0.18), Vector2(0.13, 0.13), Vector2(0.07, 0.07)], Vector3.BACK, 6)
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var count := 0
    var middle := Vector3(1.0, 4.1, 0)
    # [strands, dome size, top, first colour (crown), second (middle), third (tips), thickness, first angle]
    for tier in [[40, 3.25, 2.65, "a3c853", "7fae3f", "a9cc5c", 0.30, 12.0], [30, 2.75, 2.35, "86b244", "659638", "8ab84a", 0.30, 20.0], [16, 1.9, 1.9, "6f9f3c", "527f32", "638f38", 0.34, 20.0]]:
        for i in tier[0]:
            var a: float = TAU * (i + rng.randf_range(-0.2, 0.2)) / tier[0]
            var out := Vector3(cos(a), 0, sin(a))
            var wave := 1.0 + 0.09 * sin(a * 5.0 + 0.8) + rng.randf_range(-0.04, 0.04)
            var reach: float = tier[1] * wave
            var start := deg_to_rad(tier[7] + rng.randf_range(-6.0, 10.0))
            var path := PackedVector3Array()
            for k in 6:
                var phi := lerpf(start, PI * 0.5, k / 5.0)
                path.append(middle + out * sin(phi) * reach + Vector3.UP * cos(phi) * tier[2] * wave)
            # The water side hangs almost to the water, the land side stays above head height.
            var low := smoothstep(-0.1, 0.55, cos(a))
            var hem := lerpf(rng.randf_range(2.1, 2.9), rng.randf_range(0.3, 1.1), low)
            var rim := path[-1]
            for k in range(1, 7):
                var t := k / 6.0
                path.append(rim + out * (0.22 * sin(t * PI * 0.6)) + Vector3.DOWN * (rim.y - hem) * t)
            count = _willow_strand(st, count, path, Vector3(-sin(a), 0, cos(a)), tier[6] * rng.randf_range(0.88, 1.1),
                [Color(tier[3]), Color(tier[4]), Color(tier[5])], rng.randf_range(-0.05, 0.05), middle)
    _willow_parts = [wood.commit(), st.commit(), look]

## Smooth, slightly flat lock of leaves along path, thick at the crown and thin at its tip; the shading
## leans to the crown's own roundness so that neighbours flow together. Returns the new vertex count.
static func _willow_strand(st: SurfaceTool, base: int, path: PackedVector3Array, side: Vector3, width: float, tints: Array, tone: float, middle: Vector3) -> int:
    const SIDES := 6
    var last := path.size() - 1
    for k in path.size():
        var t := k / float(last)
        var tangent := (path[mini(k + 1, last)] - path[maxi(k - 1, 0)]).normalized()
        var out := side.cross(tangent).normalized()
        var r := width * (0.45 if k == 0 else 1.0) * (1.0 - 0.45 * smoothstep(0.35, 0.95, t)) * (0.12 if k == last else 1.0)
        var tint: Color = (tints[0] as Color).lerp(tints[1], smoothstep(0.1, 0.55, t)).lerp(tints[2], smoothstep(0.6, 1.0, t))
        tint = tint.lightened(tone) if tone > 0.0 else tint.darkened(-tone)
        var dome := Vector3(path[k].x - middle.x, maxf(path[k].y - middle.y, 0.0) * 1.5, path[k].z - middle.z).normalized()
        for q in SIDES:
            var angle := TAU * q / SIDES
            var around := (side * cos(angle) + out * sin(angle)).normalized()
            st.set_color(tint)
            st.set_normal((around * 0.75 + dome * 0.6).normalized())
            st.add_vertex(path[k] + (side * cos(angle) + out * sin(angle) * 0.7) * r)
    for k in last:
        for q in SIDES:
            var a := base + k * SIDES + q
            var b := base + k * SIDES + (q + 1) % SIDES
            for index in [a, b, a + SIDES, b, b + SIDES, a + SIDES]: st.add_index(index)
    return base + path.size() * SIDES

func _cherry(body: Node3D) -> void:
    var pinks: Array = [["f2b8c6", "e79bb0", "fbd3dc"], ["f6c7d2", "eeadbf", "fde0e6"], ["e9a3b7", "de8aa3", "f6c2cf"]][profile]
    _trunk(body, 2.0, 0.24, Color("6b4a3a"))
    _wood(body, Vector3(0, 1.8, 0), Vector3(-1.4, 3.1, 0.3), 0.13, Color("6b4a3a"))
    _wood(body, Vector3(0, 1.9, 0), Vector3(1.3, 3.2, -0.4), 0.13, Color("6b4a3a"))
    _wood(body, Vector3(0, 2.0, 0), Vector3(0.1, 3.4, 1.2), 0.12, Color("6b4a3a"))
    _lobe(body, Vector3(0, 3.9, 0), Vector3(4.2, 2.0, 4.0), Color(pinks[0]))
    for i in range(6):
        var a := TAU * i / 6.0 + _rng.randf_range(-0.3, 0.3)
        _lobe(body, Vector3(cos(a) * 1.8, 3.6 + _rng.randf_range(-0.2, 0.6), sin(a) * 1.7), Vector3(2.0, 1.4, 1.9), _pick(pinks))
    _lobe(body, Vector3(0.2, 4.8, -0.1), Vector3(2.4, 1.2, 2.2), Color(pinks[2]))
