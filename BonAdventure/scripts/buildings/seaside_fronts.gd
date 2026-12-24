extends RefCounted
## Friendlier hospital, airport and bank fronts (user, 22 Dec 2026), used once by each building's step
## `seaside_front`: each gets its own wall colour from the Seaside village palette, a clearer sign and
## a proper entrance roof. Walls are repainted inside the merged meshes (seaside.gd) and the new pieces
## are plain meshes that the bake merges into the front, so nothing extra is drawn. Doors, picking,
## old solids and positions stay. Town coordinates; the hospital and the airport face -Z, the bank -X.
const Palette := preload("res://scripts/core/game_palette.gd")
const Seaside := preload("res://scripts/buildings/seaside.gd")
const Solids := preload("res://scripts/buildings/roof_solids.gd")

var kit = preload("res://scripts/world/soft_kit.gd").new()
var holder: Node3D

func hex(colour: Color) -> String:
	return colour.to_html(false)

func start(town: Node3D, facade: String) -> Node3D:
	var front: Node3D = town.get_node(facade)
	holder = Node3D.new()
	holder.name = "Seaside entrance"
	front.add_child(holder)
	holder.global_transform = town.global_transform
	kit.begin()
	return front

func finish(title: String) -> void:
	var view := MeshInstance3D.new()
	view.name = title
	view.mesh = kit.finish(title)
	holder.add_child(view)
	var tris := 0
	for s in view.mesh.get_surface_count():
		tris += (view.mesh as ArrayMesh).surface_get_array_index_len(s) / 3
	print("seaside_fronts: %s, %d triangles" % [title, tris])

## The roof can be stood on. Only this may be solid in front of a facade (above head height, name
## "RoofSolid": docs/evidence/town-checks/check_map_facades.gd), so the columns are not.
func roof_solid(low: Vector3, size: Vector3) -> void:
	Solids.add_box(holder, "Entrance roof", holder.global_transform * AABB(low, size)).name = "RoofSolid"

## Accepts a wall face when none of its corners lies in one of `rooms` (inside the wall's outer face).
func outside(rooms: Array) -> Callable:
	return func(corners: PackedVector3Array) -> bool:
		for p in corners:
			for room: Rect2 in rooms:
				if room.has_point(Vector2(p.x, p.z)):
					return false
		return true

## Accepts a piece that lies wholly in `box`.
func within(box: AABB) -> Callable:
	return func(corners: PackedVector3Array) -> bool:
		for p in corners:
			if not box.has_point(p):
				return false
		return true

func paint(town: Node3D, path: String, rules: Dictionary, where := Callable()) -> void:
	var n := Seaside.paint_merged(town, town.get_node(path), rules, where, ["shell", "area"])
	print("seaside_fronts: %s, %d corners painted" % [path, n])
	assert(n > 0, "seaside_fronts: nothing painted under %s" % path)

func column(at: Vector3, height: float, foot: Color) -> void:
	kit.cyl(at + Vector3(0, height * .5, 0), Vector3(.34, height, .34), hex(Palette.WHITEWASH), kit.MATTE, Vector3.ZERO, 10)
	kit.soft_box(at + Vector3(0, .26, 0), Vector3(.52, .52, .52), hex(foot), kit.MATTE, Vector3.ZERO, .4)
	kit.soft_box(at + Vector3(0, height - .1, 0), Vector3(.5, .2, .5), hex(Palette.WHITEWASH), kit.MATTE, Vector3.ZERO, .4)

