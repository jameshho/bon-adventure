extends SceneTree
## Draws the town map (docs/guides/MINIGAMES.md#town-map-and-guide-arrow; redrawn 23 Dec 2026): an
## illustrated picture made from the real town, assets/maps/town_map.png, and data/town_map.json:
## the picture's frame in town coordinates, where each building's entrance and each minigame is,
## and where each building's little picture stands. The game only shows these
## (scripts/ui/town_map_panel.gd, guide_arrow.gd); nothing is drawn from the meshes at play time.
##
## 1. The ground (sea, beach, grass, roads, park, lake, zoo, runway) is painted by
##    town_map_ground.gdshader from masks: each kind of ground mesh of the town seen from above.
## 2. Every building, and a few things that belong to the place (trees, animals, boats), is
##    photographed at an angle with its front to you, given a cream rim (town_map_sticker.gdshader)
##    and put on its own spot, a little larger than life so it can be recognised on a phone.
##
## Run again after a building, an entrance or a minigame NPC moves or changes its looks. Needs a
## window (it renders), about a minute. Writes no saves with an isolated HOME (README "Checks"):
##   HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none VT_NEARBY=0 godot --path . --resolution 1100x800 --script res://tools/bake_town_map.gd
## then `godot --headless --path . --import` so the game sees the new picture (or open the editor).
const ModularTown := preload("res://scripts/world/modular_town.gd")
const Board := preload("res://scripts/learning/activity_board.gd")
const IMAGE := "res://assets/maps/town_map.png"
const DATA := "res://data/town_map.json"
## The picture's width in pixels (loaded only while the map is open).
const PIXELS := 1400
## Everything is drawn at this many times the size, then made smaller (smooth edges).
const OVER := 2
## Town metres of sea shown around the shallows.
const MARGIN := 7.0
## The ground is seen at an angle: north-south is this much shorter than east-west.
const TILT := 0.78
## How far down the camera looks at a building (degrees), and how far it stands to the side.
const PITCH := 26.0
const SIDE := 27.0
const LAYER := 1 << 18
## Each place on the map: its places.* phrase (the name shown) and its Main.ENTRANCES key. Pizza
## and Burger has no label of its own ("restaurants" is Alta Cocina's door, beside it).
const PLACES := [
	["home", "home"], ["supermarket", "supermarket"], ["library", "library"], ["bank", "bank"],
	["police_station", "police"], ["restaurants", "restaurants"], ["taqueria", "taqueria"],
	["airport", "airport"], ["control_tower", "tower"], ["warehouse", "warehouse"],
	["farm_barn", "barn"], ["school", "school"], ["hospital", "hospital"],
	["sports_store", "sports"], ["clothing_store", "clothing"], ["electronics_store", "electronics"],
	["furniture_store", "furniture"], ["bakery_cafe", "bakery"], ["chapel", "chapel"],
	["playground", "playground"], ["mystery_house", "mystery"],
]


