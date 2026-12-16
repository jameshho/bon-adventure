extends RefCounted
## Details for a building's blank side and rear walls (15 Dec 2026, sides pass;
## docs/evidence/exterior-sides-20261215/NOTES.md): high blind windows, a closed service door, a
## wall lamp, a meter box, a vent, downpipes, a painted band, a bin store. Used by a step in the
## building's own script:
##   var sides = preload("res://scripts/buildings/exterior_sides.gd").new(town, game, [part, ...], part)
##   sides.wall("x", -159.09, -1)       # the wall in the plane x = -159.09, facing -x
##   sides.window(124.0, 4.3, 1.8, 0.8, "meadow")
##   sides.door(117.0, Palette.accent("sky", 2)); sides.lamp(117.0, 2.85); sides.downpipe(113.3, 5.9)
##   print(sides.commit())
## Positions are town coordinates (Apartment space): `u` runs along the wall (z for an "x" wall,
## x for a "z" wall), heights are above the ground.
## Phone budget: nothing here stays a node. commit() writes every piece as a vertex-coloured box
## (12 triangles) into the unit's existing merged "Baked shell" mesh that already covers the spot
## (as exterior_trim.gd plinth_in_shell() does), so the pass adds no mesh, node, material or draw
## call, and a closed building's outside copy (tools/outside_bake.gd) carries the pieces.
## Windows and doors are built by the shared components (scenes/props/window.tscn with
## see_through off; scenes/props/door.tscn with interactive off) and their built boxes are then
## written into the shell the same way, colour for colour; the component node is freed. So the
## look is the components', nothing opens into the building, and no new word object appears.
## A later change to a component does not reach these baked copies.
const Palette := preload("res://scripts/core/game_palette.gd")
const Trim := preload("res://scripts/buildings/exterior_trim.gd")
const Doors := preload("res://scripts/buildings/shared_doors.gd")
const WINDOW := preload("res://scenes/props/window.tscn")
const GlassWindow := preload("res://scripts/world/glass_window.gd")
const LAMP_GLOW := Color("ffe9a8")
## Doors stand this far out from the wall face, in front of the stone base (0.06).
const DOOR_OUT := 0.1

var town: Node3D
var game
var roots: Array
var parent: Node3D
var axis := "x"
var face := 0.0
var facing := 1.0
var boxes: Array = []
var counts := {"windows": 0, "doors": 0, "boxes": 0, "solids": 0}

func _init(the_town: Node3D, the_game, shell_roots: Array, component_parent: Node3D) -> void:
	town = the_town
	game = the_game
	roots = shell_roots
	parent = component_parent

## The wall the next pieces go on: plane `plane_axis` = `at` ("x" or "z"), facing `direction`
## (+1 or -1 along that axis).
func wall(plane_axis: String, at: float, direction: float) -> void:
	axis = plane_axis
	face = at
	facing = direction

## A box on the wall: u0..u1 along it, y0..y1 high, from d0 to d1 out of the face.
func piece(u0: float, u1: float, y0: float, y1: float, d0: float, d1: float, colour: Color) -> void:
	var a := face + facing * d0
	var b := face + facing * d1
	var low := Vector3(minf(a, b), y0, minf(u0, u1)) if axis == "x" else Vector3(minf(u0, u1), y0, minf(a, b))
	var high := Vector3(maxf(a, b), y1, maxf(u0, u1)) if axis == "x" else Vector3(maxf(u0, u1), y1, maxf(a, b))
	boxes.append([low, high, colour])

## Town position of the point `u` along the wall, `y` high, `out` in front of the face.
func at(u: float, y: float, out: float) -> Vector3:
	return Vector3(face + facing * out, y, u) if axis == "x" else Vector3(u, y, face + facing * out)

## Basis whose +Z points out of the wall (the components' front).
func outward() -> Basis:
	var z := Vector3(facing, 0, 0) if axis == "x" else Vector3(0, 0, facing)
	return Basis(Vector3.UP.cross(z), Vector3.UP, z)

## A blind window (built by the shared window component: solid dark glass, preset frame in the
## accent's deep tone or trim cream), centre at `u`, `y`.
func window(u: float, y: float, width: float, height: float, accent := "", style := GlassWindow.FrameStyle.SHOPFRONT) -> void:
	var pane: Node3D = WINDOW.instantiate()
	pane.width = width
	pane.height = height
	pane.see_through = false
	pane.outside = GlassWindow.Outside.FRONT
	pane.frame_style = style
	pane.frame_accent = accent
	parent.add_child(pane)
	pane.transform = parent.global_transform.affine_inverse() * town.global_transform * Transform3D(outward(), at(u, y, 0.03))
	_take(pane)
	counts.windows += 1

