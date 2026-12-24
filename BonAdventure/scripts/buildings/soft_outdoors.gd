extends RefCounted
## Outdoors looks round (24 Dec 2026; numbers and pictures docs/evidence/soft-outdoors-20261223/README.md):
## the playground in rounded wood and seaside colours, a beach with parasols and planked piers, a painted
## airstrip, real pen ground and ponds in the zoo, and a tiled gazebo. Steps of playground.gd and base.gd.
## Shapes only: words, click areas, seats and collisions stay as they were (verify.gd in that folder).
const Kit := preload("res://scripts/world/soft_kit.gd")
const Roofs := preload("res://scripts/buildings/soft_roofs.gd")
const Palette := preload("res://scripts/core/game_palette.gd")
const Solids := preload("res://scripts/buildings/roof_solids.gd")

const CORAL := Color("e8806a")
const SEA_GREEN := Color("6fbfae")
const SKY_BLUE := Color("5fb0dc")
const SUNNY := Color("f4c95d")
const PLANK := Color("d9ab72")
const LIGHT := Color("faf1de")
const ROPE := Color("d8c39a")

# --- Playground ----------------------------------------------------------------------------------

const EQUIPMENT := "RelocatedSites/Playground/Playground equipment"

static func playground(town: Node3D) -> void:
	var top := town.get_node(EQUIPMENT)
	var red := {"d6453a": CORAL, "b3362e": CORAL.darkened(.12), "f1e4c9": LIGHT, "353b44": Palette.COBALT, "2f6fc8": SKY_BLUE,
		"f2c232": SUNNY, "f4f1ea": ROPE, "8c5f45": PLANK.darkened(.16), "c9b79c": PLANK, "e2c491": PLANK, "d6a560": PLANK,
		"f2e6cf": LIGHT, "e0614f": CORAL}
	var green := red.duplicate()
	green["d6453a"] = SEA_GREEN
	green["e0614f"] = SEA_GREEN
	var ropes := red.duplicate()
	ropes["353b44"] = ROPE.darkened(.12)
	var report := []
	for entry in [["West play tower", green], ["East play tower", red], ["Tower stairs", green], ["Rope bridge", ropes],
			["Playground slide", red], ["Monkey bars", green], ["Merry-go-round", red], ["Swing set", red], ["Seesaw", green]]:
		var title: String = entry[0]
		var group := top.get_node(title) as Node3D
		var kit := Kit.new()
		kit.begin()
		var moving: Array[Node3D] = []
		if title == "Swing set":
			moving = [group.get_node("Swing"), group.get_node("Swing2")]
		elif title == "Seesaw":
			moving = [group.get_node("Seesaw beam")]
		if title.ends_with("tower"):
			_tower_roof(kit, group, CORAL if title.begins_with("East") else SEA_GREEN)
			for old in ["Hipped roof", "Roof cap", "Flag pole", "Pennant"]:
				_drop_views(group.get_node(old))
		var arches := 0
		if title == "Monkey bars":
			arches = _arches(kit, group)
		var count := arches + soften(kit, group, group, entry[1], moving)
		_hang(group, kit.finish("Soft " + title), "Soft " + title)
		for part in moving:
			var own := Kit.new()
			own.begin()
			count += soften(own, part, part, entry[1], [])
			_hang(part, own.finish("Soft " + str(part.name)), "Soft " + str(part.name))
		report.append("%s %d" % [title, count])
	_play_corner(town)
	var ground := top.get_node("Playground safety surface") as MeshInstance3D
	var sand := ground.material_override.duplicate() as ShaderMaterial
	for paint in [["base_color", Color("f3d9a6")], ["light_color", Color("f7e2b6")], ["shade_color", Color("ebcd94")]]:
		sand.set_shader_parameter(paint[0], paint[1])
	sand.set_shader_parameter("grain_strength", .16)
	sand.set_shader_parameter("ripple_strength", .035)
	ground.material_override = sand
	print("PLAYGROUND soft: ", ", ".join(report))

## The climbing arch's two hoops: each a single tube whose segments share their rings (it was 16
## straight cylinders, which left cracks at the joints).
static func _arches(kit: Kit, group: Node3D) -> int:
	var hoops := {}
	var count := 0
	for part in group.get_children():
		if not str(part.name).begins_with("Arch") or str(part.name).begins_with("Arch foot"):
			continue
		for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			var place := group.global_transform.affine_inverse() * view.global_transform
			hoops[snappedf(place.origin.x, .01)] = (view.mesh.get_aabb().size * place.basis.get_scale()).x * .5
			_drop(view)
			count += 1
	assert(hoops.size() == 2 and count == 32, "playground: %d hoops from %d pieces" % [hoops.size(), count])
	for x in hoops:
		var line := PackedVector3Array()
		for k in 17:
			line.append(Vector3(x, .15 + 2.0 * sin(k * PI / 16.0), 1.75 * cos(k * PI / 16.0)))
		_tube(kit, line, hoops[x], 8, Kit.hex(SEA_GREEN))
	return count