## The buildings' pictures: place name (or "burger", which has no label) -> building unit, the way
## its front looks on the map (0 = down/south, 90 = right/east, 180 = up/north, 270 = left/west)
## and the picture's width in town metres. `box` is only for a unit with two buildings; other
## boxes come from data/nearby_units.json (pieces that
## run past the box are cut). `shift` moves a picture (metres west, north).
const PICTURES := {
	"home": {"unit": "home", "front": 180, "wide": 46.0, "shift": [5, 0]},
	"restaurants": {"unit": "restaurants", "front": 180, "wide": 37.0, "shift": [5, 0]},
	"taqueria": {"unit": "taqueria", "front": 180, "wide": 25.0, "box": [-68.6, 24.0, -53.5, 46.0]},
	"burger": {"unit": "burger", "front": 180, "wide": 36.0, "shift": [-5, 0]},
	"police_station": {"unit": "police", "front": 270, "wide": 41.0},
	"supermarket": {"unit": "supermarket", "front": 270, "wide": 46.0},
	"clothing_store": {"unit": "clothing", "front": 270, "wide": 36.0},
	"mystery_house": {"unit": "mystery", "front": 90, "wide": 40.0, "shift": [0, -9]},
	"bank": {"unit": "bank", "front": 90, "wide": 35.0, "shift": [0, 0]},
	"electronics_store": {"unit": "electronics", "front": 90, "wide": 35.0, "shift": [0, 5]},
	"bakery_cafe": {"unit": "bakery", "front": 90, "wide": 36.0, "shift": [0, 10]},
	"furniture_store": {"unit": "furniture", "front": 0, "wide": 38.0, "shift": [7, 0]},
	"sports_store": {"unit": "sports", "front": 0, "wide": 29.0, "box": [88.5, 226.8, 103.6, 254.8], "shift": [1, 0]},
	"hospital": {"unit": "hospital", "front": 0, "wide": 37.0},
	"school": {"unit": "school", "front": 0, "wide": 60.0, "shift": [0, -22]},
	"warehouse": {"unit": "warehouse", "front": 0, "wide": 42.0, "shift": [-1, 0]},
	"control_tower": {"unit": "airport", "front": 0, "wide": 19.0, "box": [-78.0, 241.0, -62.0, 257.5], "side": -27.0, "shift": [1, 0]},
	"airport": {"unit": "airport", "front": 0, "wide": 46.0, "box": [-114.0, 232.0, -78.8, 257.0], "shift": [-3, 0]},
	"farm_barn": {"unit": "barn", "front": 180, "wide": 40.0, "box": [58.0, 75.0, 90.5, 87.0]},
	"chapel": {"unit": "chapel", "front": 0, "wide": 31.0},
}
## Smaller things on the map: a node of the town, the way it is seen from, its width in metres and,
## where needed, its own spot (animals wander), a second node, and its place name.
const THINGS := [
	["RelocatedSites/Playground/Playground equipment", 0, 34.0, [], "", "playground"],
	["RelocatedSites/Gazebo", 0, 13.0, [], "Map facades/GAZEBO"],
	["WashingtonStatue", 90, 8.0],
	["PublicGarden/Monument fountain", 0, 12.0],
	["PublicGarden/Monument fountain2", 0, 12.0],
	["Swan boat", 60, 13.0],
	["Vehicles/Turboprop", 0, 24.0],
	["ParkZoo/Elephant", 90, 10.0, [-60.5, 112.0]],
	["ParkZoo/Lion", 90, 7.5, [-71.0, 118.5]],
	["ParkZoo/Giraffe", 270, 8.0, [-95.5, 88.0]],
	["ParkZoo/Zebra", 90, 6.5, [-86.5, 95.0]],
	["ParkZoo/Tiger", 90, 7.5, [-65.0, 91.5]],
	["ParkZoo/Panda", 0, 7.0, [-91.0, 114.0]],
	["ParkZoo/Horse", 90, 8.0, [49.5, 97.0]],
	["ParkZoo/Cow", 90, 8.0, [61.0, 102.0]],
	["ParkZoo/Pig", 270, 6.5, [72.0, 101.0]],
	["ParkZoo/Sheep", 90, 7.0, [83.0, 99.0]],
]
## Trees: one drawn for every node with one of these names.
const TREES := ["Trees/Tree_", "LandscapeTree", "OutdoorDressing/LandscapeTree", "PublicGarden/Garden grove tree", "PublicGarden/Garden specimen tree", "PublicGarden/Weeping willow"]

## Ground masks: name -> [how the town's meshes begin, softness in pixels].
const GROUND := {
	"beach": [["Island beaches", "Natural town terrain"], 7],
	"land": [["Natural town terrain"], 7],
	"park": [["Central Park meadow"], 5],
	"walk": [["Loop road sidewalks", "Curving neighborhood road"], 5],
	"road": [["Curving neighborhood road"], 4],
	"yard": [["Hospital parking", "School parking", "East delivery parking", "Police parking", "Airport parking", "Sports parking", "Restaurant parking", "Pizza and Burger parking", "Furniture parking", "Electronics parking", "Clothing parking", "Bank parking", "Bakery parking", "Warehouse parking", "Home garage drive", "Driveway", "*entrance connection"], 9],
	"path": [["PublicGarden/*walk", "PublicGarden/*connection", "PublicGarden/*entrance", "PublicGarden/*promenade", "PublicGarden/*access", "PublicGarden/Garden walks"], 3],
	"plaza": [["Statue plaza", "ParkZoo/ZooZones/Zoo path", "ParkZoo/ZooZones/Zoo cross path", "ParkZoo/ZooZones/Zoo plaza", "ParkZoo/Visitor walk"], 3],
	"water": [["PublicGarden/Public Garden lagoon", "RelocatedSites/Home/Swimming pool"], 6],
	"isle": [["PublicGarden/Lagoon island"], 3],
	"runway": [["Airport runway", "Airport taxiway", "Airport apron"], 4],
	"marks": [["Runway center marking", "Taxiway center marking", "Reference crossing"], 1],
	"wood": [["South pier", "West pier", "East pier", "PublicGarden/Swan boat landing"], 2],
	"bridge": [["PublicGarden/Bridge"], 2],
	"zoo": [["ParkZoo/ANIMALES SALVAJES lawn", "ParkZoo/LA GRANJA lawn"], 4],
	"sand": [["RelocatedSites/Playground/Playground equipment/Playground safety surface"], 4],
	"flowers": [["PublicGarden/Entrance tapered flower bed", "PublicGarden/Monument border bed", "Flower bed"], 2],
}