## A closed service door (built by the shared door component) with a stone step, middle at `u`.
func door(u: float, leaf: Color, width := 1.1, height := 2.2) -> void:
	piece(u - width * 0.5 - 0.25, u + width * 0.5 + 0.25, 0.0, 0.12, 0.0, 0.7, Palette.STONE)
	var pose := parent.global_transform.affine_inverse() * town.global_transform * Transform3D(outward(), at(u, 0.12, DOOR_OUT))
	var built := Doors.place(parent, Doors.HINGED, "Service door", pose, {
		"width": width, "height": height, "wall_thickness": 0.14, "interactive": false,
		"leaf_name": "Service door leaf", "leaf_color": leaf, "frame_color": Palette.TRIM, "handle_color": Palette.IRON})
	_take(built)
	counts.doors += 1

# The boxes a component built (its meshes, in their materials' colours) join the pieces; the
# component itself goes.
func _take(component: Node3D) -> void:
	var to_town := town.global_transform.affine_inverse()
	for node in component.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh.mesh == null or not mesh.visible:
			continue
		var material := mesh.material_override if mesh.material_override != null else mesh.mesh.surface_get_material(0)
		if not material is BaseMaterial3D:
			push_warning("exterior_sides: %s has no plain colour, left out" % mesh.name)
			continue
		var box: AABB = to_town * mesh.global_transform * mesh.mesh.get_aabb()
		var colour: Color = (material as BaseMaterial3D).albedo_color
		colour.a = 1.0
		boxes.append([box.position, box.end, colour])
	for child in component.find_children("*", "", true, false):
		game.doors.erase(child)
	component.get_parent().remove_child(component)
	component.free()

## A wall lamp: back plate, arm, shade and a warm bulb under it; `y` is the shade's height.
func lamp(u: float, y: float) -> void:
	piece(u - 0.09, u + 0.09, y - 0.22, y + 0.14, 0.0, 0.04, Palette.IRON)
	piece(u - 0.04, u + 0.04, y + 0.03, y + 0.11, 0.04, 0.28, Palette.IRON)
	piece(u - 0.18, u + 0.18, y - 0.02, y + 0.07, 0.1, 0.46, Palette.IRON)
	piece(u - 0.11, u + 0.11, y - 0.18, y - 0.02, 0.17, 0.39, LAMP_GLOW)

## A meter box at waist height with a conduit down to the base.
func meter(u: float) -> void:
	piece(u - 0.3, u + 0.3, 1.0, 1.8, 0.0, 0.16, Palette.STONE)
	piece(u - 0.24, u + 0.24, 1.06, 1.74, 0.16, 0.18, Palette.TRIM)
	piece(u + 0.14, u + 0.19, 1.34, 1.46, 0.18, 0.21, Palette.IRON)
	piece(u - 0.035, u + 0.035, Trim.PLINTH_TOP, 1.0, 0.0, 0.07, Palette.IRON)

## A louvred vent, centre at `u`, `y`.
func vent(u: float, y: float, width := 0.7, height := 0.45) -> void:
	piece(u - width * 0.5, u + width * 0.5, y - height * 0.5, y + height * 0.5, 0.0, 0.04, Palette.TRIM)
	var slats := 3
	for i in slats:
		var mid := y - height * 0.5 + height * (i + 1.0) / (slats + 1.0)
		piece(u - width * 0.5 + 0.07, u + width * 0.5 - 0.07, mid - 0.035, mid + 0.035, 0.04, 0.065, Palette.IRON)

## A downpipe from the roof edge (`top`) to the base, with a hopper head and a shoe.
func downpipe(u: float, top: float) -> void:
	piece(u - 0.05, u + 0.05, Trim.PLINTH_TOP + 0.1, top - 0.2, 0.07, 0.17, Palette.STONE)
	piece(u - 0.12, u + 0.12, top - 0.22, top, 0.0, 0.2, Palette.STONE)
	piece(u - 0.05, u + 0.05, Trim.PLINTH_TOP, Trim.PLINTH_TOP + 0.1, 0.07, 0.3, Palette.STONE)

## A painted band along the wall.
func band(u0: float, u1: float, y0: float, y1: float, colour: Color) -> void:
	piece(u0, u1, y0, y1, 0.0, 0.02, colour)

## A bin store against the wall from `u0` to `u1`: a stone slab, a stone screen at each end and
## two bins with lids in `colour`. Solid (one invisible body), so the player walks round it.
func bins(u0: float, u1: float, colour: Color) -> void:
	var a := minf(u0, u1)
	var b := maxf(u0, u1)
	piece(a, b, 0.0, 0.06, 0.0, 0.95, Palette.STONE)
	piece(a, a + 0.07, 0.06, 1.3, 0.0, 0.95, Palette.STONE)
	piece(b - 0.07, b, 0.06, 1.3, 0.0, 0.95, Palette.STONE)
	var room := (b - a - 0.14) * 0.5
	for i in 2:
		var mid := a + 0.07 + room * (i + 0.5)
		var half := minf(room * 0.5 - 0.08, 0.34)
		piece(mid - half, mid + half, 0.06, 0.98, 0.12, 0.8, colour)
		piece(mid - half - 0.03, mid + half + 0.03, 0.98, 1.06, 0.09, 0.83, Palette.IRON)
	_solid("Bin store", at((a + b) * 0.5, 0.65, 0.475), Vector3(b - a, 1.3, 0.95))