## A round tube along `line` (in one upright plane across x), its rings shared by both neighbours.
static func _tube(kit: Kit, line: PackedVector3Array, radius: float, sides: int, tint: String) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for i in line.size():
		var ahead := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var up := ahead.cross(Vector3.RIGHT).normalized()
		for k in sides + 1:
			var a := k * TAU / sides
			var n := Vector3.RIGHT * cos(a) + up * sin(a)
			verts.append(line[i] + n * radius)
			norms.append(n)
	for i in line.size() - 1:
		for k in sides:
			var o := i * (sides + 1) + k
			var out := norms[o] + norms[o + 1]
			kit._face(ids, verts, o, o + 1, o + sides + 2, out)
			kit._face(ids, verts, o, o + sides + 2, o + sides + 1, out)
	kit._emit(Vector3.ZERO, Vector3.ZERO, verts, norms, ids, tint, Kit.MATTE)

## Every plain box, bar and slab under `top` drawn again into `kit`, rounded and in the new colours; the
## old views go, their nodes and colliders stay. Returns how many views were replaced.
static func soften(kit: Kit, top: Node3D, frame: Node3D, paint: Dictionary, leave: Array) -> int:
	var count := 0
	var back := frame.global_transform.affine_inverse()
	for view: MeshInstance3D in top.find_children("*", "MeshInstance3D", true, false):
		if view.mesh == null or view.mesh.get_surface_count() == 0 or leave.any(func(n: Node) -> bool: return n.is_ancestor_of(view)):
			continue
		var place := back * view.global_transform
		var size := view.mesh.get_aabb().size * place.basis.get_scale()
		var turn := place.basis.orthonormalized().get_euler()
		var middle := place * view.mesh.get_aabb().get_center()
		var material := (view.material_override if view.material_override else view.get_active_material(0)) as BaseMaterial3D
		var tint: String = Kit.hex(paint.get(material.albedo_color.to_html(false), material.albedo_color))
		var thin := minf(size.x, minf(size.y, size.z))
		if view.mesh is BoxMesh:
			if thin >= .1:
				kit.soft_box(middle, size, tint, Kit.MATTE, turn, .45)
			else:
				kit.bx(middle, size, tint, Kit.MATTE, turn)
		elif view.mesh is CylinderMesh:
			var wide := maxf(size.x, size.z)
			var sides := 24 if wide > 2.0 else (12 if wide > .3 else (8 if wide > .12 else 5))
			var tube := view.mesh as CylinderMesh
			kit.cyl(middle, size, tint, Kit.MATTE, turn, sides, tube.top_radius / maxf(tube.bottom_radius, .001))
		else:
			_append(kit, view.mesh, place, tint)
		_drop(view)
		count += 1
	return count

static func _append(kit: Kit, mesh: Mesh, place: Transform3D, tint: String) -> void:
	var flat := place.basis.inverse().transposed()
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var points: PackedVector3Array = place * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var norms := PackedVector3Array()
		for n in arrays[Mesh.ARRAY_NORMAL]:
			norms.append((flat * n).normalized())
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		kit._emit(Vector3.ZERO, Vector3.ZERO, points, norms, ids, tint, Kit.MATTE)

## The tower's tiled hat, a ball on top and a pennant, in the old roof's outline.
static func _tower_roof(kit: Kit, tower: Node3D, tint: Color) -> void:
	var old := tower.get_node("Hipped roof") as MeshInstance3D
	var box := old.transform * old.mesh.get_aabb()
	var c := box.get_center()
	Roofs.cone(kit, Vector3(c.x, 0, c.z), box.size.x * .5 * sqrt(2.0), 4, box.position.y + .02, box.end.y - .05, tint, 4, PI / 4)
	kit.cyl(Vector3(c.x, box.end.y + .3, c.z), Vector3(.09, .9, .09), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 6)
	kit.ball(Vector3(c.x, box.end.y + .02, c.z), Vector3(.42, .34, .42), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 10)
	kit.ball(Vector3(c.x, box.end.y + .78, c.z), Vector3(.16, .16, .16), Kit.hex(SUNNY), Kit.MATTE, Vector3.ZERO, 8)
	kit.prism(Vector3(c.x + .3, box.end.y + .56, c.z), Vector3(.34, .56, .05), Kit.hex(SUNNY), Kit.MATTE, Vector3(0, 0, -PI / 2))