## The masks' order in the ground shader ("_wide" = the same mask, much softer).
const MASKS := ["beach", "beach_wide", "land", "park", "walk", "road", "yard", "path", "water", "water_wide", "isle", "runway", "marks", "wood", "zoo", "plaza", "sand", "flowers", "bridge"]

var main: Node
var town: Node3D
## The picture's frame in town metres: x low..high (east..west), z low..high (south..north).
var low := Vector2.ZERO
var high := Vector2.ZERO
var pixels := Vector2i.ZERO
## Every drawn mesh of the town: [node, path below the town, box in town metres].
var meshes: Array = []
## Pictures to put on the ground: {image, at (pixels), anchor, z}.
var stickers: Array = []
## Place name -> its picture on the map [left, top, width, height], 0 to 1.
var picture_rects := {}

func _initialize() -> void:
	run.call_deferred()

func settle(frames: int) -> void:
	for i in range(frames):
		await process_frame

func town2(town: Node3D, world: Vector3) -> Array:
	var p := town.to_local(world)
	return [snappedf(p.x, 0.1), snappedf(p.z, 0.1)]

## A town point (x, z) in the big drawing's pixels (north up, west left).
func at_pixel(x: float, z: float) -> Vector2:
	return Vector2((high.x - x) / (high.x - low.x), (high.y - z) / (high.y - low.y)) * Vector2(pixels * OVER)

func town_box(node: GeometryInstance3D) -> AABB:
	return town.global_transform.affine_inverse() * (node.global_transform * node.get_aabb())

func collect() -> void:
	for node in town.find_children("*", "GeometryInstance3D", true, false):
		if node is MeshInstance3D or node is MultiMeshInstance3D or node is CSGShape3D or node is Label3D:
			meshes.append([node, str(town.get_path_to(node)), town_box(node), node.is_visible_in_tree() and str(node.name) != "Far stand-in"])
			node.layers = 0

## Draws right now, also when the window is covered.
func draw_now() -> void:
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)

func camera_view(size: Vector2i, see_through: bool) -> Camera3D:
	var view := SubViewport.new()
	view.size = size
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_8X
	view.transparent_bg = see_through
	root.add_child(view)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.cull_mask = LAYER
	camera.near = 1.0
	camera.far = 900.0
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color.BLACK
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("fff6ea")
	air.ambient_light_energy = 0.95
	camera.environment = air
	view.add_child(camera)
	camera.current = true
	return camera

func picture_of(camera: Camera3D) -> Image:
	await settle(2)
	draw_now()
	return camera.get_viewport().get_texture().get_image()

# --- The ground -----------------------------------------------------------------------------------

func is_ground(path: String, starts: Array) -> bool:
	if path.contains("edging"):
		return false
	for start: String in starts:
		if start.contains("*"):
			var parts := start.split("*")
			var top := path.get_slice("/", 0) if parts[0] == "" else parts[0] + path.trim_prefix(parts[0]).get_slice("/", 0)
			if path.begins_with(parts[0]) and top.rstrip("0123456789").ends_with(parts[1]):
				return true
		elif path.begins_with(start):
			return true
	return false

## The masks of GROUND as images: the meshes in white on black from straight above, softened.
func ground_masks() -> Dictionary:
	var size := pixels * OVER
	size.y = roundi(size.y / TILT)
	var camera := camera_view(size, false)
	var scale := town.global_basis.get_scale().x
	camera.size = (high.y - low.y) * scale
	var east := (town.global_basis * Vector3(-1, 0, 0)).normalized()
	var north := (town.global_basis * Vector3(0, 0, 1)).normalized()
	var middle := (low + high) * 0.5
	camera.global_transform = Transform3D(Basis(east, north, Vector3.UP), town.to_global(Vector3(middle.x, 0, middle.y)) + Vector3.UP * 400.0)
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	var masks := {}
	for key: String in GROUND:
		var shown: Array = []
		for entry in meshes:
			if is_ground(entry[1], GROUND[key][0]):
				var node: GeometryInstance3D = entry[0]
				shown.append([node, node.visible, node.material_override])
				node.visible = true
				node.layers = LAYER
				node.material_override = white
		if shown.is_empty():
			push_error("no ground meshes for " + key)
		var image: Image = await picture_of(camera)
		image.convert(Image.FORMAT_RF)
		for old in shown:
			old[0].visible = old[1]
			old[0].layers = 0
			old[0].material_override = old[2]
		masks[key] = soft(image, GROUND[key][1])
		if key in ["beach", "water"]:
			masks[key + "_wide"] = soft(image, 60 if key == "beach" else 36)
	camera.get_viewport().queue_free()
	return masks

