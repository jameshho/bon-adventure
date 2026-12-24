extends RefCounted
## The town's roofs, one family (24 Dec 2026; docs/evidence/soft-roofs-20261223/README.md): clay tiles in
## gentle colours over the old flat slabs, whose size, height, collision and word stay. Each building
## has a step `soft_roof` in its own script that calls unit(). Two buildings also have `joined_paths`.
## Town coordinates (+X west, +Z north).
const Kit := preload("res://scripts/world/soft_kit.gd")
const Roofs := preload("res://scripts/buildings/soft_roofs.gd")
const Seaside := preload("res://scripts/buildings/seaside.gd")

## part: where the new mesh hangs (Main's Apartment). fields: [x0, z0, x1, z1, top of the slab, tint].
## paint: old colour -> new for the pieces above `above`. lights: skylights [x, y, z].
## chimneys: [x, y, z, tint]. tile: tile size where the usual one is too many.
const TOWN := {
	"school": {"part": "Buildings/School", "above": 2.4, "tile": 4.2, "paint": {"7d2a3a": "c98a78"},
		"fields": [[-17.8, 220.8, 37.8, 242.3, 6.34, "c98a78"], [-17.8, 242.3, -3.4, 255.7, 6.34, "c98a78"],
			[-17.8, 255.7, -3.4, 293.8, 8.84, "c17f6e"], [25.5, 242.3, 37.8, 277.0, 6.34, "c98a78"],
			[-3.4, 265.1, 25.5, 277.0, 6.34, "c98a78"], [-3.4, 277.0, 37.8, 293.8, 8.84, "c17f6e"]],
		"lights": [[0, 6.34, 227], [20, 6.34, 227], [17, 8.84, 281.5]]},
	"police": {"part": "RelocatedSites/Police", "above": 5.6, "paint": {"2f4a78": "7d9abb", "789fc1": "6484a8"},
		"fields": [[-161.3, 69.7, -138.7, 90.3, 6.01, "7d9abb"]], "lights": [[-150, 6.01, 74], [-150, 6.01, 86]]},
	"supermarket": {"part": "RelocatedSites/Supermarket", "above": 5.7, "paint": {"5b6670": "e4cd8c"},
		"fields": [[-159.3, 112.7, -132.7, 139.3, 6.01, "e4cd8c"]],
		"lights": [[-152, 6.01, 119], [-140, 6.01, 119], [-152, 6.01, 133], [-140, 6.01, 133]]},
	"sports": {"part": "Buildings/SportsStore", "above": 4.5, "paint": {"2f8a3a": "94c396"},
		"fields": [[88.8, 229.8, 103.2, 254.1, 4.79, "94c396"]], "lights": [[96, 4.79, 235.5], [96, 4.79, 248.5]]},
	"furniture": {"part": "Buildings/FurnitureStore", "above": 4.55, "paint": {"16536a": "80bab4"}, "only": "Roof", "tile": 2.9,
		"fields": [[114.3, 227.8, 137.7, 253.2, 4.79, "80bab4"]], "lights": [[120, 4.79, 234], [132, 4.79, 247]]},
	"bakery": {"part": "Buildings/BakeryCafe", "above": 4.5, "paint": {"b8463a": "dda184"},
		"fields": [[125.8, 158.8, 148.1, 173.1, 4.79, "dda184"]], "chimneys": [[143, 4.7, 169.5, "c9735c"]]},
	"clothing": {"part": "Buildings/ClothingStore", "above": 5.2, "paint": {"b44a6a": "d794a6"},
		"fields": [[-144.9, 158.1, -129.1, 169.9, 5.45, "d794a6"]], "lights": [[-140.5, 5.45, 160.8]]},
	"electronics": {"part": "Buildings/ElectronicsStore", "above": 5.2, "paint": {"2a6aa8": "88b8dd"},
		"fields": [[125.0, 130.9, 141.0, 143.1, 5.5, "88b8dd"]], "lights": [[137, 5.5, 133.8]]},
	"hospital": {"part": "Buildings/Hospital", "above": 16.0, "paint": {"87a7a5": "a3c9bd", "ff9b8a": "e8a594"},
		"fields": [[55.8, 220.8, 74.2, 225.6, 16.92, "a3c9bd"], [55.8, 238.8, 74.2, 253.3, 16.92, "a3c9bd"]]},
	"airport": {"part": "Airport", "above": 6.9, "paint": {"3f7c9d": "86b4ca", "b8463a": "d07c66"}, "only": "none",
		"fields": [[-112.9, 236.1, -79.1, 253.9, 7.24, "86b4ca"]], "lights": [[-105, 7.24, 240], [-87, 7.24, 240], [-105, 7.24, 250], [-87, 7.24, 250]]},
	"bank": {"part": "RelocatedSites/Bank", "above": 3.95, "paint": {"617b91": "cb8263"},
		"fields": [[141.8, 102.0, 149.9, 114.0, 4.22, "cb8263"]]},
	"burger": {"part": "BurgerSite", "above": 4.35, "paint": {"a02a20": "cf7f69"},
		"fields": [[-101.0, 32.0, -71.0, 42.0, 4.64, "cf7f69"], [-85.0, 24.0, -71.0, 32.0, 4.64, "cf7f69"]],
		"chimneys": [[-74.5, 4.6, 26.5, "c9735c"]]},
	"taqueria": {"part": "TaqueriaSite", "above": 5.1, "paint": {"b44a6a": "e8ba84"},
		"fields": [[-67.6, 25.9, -54.4, 42.1, 5.24, "e8ba84"]], "chimneys": [[-57.5, 5.2, 29, "c9735c"]]},
	"restaurants": {"part": "Map facades/FINE DINING", "above": 4.38, "paint": {"2e241e": "a8694f", "1f1c19": "8f5642"}, "slopes": true,
		"fields": []},
	"mystery": {"part": "MysteryHouse", "above": 5.9, "paint": {"7d4cc6": "a08fc4", "5b3399": "8573ad", "11173d": "5d5c8f"}, "slopes": true, "fields": []},
	"barn": {"part": "Barn", "above": 3.0, "slopes": true, "paint": {"5b6670": "93a5a6", "33454d": "78898c"}, "fields": []},
	"chapel": {"part": "RelocatedSites/Chapel", "above": 4.4, "paint": {"5b6670": "8fa3b5", "435268": "768a9e"}, "fields": []},
	"warehouse": {"part": "Warehouse", "above": 4.3, "paint": {"9aa1a8": "d0ad82"},
		"fields": [[-51.0, 221.1, -28.2, 235.1, 8.32, "d0ad82"], [-57.8, 221.1, -51.6, 235.1, 4.47, "d0ad82"]],
		"lights": [[-45, 8.32, 224.6], [-34, 8.32, 224.6], [-45, 8.32, 231.6], [-34, 8.32, 231.6]]},
}