## The corner beside the fence: a round-edged sandbox with a castle, a striped tent and a beach ball.
static func _play_corner(town: Node3D) -> void:
	var site := town.get_node("RelocatedSites/Playground")
	var kit := Kit.new()
	kit.begin()
	for x in [-1, 1]:
		kit.soft_box(Vector3(x * 1.86, 0, 0), Vector3(.28, .42, 3.0), Kit.hex(PLANK), Kit.MATTE, Vector3.ZERO, .6)
	for z in [-1, 1]:
		kit.soft_box(Vector3(0, 0, z * 1.36), Vector3(3.5, .42, .28), Kit.hex(PLANK), Kit.MATTE, Vector3.ZERO, .6)
	for x in [-1, 1]:
		for z in [-1, 1]:
			kit.cyl(Vector3(x * 1.86, .03, z * 1.36), Vector3(.36, .5, .36), Kit.hex(SKY_BLUE), Kit.MATTE, Vector3.ZERO, 10, .9)
	_swap(site.get_node("Sandbox"), kit.finish("Soft sandbox"))
	kit = Kit.new()
	kit.begin()
	var sand := Kit.hex(Color("f3dba8"))
	var wet := Kit.hex(Color("e2c188"))
	kit.bx(Vector3(0, -.12, 0), Vector3(3.46, .1, 2.5), sand)
	kit.dome(Vector3(-.5, -.02, .1), Vector3(2.0, .2, 1.5), sand, Kit.MATTE, Vector3.ZERO, 10)
	for spot in [Vector2(-.9, -.25), Vector2(-.1, -.25), Vector2(-.1, .45), Vector2(-.9, .45)]:
		kit.cyl(Vector3(spot.x, .2, spot.y), Vector3(.34, .4, .34), wet, Kit.MATTE, Vector3.ZERO, 8, .82)
		kit.cyl(Vector3(spot.x, .5, spot.y), Vector3(.36, .24, .36), Kit.hex(CORAL), Kit.MATTE, Vector3.ZERO, 8, .05)
	kit.soft_box(Vector3(-.5, .14, .1), Vector3(.7, .28, .62), wet, Kit.MATTE, Vector3.ZERO, .3)
	kit.cyl(Vector3(1.05, .1, .3), Vector3(.4, .36, .4), Kit.hex(SEA_GREEN), Kit.MATTE, Vector3(PI, 0, 0), 10, .75)
	kit.cyl(Vector3(1.05, .27, .3), Vector3(.44, .06, .44), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 10)
	kit.soft_box(Vector3(.9, -.02, -.5), Vector3(.5, .07, .12), Kit.hex(SUNNY), Kit.MATTE, Vector3(0, .5, 0), .5)
	_swap(site.get_node("Sand"), kit.finish("Soft sand"))
	# Tent: two leaning cloths of striped canvas on a rounded wooden frame. The cloth's own frame leans.
	kit = Kit.new()
	kit.begin()
	for stripe in 6:
		kit.soft_box(Vector3(0, 0, -1.0 + stripe * .4), Vector3(2.4, .08, .4), Kit.hex(LIGHT if stripe % 2 else SEA_GREEN), Kit.MATTE, Vector3.ZERO, .3)
	for z in [-1.17, 1.17]:
		kit.soft_box(Vector3(0, .02, z), Vector3(2.6, .11, .11), Kit.hex(PLANK), Kit.MATTE, Vector3.ZERO, .6)
	# The second cloth ("Tent slope") had no view of its own any more: both are drawn under the word.
	var tent := site.get_node("Play Tent") as Node3D
	var cloth := kit.finish("Tent cloth")
	kit = Kit.new()
	kit.begin()
	_append_coloured(kit, cloth, 0, Transform3D.IDENTITY)
	_append_coloured(kit, cloth, 0, tent.transform.affine_inverse() * (site.get_node("Tent slope") as Node3D).transform)
	_swap(tent, kit.finish("Soft tent"))
	kit = Kit.new()
	kit.begin()
	for k in 6:
		_ball_slice(kit, Vector3.ZERO, .35, k, 6, Kit.hex([CORAL, LIGHT, SKY_BLUE][k % 3]))
	_swap(site.get_node("Playground ball"), kit.finish("Soft beach ball"))

static func _ball_slice(kit: Kit, at: Vector3, radius: float, k: int, slices: int, tint: String) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var ids := PackedInt32Array()
	for i in 9:
		for j in 3:
			var up := PI * i / 8.0
			var a := (k + j / 2.0) * TAU / slices
			var n := Vector3(sin(up) * cos(a), cos(up), sin(up) * sin(a))
			verts.append(n * radius)
			norms.append(n)
	for i in 8:
		for j in 2:
			var o := i * 3 + j
			if i > 0:
				kit._face(ids, verts, o, o + 1, o + 4, norms[o] + norms[o + 4])
			if i < 7:
				kit._face(ids, verts, o, o + 4, o + 3, norms[o] + norms[o + 4])
	kit._emit(at, Vector3(0, 0, .4), verts, norms, ids, tint, Kit.MATTE)

# --- Beach and piers -----------------------------------------------------------------------------