## `image` with its edges blurred over about `radius` pixels of the finished picture.
func soft(image: Image, radius: int) -> Image:
	var out := image.duplicate() as Image
	var small := Vector2i(Vector2(pixels) / maxf(radius * 0.5, 0.5))
	while out.get_width() > small.x * 2:
		out.resize(maxi(out.get_width() / 2, small.x), maxi(out.get_height() / 2, small.y), Image.INTERPOLATE_BILINEAR)
	out.resize(small.x, small.y, Image.INTERPOLATE_BILINEAR)
	out.resize(pixels.x, pixels.y, Image.INTERPOLATE_CUBIC)
	return out

# --- The little pictures --------------------------------------------------------------------------

## Photographs `nodes` from `side` degrees (0 = from the south, 90 = from the east) into a sticker
## `wide` town metres across, standing on its own spot plus `shift`.
func add_sticker(camera: Camera3D, nodes: Array, side: float, wide: float, shift := Vector2.ZERO, name := "") -> void:
	if nodes.is_empty():
		push_error("nothing to draw for " + name)
		return
	var box: AABB = nodes[0][2]
	for entry in nodes:
		entry[0].layers = LAYER
		entry[0].visible = true
		box = box.merge(entry[2])
	var turn := deg_to_rad(side)
	var from := Vector3(-sin(turn) * cos(deg_to_rad(PITCH)), sin(deg_to_rad(PITCH)), -cos(turn) * cos(deg_to_rad(PITCH)))
	var middle := box.get_center()
	camera.look_at_from_position(town.to_global(middle + from * 200.0), town.to_global(middle), Vector3.UP)
	var reach := Vector2.ZERO
	for i in 8:
		var p := camera.to_local(town.to_global(box.get_endpoint(i)))
		reach = reach.max(Vector2(absf(p.x), absf(p.y)))
	camera.size = maxf(reach.x, reach.y) * 2.04
	var image: Image = await picture_of(camera)
	for entry in nodes:
		entry[0].layers = 0
	var foot := camera.unproject_position(town.to_global(Vector3(middle.x, 0.0, middle.z)))
	var used := image.get_used_rect()
	if used.size.x < 4:
		push_error("empty picture for " + name)
		return
	image = image.get_region(used)
	foot -= Vector2(used.position)
	keep_whole(image)
	var target := wide / (high.x - low.x) * pixels.x * OVER
	var ratio := target / used.size.x
	image.resize(roundi(target), maxi(1, roundi(used.size.y * ratio)), Image.INTERPOLATE_LANCZOS)
	var spot := at_pixel(middle.x + shift.x, middle.z + shift.y)
	stickers.append({"image": image, "at": spot - foot * ratio, "foot": spot.y, "small": wide < 16.0, "name": name})
	if name != "":
		var whole := Vector2(pixels * OVER)
		var corner: Vector2 = (spot - foot * ratio) / whole
		picture_rects[name] = [snappedf(corner.x, 0.0001), snappedf(corner.y, 0.0001), snappedf(image.get_width() / whole.x, 0.0001), snappedf(image.get_height() / whole.y, 0.0001)]

## Clears loose bits (a lamp, a piece of fence) that do not touch the building's picture.
func keep_whole(image: Image) -> void:
	var step := 4
	var wide := ceili(image.get_width() / float(step))
	var tall := ceili(image.get_height() / float(step))
	var group := PackedInt32Array()
	group.resize(wide * tall)
	var sizes := [0]
	for start in wide * tall:
		if group[start] != 0 or not _filled(image, start % wide, start / wide, step):
			continue
		sizes.append(0)
		var id := sizes.size() - 1
		var todo := [start]
		group[start] = id
		while not todo.is_empty():
			var cell: int = todo.pop_back()
			sizes[id] += 1
			var x := cell % wide
			var y := cell / wide
			for next in [Vector2i(x + 1, y), Vector2i(x - 1, y), Vector2i(x, y + 1), Vector2i(x, y - 1)]:
				if next.x < 0 or next.y < 0 or next.x >= wide or next.y >= tall:
					continue
				var other: int = next.y * wide + next.x
				if group[other] == 0 and _filled(image, next.x, next.y, step):
					group[other] = id
					todo.append(other)
	var biggest: int = sizes.max()
	for cell in wide * tall:
		if sizes[group[cell]] < biggest * 0.12:
			image.fill_rect(Rect2i((cell % wide) * step, (cell / wide) * step, step, step), Color(0, 0, 0, 0))

