extends SceneTree
## What fills memory after loading the town and walking around (1 Dec 2026; findings in this
## folder's README.md). Natively, with the web paths forced where they can be: nearby loading and
## far-unit freeing (VT_NEARBY=1), far plush meshes (FarPlushMeshes node, as app.gd adds it),
## shared sign sizes (SignLanguage.share_sizes). Prints "MEM" lines and writes nothing into the
## project (results also in user://page_memory.json under the isolated HOME).
## 1. Stages: engine only, data files parsed, the town at the home (as a web start), then a walk
##    across town (each stop: static memory and its high-water mark, the process's resident size,
##    video memory, objects / resources / nodes, loaded units).
## 2. At the end: nodes by class; every resource reachable from the tree, by class, with its size
##    (mesh surface bytes, collision shape data, texture pixels, audio data, font data and glyph
##    caches); script containers (Array/Dictionary/Packed*) held in script variables, by script;
##    and the static-memory cost of 2,000 nodes of common classes, of a 16 MB mesh and of a 1 M
##    face collision shape (is there a CPU copy?).
## Graphics, isolated HOME, full town (dev_focus.txt = all), silent:
## HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=1 godot --audio-driver Dummy --path . --resolution 1280x800 --script res://docs/evidence/page-memory-20261201/probe.gd
const NearbyUnits := preload("res://scripts/world/nearby_units.gd")
const FarPlushMeshes := preload("res://scripts/characters/far_plush_meshes.gd")
const SignLanguage := preload("res://scripts/world/sign_language.gd")
const ROUTE := ["restaurants", "library", "school", "hospital", "police", "bank", "supermarket",
	"sports", "airport", "barn", "chapel", "playground", "mystery", "home"]

var main: Node
var results := {"stages": []}

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await process_frame

func mb(bytes: float) -> float:
	return snappedf(bytes / 1048576.0, 0.1)

func rss_mb() -> float:
	var out := []
	OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], out)
	return mb(float(str(out[0]).strip_edges()) * 1024.0) if not out.is_empty() else 0.0

func stage(label: String) -> void:
	await frames(5)
	var row := {
		"stage": label,
		"static_mb": mb(OS.get_static_memory_usage()),
		"static_max_mb": mb(Performance.get_monitor(Performance.MEMORY_STATIC_MAX)),
		"rss_mb": rss_mb(),
		"video_mb": mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)),
		"texture_mb": mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)),
		"buffer_mb": mb(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)),
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"units": (main.apartment.get_meta("loaded_units", []) as Array).duplicate() if main != null else [],
		"far_files": DirAccess.get_files_at("user://far_meshes/").size() if DirAccess.dir_exists_absolute("user://far_meshes/") else 0,
		"far_mb": mb(folder_bytes("user://far_meshes/")),
	}
	results.stages.append(row)
	print("MEM stage %-22s static %6.1f MB (max %6.1f)  rss %6.1f  video %5.1f (tex %5.1f buf %5.1f)  objects %6d  resources %6d  nodes %6d  units %d  far_meshes %d files %.1f MB" % [
		label, row.static_mb, row.static_max_mb, row.rss_mb, row.video_mb, row.texture_mb, row.buffer_mb,
		row.objects, row.resources, row.nodes, row.units.size(), row.far_files, row.far_mb])

func folder_bytes(path: String) -> int:
	var total := 0
	if not DirAccess.dir_exists_absolute(path):
		return 0
	for name in DirAccess.get_files_at(path):
		var file := FileAccess.open(path.path_join(name), FileAccess.READ)
		if file:
			total += file.get_length()
	return total

func centre(key: String) -> Vector2:
	var box: Array = NearbyUnits.data().boxes[key][0]
	return Vector2((box[0] + box[2]) * 0.5, (box[1] + box[3]) * 0.5)

func stand_at(key: String) -> void:
	var at := centre(key)
	main.player.global_position = main.apartment.to_global(Vector3(at.x, 3.0, at.y))
	main.player.velocity = Vector3.ZERO