## Beach picnics: [place, turn, canopy colour, extra].
const PICNICS := {
	"Sailing boats": [[Vector3(17.5, 0, 1.0), .5, "coral", "castle"], [Vector3(22.5, 0, .4), -.4, "sky", "ring"], [Vector3(5.0, 0, 0.6), .2, "green", "board"], [Vector3(-3.5, 0, -.2), -.6, "sun", "ball"]],
	"West beach picnic": [[Vector3(172.0, 0, 165.5), 1.4, "sky", "board"], [Vector3(172.2, 0, 179.0), 1.9, "coral", "castle"]],
	"East beach picnic": [[Vector3(-180.8, 0, 102.0), -1.5, "green", "ring"], [Vector3(-181.0, 0, 116.5), -1.8, "sun", "board"]],
}
const CLOTH := {"coral": CORAL, "sky": SKY_BLUE, "green": SEA_GREEN, "sun": SUNNY}

static func beach(town: Node3D, _game) -> void:
	var beach_view := town.get_node("Island beaches") as MeshInstance3D
	var ground := beach_view.mesh.generate_triangle_mesh()
	var holder := town.get_node("SeasideOutdoors")
	for title: String in PICNICS:
		var kit := Kit.new()
		kit.begin()
		# The south beach shares its mesh with the boats in front of it: one draw for both.
		var boats: MeshInstance3D = null
		if title == "Sailing boats":
			boats = town.find_child(title, true, false) as MeshInstance3D
			for s in boats.mesh.get_surface_count():
				_append_coloured(kit, boats.mesh, s, Transform3D.IDENTITY)
			assert(boats.transform.is_equal_approx(Transform3D.IDENTITY), "beach: the boats' mesh is not in town coordinates")
		for spot in PICNICS[title]:
			var at: Vector3 = spot[0]
			var hit: Dictionary = ground.intersect_segment(at + Vector3.UP * 4, at - Vector3.UP * 4)
			assert(not hit.is_empty(), "beach: no sand at %s" % at)
			at.y = hit.position.y - .02
			_picnic(kit, at, spot[1], CLOTH[spot[2]], spot[3])
			_solid(holder, "Parasol solid", at + Vector3.UP * 1.2, Vector3(.16, 2.4, .16))
		var mesh := kit.finish(title)
		if boats != null:
			boats.mesh = mesh
		else:
			_hang(holder, mesh, title).visibility_range_end = 110.0
	for title in ["South pier", "West pier", "East pier"]:
		_pier(town.get_node(title))
	print("BASE beach: 8 parasols, 3 planked piers")

