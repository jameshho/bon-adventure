extends RefCounted
## Pizza and Burger own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps
## for the burger unit (scenes/town/burger.scn; split from restaurants on 14 Dec 2026, its earlier
## steps are in scripts/buildings/restaurants.gd).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- burger
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["exterior_base"]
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
