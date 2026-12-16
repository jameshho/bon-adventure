extends RefCounted
## Taquería own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## taqueria unit (scenes/town/taqueria.scn; split from restaurants on 14 Dec 2026, its earlier
## steps are in scripts/buildings/restaurants.gd).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- taqueria
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["outside_walls", "facade_cleanup"]
const Trim := preload("res://scripts/buildings/exterior_trim.gd")

## The side and rear walls take the town's single outside style (15 Dec 2026;
## BUILDING_DESIGN_BLUEPRINT.md "Exterior pass", docs/guides/TOWN_DESIGN_BRIEF.md "Restaurant, barn
## and airport finish", docs/evidence/interiors-restaurants-barn-airport-20261215/). The taquería
## was in none of the exterior groups, so its base and roof edge come first: the shared stone
## plinth on the two sides and the rear, the cream coping on the flat roof's edge there (the front
## keeps its gable). Then, from scripts/buildings/room_finish.gd: windows on the sides, two small
## high windows, a closed service door (scenes/props/door.tscn, never opens) and a lamp at the
## rear, vents and downpipes. The inside already met the bar and is not touched.
func outside_walls(town: Node3D, game) -> void:
	var Finish := preload("res://scripts/buildings/room_finish.gd")
	var site: Node3D = town.get_node("TaqueriaSite")
	var shop: Node3D = site.get_node("Cafe")
	Trim.plinth(game, shop, [
		[-67.68, 25.81, -67.62, 42.1],    # east wall
		[-54.38, 25.81, -54.32, 42.1],    # west wall
		[-67.62, 25.81, -54.38, 25.87],   # rear wall
	])
	Trim.coping(game, shop, [
		[-67.85, 25.65, -67.55, 42.3],    # east
		[-54.45, 25.65, -54.15, 42.3],    # west
		[-67.55, 25.65, -54.45, 25.95],   # rear
	], 5.24)
	var out := Finish.new(town, game, site, "Outside finish")
	var s := Vector2(0, -1)
	var to_west := Vector2(1, 0)    # +X is west
	var to_east := Vector2(-1, 0)
	for z in [31.0, 37.0]:
		out.window("Side window", Vector3(-67.62, 2.6, z), to_east, Vector2(1.3, 1.3), 1)
		out.window("Side window", Vector3(-54.38, 2.6, z), to_west, Vector2(1.3, 1.3), 1)
	out.vent(Vector3(-67.62, 3.3, 27.6), to_east)
	out.vent(Vector3(-54.38, 3.3, 27.6), to_west)
	for x in [-62.6, -65.4]:
		out.window("Rear window", Vector3(x, 3.5, 25.87), s, Vector2(1.4, .8), 1)
	out.service_door("Service door", Vector3(-58.0, .04, 25.87), s, Vector2(1.1, 2.3), Color("c0582f"))
	out.wall_lamp(Vector3(-58.0, 2.95, 25.87), s)
	out.vent(Vector3(-55.5, 3.4, 25.87), s, Vector2(.9, .5))
	for x in [-67.2, -54.8]:
		out.downpipe(Vector3(x, 0, 25.87), s, 5.0)
	print("TAQUERIA ", out.report())


## Shop front clean-up (user, 16 Dec 2026; docs/evidence/cleanup-shops-20261216/NOTES.md): the
## open strip between the loading door (2.9 high) and the door header (3.6) is filled with wall and a
## cream shop-front transom, and the right-hand window becomes a copy of the left one (it was a teal
## quad in the facade's shell, so the two windows differed in colour).
func facade_cleanup(town: Node3D, game) -> void:
	var fix := preload("res://scripts/buildings/facade_cleanup.gd")
	var cafe: Node3D = town.get_node("TaqueriaSite/Cafe")
	print("taqueria facade_cleanup: ", fix.match_glazing(town, "Map facades/TAQUERÍA", "Blue glazing/Glass"))
	print("taqueria facade_cleanup: ", fix.door_transom(town, game, cafe, cafe.get_node("DoorHeader"),
			[-62.7, -59.3], [41.88, 42.13], 2.9, 3.6, Vector2(0, 1), ""))