static func unit(town: Node3D, title: String) -> void:
	var plan: Dictionary = TOWN[title]
	var part := town.get_node(plan.part) as Node3D
	var above: float = plan.above
	var high := func(corners: PackedVector3Array) -> bool:
		for p in corners:
			if p.y < above:
				return false
		return true
	var merged := Seaside.paint_merged(town, part, plan.paint, _over_the_wall if title == "restaurants" else high, ["shell", "room", "area"] if plan.has("slopes") else ["shell", "room"])
	if title == "barn":   # the hen house is one mesh of its own, not marked as merged
		merged += Seaside.paint_merged(town, part.get_node("Hen house/Coop/Coop floor"), plan.paint, high, [""])
	var pieces := 0
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if view.mesh == null or view.has_meta("baked_merge") or (plan.has("only") and not str(part.get_path_to(view)).contains(plan.only)):
			continue
		var box: AABB = town.global_transform.affine_inverse() * view.global_transform * view.mesh.get_aabb()
		if box.position.y >= above - .25 and box.end.y >= above:
			pieces += Seaside.paint_pieces(view, plan.paint)
	if title == "restaurants":
		_warm_slopes(town, part, Color("b06f55"))
	var faces := 0
	if not plan.fields.is_empty() or plan.has("chimneys"):
		var kit := Kit.new()
		kit.begin()
		for f in plan.fields:
			var field := Rect2(f[0], f[1], f[2] - f[0], f[3] - f[1])
			var tile: float = plan.get("tile", 2.4 if field.get_area() > 300.0 else 1.9)   # bigger tiles on the big slabs keep the files small
			Roofs.tiles(kit, field, f[4] + .02, 0.0, Color(f[5]), tile, tile)
		for l in plan.get("lights", []):
			Roofs.skylight(kit, Vector3(l[0], l[1], l[2]))
		for c in plan.get("chimneys", []):
			Roofs.chimney(kit, Vector3(c[0], c[1], c[2]), Color(c[3]))
		var mesh: ArrayMesh = kit.finish("Soft tiles")
		faces = mesh.get_faces().size() / 3
		if not _join_shell(town, part, mesh):
			var view := MeshInstance3D.new()
			view.name = "Soft tiles"
			view.mesh = mesh
			part.add_child(view, true)
			view.global_transform = town.global_transform
			print("ROOFS %s: no shell to join, tiles are their own piece" % title)
	print("ROOFS %s: %d merged corners and %d pieces painted, %d triangles of tiles" % [title, merged, pieces, faces])

