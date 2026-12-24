extends RefCounted
## Bakery / Café own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## bakery unit (scenes/town/bakery.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- bakery
## Never rename or remove a baked step (add a new one that undoes it).
## Record: docs/guides/TOWN_DESIGN_BRIEF.md "Supermarket product art — 8 November 2026" (reuse).
const STEPS := ["shop_products", "coplanar_gaps", "coplanar_gaps_2", "glass_windows", "shop_row_style", "table_meals", "palette_snap", "exterior_pass", "exterior_sides", "facade_cleanup", "chair_seats", "counter_collision", "counter_collision_2", "soft_chairs", "soft_cafe", "soft_roof"]
const Products = preload("res://scripts/buildings/supermarket_products.gd")
const INTERIOR := "Buildings/BakeryCafe/Interior"
## Plain bottles in the drinks fridge by colour, and the three drink words, as product models.
const DRINKS := {"f5f5f2": ["milk", 0], "f29a4b": ["juice", 0], "9fd17a": ["juice", 1], "f7d36b": ["soda", 1], "f2a2ae": ["soda", 0]}
const WORD_DRINKS := {"milk": ["milk", 0], "juice": ["juice", 1], "water": ["water bottle", 0]}

## The supermarket's product models (supermarket_products.gd) reused in the café (8 Nov 2026):
## the 20 plain cylinder drinks in the fridge (interior x 5.15..5.95, z 10.1) become milk,
## juice, soda and water bottles, and the three ball loaves on the bread rack's bottom shelf
## (x 3.47..4.31, shelf top y .40) become loaves. Only meshes change: every node, word root,
## pick area and position is kept (the shared vocabulary prefabs are not touched).
func shop_products(town: Node3D, _game) -> void:
	var interior: Node3D = town.get_node(INTERIOR)
	var products := Products.new()
	var drinks := 0
	var loaves := 0
	for holder in interior.get_children():
		if not holder is Node3D:
			continue
		for child in holder.get_children():
			var mesh := child as MeshInstance3D
			if mesh == null or not mesh.material_override is BaseMaterial3D:
				continue
			var tint := (mesh.material_override as BaseMaterial3D).albedo_color.to_html(false)
			var at: Vector3 = (holder as Node3D).transform * mesh.position
			if mesh.mesh is CylinderMesh and absf(at.x - 5.55) < .5 and absf(at.z - 10.1) < .1 \
					and is_equal_approx((mesh.mesh as CylinderMesh).height, .22):
				var spec = WORD_DRINKS.get(str(holder.get_meta("word_key", "")), DRINKS.get(tint))
				if spec == null:
					continue
				mesh.mesh = products.model(spec[0], spec[1])
				mesh.material_override = null
				mesh.position.y -= .11
				drinks += 1
			elif mesh.mesh is SphereMesh and tint == "c98a45" and absf(at.x - 3.89) < .5 \
					and absf(at.z - 10.56) < .1 and absf(at.y - .5) < .05:
				mesh.mesh = products.model("bread", loaves % 3)
				mesh.material_override = null
				mesh.basis = Basis(Vector3.UP, PI / 2).scaled(Vector3.ONE * 2.2)
				mesh.position.y -= at.y - .40
				loaves += 1
	print("BAKERY shop_products: %d drinks, %d loaves" % [drinks, loaves])

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "bakery")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "bakery", 2)


## Window glass as the shared window component (12 Nov 2026, docs/guides/WINDOWS.md).
func glass_windows(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/glass_windows.gd").migrate(town, "bakery")


## Game palette and shop row (user, 18 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md "Game palette and
## shop row"): the storefront recoloured by role from scripts/core/game_palette.gd, accent "coral".
func shop_row_style(town: Node3D, game) -> void:
	var ShopRow := preload("res://scripts/buildings/shop_row.gd")
	print("shop_row bakery: ", ShopRow.restyle(town, game, "bakery"))


## Table meals (user, 23 Nov 2026: the food on the café tables should look more appealing, game
## style): the five meal words on the tables (breakfast, lunch, dinner, food, coffee; vocabulary
## prefab instances drawn from plain plates and balls, with pick boxes larger than the table) become
## clay-style meals from scripts/buildings/cafe_meals.gd. Same node names, word keys and table
## positions; each root now holds one merged model and a pick area fitted to it. The shared
## vocabulary prefabs are not touched.
const MEALS := {"Everyday_Breakfast": "breakfast", "Everyday_Lunch": "lunch", "Everyday_Dinner": "dinner",
	"Everyday_Food": "food", "Everyday_Coffee": "coffee"}
const TABLE_TOP := .815

func table_meals(town: Node3D, _game) -> void:
	var cafe: Node3D = town.get_node("Buildings/BakeryCafe")
	var art = preload("res://scripts/buildings/cafe_meals.gd").new()
	var items = preload("res://scripts/buildings/sports.gd").new()
	var done := 0
	for title in MEALS:
		var old := cafe.get_node(title) as Node3D
		var word: String = MEALS[title]
		assert(str(old.get_meta("word_key", "")) == word)
		var at := Vector3(old.position.x, TABLE_TOP, old.position.z)
		var index := old.get_index()
		cafe.remove_child(old)
		old.free()
		var root: Node3D = items.item(title, word, art.meal(word), at, 0.0, cafe)
		cafe.move_child(root, index)
		done += 1
	print("BAKERY table_meals: %d meals redrawn" % done)


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "bakery")