static func _picnic(kit: Kit, at: Vector3, turn: float, tint: Color, extra: String) -> void:
	var yaw := Basis(Vector3.UP, turn)
	var put := func(p: Vector3) -> Vector3: return at + yaw * p
	var lean := Vector3(0, turn, .13)
	var tilt := Basis.from_euler(lean)
	kit.cyl(put.call(Vector3(-.14, 1.15, 0)), Vector3(.1, 2.5, .1), Kit.hex(LIGHT), Kit.MATTE, lean, 6)
	kit.cyl(put.call(Vector3(0, .05, 0)), Vector3(.7, .18, .7), Kit.hex(Color("ecd39c")), Kit.MATTE, Vector3.ZERO, 8, .3)
	# Canopy: eight curved panels in two colours, with a short valance.
	var crown: Vector3 = put.call(Vector3(-.3, 2.5, 0))
	var rings := [[.02, 0.0], [.85, -.2], [1.38, -.6]]
	for k in 8:
		var hue := tint if k % 2 == 0 else LIGHT
		var a := k * TAU / 8.0
		var b := (k + 1) * TAU / 8.0
		for i in 2:
			var p := []
			for spec in [[a, rings[i]], [b, rings[i]], [b, rings[i + 1]], [a, rings[i + 1]]]:
				p.append(crown + tilt * Vector3(cos(spec[0]) * spec[1][0], spec[1][1], sin(spec[0]) * spec[1][0]))
			var out: Vector3 = tilt * Vector3(cos((a + b) * .5), [2.6, 1.3][i], sin((a + b) * .5)).normalized()
			Roofs._quad(kit, p[0], p[1], p[2], p[3], out, Kit.hex(hue))
			Roofs._quad(kit, p[0], p[1], p[2], p[3], -out, Kit.hex(hue.darkened(.14)))
	kit.ball(crown + Vector3.UP * .05, Vector3(.16, .16, .16), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 5)
	# Two towels with bands, a basket.
	for side in [-1, 1]:
		var hue: Color = tint if side == 1 else Palette.COBALT.lightened(.25)
		var spin := Vector3(0, turn + side * .06, 0)
		var middle: Vector3 = put.call(Vector3(side * .75 + .1, .05, 1.1))
		kit.bx(middle, Vector3(.95, .05, 1.9), Kit.hex(LIGHT), Kit.MATTE, spin)
		for z in [-.6, .6]:
			kit.bx(middle + Basis.from_euler(spin) * Vector3(0, .01, z), Vector3(.96, .05, .2), Kit.hex(hue), Kit.MATTE, spin)
	kit.bx(put.call(Vector3(-1.25, .2, .1)), Vector3(.62, .36, .42), Kit.hex(Palette.WOOD), Kit.MATTE, Vector3(0, turn + .3, 0))
	kit.bx(put.call(Vector3(-1.25, .4, .1)), Vector3(.66, .08, .46), Kit.hex(CORAL), Kit.MATTE, Vector3(0, turn + .3, 0))
	var o: Vector3 = put.call(Vector3(2.1, 0, .2))
	match extra:
		"castle":
			var wet := Kit.hex(Color("dcb67c"))
			kit.soft_box(o + Vector3.UP * .2, Vector3(.8, .46, .8), wet, Kit.MATTE, Vector3(0, turn, 0), .3)
			for x in [-1, 1]:
				for z in [-1, 1]:
					var t: Vector3 = o + yaw * Vector3(x * .42, .3, z * .42)
					kit.cyl(t, Vector3(.34, .7, .34), wet, Kit.MATTE, Vector3.ZERO, 8, .85)
					kit.cyl(t + Vector3.UP * .46, Vector3(.36, .26, .36), Kit.hex(Color("ecd39c")), Kit.MATTE, Vector3.ZERO, 8, .05)
			kit.cyl(o + Vector3(0, .62, 0), Vector3(.05, .5, .05), Kit.hex(Palette.WOOD), Kit.MATTE, Vector3.ZERO, 5)
			kit.prism(o + Vector3(.14, .78, 0), Vector3(.2, .28, .03), Kit.hex(CORAL), Kit.MATTE, Vector3(0, 0, -PI / 2))
		"ring":
			kit.ring(o + Vector3.UP * .16, Vector3(1.1, .3, 1.1), Kit.hex(CORAL), Kit.MATTE, Vector3.ZERO, .5, 14)
			for k in 4:
				var spin := Vector3(0, k * PI / 2 + .3, 0)
				kit.soft_box(o + Vector3.UP * .16 + Basis.from_euler(spin) * Vector3(.41, 0, 0), Vector3(.33, .34, .2), Kit.hex(LIGHT), Kit.MATTE, spin, .6)
		"board":
			var stand := Vector3(-.16, turn, 0)
			var up := Basis.from_euler(stand)
			kit.ball(o + up * Vector3(0, .95, 0), Vector3(.62, 2.3, .12), Kit.hex(LIGHT), Kit.MATTE, stand, 12)
			kit.soft_box(o + up * Vector3(0, .95, 0), Vector3(.12, 2.0, .15), Kit.hex(tint), Kit.MATTE, stand, .5)
		"ball":
			for k in 6:
				_ball_slice(kit, o + Vector3.UP * .32, .34, k, 6, Kit.hex([CORAL, LIGHT, SKY_BLUE][k % 3]))

## A pier of loose planks between two beams, with round mooring posts outside the walkway.
static func _pier(root: Node3D) -> void:
	var view: MeshInstance3D = root.find_children("*", "MeshInstance3D", false, false)[0]
	var size := (view.mesh as BoxMesh).size
	var turn := Vector3(0, PI / 2, 0) if size.x > size.z else Vector3.ZERO
	var yaw := Basis.from_euler(turn)
	var length := maxf(size.x, size.z)
	var width := minf(size.x, size.z)
	var kit := Kit.new()
	kit.begin()
	var count := roundi(length / .8)
	var step := length / count
	var woods := [PLANK, PLANK.lightened(.08), PLANK.darkened(.07), PLANK.lightened(.03)]
	for k in count:
		kit.bx(yaw * Vector3(0, .03, -length * .5 + step * (k + .5)), Vector3(width, .12, step - .05), Kit.hex(woods[(k * 7 + k / 3) % 4]), Kit.MATTE, turn)
	for side in [-1, 1]:
		kit.bx(yaw * Vector3(side * (width * .5 - .3), -.075, 0), Vector3(.24, .1, length), Kit.hex(PLANK.darkened(.3)), Kit.MATTE, turn)
		for k in 5:
			var at: Vector3 = yaw * Vector3(side * (width * .5 + .16), 0, -length * .5 + .4 + k * (length - .8) / 4.0)
			kit.cyl(at + Vector3.DOWN * .35, Vector3(.3, 1.9, .3), Kit.hex(PLANK.darkened(.2)), Kit.MATTE, Vector3.ZERO, 6)
			kit.cyl(at + Vector3.UP * .5, Vector3(.33, .2, .33), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 6)
			kit.dome(at + Vector3.UP * .66, Vector3(.36, .16, .36), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 6)
	view.mesh = kit.finish("Soft pier")
	view.material_override = null

# --- Airstrip ------------------------------------------------------------------------------------