func _filled(image: Image, x: int, y: int, step: int) -> bool:
	for dy in step:
		for dx in step:
			var at := Vector2i(x * step + dx, y * step + dy)
			if at.x < image.get_width() and at.y < image.get_height() and image.get_pixelv(at).a > 0.3:
				return true
	return false

const NOT_BUILDING := ["Vehicles/", "People/", "Trees/", "LandscapeTree", "OutdoorDressing/", "Streetlight", "Parking", "Bus stop", "Traffic light", "Cloud puff", "StampCoins", "PublicGarden/", "ParkZoo/", "Barn/Fence", "Wild gate", "Northern sky"]

func building_nodes(area: Array) -> Array:
	var found: Array = []
	var room := AABB(Vector3(area[0], -20.0, area[1]), Vector3(area[2] - area[0], 80.0, area[3] - area[1]))
	for entry in meshes:
		var box: AABB = entry[2]
		if not entry[3] or not room.intersects(box):
			continue
		# Not the floor plates, lawns and car parks.
		if box.end.y < 0.45 or (maxf(box.size.x, box.size.z) > 90.0 and not entry[1].begins_with("StaticRenderBatches")):
			continue
		if NOT_BUILDING.any(func(start: String) -> bool: return entry[1].begins_with(start)):
			continue
		if room.encloses(box):
			found.append(entry)
		else:
			var cut: GeometryInstance3D = null
			if entry[0] is MeshInstance3D and entry[0].mesh != null:
				cut = cut_mesh(entry[0], room)
			elif entry[0] is MultiMeshInstance3D and entry[0].multimesh != null:
				cut = cut_copies(entry[0], room)
			if cut != null:
				found.append([cut, entry[1], town_box(cut), true])
	return found

## A copy of `source` with only its triangles inside `room` (town metres): merged pieces run on
## into the building next door. Freed with the run.
func cut_mesh(source: MeshInstance3D, room: AABB) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	var to_town := town.global_transform.affine_inverse() * source.global_transform
	for surface in source.mesh.get_surface_count():
		var arrays: Array = source.mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var order := PackedInt32Array(range(points.size()))
		if arrays[Mesh.ARRAY_INDEX] != null:
			order = arrays[Mesh.ARRAY_INDEX]
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var kept := 0
		for i in range(0, order.size() - 2, 3):
			if not room.has_point(to_town * ((points[order[i]] + points[order[i + 1]] + points[order[i + 2]]) / 3.0)):
				continue
			kept += 1
			for index in [order[i], order[i + 1], order[i + 2]]:
				if arrays[Mesh.ARRAY_NORMAL] != null:
					tool.set_normal(arrays[Mesh.ARRAY_NORMAL][index])
				if arrays[Mesh.ARRAY_COLOR] != null:
					tool.set_color(arrays[Mesh.ARRAY_COLOR][index])
				if arrays[Mesh.ARRAY_TEX_UV] != null:
					tool.set_uv(arrays[Mesh.ARRAY_TEX_UV][index])
				tool.add_vertex(points[index])
		if kept == 0:
			continue
		tool.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, source.get_active_material(surface))
	if mesh.get_surface_count() == 0:
		return null
	var copy := MeshInstance3D.new()
	copy.mesh = mesh
	copy.material_override = source.material_override
	copy.layers = 0
	town.add_child(copy)
	copy.global_transform = source.global_transform
	return copy