func _solid(title: String, centre: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = title
	var shape := CollisionShape3D.new()
	var form := BoxShape3D.new()
	form.size = Vector3(size.z, size.y, size.x) if axis == "x" else size
	shape.shape = form
	body.add_child(shape)
	parent.add_child(body, true)
	body.transform = parent.global_transform.affine_inverse() * town.global_transform * Transform3D(Basis.IDENTITY, centre)
	body.owner = town
	shape.owner = town
	body.set_meta("object_name", title)
	counts.solids += 1

## Writes the collected boxes into the merged shell meshes under `roots`; returns the counts.
func commit() -> Dictionary:
	var shells: Array = []
	for root in roots:
		for node in (root as Node).find_children("*", "MeshInstance3D", true, false):
			if node.get_meta("baked_merge", "") == "shell" and node.mesh is ArrayMesh and node.mesh.get_surface_count() > 0 \
					and node.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR != 0:
				var bounds: AABB = Trim._to_town(town, node) * (node as MeshInstance3D).get_aabb()
				shells.append([node, bounds])
	if shells.is_empty():
		push_error("exterior_sides: no Baked shell under %s" % [roots])
		return counts
	var by_shell := {}
	for entry in boxes:
		var centre: Vector3 = (entry[0] + entry[1]) * 0.5
		var best: MeshInstance3D = null
		var best_gap := INF
		var best_size := INF
		for shell in shells:
			var bounds: AABB = shell[1]
			var nearest := centre.clamp(bounds.position, bounds.end)
			var gap := maxf(nearest.distance_to(centre) - 0.5, 0.0)
			var size := bounds.get_volume()
			if size < 1.0:
				continue   # a flat piece (a floor edge, a label board)
			# The shell that already covers the spot; among those, the smallest.
			if gap < best_gap - 0.001 or (absf(gap - best_gap) <= 0.001 and size < best_size):
				best = shell[0]
				best_gap = gap
				best_size = size
		if best == null:
			best = shells[0][0]
		if not by_shell.has(best):
			by_shell[best] = []
		by_shell[best].append(entry)
	for target: MeshInstance3D in by_shell:
		var mesh: ArrayMesh = target.mesh
		var to_local := Trim._to_town(town, target).affine_inverse()
		var surfaces := []
		for s in mesh.get_surface_count():
			surfaces.append([mesh.surface_get_arrays(s), mesh.surface_get_material(s), mesh.surface_get_name(s)])
		var arrays: Array = surfaces[0][0]
		var before: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		for entry in by_shell[target]:
			_add_box(arrays, to_local, entry[0], entry[1], entry[2])
			counts.boxes += 1
		var after: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		# Any other per-vertex array the mesh has (UVs) grows with the vertices.
		for slot in Mesh.ARRAY_MAX:
			if arrays[slot] == null or slot in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_COLOR, Mesh.ARRAY_INDEX]:
				continue
			var extra = arrays[slot]
			extra.resize(after * (extra.size() / before))
			arrays[slot] = extra
		mesh.clear_surfaces()
		for entry in surfaces:
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, entry[0])
			mesh.surface_set_material(mesh.get_surface_count() - 1, entry[1])
			mesh.surface_set_name(mesh.get_surface_count() - 1, entry[2])
	counts["shell meshes"] = by_shell.size()
	boxes.clear()
	return counts

# The six faces of the box low..high (town coordinates) appended to `arrays`
# (exterior_trim.gd _add_box() with a bottom face: a sill or a lamp is seen from below).
static func _add_box(arrays: Array, to_local: Transform3D, low: Vector3, high: Vector3, colour: Color) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var tangents = arrays[Mesh.ARRAY_TANGENT]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var c := (low + high) * 0.5
	var e := (high - low) * 0.5
	# Wind like the mesh's own first triangle (its corners against its normal).
	var i0: int = indices[0]
	var own := (vertices[indices[1]] - vertices[i0]).cross(vertices[indices[2]] - vertices[i0]).dot(normals[i0]) > 0.0
	for n in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var u: Vector3 = Vector3.RIGHT if absf(n.x) < 0.5 else Vector3.BACK
		var v: Vector3 = n.cross(u)
		var start := vertices.size()
		for corner in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			var p: Vector3 = c + (n + u * corner[0] + v * corner[1]) * e
			vertices.append(to_local * p)
			normals.append((to_local.basis * n).normalized())
			colours.append(colour)
			if tangents != null:
				var t: Vector3 = (to_local.basis * u).normalized()
				tangents.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		var a: Vector3 = to_local * (c + (n + u - v) * e) - to_local * (c + (n - u - v) * e)
		var b: Vector3 = to_local * (c + (n + u + v) * e) - to_local * (c + (n - u - v) * e)
		if (a.cross(b).dot(to_local.basis * n) > 0.0) != own:
			indices.append_array(PackedInt32Array([start, start + 2, start + 1, start, start + 3, start + 2]))
		else:
			indices.append_array(PackedInt32Array([start, start + 1, start + 2, start, start + 2, start + 3]))
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = indices
