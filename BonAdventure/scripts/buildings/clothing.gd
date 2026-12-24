extends RefCounted
## Clothing store own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## clothing unit (scenes/town/clothing.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- clothing
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["coplanar_gaps", "coplanar_gaps_2", "glass_windows", "shop_row_style", "palette_snap", "exterior_pass", "exterior_sides", "facade_cleanup", "calm_ceiling", "boutique", "calm_front", "soft_roof"]

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "clothing")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "clothing", 2)


## Window glass as the shared window component (12 Nov 2026, docs/guides/WINDOWS.md).
func glass_windows(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/glass_windows.gd").migrate(town, "clothing")


## Game palette and shop row (user, 18 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md "Game palette and
## shop row"): the storefront recoloured by role from scripts/core/game_palette.gd, accent "rose".
func shop_row_style(town: Node3D, game) -> void:
	var ShopRow := preload("res://scripts/buildings/shop_row.gd")
	print("shop_row clothing: ", ShopRow.restyle(town, game, "clothing"))


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "clothing")

## One base and one roof edge (exterior pass, 15 Dec 2026; BUILDING_DESIGN_BLUEPRINT.md
## "Exterior pass", docs/evidence/exterior-shops-20261215). The storefront keeps its stone base;
## the shared stone plinth (Palette.STONE, top PLINTH_TOP) now runs on along the side and rear
## walls, and the flat roof's edge gets the shared trim coping (the crown stands in front of it).
## The hidden, unused old facade label goes.
func exterior_pass(town: Node3D, game) -> void:
	var trim := preload("res://scripts/buildings/exterior_trim.gd")
	var store: Node3D = town.get_node("Buildings/ClothingStore")
	trim.plinth(game, store, [
		[-144.74, 158.25, -129.32, 158.31],   # south wall
		[-144.74, 169.69, -129.32, 169.75],   # north wall
		[-144.74, 158.31, -144.68, 169.69],   # rear wall
	])
	trim.coping(game, store, [
		[-129.33, 158.10, -129.08, 169.90],   # front, behind the crown
		[-144.93, 158.10, -144.68, 169.90],   # rear
		[-144.68, 158.10, -129.33, 158.35],   # south
		[-144.68, 169.65, -129.33, 169.90],   # north
	], 5.45)
	var old := store.get_node_or_null("Sign_CLOTHING_STORE")
	if old != null and not old.visible:
		old.free()
	print("clothing exterior_pass: plinth 3, coping 4 pieces; hidden old label removed: %s" % (old != null))


## Side and rear walls get some detail (sides pass, 15 Dec 2026; docs/evidence/exterior-sides-20261215,
## scripts/buildings/exterior_sides.gd): the blank back gets a closed service door with a lamp, a meter
## box, a bin store, two high windows and corner downpipes (the sides already have windows).
## Blind windows only, so nothing opens into the building; every piece is written into the merged shell (no new nodes or draws).
func exterior_sides(town: Node3D, game) -> void:
	var Sides := preload("res://scripts/buildings/exterior_sides.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var store: Node3D = town.get_node("Buildings/ClothingStore")
	var sides = Sides.new(town, game, [store], store)
	sides.wall("x", -144.68, -1)   # rear
	sides.door(160.7, Palette.accent("rose", 2))
	sides.lamp(160.7, 2.85)
	sides.meter(162.3)
	sides.bins(163.6, 165.6, Palette.accent("meadow", 2))
	for z in [164.6, 167.6]:
		sides.window(z, 3.75, 1.6, 0.8, "rose")
	sides.downpipe(158.7, 5.05)
	sides.downpipe(169.3, 5.05)
	print("clothing exterior_sides: ", sides.commit())


## Shop front clean-up (user, 16 Dec 2026; docs/evidence/cleanup-shops-20261216/NOTES.md): the
## open strip between the loading door (3.17 high) and the front header (4.14) is filled with wall and a
## rose shop-front transom, and the second shop window becomes a copy of the first (it was a teal quad
## in the facade's shell; the closed outside's repaint 3a8f9e -> 738fa1 had hidden that only outside).
func facade_cleanup(town: Node3D, game) -> void:
	var fix := preload("res://scripts/buildings/facade_cleanup.gd")
	var store: Node3D = town.get_node("Buildings/ClothingStore")
	print("clothing facade_cleanup: ", fix.match_glazing(town, "Map facades/CLOTHING", "Shop window glazing/Glass"))
	print("clothing facade_cleanup: ", fix.door_transom(town, game, store, store.get_node("FrontHeader"),
			[162.2, 165.8], [-129.49, -129.30], 3.17, 4.14, Vector2(1, 0), "rose"))

## The same cream ceiling and wood as the other shops (user, 23 Dec 2026: scripts/buildings/soft_seats.gd).
func calm_ceiling(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_seats.gd").new(town).clothing()

## A boutique round velvet-curtained fitting rooms (23 Dec 2026: clothing_boutique.gd).
func boutique(town: Node3D, game) -> void:
	preload("res://scripts/buildings/clothing_boutique.gd").new().build(town, game)

## A friendlier outside: tinted walls, awnings, display windows, an entrance roof (24 Dec 2026,
## scripts/buildings/shop_fronts.gd).
func calm_front(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/shop_fronts.gd").new().clothing(town)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "clothing")