func hospital(town: Node3D) -> void:
	var front := start(town, "Map facades/HOSPITAL")
	paint(town, "Buildings/Hospital", {"edf0e8": Palette.MINT_WALL, "dce6df": Palette.MINT_WALL, "d6e2df": Palette.MINT_WALL, "e8ede6": Palette.WHITEWASH, "478e91": Palette.CORAL_LIGHT})
	paint(town, "Map facades/HOSPITAL", {"c9b79c": Palette.WHITEWASH})
	paint(town, "Map facades/HOSPITAL", {"5b6670": Palette.CORAL}, within(AABB(Vector3(60, 4.0, 220), Vector3(10, 2, 1.5))))
	# A deep rounded roof with a striped valance over the old flat canopy, on white columns round its posts.
	var middle := Vector3(65, 3.78, 219.55)
	kit.soft_box(middle, Vector3(6.6, .42, 2.7), hex(Palette.CORAL), kit.MATTE, Vector3.ZERO, .45)
	kit.bx(middle + Vector3(0, -.26, 0), Vector3(6.3, .1, 2.45), hex(Palette.WHITEWASH))
	for k in 11:
		var tint: Color = Palette.CORAL if k % 2 == 0 else Palette.WHITEWASH
		kit.soft_box(Vector3(65 - 3.0 + k * .6, 3.42, 218.32), Vector3(.58, .34, .07), hex(tint), kit.MATTE, Vector3.ZERO, .5)
	for x in [62.65, 67.35]:
		column(Vector3(x, 0, 219.55), 3.5, Palette.CORAL_LIGHT)
	finish("Hospital entrance roof")
	roof_solid(Vector3(61.7, 3.6, 218.2), Vector3(6.6, .39, 2.6))
	var entry: Label3D = front.get_node("Facade lettering2")
	entry.global_position = town.to_global(Vector3(65, 3.8, 218.18))
	entry.pixel_size = .0062
	entry.modulate = Palette.WHITEWASH
	(front.get_node("Facade lettering") as Label3D).modulate = Palette.WHITEWASH

func airport(town: Node3D) -> void:
	var front := start(town, "Map facades/AIRPORT")
	var terminal := outside([Rect2(-112.88, 236.08, 33.76, 17.84)])
	paint(town, "Map facades/AIRPORT", {"f2e6cf": Palette.COBALT_DEEP, "3a8f9e": Palette.WHITEWASH}, within(AABB(Vector3(-104, 5.1, 233.9), Vector3(16, 1.9, 1.4))))
	paint(town, "Map facades/AIRPORT", {"f2e6cf": Palette.SKY_WALL, "3f7c9d": Palette.COBALT})
	paint(town, "Airport", {"f2e6cf": Palette.SKY_WALL, "f6e7cc": Palette.SKY_WALL, "c9b79c": Palette.WHITEWASH, "2a6aa8": Palette.COBALT}, terminal)
	paint(town, "Airport", {"a9a898": Palette.SKY_WALL}, within(AABB(Vector3(-79.0, -1, 240.5), Vector3(16, 40, 17))))
	var shaft := Seaside.paint_pieces(town.get_node("Airport/ControlTower"), {"d3cfbd": Palette.SKY_WALL})
	assert(shaft >= 4, "seaside_fronts: %d tower walls" % shaft)
	(front.get_node("Facade lettering") as Label3D).modulate = Palette.WHITEWASH
	# A striped half-barrel roof over the door, standing out beyond the long canopy (y 4.05..4.35).
	var low_x := -99.4
	var width := 6.8
	var depth := 4.4
	var middle := Vector3(low_x + width * .5, 4.35, 233.5)
	var rise := .8
	var radius := (width * width * .25 + rise * rise) / (2.0 * rise)
	var half := asin(width * .5 / radius)
	var bands := 9
	for k in bands:
		var a := -half + 2.0 * half * (k + .5) / bands
		var at := middle + Vector3(sin(a) * radius, cos(a) * radius - (radius - rise), 0)
		var tint: Color = Palette.COBALT if k % 2 == 0 else Palette.WHITEWASH
		kit.bx(at, Vector3(2.0 * radius * tan(half / bands) + .02, .14, depth), hex(tint), kit.MATTE, Vector3(0, 0, -a))
	for x in [low_x + .3, low_x + width - .3]:
		kit.bx(Vector3(x, 4.25, 233.5), Vector3(.3, .26, depth), hex(Palette.WHITEWASH))
		column(Vector3(x, 0, 231.75), 4.15, Palette.COBALT)
	kit.bx(Vector3(middle.x, 4.25, 231.5), Vector3(width, .26, .2), hex(Palette.WHITEWASH))
	finish("Airport entrance roof")
	roof_solid(Vector3(low_x + 1.0, 4.3, 231.3), Vector3(width - 2.0, .85, depth))