func loaded() -> Array:
	return main.apartment.get_meta("loaded_units", [])

func run() -> void:
	await frames(2)
	await stage("engine")
	# Every data file parsed once (what scripts keep from them is in the script containers below).
	var before := OS.get_static_memory_usage()
	var parsed := []
	var file_bytes := 0
	for name in DirAccess.get_files_at("res://data"):
		if name.ends_with(".json"):
			var text := FileAccess.get_file_as_string("res://data/" + name)
			file_bytes += text.length()
			parsed.append(JSON.parse_string(text))
	results["data_json"] = {"file_mb": mb(file_bytes), "parsed_mb": mb(OS.get_static_memory_usage() - before)}
	print("MEM data/*.json: %.1f MB of text, %.1f MB parsed" % [results.data_json.file_mb, results.data_json.parsed_mb])
	parsed.clear()

	SignLanguage.share_sizes = true
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var apartment: Node3D = main.get_node("Apartment")
	main.staged_loading = true
	main.initial_units = NearbyUnits.initial_for(centre("home"), apartment.transform.basis.get_scale().x, ["home"])
	get_root().add_child(main)
	await main.town_ready
	stand_at("home")
	await frames(120)
	await stage("town at home")
	var nearby := NearbyUnits.new()
	nearby.setup(main)
	main.add_child(nearby)
	var plushes := FarPlushMeshes.new()
	plushes.setup(main)
	main.add_child(plushes)
	for key in ROUTE:
		var waited := 0
		while waited < 2400:
			stand_at(key)
			await process_frame
			waited += 1
			if loaded().has(key) and waited > 240:
				break
		await frames(240)   # neighbours arrive, far units go, far plushes strip
		await stage("at " + key)

	await breakdown()
	var file := FileAccess.open("user://page_memory.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(results, "  "))
	file.close()
	print("MEM wrote ", ProjectSettings.globalize_path("user://page_memory.json"))
	quit()

# --- breakdown ---------------------------------------------------------------------------------

var seen_res := {}
var res_by_class := {}

func note(res: Resource, bytes: int, kind := "") -> void:
	var cls := kind if kind != "" else res.get_class()
	var row: Dictionary = res_by_class.get(cls, {"count": 0, "bytes": 0})
	row.count += 1
	row.bytes += bytes
	res_by_class[cls] = row

func mesh_bytes(mesh: Mesh) -> int:
	var bytes := 0
	for s in RenderingServer.mesh_get_surface_count(mesh.get_rid()):
		var surface: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), s)
		for field in ["vertex_data", "attribute_data", "skin_data", "index_data"]:
			bytes += (surface.get(field, PackedByteArray()) as PackedByteArray).size()
	return bytes

func texture_bytes(tex: Texture2D) -> int:
	if tex is ImageTexture or tex is CompressedTexture2D:
		var fmt: int = tex.get_format()
		var block := Image.create_empty(4, 4, false, fmt).get_data_size() / 16.0
		var mips := 1.33 if tex.has_method("has_mipmaps") and tex.has_mipmaps() else 1.0
		return int(tex.get_width() * tex.get_height() * block * mips)
	return tex.get_width() * tex.get_height() * 4

var glyph_bytes := 0
var font_data_bytes := 0
var font_sizes := 0

func font_bytes(font: FontFile) -> int:
	var data := font.data.size()
	font_data_bytes += data
	var glyphs := 0
	for cache in font.get_cache_count():
		for size in font.get_size_cache_list(cache):
			font_sizes += 1
			for t in font.get_texture_count(cache, size):
				var image := font.get_texture_image(cache, size, t)
				if image != null:
					glyphs += image.get_data_size()
	glyph_bytes += glyphs
	return data + glyphs