## One base, one roof edge, one sign (exterior pass, 15 Dec 2026; BUILDING_DESIGN_BLUEPRINT.md
## "Exterior pass", docs/evidence/exterior-shops-20261215). The stone base (0.60 high) is raised to
## the shared plinth top (PLINTH_TOP) and gets its missing run along the rear wall; the flat roof's
## edge gets the shared trim coping (the front pieces beside the crown reach down to the wall top,
## as the slab stops behind the facade). The facade sign board becomes the accent-deep band with
## trim letters, like the rest of the shop row. The hidden, unused old facade label goes.
func exterior_pass(town: Node3D, game) -> void:
	var trim := preload("res://scripts/buildings/exterior_trim.gd")
	var cafe: Node3D = town.get_node("Buildings/BakeryCafe")
	var facade: Node3D = town.get_node("Map facades/BAKERY _ CAFE")
	var parts := [cafe, facade, town.get_node("RelocatedSites/Bakery")]
	var deep := Color("b8463a")
	var base := trim.edit_shell(town, parts, trim.Palette.STONE, AABB(Vector3(125.5, -0.05, 158.8), Vector3(22.7, 0.7, 14.4)), "set_y", [0.55, 0.61, trim.PLINTH_TOP])
	trim.plinth(game, cafe, [[148.09, 158.85, 148.15, 173.15]])   # rear wall
	trim.coping(game, cafe, [
		[126.00, 158.81, 148.19, 159.06],   # south
		[126.00, 172.94, 148.19, 173.19],   # north
		[147.94, 159.06, 148.19, 172.94],   # rear
	], 4.79)
	trim._pieces(game, cafe, [
		[125.75, 158.81, 126.00, 162.46],   # front, beside the crown
		[125.75, 169.53, 126.00, 173.19],
	], 4.60, 4.79 + trim.COPING_HEIGHT, trim.Palette.TRIM, "Roof coping")
	var board := trim.edit_shell(town, parts, trim.Palette.TRIM, AABB(Vector3(125.4, 3.8, 160.5), Vector3(0.15, 0.65, 11.0)), "recolour", deep)
	var lettering := facade.get_node("Facade lettering") as Label3D
	preload("res://scripts/world/world_sign.gd").restyle(lettering, {"read": 15.0, "colour": trim.Palette.TRIM, "board": deep})
	var old := cafe.get_node_or_null("Section88")
	if old != null and not old.visible:
		old.free()
	print("bakery exterior_pass: base %d, board %d triangles; plinth 1, coping 5 pieces; hidden old label removed: %s" % [base, board, old != null])