## Adds `tiles` (town coordinates, vertex colours) to the merged shell piece under `part` that already
## covers most of the roof, in the shell's own material, so the roof costs no draw of its own.
static func _join_shell(town: Node3D, part: Node3D, tiles: ArrayMesh) -> bool:
	var to_town := town.global_transform.affine_inverse()
	var box := tiles.get_aabb()
	var target: MeshInstance3D
	var surface := -1
	var best := -1.0
	for node: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if node.get_meta("baked_merge", "") != "shell" or not node.mesh is ArrayMesh or node.visibility_range_end > 0.0:
			continue
		var cover: AABB = (to_town * node.global_transform * node.mesh.get_aabb()).intersection(AABB(box.position - Vector3.UP * 60, box.size + Vector3.UP * 120))
		for s in node.mesh.get_surface_count():
			var look := node.get_active_material(s) as StandardMaterial3D
			if look != null and look.vertex_color_use_as_albedo and look.albedo_texture == null and absf(look.roughness - .82) < .01 \
					and look.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and cover.size.x * cover.size.z > best:
				best = cover.size.x * cover.size.z
				target = node
				surface = s
	if target == null:
		return false
	var back := (to_town * target.global_transform).affine_inverse()
	var old := target.mesh as ArrayMesh
	var joined := ArrayMesh.new()
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		if s == surface:
			for t in tiles.get_surface_count():
				_append(arrays, tiles.surface_get_arrays(t), back)
		joined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, old.surface_get_format(s) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		joined.surface_set_material(s, old.surface_get_material(s))
	target.mesh = joined
	return true