func size_of(res: Resource) -> int:
	if res is Mesh:
		return mesh_bytes(res)
	if res is ConcavePolygonShape3D:
		return res.get_faces().size() * 12
	if res is ConvexPolygonShape3D:
		return res.points.size() * 12
	if res is HeightMapShape3D:
		return res.map_data.size() * 4
	if res is Texture2D:
		return texture_bytes(res)
	if res is AudioStreamWAV:
		return res.data.size()
	if res is AudioStreamOggVorbis:
		return res.packet_sequence.packet_data.reduce(func(sum, packets): return sum + packets.reduce(func(s, p): return s + p.size(), 0), 0) if res.packet_sequence else 0
	if res is FontFile:
		return font_bytes(res)
	if res is MultiMesh:
		return res.buffer.size() * 4
	return 0

func visit(res: Resource, depth: int) -> void:
	if res == null or seen_res.has(res.get_instance_id()) or depth > 6:
		return
	seen_res[res.get_instance_id()] = true
	note(res, size_of(res))
	if res is Script or res is PackedScene:
		return
	for prop in res.get_property_list():
		if prop.type == TYPE_OBJECT:
			var value = res.get(prop.name)
			if value is Resource:
				visit(value, depth + 1)
		elif prop.type == TYPE_ARRAY:
			var arr = res.get(prop.name)
			if arr is Array:
				for item in arr:
					if item is Resource:
						visit(item, depth + 1)
	if res is FontVariation and res.base_font:
		visit(res.base_font, depth + 1)
	if res is Font:
		for fb in res.fallbacks:
			visit(fb, depth + 1)

func breakdown() -> void:
	var by_class := {}
	var script_rows := {}
	var nodes := root.find_children("*", "", true, false)
	for node in nodes:
		var cls := node.get_class()
		by_class[cls] = by_class.get(cls, 0) + 1
		for prop in node.get_property_list():
			var usage: int = prop.usage
			if prop.type == TYPE_OBJECT:
				var value = node.get(prop.name)
				if value is Resource:
					visit(value, 0)
			elif usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.type in [TYPE_ARRAY, TYPE_DICTIONARY,
					TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_VECTOR3_ARRAY,
					TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_COLOR_ARRAY]:
				var value = node.get(prop.name)
				var bytes := var_to_bytes(value).size()
				if bytes > 64:
					var script: Script = node.get_script()
					var key: String = (script.resource_path if script else "?") + " ." + prop.name
					var row: Dictionary = script_rows.get(key, {"nodes": 0, "bytes": 0})
					row.nodes += 1
					row.bytes += bytes
					script_rows[key] = row
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			for s in mi.get_surface_override_material_count():
				visit(mi.get_surface_override_material(s), 0)
			if mi.mesh:
				for s in mi.mesh.get_surface_count():
					visit(mi.mesh.surface_get_material(s), 0)
	visit(ThemeDB.fallback_font, 0)
	if ProjectSettings.get_setting("gui/theme/custom_font", "") != "":
		visit(load(ProjectSettings.get_setting("gui/theme/custom_font")), 0)
	# Nodes by class.
	var classes := by_class.keys()
	classes.sort_custom(func(a, b): return by_class[a] > by_class[b])
	results["nodes_by_class"] = {}
	print("MEM nodes in the tree: %d" % nodes.size())
	for cls in classes.slice(0, 25):
		results.nodes_by_class[cls] = by_class[cls]
		print("MEM   node %-26s %6d" % [cls, by_class[cls]])
	# Resources by class.
	var rcls := res_by_class.keys()
	rcls.sort_custom(func(a, b): return res_by_class[a].bytes > res_by_class[b].bytes or (res_by_class[a].bytes == res_by_class[b].bytes and res_by_class[a].count > res_by_class[b].count))
	results["resources_by_class"] = {}
	print("MEM resources reachable from the tree: %d" % seen_res.size())
	for cls in rcls.slice(0, 30):
		results.resources_by_class[cls] = {"count": res_by_class[cls].count, "mb": mb(res_by_class[cls].bytes)}
		print("MEM   res %-28s %6d  %7.1f MB" % [cls, res_by_class[cls].count, mb(res_by_class[cls].bytes)])
	results["fonts"] = {"data_mb": mb(font_data_bytes), "glyph_images_mb": mb(glyph_bytes), "size_caches": font_sizes}
	print("MEM fonts: data %.1f MB, glyph cache images %.1f MB in %d size caches" % [mb(font_data_bytes), mb(glyph_bytes), font_sizes])
	# Script containers.
	var keys := script_rows.keys()
	keys.sort_custom(func(a, b): return script_rows[a].bytes > script_rows[b].bytes)
	var total := 0
	for key in keys:
		total += script_rows[key].bytes
	results["script_containers"] = {"total_mb_serialized": mb(total), "top": {}}
	print("MEM script containers (serialized size): %.1f MB" % mb(total))
	for key in keys.slice(0, 20):
		results.script_containers.top[key] = {"nodes": script_rows[key].nodes, "kb": int(script_rows[key].bytes / 1024)}
		print("MEM   script %-70s %5d nodes  %7d KB" % [key, script_rows[key].nodes, script_rows[key].bytes / 1024])
	await experiments()

