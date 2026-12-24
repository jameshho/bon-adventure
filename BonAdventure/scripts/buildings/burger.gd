extends RefCounted
## Pizza and Burger own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps
## for the burger unit (scenes/town/burger.scn; split from restaurants on 14 Dec 2026, its earlier
## steps are in scripts/buildings/restaurants.gd).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- burger
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["exterior_base", "diner_finish", "far_dining", "seaside_parking", "soft_chairs", "soft_diner", "soft_roof"]
const Trim := preload("res://scripts/buildings/exterior_trim.gd")

## One base and one roof edge (exterior pass, 15 Dec 2026; BUILDING_DESIGN_BLUEPRINT.md
## "Exterior pass", docs/evidence/exterior-leisure-20261215). The red kick band under the front
## (0.4 high, across the door too) and the green sill rail under the windows go; the shared stone
## plinth (Palette.STONE, top Trim.PLINTH_TOP) runs round every wall, open at the front and back
## doors, and the window frames stand on it. The flat red roof gets the shared trim coping on its
## edge (it had none); the coping caps the front fascia's top.
func exterior_base(town: Node3D, game) -> void:
	var site: Node3D = town.get_node("BurgerSite")
	var shop: Node3D = site.get_node("Burger")
	var parts := [site, town.get_node("Map facades/PIZZA AND BURGER")]
	var front := AABB(Vector3(-101.2, -0.05, 41.98), Vector3(30.4, 0.5, 0.4))
	var band := Trim.edit_shell(town, parts, Color("b8463a"), front, "remove")
	var rail := Trim.edit_shell(town, parts, Color("1f5a4a"), AABB(Vector3(-101.2, 0.45, 41.98), Vector3(30.4, 0.25, 0.25)), "remove")
	var frames := Trim.edit_shell(town, parts, Color("1f5a4a"), AABB(Vector3(-101.2, 0.45, 41.98), Vector3(30.4, 2.6, 0.25)), "set_y", [0.45, 0.55, Trim.PLINTH_TOP])
	Trim.plinth(game, shop, [
		[-101.06, 42.0, -90.7, 42.3],     # front, west of the door
		[-87.3, 42.0, -70.94, 42.3],      # front, east of the door
		[-71.0, 23.94, -70.94, 42.0],     # west wall
		[-85.0, 23.94, -70.94, 24.0],     # kitchen rear wall
		[-85.06, 23.94, -85.0, 24.65],    # kitchen east wall, beside the back door
		[-85.06, 25.95, -85.0, 32.0],
		[-101.06, 31.94, -85.0, 32.0],    # dining room rear wall
		[-101.06, 32.0, -101.0, 42.0],    # east wall
	])
	Trim.coping(game, shop, [
		[-101.3, 42.05, -70.7, 42.45],    # front, over the fascia
		[-101.3, 31.7, -101.05, 42.05],   # east
		[-101.05, 31.7, -85.3, 31.95],    # dining room rear
		[-85.3, 23.7, -85.05, 31.95],     # kitchen east
		[-85.05, 23.7, -70.7, 23.95],     # kitchen rear
		[-70.95, 23.95, -70.7, 42.05],    # west
	], 4.64)
	print("burger exterior_base: red band %d, sill rail %d triangles removed, %d frame triangles set on the plinth" % [band, rail, frames])