## A copy of `source` with only its instances whose middle is inside `room` (town metres).
func cut_copies(source: MultiMeshInstance3D, room: AABB) -> MultiMeshInstance3D:
	var all := source.multimesh
	if all.mesh == null:
		return null
	var to_town := town.global_transform.affine_inverse() * source.global_transform
	var kept: Array = []
	for i in all.instance_count:
		if room.has_point(to_town * all.get_instance_transform(i) * all.mesh.get_aabb().get_center()):
			kept.append(i)
	if kept.is_empty():
		return null
	var some := MultiMesh.new()
	some.transform_format = all.transform_format
	some.use_colors = all.use_colors
	some.use_custom_data = all.use_custom_data
	some.mesh = all.mesh
	some.instance_count = kept.size()
	for i in kept.size():
		some.set_instance_transform(i, all.get_instance_transform(kept[i]))
		if all.use_colors:
			some.set_instance_color(i, all.get_instance_color(kept[i]))
		if all.use_custom_data:
			some.set_instance_custom_data(i, all.get_instance_custom_data(kept[i]))
	var copy := MultiMeshInstance3D.new()
	copy.multimesh = some
	copy.material_override = source.material_override
	copy.layers = 0
	town.add_child(copy)
	copy.global_transform = source.global_transform
	return copy

## The meshes of one thing: also those the town draws in a merged piece (hidden themselves).
func nodes_below(path: String) -> Array:
	return meshes.filter(func(entry: Array) -> bool: return not str(entry[0].name) in ["Far stand-in", "Baked shell", "Baked pieces"] and entry[2].end.y > 0.3 and (entry[1] == path or entry[1].begins_with(path + "/")))

func photograph() -> void:
	for light in root.find_children("*", "Light3D", true, false):
		(light as Light3D).visible = false
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("fff3dc")
	sun.light_energy = 1.25
	sun.light_cull_mask = LAYER
	root.add_child(sun)
	var camera := camera_view(Vector2i(1024, 1024), true)
	# The light always comes from above the viewer's left shoulder.
	sun.reparent(camera)
	sun.transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(-42), deg_to_rad(-34), 0)), Vector3.ZERO)
	var boxes: Dictionary = preload("res://scripts/world/nearby_units.gd").data().get("boxes", {})
	for name: String in PICTURES:
		var p: Dictionary = PICTURES[name]
		var front := float(p.front)
		# A little to the side: fronts to the left or right turn towards the viewer.
		var side: float = front + p.get("side", -SIDE if front == 90.0 else SIDE)
		var shift: Array = p.get("shift", [0, 0])
		await add_sticker(camera, building_nodes(p.get("box", boxes[p.unit][0])), side, float(p.wide), Vector2(shift[0], shift[1]), name)
	for thing: Array in THINGS:
		var nodes := nodes_below(thing[0]) + (nodes_below(thing[4]) if thing.size() > 4 and thing[4] != "" else [])
		if nodes.is_empty():
			push_error("nothing there: " + thing[0])
			continue
		var centre: Vector3 = nodes.reduce(func(box: AABB, entry: Array) -> AABB: return box.merge(entry[2]), nodes[0][2]).get_center()
		var shift := Vector2.ZERO if thing.size() < 4 or thing[3].is_empty() else Vector2(thing[3][0] - centre.x, thing[3][1] - centre.z)
		await add_sticker(camera, nodes, float(thing[1]) + 20.0, thing[2], shift, thing[5] if thing.size() > 5 else "")
	camera.get_viewport().queue_free()

# --- Putting it together --------------------------------------------------------------------------

func compose(masks: Dictionary) -> Image:
	var size := pixels * OVER
	var view := SubViewport.new()
	view.size = size
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var ground := ColorRect.new()
	ground.size = size
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://tools/town_map_ground.gdshader")
	var sheet := Texture2DArray.new()
	sheet.create_from_images(MASKS.map(func(key: String) -> Image: return masks[key]))
	paint.set_shader_parameter("masks", sheet)
	ground.material = paint
	view.add_child(ground)
	view.add_child(waves(size, masks["beach_wide"]))
	for tree in trees(masks["beach"]):
		# Not in front of a building.
		var crown := Rect2(tree.at - Vector2(20, 45), Vector2(40, 45))
		if not stickers.any(func(s: Dictionary) -> bool: return s.name != "" and Rect2(s.at, s.image.get_size()).grow(-10.0).intersects(crown)):
			stickers.append(tree)
	stickers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.foot < b.foot)
	for s: Dictionary in stickers:
		if s.has("tree"):
			view.add_child(tree_picture(s.at, s.tree, masks["land"] if s.palm else null))
			continue
		var rim := 3.0 if s.small else 5.5
		var edge := ceili(rim * 3.0)
		var image: Image = s.image
		image.convert(Image.FORMAT_RGBA8)
		var padded := Image.create(image.get_width() + edge * 2, image.get_height() + edge * 2, false, Image.FORMAT_RGBA8)
		padded.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i(edge, edge))
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = ImageTexture.create_from_image(padded)
		sprite.position = s.at - Vector2(edge, edge)
		var look := ShaderMaterial.new()
		look.shader = preload("res://tools/town_map_sticker.gdshader")
		look.set_shader_parameter("rim", rim)
		look.set_shader_parameter("line", 1.0 if s.small else 1.6)
		sprite.material = look
		view.add_child(sprite)
	await settle(1)
	draw_now()
	var image := view.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.resize(pixels.x, pixels.y, Image.INTERPOLATE_LANCZOS)
	return image