## The runway and its taxiway in a light asphalt with proper paint: edge lines, threshold bars,
## landing marks. The paint joins the existing markings' meshes, so nothing is drawn extra.
static func airstrip(town: Node3D, game) -> void:
	var asphalt: Material = game.material_for(Color("98a3a3"))
	for title in ["Airport runway", "Airport taxiway", "Airport apron"]:
		(town.get_node(title) as MeshInstance3D).material_override = asphalt
	var runway := town.get_node("Airport runway") as MeshInstance3D
	var c: PackedVector3Array = runway.mesh.surface_get_arrays(0)[0]
	var start := (c[0] + c[1]) * .5
	var end := (c[2] + c[3]) * .5
	var along := (end - start).normalized()
	var across := (c[1] - c[0]).normalized()
	var length := start.distance_to(end)
	var rects := []   # [distance along, offset across, length, width]
	for side in [-1, 1]:
		rects.append([length * .5, side * 6.35, length - 1.2, .22])
	for far in [false, true]:
		var from := func(d: float) -> float: return length - d if far else d
		for k in 8:
			rects.append([from.call(3.2), (k - 3.5) * 1.45 + signf(k - 3.5) * .25, 3.6, .72])
		for side in [-1, 1]:
			rects.append([from.call(17.0), side * 3.0, 4.6, 1.2])
			for line in 2:
				rects.append([from.call(26.0), side * (2.4 + line * 1.0), 3.0, .45])
	_paint(town.get_node("Runway center marking"), rects, Vector3(start.x, .052, start.z), along, across)
	var t: PackedVector3Array = (town.get_node("Airport taxiway") as MeshInstance3D).mesh.surface_get_arrays(0)[0]
	var a := (t[0] + t[1]) * .5
	var b := (t[2] + t[3]) * .5
	rects = []
	for side in [-1, 1]:
		# From the runway's edge line to the apron's slanted edge.
		rects.append([13.2 - side * .7, side * 3.2, 10.2 - side * 1.4, .16])
	_paint(town.get_node("Taxiway center marking"), rects, Vector3(a.x, .052, a.z), (b - a).normalized(), (t[1] - t[0]).normalized())
	# Low lamps along both edges and a windsock: one mesh.
	var kit := Kit.new()
	kit.begin()
	for k in 9:
		for side in [-1, 1]:
			var at: Vector3 = runway.transform * (start + along * (4.0 + k * (length - 8.0) / 8.0) + across * side * 7.5)
			at.y = 0.0
			kit.cyl(at + Vector3.UP * .09, Vector3(.4, .26, .4), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 8, .8)
			kit.dome(at + Vector3.UP * .29, Vector3(.26, .16, .26), Kit.hex(SUNNY if k in [0, 8] else SKY_BLUE), Kit.MATTE, Vector3.ZERO, 8)
	var sock: Vector3 = runway.transform * (start + along * 12.0 + across * -11.0)
	sock.y = 0.0
	kit.soft_box(sock + Vector3.UP * .12, Vector3(.8, .3, .8), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, .5)
	kit.cyl(sock + Vector3.UP * 2.3, Vector3(.14, 4.4, .14), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 8, .8)
	kit.ball(sock + Vector3.UP * 4.56, Vector3(.22, .22, .22), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 8)
	var wind := Vector3(-.92, -.2, .35).normalized()
	var turn := Quaternion(Vector3.UP, wind).get_euler()
	for k in 5:
		var wide := .72 - k * .09
		kit.cyl(sock + Vector3.UP * 4.25 + wind * (.35 + k * .48), Vector3(wide, .49, wide), Kit.hex(CORAL if k % 2 == 0 else LIGHT), Kit.MATTE, turn, 10, (wide - .09) / wide)
	var holder := town.get_node("SeasideOutdoors")
	_hang(holder, kit.finish("Airstrip lamps and windsock"), "Airstrip lamps and windsock").visibility_range_end = 130.0
	_solid(holder, "Windsock solid", sock + Vector3.UP * 2.2, Vector3(.6, 4.4, .6))
	print("BASE airstrip: %.1f long, windsock at %s" % [length, sock])

static func _paint(view: MeshInstance3D, rects: Array, start: Vector3, along: Vector3, across: Vector3) -> void:
	var arrays := view.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
	# Which way round this mesh is wound, seen from above.
	var facing := (points[ids[1]] - points[ids[0]]).cross(points[ids[2]] - points[ids[0]]).y
	for rect in rects:
		var c: Vector3 = start + along * rect[0] + across * rect[1]
		var u: Vector3 = along * rect[2] * .5
		var v: Vector3 = across * rect[3] * .5
		var q := [c - u - v, c + u - v, c + u + v, c - u + v]
		if (q[1] - q[0]).cross(q[2] - q[0]).y * facing < 0.0:
			q.reverse()
		var first := points.size()
		points.append_array(PackedVector3Array(q))
		ids.append_array(PackedInt32Array([first, first + 1, first + 2, first, first + 2, first + 3]))
	var norms := PackedVector3Array()
	norms.resize(points.size())
	norms.fill(Vector3.UP)
	var fresh := []
	fresh.resize(Mesh.ARRAY_MAX)
	fresh[Mesh.ARRAY_VERTEX] = points
	fresh[Mesh.ARRAY_NORMAL] = norms
	fresh[Mesh.ARRAY_INDEX] = ids
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fresh)
	mesh.surface_set_material(0, view.mesh.surface_get_material(0))
	view.mesh = mesh

