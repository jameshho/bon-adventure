extends RefCounted
## Electronics store own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## electronics unit (scenes/town/electronics.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- electronics
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["coplanar_gaps", "coplanar_gaps_2", "glass_windows", "shop_row_style", "clay_makeover", "bigger_products", "palette_snap", "exterior_pass", "exterior_sides", "facade_cleanup", "cinema_wall", "calm_front", "soft_roof"]

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "electronics")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "electronics", 2)


## Window glass as the shared window component (12 Nov 2026, docs/guides/WINDOWS.md).
func glass_windows(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/glass_windows.gd").migrate(town, "electronics")


## Game palette and shop row (user, 18 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md "Game palette and
## shop row"): the storefront recoloured by role from scripts/core/game_palette.gd, accent "sky".
func shop_row_style(town: Node3D, game) -> void:
	var ShopRow := preload("res://scripts/buildings/shop_row.gd")
	print("shop_row electronics: ", ShopRow.restyle(town, game, "electronics"))


## Clay makeover (user, 18 Nov 2026: the store "needs a huge makeover"; design approved in chat;
## docs/guides/TOWN_DESIGN_BRIEF.md "Electronics store makeover — 18 November 2026"): the room
## rebuilt in the game palette with clay-like products, lit screens, six world signs, no prices,
## a plush clerk and a spot kept for a clerk minigame (scripts/buildings/electronics_makeover.gd).
func clay_makeover(town: Node3D, game) -> void:
	preload("res://scripts/buildings/electronics_makeover.gd").new().build(town, game)


## Small products 20% bigger and the small appliances as words (user, 23 Nov 2026: "make all the
## small items/products 20% bigger", keep the design; the rice cookers, toasters and blenders were
## not words): scripts/buildings/electronics_makeover.gd bigger(). Record:
## docs/guides/TOWN_DESIGN_BRIEF.md "Electronics store makeover", 23 Nov 2026 addendum.
func bigger_products(town: Node3D, _game) -> void:
	print("electronics bigger_products: ", preload("res://scripts/buildings/electronics_makeover.gd").new().bigger(town))


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "electronics")

## One base and one roof edge (exterior pass, 15 Dec 2026; BUILDING_DESIGN_BLUEPRINT.md
## "Exterior pass", docs/evidence/exterior-shops-20261215). The storefront keeps its stone base;
## the shared stone plinth (Palette.STONE, top PLINTH_TOP) now runs on along the side and rear
## walls, and the flat roof's edge gets the shared trim coping, open where the sign panel stands.
## The hidden, unused old facade label goes.
func exterior_pass(town: Node3D, game) -> void:
	var trim := preload("res://scripts/buildings/exterior_trim.gd")
	var store: Node3D = town.get_node("Buildings/ElectronicsStore")
	trim.plinth(game, store, [
		[125.22, 131.10, 140.84, 131.16],   # south wall
		[125.22, 142.84, 140.84, 142.90],   # north wall
		[140.78, 131.16, 140.84, 142.84],   # rear wall
	])
	trim.coping(game, store, [
		[124.97, 130.95, 125.22, 133.44],   # front, beside the sign panel
		[124.97, 140.56, 125.22, 143.05],
		[140.77, 130.95, 141.02, 143.05],   # rear
		[125.22, 130.95, 140.77, 131.20],   # south
		[125.22, 142.80, 140.77, 143.05],   # north
	], 5.50)
	var old := store.get_node_or_null("Sign_ELECTRONICS_STORE")
	if old != null and not old.visible:
		old.free()
	print("electronics exterior_pass: plinth 3, coping 5 pieces; hidden old label removed: %s" % (old != null))


## Side and rear walls get some detail (sides pass, 15 Dec 2026; docs/evidence/exterior-sides-20261215,
## scripts/buildings/exterior_sides.gd): the blank back gets a closed service door with a lamp, a meter
## box, a bin store, two high windows and corner downpipes (the sides already have windows).
## Blind windows only, so nothing opens into the building; every piece is written into the merged shell (no new nodes or draws).
func exterior_sides(town: Node3D, game) -> void:
	var Sides := preload("res://scripts/buildings/exterior_sides.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var store: Node3D = town.get_node("Buildings/ElectronicsStore")
	var sides = Sides.new(town, game, [store], store)
	sides.wall("x", 140.78, 1)   # rear
	sides.door(140.3, Palette.accent("sky", 2))
	sides.lamp(140.3, 2.85)
	sides.meter(138.7)
	sides.bins(135.4, 137.4, Palette.accent("meadow", 2))
	for z in [133.4, 136.4]:
		sides.window(z, 3.75, 1.6, 0.8, "sky")
	sides.downpipe(131.55, 5.1)
	sides.downpipe(142.45, 5.1)
	print("electronics exterior_sides: ", sides.commit())


## Shop front clean-up (user, 16 Dec 2026; docs/evidence/cleanup-shops-20261216/NOTES.md): the
## second shop window becomes a copy of the first (it was a teal quad in the facade's shell, so the
## two windows differed in colour). The door fills its opening (4.19), so no transom is needed.
func facade_cleanup(town: Node3D, _game) -> void:
	var fix := preload("res://scripts/buildings/facade_cleanup.gd")
	print("electronics facade_cleanup: ", fix.match_glazing(town, "Map facades/ELECTRONICS", "Shop window glazing/Glass"))

## A home-cinema wall, a kitchen corner for the appliances, fluted islands (23 Dec 2026: electronics_studio.gd).
func cinema_wall(town: Node3D, game) -> void:
	preload("res://scripts/buildings/electronics_studio.gd").new().build(town, game)

## A friendlier outside: tinted walls, awnings, display windows, an entrance roof (24 Dec 2026,
## scripts/buildings/shop_fronts.gd).
func calm_front(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/shop_fronts.gd").new().electronics(town)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "electronics")