## The diner finished inside and its blank outside walls dressed (15 Dec 2026;
## docs/guides/TOWN_DESIGN_BRIEF.md "Restaurant, barn and airport finish",
## docs/evidence/interiors-restaurants-barn-airport-20261215/; pieces from
## scripts/buildings/room_finish.gd, town coordinates). Decoration only: tables, words, the
## counter, the order game spots and the walk lines are as they were.
## - Dining room (floor .10, ceiling 4.3): a red wainscot with a cream row and a chrome rail on
##   the two solid walls, pictures of the food (no lettering), a clock, a red ceiling lamp over
##   each table.
## - Kitchen: white wall tiles with a red row, a plate shelf, a utensil rail, two ceiling lamps
##   and a window over the sink (one pane on each face of the rear wall).
## - Outside: wall lamps on the patio wall and by the back door, vents and downpipes on the alley
##   and rear walls.
## - The fixed `Back door` slab (docs/guides/DOORS.md) becomes two closed shared doors
##   (scenes/props/door.tscn, never open), one on each face of the kitchen's patio wall.
func diner_finish(town: Node3D, game) -> void:
	var Finish := preload("res://scripts/buildings/room_finish.gd")
	var Doors := preload("res://scripts/buildings/shared_doors.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var site: Node3D = town.get_node("BurgerSite")
	var shop: Node3D = site.get_node("Burger")
	var kit := Finish.new(town, game, site, "Diner finish")
	var red := Color("c62f24")
	var cream := Color("f4ead6")
	var chrome := Color("c9d1d6")
	var white := Color("f7f4ee")
	var n := Vector2(0, 1)
	var s := Vector2(0, -1)
	var to_west := Vector2(1, 0)    # +X is west
	var to_east := Vector2(-1, 0)
	# Dining room: the west wall (x -71.25) and the rear wall east of the counter (z 32.25).
	kit.band("Diner wall band", Vector3(-71.25, .1, 33.0), Vector3(-71.25, .1, 41.78), to_east, 1.0, red, cream, chrome)
	kit.band("Diner wall band", Vector3(-100.78, .1, 32.25), Vector3(-85.0, .1, 32.25), n, 1.0, red, cream, chrome)
	var z := 35.0
	for kind in ["pizza", "burger", "soda"]:
		kit.picture(kind, Vector3(-71.25, 2.35, z), to_east, Vector2(1.5, 1.2), red)
		z += 2.5
	kit.clock(Vector3(-71.25, 3.65, 37.5), to_east, red, .7)
	kit.picture("soda", Vector3(-98.6, 2.75, 32.25), n, Vector2(1.2, 1.5), red)
	kit.picture("pizza", Vector3(-88.9, 2.75, 32.25), n, Vector2(1.5, 1.2), red)
	for at in [Vector2(-73.6, 39.6), Vector2(-77.4, 39.6), Vector2(-81.2, 39.6), Vector2(-73.6, 36.4), Vector2(-77.4, 36.4), Vector2(-81.2, 36.4),
			Vector2(-92.6, 39.0), Vector2(-95.9, 39.0), Vector2(-92.6, 35.6), Vector2(-95.9, 35.6)]:
		kit.pendant(Vector3(at.x, 4.305, at.y), 1.15, red, .7)
	# Kitchen (x -84.75..-71.25, z 24.25..32, ceiling 4.4).
	kit.band("Kitchen wall tiles", Vector3(-84.75, .08, 24.25), Vector3(-71.25, .08, 24.25), n, 1.3, white, red, chrome, .5)
	kit.band("Kitchen wall tiles", Vector3(-71.25, .08, 24.25), Vector3(-71.25, .08, 32.0), to_east, 1.3, white, red, chrome, .5)
	kit.band("Kitchen wall tiles", Vector3(-84.75, .08, 26.0), Vector3(-84.75, .08, 32.0), to_west, 1.3, white, red, chrome, .5)
	kit.wall_shelf("plates", Vector3(-71.25, 2.05, 27.6), to_east, 2.4, Palette.WOOD)
	kit.utensil_rail(Vector3(-81.0, 2.1, 24.25), n, 1.8)
	kit.window("Kitchen sink window inside", Vector3(-73.8, 2.3, 24.25), n, Vector2(1.2, 1.0), 1, "", false)
	for x in [-81.0, -75.0]:
		kit.pendant(Vector3(x, 4.4, 28.9), .95, white, .7)
	print("PIZZA AND BURGER ", kit.report())

	var out := Finish.new(town, game, site, "Outside finish")
	# Alley wall (x -71, faces west).
	for wz in [27.0, 30.2]:
		out.vent(Vector3(-71.0, 3.2, wz), to_west)
	out.wall_lamp(Vector3(-71.0, 3.0, 37.0), to_west)
	for wz in [24.5, 41.5]:
		out.downpipe(Vector3(-71.0, 0, wz), to_west, 4.5)
	# Kitchen rear wall (z 24, faces south).
	out.window("Kitchen sink window", Vector3(-73.8, 2.3, 24.0), s, Vector2(1.2, 1.0), 1)
	for x in [-83.3, -77.4]:
		out.vent(Vector3(x, 3.4, 24.0), s, Vector2(.9, .5))
	out.wall_lamp(Vector3(-80.3, 3.0, 24.0), s)
	out.downpipe(Vector3(-84.5, 0, 24.0), s, 4.5)
	# Patio: the dining room's rear wall (z 32) and the kitchen's east wall (x -85) with the back door.
	for x in [-90.0, -96.0]:
		out.wall_lamp(Vector3(x, 3.0, 32.0), s)
	out.wall_lamp(Vector3(-85.0, 3.0, 25.3), to_east)
	var gone: int = Doors.remove(game, shop, ["Back door", "Back door window", "Back door handle"])
	var green := Color("2f7a52")
	out.service_door("Back door", Vector3(-85.0, .08, 25.3), to_east, Vector2(1.1, 2.4), green)
	out.service_door("Back door inside", Vector3(-84.75, .08, 25.3), to_west, Vector2(1.1, 2.4), green)
	print("PIZZA AND BURGER %s; old back door parts removed: %d" % [out.report(), gone])

## The dining room seen from afar (16 Dec 2026, docs/evidence/cleanup-pizza-hospital-20261216/).
## The glass front shows the room, but its tables, chairs and booths are word props, each its own
## draw, which render_culling.gd hides beyond 31.5 m (mid props, MID_PROP_RANGE * RANGE_SHARE), so
## the room looked empty from the street. Drawing them further would cost about 5 draws a table
## (50+ in all) as far as the shell range; opaque glass would hide the room up close too. Instead
## one copy of their shapes, vertex-coloured in one mesh ("Far dining": one draw, no shadow), is
## drawn from where the real props hide (visibility_range_begin) out to the unit's far stand-in.
## Each piece is drawn 2 % smaller about its own middle, so where a real prop is still showing
## (one kept because it faces outdoors) the real one covers it instead of flickering. Meta
## keep_own_draw keeps it out of the runtime batches; its range start keeps it out of the shell
## bake (tools/shell_bake.gd) and the runtime trim. Nothing in the room changes.
const FAR_DINING_WORDS := ["table", "chair", "bench"]
const FAR_DINING_SHRINK := 0.98

func far_dining(town: Node3D, _game) -> void:
	var RenderCulling := preload("res://scripts/world/render_culling.gd")
	var shop: Node3D = town.get_node("BurgerSite/Burger")
	var old := shop.get_node_or_null("Far dining")
	if old != null:
		shop.remove_child(old)
		old.free()
	var to_shop := Trim._to_town(town, shop).affine_inverse()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	var pieces := 0
	for holder_name in ["Dining room", "Booths"]:
		for prop in shop.get_node(holder_name).find_children("*", "Node3D", true, false):
			if not String(prop.get_meta("word_key", "")) in FAR_DINING_WORDS:
				continue
			for child in prop.get_children():
				var shape := child as MeshInstance3D
				if shape == null or not String(shape.name) in ["Model", "Seat"] or shape.mesh == null:
					continue
				var mesh: Mesh = shape.mesh
				var place: Transform3D = to_shop * Trim._to_town(town, shape)
				var middle: Vector3 = place * shape.get_aabb().get_center()
				for s in mesh.get_surface_count():
					var arrays: Array = RenderCulling.surface_arrays(mesh, s)
					if arrays.is_empty():
						continue
					var material: Material = shape.get_surface_override_material(s)
					if material == null:
						material = shape.material_override if shape.material_override != null else mesh.surface_get_material(s)
					var tint := Color(0.7, 0.7, 0.7)
					var own_colours := false
					if material is BaseMaterial3D:
						tint = (material as BaseMaterial3D).albedo_color
						own_colours = (material as BaseMaterial3D).vertex_color_use_as_albedo
					var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					var faces = arrays[Mesh.ARRAY_NORMAL]
					var painted = arrays[Mesh.ARRAY_COLOR]
					var order = arrays[Mesh.ARRAY_INDEX]
					var start := vertices.size()
					for i in points.size():
						vertices.append(middle + (place * points[i] - middle) * FAR_DINING_SHRINK)
						normals.append((place.basis * faces[i]).normalized() if faces != null else Vector3.UP)
						var colour: Color = tint
						if own_colours and painted != null:
							colour = tint * (painted as PackedColorArray)[i]
						colour.a = 1.0
						colours.append(colour)
					if order == null or (order as PackedInt32Array).is_empty():
						for i in points.size():
							indices.append(start + i)
					else:
						for i in order:
							indices.append(start + i)
				pieces += 1
	var merged := []
	merged.resize(Mesh.ARRAY_MAX)
	merged[Mesh.ARRAY_VERTEX] = vertices
	merged[Mesh.ARRAY_NORMAL] = normals
	merged[Mesh.ARRAY_COLOR] = colours
	merged[Mesh.ARRAY_INDEX] = indices
	var far_mesh := ArrayMesh.new()
	far_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, merged)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = 0.85
	far_mesh.surface_set_material(0, finish)
	var far := MeshInstance3D.new()
	far.name = "Far dining"
	far.mesh = far_mesh
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	far.visibility_range_begin = RenderCulling.MID_PROP_RANGE * RenderCulling.RANGE_SHARE
	far.set_meta("keep_own_draw", true)
	shop.add_child(far)
	far.owner = town
	print("BURGER far_dining: %d pieces, %d triangles in one far mesh from %.1f m" % [pieces, indices.size() / 3, far.visibility_range_begin])


## The one car park that belongs to a building instead of the base still had its own plain grey, so the
## Seaside ground (base.gd seaside_ground) missed it: it takes the road paint of the car park next door
## (23 Dec 2026).
func seaside_parking(town: Node3D, _game) -> void:
	var like := town.get_node("Restaurant parking").find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var lot := town.get_node("BurgerSite/Pizza and Burger parking").find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	assert(like.material_override is ShaderMaterial, "seaside_parking: no road paint next door")
	lot.material_override = like.material_override
	print("BURGER seaside_parking: ", like.material_override.get_shader_parameter("base_color"))

## One family of soft furniture in every room (user, 23 Dec 2026: scripts/buildings/soft_seats.gd).
func soft_chairs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_seats.gd").new(town).burger()

## The diner redrawn in cream, coral and mint (user, 23 Dec 2026: scripts/buildings/burger_room.gd).
func soft_diner(town: Node3D, game) -> void:
	preload("res://scripts/buildings/burger_room.gd").new().build(town, game)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "burger")