# --- Zoo -----------------------------------------------------------------------------------------

## Pens on real ground (the lawn's own shader in each pen's colour) and ponds with a sandy bank, a
## shallow edge, deep water and lily pads instead of one flat blue sheet.
static func zoo(town: Node3D) -> void:
	var lawn: ShaderMaterial = load("res://shaders/grass.tres")
	for pen in [["SAVANNA", "d8c987"], ["FOREST", "8bb068"], ["BAMBOO GROVE", "a3cb74"], ["WILDLIFE PLAINS", "b3c978"]]:
		var view := town.get_node("ParkZoo/Zone ground " + pen[0]) as MeshInstance3D
		var tint := Color(pen[1])
		var ground := lawn.duplicate() as ShaderMaterial
		for paint in [["base_color", tint], ["lush_color", tint.darkened(.08)], ["dry_color", tint.lightened(.12)]]:
			ground.set_shader_parameter(paint[0], paint[1])
		view.material_override = ground
	var ponds := 0
	for view: MeshInstance3D in town.get_node("ParkZoo/ZooZones").find_children("*", "MeshInstance3D", false, false):
		var material := view.material_override if view.material_override else view.get_active_material(0)
		if not material is BaseMaterial3D or material.albedo_color.to_html(false) != "79c3dc" or not view.mesh is ArrayMesh:
			continue
		_pond(view, ponds)
		ponds += 1
	assert(ponds == 2, "zoo: %d ponds" % ponds)
	print("BASE zoo: 4 pens, 2 ponds")

static func _pond(view: MeshInstance3D, number: int) -> void:
	var box := view.mesh.get_aabb()
	var c := box.get_center()
	var kit := Kit.new()
	kit.begin()
	const SIDES := 28
	var hues := [Color("e6cf9d"), Color("a5ded6"), Color("6cc5cb"), Color("43abb8"), Color("3a9fb0")]
	var shares := [1.13, 1.0, .82, .56, .3, 0.0]
	var rim := func(angle: float, share: float) -> Vector3:
		var wobble := 1.0 + (.035 * sin(angle * 3.0 + number) + .03 * sin(angle * 5.0 + 1.0)) * (1.0 if share < 1.0 else .4)
		return c + Vector3(cos(angle) * box.size.x * .5 * share * wobble, .006, sin(angle) * box.size.z * .5 * share * wobble)
	for k in SIDES:
		var a := k * TAU / SIDES
		var b := (k + 1) * TAU / SIDES
		for i in 5:
			Roofs._quad(kit, rim.call(a, shares[i]), rim.call(b, shares[i]), rim.call(b, shares[i + 1]), rim.call(a, shares[i + 1]), Vector3.UP, Kit.hex(hues[i]))
	for pad in [Vector3(-.5, .34, .5), Vector3(-.28, .52, .36), Vector3(.42, .44, .44), Vector3(.12, -.62, .4)]:
		var at: Vector3 = c + Vector3(pad.x * box.size.x * .5, .025, pad.y * box.size.z * .5)
		kit.cyl(at, Vector3(pad.z, .03, pad.z), Kit.hex(Color("6fae58")), Kit.MATTE, Vector3.ZERO, 9)
		if pad.z > .42:
			kit.cyl(at + Vector3.UP * .06, Vector3(.2, .1, .2), Kit.hex(Palette.PIG), Kit.MATTE, Vector3(PI, 0, 0), 6, .5)
			kit.ball(at + Vector3.UP * .1, Vector3(.09, .07, .09), Kit.hex(SUNNY), Kit.MATTE, Vector3.ZERO, 6)
	view.mesh = kit.finish("Zoo pond")
	view.material_override = null

# --- Gazebo --------------------------------------------------------------------------------------

