extends SceneTree
## 16 Dec 2026 rails survey (docs/evidence/rails-collision-20261216/NOTES.md): every rail-like piece
## in the whole town (rail, railing, handrail, guard, balustrade, banister, fence, barrier, parapet)
## and whether movement collision covers it.
## Pieces come from two places: the live town (nodes that still have a mesh) and the unit scenes as
## they were before the 9 Dec 2026 shell merge (commit 26361a99, extracted to VT_OLD_SCENES), whose
## rails were merged into "Baked shell"/"Baked pieces" and lost their node. An old piece is placed
## under its nearest parent that still exists, so a site moved since then is followed.
## Coverage: small box probes (6 cm) along the piece's own long axis through its middle (sloped rails too), against
## StaticBody collision on the player's mask (1 | FIGURE_LAYER); "height" is the piece's top above
## the first floor found straight below it.
## HOME=<scratch> VT_FOCUS=all VT_SPAWN=none VT_OLD_SCENES=<dir> VT_SCAN_OUT=<file.tsv> \
##   godot --headless --path . --script res://docs/evidence/rails-collision-20261216/scan.gd
## Writes only VT_SCAN_OUT.
const ModularTown := preload("res://scripts/world/modular_town.gd")
const MASK := 1 | 256
var rx := RegEx.create_from_string("(?i)(rail|fence|guard|balust|banister|barrier|parapet|queue|stanchion|rope)")
var space: PhysicsDirectSpaceState3D
var town: Node3D
var rows: Array = []
var probe := PhysicsShapeQueryParameters3D.new()

func _initialize() -> void: run.call_deferred()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("bake_world_only", true)
	root.add_child(game)
	game.set_process(false)
	while game.apartment == null or not game.apartment.has_meta("translated_signs"):
		await process_frame
	town = game.apartment
	for i in 4:
		await physics_frame
	space = town.get_world_3d().direct_space_state
	var cube := BoxShape3D.new()
	cube.size = Vector3(.06, .06, .06)
	probe.shape = cube
	probe.collision_mask = MASK
	probe.collide_with_areas = false
	var units: Dictionary = ModularTown.registry()
	var seen := {}
	# --- live pieces
	for node in town.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if not _matches(mi) or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var path := String(town.get_path_to(mi))
		seen[path] = true
		_add_row("live", path, mi.global_transform, mi.mesh.get_aabb(), units)
	# --- pieces merged since 9 Dec 2026 (old scenes)
	var folder := OS.get_environment("VT_OLD_SCENES")
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with(".scn") or file == "base.scn":
			continue
		var holder: Node = (load(folder.path_join(file)) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_DISABLED)
		for node in holder.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if not _matches(mi) or mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var rel := String(holder.get_path_to(mi))
			var parts := rel.split("/")
			parts[0] = parts[0].replace("__", "/")
			var path := "/".join(parts)
			if seen.has(path):
				continue
			var live := town.get_node_or_null(NodePath(path))
			if live is MeshInstance3D and (live as MeshInstance3D).mesh != null and (live as MeshInstance3D).mesh.get_surface_count() > 0:
				continue
			# nearest live ancestor, and the old transform below it
			var xf := Transform3D.IDENTITY
			var walk: Node = mi
			var anchor: Node3D = null
			while walk != holder:
				var wpath := String(holder.get_path_to(walk)).split("/")
				wpath[0] = wpath[0].replace("__", "/")
				var there := town.get_node_or_null(NodePath("/".join(wpath)))
				if there is Node3D and walk != mi:
					anchor = there
					break
				if walk is Node3D:
					xf = (walk as Node3D).transform * xf
				walk = walk.get_parent()
			var world: Transform3D = (anchor.global_transform if anchor != null else town.global_transform) * xf
			seen[path] = true
			_add_row("merged(" + file.get_basename() + ")", path, world, mi.mesh.get_aabb(), units)
		holder.free()
	var out := FileAccess.open(OS.get_environment("VT_SCAN_OUT"), FileAccess.WRITE)
	out.store_line("\t".join(["unit", "source", "path", "centre", "size", "floor_y", "top_above_floor", "bottom_above_floor", "covered"]))
	for r in rows:
		out.store_line("\t".join(r))
	out.close()
	print("RAILS SCAN: %d pieces" % rows.size())
	quit(0)

func _matches(node: Node) -> bool:
	return rx.search(String(node.name)) != null or (node.get_parent() != null and rx.search(String(node.get_parent().name)) != null)

func _unit_of(path: String, units: Dictionary) -> String:
	for key in units:
		for part in units[key].parts:
			if path == part or path.begins_with(part + "/"):
				return key
	return "base"

func _add_row(source: String, path: String, xf: Transform3D, local: AABB, units: Dictionary) -> void:
	var box := xf * local
	var c := box.get_center()
	# floor below
	var ray := PhysicsRayQueryParameters3D.create(Vector3(c.x, box.position.y - .02, c.z), Vector3(c.x, box.position.y - 40, c.z), 1)
	var hit := space.intersect_ray(ray)
	var floor_y: float = hit.position.y if hit else NAN
	# coverage along the piece's own long axis (sloped stair rails included), through its middle
	var axis := 0
	for a in [1, 2]:
		if local.size[a] * xf.basis[a].length() > local.size[axis] * xf.basis[axis].length():
			axis = a
	var length: float = local.size[axis] * xf.basis[axis].length()
	var n := clampi(int(length / .25), 1, 40)
	var hits := 0
	for i in n:
		var q := local.get_center()
		q[axis] = local.position[axis] + local.size[axis] * (i + .5) / n
		probe.transform = Transform3D(Basis.IDENTITY, xf * q)
		if not space.intersect_shape(probe, 1).is_empty():
			hits += 1
	rows.append([_unit_of(path, units), source, path, "%.2f,%.2f,%.2f" % [c.x, c.y, c.z],
		"%.2f,%.2f,%.2f" % [box.size.x, box.size.y, box.size.z], "%.2f" % floor_y,
		"%.2f" % (box.end.y - floor_y), "%.2f" % (box.position.y - floor_y), "%d/%d" % [hits, n]])