## A tree for each real one that stands on land.
func trees(ground: Image) -> Array:
	var found: Array = []
	for start: String in TREES:
		var slash := start.rfind("/")
		var home: Node = town if slash < 0 else town.get_node_or_null(start.left(slash))
		if home == null:
			continue
		for node in home.get_children():
			if node is Node3D and str(node.name).begins_with(start.substr(slash + 1)):
				var p := town.to_local((node as Node3D).global_position)
				var at := at_pixel(p.x, p.z)
				if ground.get_pixelv(Vector2i((at / float(OVER)).clamp(Vector2.ZERO, Vector2(pixels - Vector2i.ONE)))).r < 0.5:
					continue
				found.append({"name": "", "palm": not start.contains("/Garden"), "tree": hash(str(node.name)) % 12 if start.contains("Garden") else hash(str(node.name)) % 9, "at": at, "foot": at.y})
	return found

## One round tree (a palm on the beach); `kind` picks its size and colour.
func tree_picture(at: Vector2, kind: int, land: Image) -> Node2D:
	var node := Node2D.new()
	node.position = at
	var size := 17.0 + (kind % 3) * 3.5
	var leaf := Color("7fc05a")
	if kind % 4 == 1:
		leaf = Color("94cf62")
	elif kind % 4 == 2:
		leaf = Color("66b06a")
	if kind == 9:
		leaf = Color("f5a35c")
	elif kind == 10:
		leaf = Color("f4a6bd")
	var spot := (at / float(OVER)).clamp(Vector2.ZERO, Vector2(pixels - Vector2i.ONE))
	var palm := land != null and land.get_pixelv(Vector2i(spot)).r < 0.6
	node.draw.connect(func() -> void:
		node.draw_set_transform(Vector2(size * 0.2, 0), 0.0, Vector2(1.0, 0.45))
		node.draw_circle(Vector2.ZERO, size * 0.95, Color(0.1, 0.3, 0.2, 0.16), true, -1.0, true)
		node.draw_set_transform(Vector2.ZERO)
		node.draw_line(Vector2.ZERO, Vector2(0, -size * 1.1), Color("a9764a"), size * 0.3, true)
		var top := Vector2(0, -size * 1.5)
		if palm:
			for i in 6:
				var way := Vector2.from_angle(-PI * 0.5 + (i - 2.5) * 0.72)
				node.draw_line(top, top + way * size * 1.1 + Vector2(0, size * 0.25), leaf if i % 2 else leaf.darkened(0.1), size * 0.4, true)
			return
		var puffs := [Vector2(-0.55, 0.25), Vector2(0.55, 0.25), Vector2(0, -0.3)]
		for p: Vector2 in puffs:
			node.draw_circle(top + p * size, size * 0.78, leaf.darkened(0.22), true, -1.0, true)
		for p: Vector2 in puffs:
			node.draw_circle(top + p * size + Vector2(0, -2), size * 0.7, leaf, true, -1.0, true)
		node.draw_circle(top + Vector2(-0.25, -0.45) * size, size * 0.34, leaf.lightened(0.28), true, -1.0, true))
	return node

## A few small waves on the open sea, always the same ones.
func waves(size: Vector2i, shore: Image) -> Node2D:
	var node := Node2D.new()
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var spots: Array = []
	for i in 4000:
		var at := Vector2(random.randf(), random.randf())
		var clear := true
		for d in [Vector2.ZERO, Vector2(0.02, 0), Vector2(-0.02, 0)]:
			var q: Vector2 = (at + d).clamp(Vector2.ZERO, Vector2(0.999, 0.999)) * Vector2(shore.get_size())
			clear = clear and shore.get_pixelv(Vector2i(q)).r < 0.07
		if not clear or at.x < 0.025 or at.x > 0.975 or at.y < 0.03 or at.y > 0.97:
			continue
		at *= Vector2(size)
		if spots.all(func(other: Vector2) -> bool: return other.distance_to(at) > size.x * 0.06):
			spots.append(at)
	node.draw.connect(func() -> void:
		for at: Vector2 in spots:
			var line := PackedVector2Array()
			for i in 25:
				var t := i / 24.0
				line.append(at + Vector2((t - 0.5) * 60.0, -absf(sin(t * TAU)) * 9.0))
			node.draw_polyline(line, Color(1, 1, 1, 0.75), 5.0, true))
	return node