## The gazebo as a seaside bandstand: a tiled eight-sided hat with a ball on top, round posts with
## brackets and a planked floor with a border.
static func gazebo(town: Node3D) -> void:
	var cap := town.get_node("Map facades/GAZEBO/Faceted roof cap") as MeshInstance3D
	var cone := cap.mesh as CylinderMesh
	var flat := cap.mesh.get_aabb()
	var turn := 0.0
	for p in cone.get_mesh_arrays()[Mesh.ARRAY_VERTEX]:
		if absf(Vector2(p.x, p.z).length() - cone.bottom_radius) < .01:
			turn = atan2(p.z, p.x)
			break
	var kit := Kit.new()
	kit.begin()
	Roofs.cone(kit, Vector3.ZERO, cone.bottom_radius, 8, flat.position.y + .01, flat.end.y, Palette.TERRACOTTA_LIGHT, 5, turn)
	kit.cyl(Vector3(0, flat.end.y + .06, 0), Vector3(.7, .24, .7), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 10, .7)
	kit.ball(Vector3(0, flat.end.y + .36, 0), Vector3(.42, .42, .42), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 10)
	cap.mesh = kit.finish("Soft gazebo roof")
	cap.material_override = null
	var site := town.get_node("RelocatedSites/Gazebo") as Node3D
	var middle := (site.get_node("Gazebo deck") as Node3D).position
	kit = Kit.new()
	kit.begin()
	for title in ["Gazebo post", "Gazebo post2", "Gazebo post3", "Gazebo post4"]:
		var post := site.get_node(title) as Node3D
		var at := post.position
		kit.cyl(at, Vector3(.24, 3.3, .24), Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, 10, .85)
		kit.cyl(Vector3(at.x, .26, at.z), Vector3(.42, .44, .42), Kit.hex(Palette.COBALT), Kit.MATTE, Vector3.ZERO, 10, .75)
		kit.cyl(Vector3(at.x, 3.1, at.z), Vector3(.42, .18, .42), Kit.hex(LIGHT), Kit.MATTE, Vector3(PI, 0, 0), 10, .6)
		for toward in [Vector3(signf(middle.x - at.x), 0, 0), Vector3(0, 0, signf(middle.z - at.z))]:
			kit.tube([Vector3(at.x, 2.35, at.z) + toward * .06, Vector3(at.x, 2.85, at.z) + toward * .24, Vector3(at.x, 3.2, at.z) + toward * .78], [.05, .05, .05], Kit.hex(Palette.COBALT), Kit.MATTE, 6)
		_drop(post.find_children("*", "MeshInstance3D", false, false)[0])
	var deck: MeshInstance3D = site.get_node("Gazebo deck").find_children("*", "MeshInstance3D", false, false)[0]
	var size := (deck.mesh as BoxMesh).size
	var step := size.z / 11
	for k in 11:
		kit.bx(middle + Vector3(0, 0, -size.z * .5 + step * (k + .5)), Vector3(size.x - .3, size.y, step - .035), Kit.hex(PLANK.lightened(.06) if k % 2 else PLANK))
	for out in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var long := Vector3(.16, size.y + .02, size.z) if absf(out.x) > 0 else Vector3(size.x, size.y + .02, .16)
		kit.soft_box(middle + out * (size.x * .5 - .08), long, Kit.hex(LIGHT), Kit.MATTE, Vector3.ZERO, .5)
	_drop(deck)
	_hang(site, kit.finish("Soft gazebo"), "Soft gazebo")
	print("BASE gazebo: tiled roof, four round posts, planked floor")

# --- Small helpers -------------------------------------------------------------------------------

static func _append_coloured(kit: Kit, mesh: Mesh, s: int, place: Transform3D) -> void:
	var arrays := mesh.surface_get_arrays(s)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var base: int = kit._v[Kit.MATTE].size()
	for i in points.size():
		kit._v[Kit.MATTE].append(place * points[i])
		kit._n[Kit.MATTE].append((place.basis * arrays[Mesh.ARRAY_NORMAL][i]).normalized())
		kit._c[Kit.MATTE].append(arrays[Mesh.ARRAY_COLOR][i])
	for i in arrays[Mesh.ARRAY_INDEX]:
		kit._i[Kit.MATTE].append(base + i)

static func _solid(parent: Node, title: String, at: Vector3, size: Vector3) -> void:
	var body := Solids.body_for(BoxMesh.new())
	(body.get_child(0) as CollisionShape3D).shape.size = size
	body.name = title
	body.position = at
	parent.add_child(body, true)

static func _hang(parent: Node, mesh: Mesh, title: String) -> MeshInstance3D:
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = mesh
	parent.add_child(view, true)
	return view

## The word's own view gets a new mesh; its root, click area and collider stay.
static func _swap(root: Node, mesh: Mesh) -> void:
	var views := root.find_children("*", "MeshInstance3D", true, false)
	assert(views.size() == 1, "soft_outdoors: %d views in %s" % [views.size(), root.name])
	views[0].mesh = mesh
	views[0].material_override = null

static func _drop_views(node: Node) -> void:
	for view in [node] + node.find_children("*", "MeshInstance3D", true, false):
		if view is MeshInstance3D:
			_drop(view)

## A view that is replaced: gone, unless something hangs on it (a collider), which stays without a mesh.
static func _drop(view: MeshInstance3D) -> void:
	if view.get_child_count() > 0 or not view.get_meta_list().is_empty():
		view.mesh = null
		return
	view.get_parent().remove_child(view)
	view.free()
