extends RefCounted
## Pizza and Burger own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps
## for the burger unit (scenes/town/burger.scn; split from restaurants on 14 Dec 2026, its earlier
## steps are in scripts/buildings/restaurants.gd).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- burger
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["exterior_base", "diner_finish"]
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