## The arched roof hid the airport's name from the car park (23 Dec 2026): the arch is flatter now, and the
## one odd teal window has the colour of the other panes.
func airport_sign_clear(town: Node3D) -> void:
	const EAVE := 4.31
	var front: Node3D = town.get_node("Map facades/AIRPORT")
	var n := Seaside.move_merged(town, front, AABB(Vector3(-99.6, EAVE, 231.1), Vector3(7.2, 1.2, 4.7)),
			func(at: Vector3) -> Vector3: return Vector3(at.x, EAVE + (at.y - EAVE) * .3, at.z), ["shell", "room"])
	assert(n > 0, "airport_sign_clear: no roof found")
	paint(town, "Map facades/AIRPORT", {"3a8f9e": Color(.45, .56, .63)})
	holder = front.get_node("Seaside entrance")
	var old := holder.get_node("RoofSolid")
	holder.remove_child(old)
	old.free()
	roof_solid(Vector3(-98.4, 4.2, 231.3), Vector3(4.8, .38, 4.4))
	print("seaside_fronts: airport arch lowered, %d corners" % n)

func bank(town: Node3D) -> void:
	var front := start(town, "Map facades/BANK")
	var walls := outside([Rect2(126.5, 101.98, 23.3, 12.04)])
	paint(town, "RelocatedSites/Bank", {"c9b79c": Palette.BUTTER_WALL, "f2e6cf": Palette.BUTTER_WALL, "829a8f": Palette.TERRACOTTA_LIGHT, "33454d": Palette.COBALT_DEEP}, walls)
	paint(town, "Map facades/BANK", {"f2e6cf": Palette.BUTTER_WALL, "5b6670": Palette.COBALT_DEEP, "c9b79c": Palette.WHITEWASH})
	var roofs := Seaside.paint_pieces(town.get_node("RelocatedSites/Bank"), {"b4ae8f": Palette.TERRACOTTA_LIGHT})
	print("seaside_fronts: %d bank roof pieces" % roofs)
	# The side and back walls are single boxes seen from both sides: a thin skin colours the outside only.
	for skin in [[Vector3(134.0, 2.9, 114.13), Vector3(15.2, 5.8, .02)], [Vector3(134.0, 2.9, 101.88), Vector3(15.2, 5.8, .02)],
			[Vector3(145.8, 2.0, 114.13), Vector3(8.4, 4.0, .02)], [Vector3(145.8, 2.0, 101.88), Vector3(8.4, 4.0, .02)],
			[Vector3(150.01, 2.0, 108.0), Vector3(.02, 4.0, 12.25)]]:
		kit.bx(skin[0], skin[1], hex(Palette.BUTTER_WALL))
	(front.get_node("Facade lettering") as Label3D).modulate = Palette.WHITEWASH
	# A tiled lean-to roof below the sign, on two white columns beside the entry path.
	var wall_y := 4.5
	var edge_y := 3.95
	var reach := 2.3
	var length := 5.6
	var tilt := atan2(wall_y - edge_y, reach)
	var slope := Vector2(reach, wall_y - edge_y).length()
	var middle := Vector3(126.0 - reach * .5, (wall_y + edge_y) * .5, 108)
	kit.bx(middle, Vector3(slope, .12, length), hex(Palette.TERRACOTTA), kit.MATTE, Vector3(0, 0, tilt))
	var rows := 14
	for k in rows:
		kit.cyl(middle + Vector3(-sin(tilt) * .07, cos(tilt) * .07, -length * .5 + length * (k + .5) / rows), Vector3(.24, slope + .06, .2), hex(Palette.TERRACOTTA_LIGHT), kit.MATTE, Vector3(0, 0, tilt - PI / 2), 6)
	var post_x := 126.0 - reach + .35
	kit.bx(Vector3(post_x, 3.78, 108), Vector3(.24, .26, length - .2), hex(Palette.WHITEWASH))
	for z in [108 - length * .5 + .35, 108 + length * .5 - .35]:
		kit.bx(Vector3(126.0 - reach * .5, 3.78, z), Vector3(reach, .22, .2), hex(Palette.WHITEWASH))
		column(Vector3(post_x, 0, z), 3.7, Palette.COBALT)
	finish("Bank entrance roof")
	roof_solid(Vector3(126.0 - reach, 3.7, 108 - length * .5), Vector3(reach, .65, length))