## Static memory for 2,000 nodes of a class in the tree, and whether meshes and shapes keep a
## CPU-side copy.
func experiments() -> void:
	var box := BoxMesh.new()
	var shape := BoxShape3D.new()
	var makers := {
		"Node3D": func() -> Node: return Node3D.new(),
		"MeshInstance3D (shared mesh)": func() -> Node:
			var m := MeshInstance3D.new()
			m.mesh = box
			return m,
		"StaticBody3D + CollisionShape3D": func() -> Node:
			var b := StaticBody3D.new()
			var c := CollisionShape3D.new()
			c.shape = shape
			b.add_child(c)
			return b,
		"Area3D + CollisionShape3D": func() -> Node:
			var b := Area3D.new()
			var c := CollisionShape3D.new()
			c.shape = shape
			b.add_child(c)
			return b,
		"Label3D": func() -> Node:
			var l := Label3D.new()
			l.text = "manzana"
			return l,
		"Node (scripted, empty)": func() -> Node: return Node.new(),
	}
	results["per_node_bytes"] = {}
	for name in makers:
		var holder := Node3D.new()
		root.add_child(holder)
		await frames(3)
		var before := OS.get_static_memory_usage()
		for i in 2000:
			var n: Node = makers[name].call()
			if n is Node3D:
				n.position = Vector3(i % 50, -500.0, i / 50)
			holder.add_child(n)
		await frames(3)
		var each := (OS.get_static_memory_usage() - before) / 2000.0
		results.per_node_bytes[name] = int(each)
		print("MEM per node %-34s %6d bytes" % [name, int(each)])
		holder.free()
		await frames(3)
	# A 16 MB mesh: does static memory grow by its size (a CPU copy) or not (GPU only)?
	var verts := PackedVector3Array()
	verts.resize(1398101)   # 16 MB of positions
	for i in verts.size():
		verts[i] = Vector3(i % 97, i % 89, i % 83)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var before := OS.get_static_memory_usage()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)
	arrays.clear()
	await frames(3)
	var after_mesh := OS.get_static_memory_usage() - before
	var faces := PackedVector3Array()
	faces.resize(3 * 349525)   # 12 MB of faces
	for i in faces.size():
		faces[i] = Vector3(i % 101, (i * 7) % 103, (i * 13) % 107)
	var concave := ConcavePolygonShape3D.new()
	before = OS.get_static_memory_usage()
	concave.set_faces(faces)
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = concave
	body.add_child(col)
	body.position = Vector3(0, -900, 0)
	root.add_child(body)
	await frames(3)
	var after_shape := OS.get_static_memory_usage() - before
	results["copies"] = {"mesh_16mb_static_mb": mb(after_mesh), "shape_12mb_faces_static_mb": mb(after_shape)}
	print("MEM a 16 MB mesh adds %.1f MB of static memory; a 12 MB concave shape (in a body) adds %.1f MB" % [mb(after_mesh), mb(after_shape)])
	body.free()