## Side and rear walls get some detail (sides pass, 15 Dec 2026; docs/evidence/exterior-sides-20261215,
## scripts/buildings/exterior_sides.gd): high windows and a pale coral band on the two long sides; at the
## back a closed kitchen door with a lamp, a meter box, a vent, a bin store, two high windows and downpipes.
## Blind windows only, so nothing opens into the building; every piece is written into the merged shell (no new nodes or draws).
func exterior_sides(town: Node3D, game) -> void:
	var Sides := preload("res://scripts/buildings/exterior_sides.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var cafe: Node3D = town.get_node("Buildings/BakeryCafe")
	var sides = Sides.new(town, game, [cafe, town.get_node("Map facades/BAKERY _ CAFE")], cafe)
	sides.wall("x", 148.09, 1)   # rear
	sides.door(161.0, Palette.accent("coral", 2))   # the south end: a tree stands by the north end
	sides.lamp(161.0, 2.75)
	sides.meter(162.6)
	sides.vent(162.6, 3.3)
	sides.bins(164.1, 166.1, Palette.accent("meadow", 2))
	for z in [168.2, 171.0]:
		sides.window(z, 3.3, 1.6, 0.7, "coral")
	sides.downpipe(159.3, 4.4)
	sides.downpipe(172.7, 4.4)
	for south in [true, false]:
		sides.wall("z", 158.91 if south else 173.09, -1 if south else 1)
		sides.band(127.4, 148.07, 2.55, 2.75, Palette.accent("coral", 0))
		for x in [132.5, 138.5, 144.5]:
			sides.window(x, 3.3, 1.6, 0.7, "coral")
	print("bakery exterior_sides: ", sides.commit())


## Shop front clean-up (16 Dec 2026, second round; docs/evidence/cleanup-shops-2-20261216/NOTES.md): the
## south display window was a grey-teal (779fa2) quad in the facade's shell; it becomes a copy of the
## north display window component.
func facade_cleanup(town: Node3D, _game) -> void:
	var fix := preload("res://scripts/buildings/facade_cleanup.gd")
	print("bakery facade_cleanup: ", fix.match_glazing(town, "Map facades/BAKERY _ CAFE", "Cafe display glazing/Glass", Color("779fa2")))

## Town pass (16 Dec 2026, docs/evidence/town-pass-b-20261216/NOTES.md): the café chairs and the booth bench are
## sit_enabled, but the shell bake merged most of their seat meshes into the room, so only one
## seat per table still had a top to sit on (seating_controller.gd add_seats()). Each meshless
## seat now carries sit_position: the seat top of the remaining seat nearest its height, the
## same height above its node.
func chair_seats(town: Node3D, _game) -> void:
	var part: Node3D = town.get_node("Buildings/BakeryCafe")
	var tops: Array = []   # [node y, seat top above the node]
	var empty: Array[Node3D] = []
	for node in part.find_children("*", "Node3D", true, false):
		if not node.get_meta("sit_enabled", false) or node.has_meta("sit_position"):
			continue
		var meshes: Array = node.find_children("*", "MeshInstance3D", true, false)
		if node is MeshInstance3D: meshes.append(node)
		meshes = meshes.filter(func(mesh): return mesh.mesh != null)
		if meshes.is_empty():
			empty.append(node)
			continue
		var top := -INF
		for mesh in meshes:
			top = maxf(top, (mesh.global_transform * mesh.get_aabb()).end.y)
		tops.append([node.global_position.y, top - node.global_position.y])
	if tops.is_empty():
		push_error("bakery chair_seats: no seat with a top")
		return
	for node in empty:
		var best: Array = tops[0]
		for entry in tops:
			if absf(entry[0] - node.global_position.y) < absf(best[0] - node.global_position.y): best = entry
		node.set_meta("sit_position", node.to_local(node.global_position + Vector3.UP * float(best[1])))
	print("bakery chair_seats: ", empty.size(), " seats from ", tops.size(), " with a top")

## The front counter's collision box stood 1.2 tall, 0.38 above the counter top, so the cookies,
## cupcake, cash register and napkin holder on the counter sat inside it and no click reached
## them (town pass, 16 Dec 2026). The box now ends at the counter top; its bottom is unchanged.
func counter_collision(town: Node3D, _game) -> void:
	var body: StaticBody3D = town.get_node(INTERIOR + "/Front counter collision")
	var counter: Node3D = town.get_node(INTERIOR + "/Counter body")
	var top := -INF
	for mesh in counter.find_children("*", "MeshInstance3D", true, false) + ([counter] if counter is MeshInstance3D else []):
		top = maxf(top, (mesh.global_transform * mesh.get_aabb()).end.y)
	for shape in body.get_children():
		if not (shape is CollisionShape3D and shape.shape is BoxShape3D): continue
		var box: BoxShape3D = shape.shape.duplicate()
		var bottom: float = -box.size.y * 0.5
		var local_top: float = shape.to_local(Vector3(shape.global_position.x, top, shape.global_position.z)).y
		var centre: Vector3 = shape.to_global(Vector3(0, (bottom + local_top) * 0.5, 0))
		box.size.y = local_top - bottom
		shape.shape = box
		shape.global_position = centre
		print("bakery counter_collision: top %.2f -> %.2f" % [town.to_local(shape.to_global(Vector3(0, box.size.y * 0.5, 0))).y + 0.0, town.to_local(Vector3(0, top, 0)).y])

## The same collision box was also 4 cm deeper on each side than the counter's own word pick box
## (Counter body), so it hid that pick box: "counter" could not be clicked on this counter. The
## collision now sits 2 cm inside the pick box on every side, keeping its height.
func counter_collision_2(town: Node3D, _game) -> void:
	var shape: CollisionShape3D = town.get_node(INTERIOR + "/Front counter collision").get_child(0)
	var pick: CollisionShape3D = town.get_node(INTERIOR + "/Counter body").find_children("*", "CollisionShape3D", true, false)[0]
	var box: BoxShape3D = shape.shape.duplicate()
	var area_size: Vector3 = (pick.shape as BoxShape3D).size * pick.global_basis.get_scale() / shape.global_basis.get_scale()
	var inset: float = 0.02 * town.global_basis.get_scale().x / shape.global_basis.get_scale().x
	box.size.x = area_size.x - 2.0 * inset
	box.size.z = area_size.z - 2.0 * inset
	shape.shape = box
	print("bakery counter_collision_2: size ", box.size, " pick ", area_size)

## One family of soft furniture in every room (user, 23 Dec 2026: scripts/buildings/soft_seats.gd).
func soft_chairs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_seats.gd").new(town).bakery()

## The café redrawn in cream, rose and sea green (user, 23 Dec 2026: scripts/buildings/cafe_room.gd).
func soft_cafe(town: Node3D, game) -> void:
	preload("res://scripts/buildings/cafe_room.gd").new().build(town, game)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "bakery")