func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("bake_town_map.gd renders: run it with a window (no --headless)")
		quit(1)
		return
	# No waiting for the screen: a covered window gets hardly any frames on macOS.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await settle(10)
	town = main.apartment
	if not town.get_meta("reference_west_positive_x", false):
		push_error("town is not +X west: the map frame below assumes it")
	main.player.visible = false
	main.player.set_physics_process(false)
	main.hud.hide()
	main.day_night.pause()
	main.day_night.set_time(12 * 60)
	# Where things are, before the photographs change what is drawn.
	var found := places_and_games()
	# Everything drawn whatever its distance (this run only; nothing is saved).
	for node in town.find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).visibility_range_end = 0.0
	for node in town.find_children("*", "Node3D", true, false):
		(node as Node3D).visibility_parent = NodePath()
	for roof in town.find_children("Home roof*", "Node3D", true, false):
		(roof as Node3D).visible = true
	collect()
	var shallows := town.get_node("Coastal shallows") as MeshInstance3D
	var sea := town_box(shallows)
	low = Vector2(sea.position.x, sea.position.z) - Vector2(MARGIN, MARGIN)
	high = Vector2(sea.end.x, sea.end.z) + Vector2(MARGIN, MARGIN)
	pixels = Vector2i(PIXELS, roundi(PIXELS * (high.y - low.y) / (high.x - low.x) * TILT))
	var masks: Dictionary = await ground_masks()
	await photograph()
	var image: Image = await compose(masks)
	image.save_png(ProjectSettings.globalize_path(IMAGE))
	var data := {
		"_comment": "Written by tools/bake_town_map.gd (do not edit by hand). frame: the picture assets/maps/town_map.png covers town x from west (left edge) to east and z from north (top edge) to south; places: each building's standing point outside its entrance (at) and its door, in town coordinates (Main's Apartment frame, +X west / +Z north); games: where each minigame's NPC (or box) stands; pictures: each building's little picture on the map (left, top, width, height, 0 to 1). Used by scripts/ui/town_map_panel.gd and guide_arrow.gd.",
		"frame": {"west": snappedf(high.x, 0.1), "east": snappedf(low.x, 0.1), "north": snappedf(high.y, 0.1), "south": snappedf(low.y, 0.1), "pixels": [pixels.x, pixels.y]},
		"places": found.places,
		"games": found.games,
		"pictures": picture_rects,
	}
	var file := FileAccess.open(DATA, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t") + "\n")
	file.close()
	print("TOWN MAP %dx%d px, %d places, %d games, %d pictures" % [pixels.x, pixels.y, found.places.size(), found.games.size(), stickers.size()])
	quit(0)

func places_and_games() -> Dictionary:
	# Places and games.
	var places := []
	for entry in PLACES:
		var e: Array = main.ENTRANCES[entry[1]]
		var site := ModularTown.building(town, e[0], e[1], e[2])
		if site == null:
			push_error("no building for " + str(entry[1]))
			continue
		places.append({"name": entry[0], "unit": e[0], "at": town2(town, site.to_global(e[3])), "door": town2(town, site.to_global(e[4]))})
	var games := {}
	var board = Board.shared()
	for id in board.activities.keys():
		var session: Object = board.session(id)
		var node: Node3D = null
		if session != null:
			var host = session.get("host")
			if host != null and host.get("npc") is Node3D:
				node = host.npc
		if node == null and str(id) == "electrical_box":
			# The first box (outside the home's garage); the game opens the nearest one.
			var found := main.get_tree().get_nodes_in_group(preload("res://scripts/world/electrical_box.gd").GROUP)
			if not found.is_empty():
				node = found[0]
		if node == null and str(id) == "radar_patrol":
			var e: Array = main.ENTRANCES["tower"]
			var site := ModularTown.building(town, e[0], e[1], e[2])
			if site != null:
				games[id] = town2(town, site.to_global(e[4]))
			continue
		if node == null:
			push_error("no place found for game " + str(id))
			continue
		games[id] = town2(town, node.global_position)
	return {"places": places, "games": games}
