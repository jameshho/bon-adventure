extends RefCounted
## Shop front clean-up (user, 16 Dec 2026; docs/evidence/cleanup-shops-20261216/NOTES.md). Used by
## the `facade_cleanup` steps of the clothing store, the taquería and the electronics store, and
## (second round, docs/evidence/cleanup-shops-2-20261216/NOTES.md) the sports store and the bakery:
##   var fix := preload("res://scripts/buildings/facade_cleanup.gd")
##   fix.match_glazing(town, "Map facades/CLOTHING", "Shop window glazing")
##   fix.door_transom(town, game, parent, header, [z0, z1] or [x0, x1], bottom, top, facing, accent)
## match_glazing(): a map facade had one shop window as the shared window component (opaque glass)
## and the other only as a teal quad (3a8f9e) merged into its Baked shell, so the two windows
## differed in colour. The teal quad goes and a copy of the window takes its place. `colour`: the
## quad's colour where palette_snap moved it off teal (the bakery's 779fa2).
## door_transom(): above a closed building's loading door (its `height` in data/buildings.json) the
## wall opening ran on up to the door header, an open strip into the shop (into the sky in the
## closed building's outside copy). It is filled with wall in the header's colour (a plain box the
## shell merge folds into the Baked shell) and a framed shop-front transom (scenes/props/window.tscn,
## opaque glass) in front of it.
## Coordinates are town coordinates (Apartment space, +X west, +Z north).
const WINDOW := preload("res://scenes/props/window.tscn")
const GlassWindow := preload("res://scripts/world/glass_window.gd")
const Trim := preload("res://scripts/buildings/exterior_trim.gd")
const TEAL := Color("3a8f9e")


static func match_glazing(town: Node3D, facade_path: String, glazing: String, colour := TEAL) -> String:
	var facade := town.get_node(facade_path) as Node3D
	var window := facade.get_node(glazing) as Node3D
	var teal := _colour_box(town, facade, colour)
	if teal.size == Vector3.ZERO:
		push_error("facade_cleanup: no %s glazing in %s" % [colour.to_html(false), facade_path])
		return "nothing"
	var removed := Trim.edit_shell(town, [facade], colour, teal, "remove")
	var copy: Node3D = WINDOW.instantiate()
	for property in window.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
			copy.set(property.name, window.get(property.name))
	copy.name = glazing + " 2"
	var pose := Trim._to_town(town, window)
	pose.origin = teal.get_center()
	window.get_parent().add_child(copy)
	copy.transform = Trim._to_town(town, window.get_parent()).affine_inverse() * pose
	copy.owner = window.owner
	return "%s: %d teal triangles removed, %s added at %s" % [facade_path, removed, copy.name, pose.origin]


## Fills the opening above a loading door. `span` = the opening's two edges along the wall,
## `wall` = [back, front] of the filling across the wall (the front is the outdoor face),
## bottom..top = door top to the header's underside, `facing` = outward (x, z).
static func door_transom(town: Node3D, game, parent: Node3D, header: Node3D, span: Array, wall: Array,
		bottom: float, top: float, facing: Vector2, accent: String) -> String:
	var along_x := absf(facing.y) > 0.5
	var mid: float = (span[0] + span[1]) * 0.5
	var length: float = absf(span[1] - span[0])
	var depth: float = absf(wall[1] - wall[0])
	var across: float = (wall[0] + wall[1]) * 0.5
	var size := Vector3(length, top - bottom, depth) if along_x else Vector3(depth, top - bottom, length)
	var at := Vector3(mid, (bottom + top) * 0.5, across) if along_x else Vector3(across, (bottom + top) * 0.5, mid)
	var fill: Node3D = game.box("Door transom wall", Vector3.ZERO, size, _colour_of(header), "", false)
	fill.reparent(parent, false)
	var to_parent := Trim._to_town(town, parent).affine_inverse()
	fill.transform = to_parent * Transform3D(Basis.IDENTITY, at)
	fill.owner = game.apartment
	# The transom: 0.1 inside the opening's edges all round (its frame covers that), glass 2 cm in
	# front of the filling's outdoor face.
	var out := Vector3(facing.x, 0, facing.y).normalized()
	var glass: Node3D = WINDOW.instantiate()
	glass.name = "Door transom"
	glass.width = length - 0.32
	glass.height = top - bottom - 0.3
	glass.see_through = false
	glass.frame_style = GlassWindow.FrameStyle.SHOPFRONT
	glass.frame_accent = accent
	var front := Vector3(mid, 0, wall[1]) if along_x else Vector3(wall[1], 0, mid)
	front.y = (bottom + top) * 0.5 + 0.02
	parent.add_child(glass)
	glass.transform = to_parent * Transform3D(Basis(Vector3.UP.cross(out), Vector3.UP, out), front + out * 0.04)
	glass.owner = game.apartment
	return "transom %.2f x %.2f over %s" % [length, top - bottom, at]


static func _colour_of(node: Node) -> Color:
	for mesh in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var material = (mesh as MeshInstance3D).get_active_material(0)
		if material is StandardMaterial3D:
			return material.albedo_color
	return Color("f2e6cf")


## Town-space box around the shell triangles of `colour` under `root`.
static func _colour_box(town: Node3D, root: Node, colour: Color) -> AABB:
	var box := AABB()
	var first := true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if node.get_meta("baked_merge", "") != "shell" or not node.mesh is ArrayMesh:
			continue
		var to_town := Trim._to_town(town, node)
		for s in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(s)
			var colours = arrays[Mesh.ARRAY_COLOR]
			if colours == null:
				continue
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for i in vertices.size():
				if Trim._same(colours[i], colour):
					var p: Vector3 = to_town * vertices[i]
					box = AABB(p, Vector3.ZERO) if first else box.expand(p)
					first = false
	return box
