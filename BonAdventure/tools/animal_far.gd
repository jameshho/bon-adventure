extends SceneTree
## One lighter far version inside each clay animal mesh (24 Dec 2026, docs/evidence/speed-2-20261224/):
## a second list of triangles over the same vertices (a mesh "lod"), so the near animal is untouched to
## the byte, colours stay, and rigs keep moving. The engine takes it by itself once its error is
## smaller than a third of a pixel (project default: 1 pixel; the error is written down three times too big).
##   godot --headless --path . --script res://tools/animal_far.gd -- [<folder of clay_meshes>...] [--limit 0.01] [--dry]
## Without folders: every *_rig folder and the animals drawn from their plain folder (PLAIN). Run it again
## after a rig or a clay animal is rebuilt or lightened; it replaces an older far version.
## Method: tools/lighten_clay.gd thin() (a colour edge costs like a dent), not ImporterMesh.generate_lods(),
## which ignores vertex colours and moved the zebra's stripes.
const Lighten := preload("res://tools/lighten_clay.gd")
const MESHES := "res://scenes/animals/clay_meshes/"
const PLAIN := ["hen", "chick", "rooster", "monkey", "crab"]
## Allowed error as a share of the animal's height; the crab, light already, needs more to save half.
const LIMIT := .01
const LIMITS := {"crab": .02}
const SAFETY := 3.0
## Seen small, a wrong colour or shade shows sooner than a wrong shape: stricter than when lightening.
const COLOUR_WEIGHT := .1
const NORMAL_WEIGHT := .03
## Parts smaller than this stay as they are; a far version must save at least half.
const MIN_TRIANGLES := 300

func _initialize() -> void:
	Lighten.colour_weight = COLOUR_WEIGHT
	Lighten.normal_weight = NORMAL_WEIGHT
	var folders: Array = []
	var limit := LIMIT
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		if args[i] == "--limit":
			i += 1
			limit = float(args[i])
		elif not args[i].begins_with("--"):
			folders.append(args[i])
		i += 1
	if folders.is_empty():
		folders = Array(DirAccess.get_directories_at(MESHES)).filter(func(f: String) -> bool: return f.ends_with("_rig") or f in PLAIN)
	var sum := [0, 0, 0, 0]
	for folder: String in folders:
		var one := _animal(folder, limit if limit != LIMIT else float(LIMITS.get(folder, LIMIT)), args.has("--dry"))
		for k in 4: sum[k] += one[k]
	print("FAR all: %d -> %d triangles, %d -> %d bytes" % sum)
	quit()

## The same surface with every point stored once (eyes were saved with three points per triangle): only
## points equal to the last bit are shared, so nothing moves and the file shrinks.
func _share_points(surface: Dictionary) -> Dictionary:
	var count: int = surface.vertex_count
	var format: int = surface.format
	# The vertex buffer holds all positions, then all normals and tangents.
	var place := RenderingServer.mesh_surface_get_format_vertex_stride(format, count)
	var normal := RenderingServer.mesh_surface_get_format_normal_tangent_stride(format, count)
	var colour := RenderingServer.mesh_surface_get_format_attribute_stride(format, count)
	var bones := RenderingServer.mesh_surface_get_format_skin_stride(format, count)
	var blocks := [[surface.vertex_data, 0, place], [surface.vertex_data, place * count, normal]]
	if colour > 0: blocks.append([surface.attribute_data, 0, colour])
	if bones > 0: blocks.append([surface.skin_data, 0, bones])
	var seen := {}
	var first := PackedInt32Array()
	var index := PackedInt32Array()
	for v in count:
		var key := PackedByteArray()
		for block in blocks: key.append_array((block[0] as PackedByteArray).slice(block[1] + v * block[2], block[1] + (v + 1) * block[2]))
		if not seen.has(key):
			seen[key] = first.size()
			first.append(v)
		index.append(seen[key])
	var packed: Array[PackedByteArray] = []
	for block in blocks:
		var out := PackedByteArray()
		for v in first: out.append_array((block[0] as PackedByteArray).slice(block[1] + v * block[2], block[1] + (v + 1) * block[2]))
		packed.append(out)
	var made := surface.duplicate()
	made.vertex_count = first.size()
	made.vertex_data = packed[0] + packed[1]
	if colour > 0: made.attribute_data = packed[2]
	if bones > 0: made.skin_data = packed[-1]
	made.format = format | Mesh.ARRAY_FORMAT_INDEX
	var wide := first.size() > 65536
	var bytes := PackedByteArray()
	bytes.resize(count * (4 if wide else 2))
	for k in count:
		if wide: bytes.encode_u32(k * 4, index[k])
		else: bytes.encode_u16(k * 2, index[k])
	made.index_data = bytes
	made.index_count = count
	return made

func _animal(folder: String, limit: float, dry: bool) -> Array:
	var files := Array(DirAccess.get_files_at(MESHES + folder)).filter(func(f: String) -> bool: return f.ends_with(".res"))
	var meshes := {}
	var height := 0.0
	for f: String in files:
		var mesh := load(MESHES + folder + "/" + f) as ArrayMesh
		if mesh != null:
			meshes[f] = mesh
			height = maxf(height, mesh.get_aabb().size.y)
	var sum := [0, 0, 0, 0]
	for f: String in meshes:
		var mesh: ArrayMesh = meshes[f]
		var path := MESHES + folder + "/" + f
		var old := FileAccess.get_file_as_bytes(path).size()
		var surfaces: Array = mesh.get("_surfaces")
		var changed := false
		for s in surfaces.size():
			if not surfaces[s].has("index_data") and int(surfaces[s].vertex_count) / 3 >= MIN_TRIANGLES:
				surfaces[s] = _share_points(surfaces[s])
				mesh.set("_surfaces", surfaces)
				surfaces = mesh.get("_surfaces")
				changed = true
			var arrays := mesh.surface_get_arrays(s)
			var full: int = arrays[Mesh.ARRAY_INDEX].size() / 3 if arrays[Mesh.ARRAY_INDEX] != null else arrays[Mesh.ARRAY_VERTEX].size() / 3
			var far := full
			if full >= MIN_TRIANGLES and surfaces[s].has("index_data"):
				var kept: Array = []
				Lighten.thin(arrays, limit, height, kept)
				if kept.size() / 3 <= full / 2 and not kept.is_empty():
					far = kept.size() / 3
					var bytes := PackedByteArray()
					var wide: bool = int(surfaces[s].vertex_count) > 65536
					bytes.resize(kept.size() * (4 if wide else 2))
					for k in kept.size():
						if wide: bytes.encode_u32(k * 4, kept[k])
						else: bytes.encode_u16(k * 2, kept[k])
					surfaces[s]["lods"] = [limit * height * SAFETY, bytes]
					changed = true
			if OS.has_environment("PARTS"): print("  ", f, " ", full, " -> ", far)
			sum[0] += full
			sum[1] += far
		if changed and not dry:
			mesh.set("_surfaces", surfaces)
			ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
		sum[2] += old
		sum[3] += FileAccess.get_file_as_bytes(path).size()
	print("FAR %s: %d -> %d triangles, %d -> %d bytes, height %.2f" % ([folder] + sum + [height]))
	return sum