static func _append(arrays: Array, more: Array, place: Transform3D) -> void:
	var start: int = arrays[Mesh.ARRAY_VERTEX].size()
	var count: int = more[Mesh.ARRAY_VERTEX].size()
	var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(start))
	var new_ids: PackedInt32Array = more[Mesh.ARRAY_INDEX] if more[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(count))
	for i in new_ids:
		ids.append(start + i)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	points.append_array(place * (more[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for n: Vector3 in more[Mesh.ARRAY_NORMAL]:
		normals.append((place.basis * n).normalized())
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	colours.append_array(more[Mesh.ARRAY_COLOR])
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_INDEX] = ids
	for slot in [Mesh.ARRAY_TANGENT, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
		if arrays[slot] != null:
			var filled = arrays[slot]
			filled.resize(filled.size() / start * (start + count))
			arrays[slot] = filled

## Alta Cocina: the roof's ribs share their colour with the window frames below the eaves.
static func _over_the_wall(corners: PackedVector3Array) -> bool:
	var low := INF
	var back := true
	for p in corners:
		low = minf(low, p.y)
		back = back and p.z < 26.2
	return low > (4.38 if back else 6.6)

## Alta Cocina's slopes wear a picture of dark boards: the same boards, in clay.
static func _warm_slopes(town: Node3D, part: Node3D, tint: Color) -> void:
	for view: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
		if view.mesh == null or not view.has_meta("baked_merge"):
			continue
		var place: Transform3D = town.global_transform.affine_inverse() * view.global_transform
		for s in view.mesh.get_surface_count():
			var material := view.get_active_material(s) as StandardMaterial3D
			if material == null or material.albedo_texture == null:
				continue
			var low := INF
			for p: Vector3 in view.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				low = minf(low, (place * p).y)
			print("ROOFS slope? %s surface %d from y %.2f, picture %s" % [view.name, s, low, material.albedo_texture.get_size()])
			if low < 4.3:
				continue
			var image := material.albedo_texture.get_image()
			if image.is_compressed():
				image.decompress()
			image.convert(Image.FORMAT_RGB8)
			var sum := 0.0
			for y in image.get_height():
				for x in image.get_width():
					sum += image.get_pixel(x, y).get_luminance()
			var middle := sum / (image.get_width() * image.get_height())
			for y in image.get_height():
				for x in image.get_width():
					var look := clampf(image.get_pixel(x, y).get_luminance() / maxf(middle, .001), .8, 1.12)
					image.set_pixel(x, y, Color(tint.r * look, tint.g * look, tint.b * look))
			image.generate_mipmaps()
			var warm := material.duplicate() as StandardMaterial3D
			warm.albedo_texture = ImageTexture.create_from_image(image)
			view.mesh.surface_set_material(s, warm)

# --- Forecourts in two buildings' own scenes ------------------------------------------------------

## The bank's polished floor reached 5 m past its wall, a cream strip on the lawn: it ends at the walls.
static func bank_paths(town: Node3D) -> void:
	_fit(town, town.get_node("RelocatedSites/Bank/Bank polished stone floor"), Rect2(126.4, 106.0, 9.6, 7.9))

## The supermarket's grey walkway stuck out past the paved one that lies over it.
static func supermarket_paths(town: Node3D) -> void:
	_fit(town, town.get_node("RelocatedSites/Supermarket/Market walkway"), Rect2(-133.0, 123.7, 3.9, 4.6))

## Gives a flat word slab (one box and its click area) the outline `to`, in town coordinates.
static func _fit(town: Node3D, slab: Node3D, to: Rect2) -> void:
	var place: Transform3D = town.global_transform.affine_inverse() * slab.global_transform
	place.origin = Vector3(to.get_center().x, place.origin.y, to.get_center().y)
	slab.global_transform = town.global_transform * place
	var turned := absf(place.basis.orthonormalized().x.x) < .5
	var size := (Vector2(to.size.y, to.size.x) if turned else to.size) / place.basis.get_scale().x
	for node in slab.find_children("*", "", true, false):
		if node is MeshInstance3D and node.mesh is BoxMesh:
			var box := node.mesh.duplicate() as BoxMesh
			box.size = Vector3(size.x, box.size.y, size.y)
			node.mesh = box
		elif node is CollisionShape3D and node.shape is BoxShape3D:
			var shape := node.shape.duplicate() as BoxShape3D
			shape.size = Vector3(size.x, shape.size.y, size.y)
			node.shape = shape
