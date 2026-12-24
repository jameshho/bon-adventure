extends RefCounted
## Furniture store own script (docs/guides/MODULAR_TOWN.md, "Changing a building"); the store is saved
## in scenes/town/furniture.scn. Store-local frame (Buildings/FurnitureStore, scale 1.3): walls
## x = +-12, front z -14.5 (door gap |x| < 1.8), rear z 11.5, floor top y .03 (Y0). Seen from
## the door, +X is on the LEFT. Rooms: living (x < -4.6, front), bedroom and dining (x < -4.4,
## middle and rear), dining, office and lighting (x > 4.7); the centre spine holds two seating
## islands and the salesperson.
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- furniture
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["showroom_tidy", "coplanar_gaps", "coplanar_gaps_2", "shop_row_style", "palette_snap", "exterior_pass", "exterior_sides", "showroom_seats", "showroom_seat_words", "sofa_pick_box", "soft_office_chairs", "showroom_rooms", "calm_front", "soft_roof", "unseen_faces"]

const Y0 := .03
const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER

var g
var store: Node3D
var room: Node3D

## 9 Nov 2026 (docs/guides/TOWN_DESIGN_BRIEF.md "Interiors polish"). The furniture prefabs got
## product-art models (tools/build_furniture_props.gd); this step fits the store to them:
## 1. the sofa cushions, bed pillows and blanket sat inside the old sofa and mattress, so the
##    pointer could not reach them; they now rest on the new seat and mattress;
## 2. the living-room rug grows so both armchairs stand on it;
## 3. the centre islands get a rug each and the lone chair joins the head of the dining table
##    (seating vignettes instead of scattered pieces);
## 4. the bedroom divider teaches "divider" like the living-room one;
## 5. the 28 Oct builder turned the vocabulary prefabs as if their fronts were +Z (they are -Z),
##    so chairs faced away from the tables, the sofa and armchairs away from the coffee table,
##    and the TV, wardrobe, nightstands, dresser, mirror, desks and bookshelves faced the wall;
##    every placed prefab except the bed and its pillows turns half a turn.
func showroom_tidy(town: Node3D, game) -> void:
	g = game
	store = town.get_node_or_null("Buildings/FurnitureStore")
	if store == null:
		push_error("furniture: store not found")
		return
	room = store.get_node("Interior")
	# 5. Fronts to the room (done first: the lone chair below is placed afterwards).
	var turned: Array = []
	for node in store.get_children() + room.get_children():
		var file := str(node.scene_file_path)
		if not file.begins_with("res://scenes/props/vocabulary/") or file.get_file().get_basename() in ["bed", "pillow"]:
			continue
		node.rotation.y = wrapf(node.rotation.y + PI, -PI, PI)
		turned.append(file.get_file().get_basename())
	print("furniture: turned %d prefabs to face the room: %s" % [turned.size(), ", ".join(turned)])
	# 1. Cushions lean on the sofa's back cushions (the sofa now faces -X, the TV; back at +X).
	for z in [-10.15, -8.45]:
		var cushion := _word_at(room, "cushion", Vector3(-5.45, .62, z))
		if cushion:
			cushion.position = Vector3(-5.58, Y0 + .6 + .2, z)
	# Pillows by the headboard (bed head toward -X), side by side on the mattress (top Y0+.66).
	var pillows := [store.get_node_or_null("Pillow"), _word_at(room, "pillow", Vector3(-11.3, Y0 + .62, 1.1))]
	var pillow_z := [.05, .95]
	for k in 2:
		var pillow: Node3D = pillows[k]
		if pillow == null:
			push_error("furniture: pillow %d not found" % k)
			continue
		pillow.position = Vector3(-11.42, Y0 + .66, pillow_z[k])
		pillow.scale = Vector3.ONE * .8
	var blanket := _word_at(room, "blanket", Vector3(-9.85, Y0 + .6, .5))
	if blanket:
		blanket.position.y = Y0 + .66 + .05
	# 2. Living rug: 6 x 7.4 so both armchairs (z -12.6 and -6.0) stand on it.
	var old_rug := room.get_node_or_null("Living rug")
	if old_rug:
		var at: Vector3 = old_rug.position
		room.remove_child(old_rug)
		old_rug.free()
		rug("Living rug", Vector3(at.x, 0, -9.3), Vector2(6.0, 7.4), "b8a68a", "8c7a5c")
	# 3. Centre islands: a reading corner (two armchairs, side table, red ottoman) and a seating
	# sampler (ottoman, stool, bench), each on its own rug; the lone chair heads the dining table.
	rug("Island rug", Vector3(-3.1, 0, -8.85), Vector2(2.4, 7.2), "c9d6dc", "6f8a96")
	rug("Seating rug", Vector3(3.2, 0, -9.7), Vector2(2.4, 5.4), "d8c8a8", "9c8460")
	var lone := store.get_node_or_null("Chair")
	if lone:
		lone.position = Vector3(6.3, Y0, -10.2)
		lone.rotation = Vector3(0, -PI / 2, 0)
	# 4. The bedroom divider is a word like the living-room divider.
	var divider := room.get_node_or_null("Bedroom divider")
	if divider:
		divider.set_meta("word_key", "divider")
		divider.set_meta("learning_object", true)
		if divider.find_children("*", "CollisionObject3D", true, false).is_empty():
			_pick_area(divider, Vector3(.16, 2.8, 5.0))

## The child of `parent` with word `word` nearest to `p` (within 0.3), or null.
func _word_at(parent: Node3D, word: String, p: Vector3) -> Node3D:
	var best: Node3D = null
	var gap := .3
	for child in parent.get_children():
		if child is Node3D and str(child.get_meta("word_key", "")) == word and child.position.distance_to(p) < gap:
			gap = child.position.distance_to(p)
			best = child
	if best == null:
		push_error("furniture: no %s near %s" % [word, p])
	return best

## A rug (as the 28 Oct builder drew them): a border and a field, picked by a thin area.
func rug(title: String, p: Vector3, size: Vector2, tint: String, border: String) -> void:
	var node := Node3D.new()
	node.name = title
	node.position = Vector3(p.x, Y0, p.z)
	node.set_meta("word_key", "rug")
	node.set_meta("learning_object", true)
	for part in [[.02, Vector3(size.x, .03, size.y), border], [.04, Vector3(size.x - .4, .03, size.y - .4), tint]]:
		var mesh := MeshInstance3D.new()
		mesh.mesh = g.shared_box_mesh(part[1])
		mesh.material_override = g.material_for(Color(part[2]))
		mesh.position = Vector3(0, part[0], 0)
		node.add_child(mesh)
	_pick_area(node, Vector3(size.x, .1, size.y), Vector3(0, .05, 0))
	room.add_child(node)

func _pick_area(node: Node3D, size: Vector3, at := Vector3.ZERO) -> void:
	var area := Area3D.new()
	area.name = "Interaction"
	area.collision_layer = 2
	area.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = at
	area.add_child(shape)
	node.add_child(area)

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "furniture")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "furniture", 2)


## Game palette and shop row (user, 18 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md "Game palette and
## shop row"): the storefront recoloured by role from scripts/core/game_palette.gd, accent "teal".
func shop_row_style(town: Node3D, game) -> void:
	var ShopRow := preload("res://scripts/buildings/shop_row.gd")
	print("shop_row furniture: ", ShopRow.restyle(town, game, "furniture"))


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "furniture")

## One base, one roof edge, one sign (exterior pass, 15 Dec 2026; BUILDING_DESIGN_BLUEPRINT.md
## "Exterior pass", docs/evidence/exterior-shops-20261215). The shared stone plinth (Palette.STONE,
## top PLINTH_TOP) runs along the side and rear walls; the four parapets get the shared trim coping
## and one colour (the right one was iron grey). The one-off framed plaque over the door (border,
## plaque and sofa logo) goes; the shop name now reads on the accent-deep parapet band in trim
## letters, like the rest of the shop row.
func exterior_pass(town: Node3D, game) -> void:
	var trim := preload("res://scripts/buildings/exterior_trim.gd")
	var store: Node3D = town.get_node("Buildings/FurnitureStore")
	var deep := Color("16536a")
	trim.plinth(game, store, [
		[113.85, 227.41, 113.91, 253.65],   # west wall
		[138.09, 227.41, 138.15, 253.65],   # east wall
		[113.91, 253.59, 138.09, 253.65],   # rear wall
	])
	trim.coping(game, store, [
		[113.52, 227.08, 138.48, 227.33],   # front parapet
		[113.52, 253.67, 138.48, 253.92],   # rear parapet
		[113.52, 227.33, 113.77, 253.67],   # west parapet
		[138.23, 227.33, 138.48, 253.67],   # east parapet
	], 5.45)
	var painted := 0
	var parapet := AABB(Vector3(137.8, 4.5, 227.1), Vector3(0.6, 1.0, 26.8))
	for node in store.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var box: AABB = town.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		if parapet.encloses(box) and box.size.z > 20.0:
			mesh.material_override = game.material_for(deep)
			painted += 1
	var removed := 0
	for title in ["Interior/Sign border", "Interior/Sign plaque"]:
		var old := store.get_node_or_null(title)
		if old != null:
			old.free()
			removed += 1
	var logo := AABB(Vector3(122.8, 3.3, 226.7), Vector3(1.3, 0.55, 0.2))
	var sofa := trim.edit_shell(town, [store], Color("e88a2e"), logo, "remove") + trim.edit_shell(town, [store], Color("f0a050"), logo, "remove")
	var name_label := store.get_node("Section88") as Label3D
	name_label.global_position = town.global_transform * Vector3(126.0, 5.0, 227.07)
	preload("res://scripts/world/world_sign.gd").restyle(name_label, {"read": 15.0, "colour": trim.Palette.TRIM, "board": deep, "fit_width": 20.0})
	print("furniture exterior_pass: parapet painted %d, plaque nodes %d, logo %d triangles removed; plinth 3, coping 4 pieces" % [painted, removed, sofa])


## Side and rear walls get some detail (sides pass, 15 Dec 2026; docs/evidence/exterior-sides-20261215,
## scripts/buildings/exterior_sides.gd): high windows and a pale teal band on the two long sides; at the
## back a closed service door with a lamp, a meter box, a bin store, three high windows and downpipes.
## Blind windows only, so nothing opens into the building; every piece is written into the merged shell (no new nodes or draws).
func exterior_sides(town: Node3D, game) -> void:
	var Sides := preload("res://scripts/buildings/exterior_sides.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var store: Node3D = town.get_node("Buildings/FurnitureStore")
	var sides = Sides.new(town, game, [store], store)
	sides.wall("z", 253.59, 1)   # rear
	sides.door(117.0, Palette.INK)
	sides.lamp(117.0, 2.8)
	sides.meter(118.7)
	sides.bins(120.2, 122.2, Palette.accent("meadow", 2))
	for x in [126.0, 130.5, 135.0]:
		sides.window(x, 3.4, 2.0, 0.7, "teal")
	sides.downpipe(114.3, 4.45)
	sides.downpipe(137.7, 4.45)
	for west in [true, false]:
		sides.wall("x", 113.91 if west else 138.09, -1 if west else 1)
		sides.band(227.9, 253.57, 2.65, 2.85, Palette.accent("teal", 0))
		for z in [234.0, 240.5, 247.0]:
			sides.window(z, 3.4, 2.0, 0.7, "teal")
	print("furniture exterior_sides: ", sides.commit())

## Town pass (16 Dec 2026, docs/evidence/town-pass-b-20261216/NOTES.md): the showroom's ottomans
## and stool are seats too (seating_controller.gd: words other than chair, bench, armchair, sofa
## and wheelchair opt in with sit_enabled; the stool is one mesh and sits on its top).
func showroom_seats(town: Node3D, _game) -> void:
	var store: Node3D = town.get_node("Buildings/FurnitureStore")
	var count := 0
	for node in store.find_children("*", "Node3D", true, false):
		if str(node.get_meta("word_key", "")) in ["ottoman", "stool"]:
			node.set_meta("sit_enabled", true)
			count += 1
	print("furniture showroom_seats: ", count)

## Undoes showroom_seats (same day): a seat is an interactable, and interactables are not words
## (area_vocabulary.gd _drop_interactables()), so the furniture store's only ottomans and stool
## dropped out of its word list. They are words again until the user decides (NOTES.md).
func showroom_seat_words(town: Node3D, _game) -> void:
	var store: Node3D = town.get_node("Buildings/FurnitureStore")
	var count := 0
	for node in store.find_children("*", "Node3D", true, false):
		if str(node.get_meta("word_key", "")) in ["ottoman", "stool"] and node.has_meta("sit_enabled"):
			node.remove_meta("sit_enabled")
			count += 1
	print("furniture showroom_seat_words: ", count)

## The showroom sofa's main pick box stood 1.5 tall around the whole sofa, so the two throw
## cushions on it (the chapter's only "cushion") sat inside it and every click went to the sofa
## (town pass, 16 Dec 2026). The box now ends at the seat cushions' top; the back and arm boxes
## (Shape2..4) are unchanged, so the sofa is still picked and sat on as before.
func sofa_pick_box(town: Node3D, _game) -> void:
	var sofa: Node3D = town.get_node("Buildings/FurnitureStore/Sofa")
	var shape: CollisionShape3D = sofa.get_node("Interaction/Shape")
	var top := -INF
	for name in ["Cushion left", "Cushion middle", "Cushion right"]:
		var mesh: MeshInstance3D = sofa.get_node(name)
		top = maxf(top, (mesh.global_transform * mesh.get_aabb()).end.y)
	var box: BoxShape3D = shape.shape.duplicate()
	var bottom: float = -box.size.y * 0.5
	var local_top: float = shape.to_local(Vector3(shape.global_position.x, top, shape.global_position.z)).y
	var centre: Vector3 = shape.to_global(Vector3(0, (bottom + local_top) * 0.5, 0))
	box.size.y = local_top - bottom
	shape.shape = box
	shape.global_position = centre
	print("furniture sofa_pick_box: top now %.2f (town)" % town.to_local(shape.to_global(Vector3(0, box.size.y * 0.5, 0))).y)

## One family of soft furniture in every room (user, 23 Dec 2026: scripts/buildings/soft_seats.gd).
func soft_office_chairs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_seats.gd").new(town).furniture()

## Real rooms, a library wall and lamps of many shapes (23 Dec 2026: furniture_showroom.gd).
func showroom_rooms(town: Node3D, game) -> void:
	preload("res://scripts/buildings/furniture_showroom.gd").new().build(town, game)

## A friendlier outside: tinted walls, awnings, display windows, an entrance roof (24 Dec 2026,
## scripts/buildings/shop_fronts.gd).
func calm_front(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/shop_fronts.gd").new().furniture(town)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "furniture")

## Faces nobody can see go out of the merged pieces, and the street front becomes a piece of its own, so
## it is not drawn behind the player: the roof adds nothing to the file or the rooms
## (24 Dec 2026; scripts/buildings/unseen_faces.gd).
func unseen_faces(town: Node3D, _game) -> void:
	const Unseen := preload("res://scripts/buildings/unseen_faces.gd")
	var store := town.get_node("Buildings/FurnitureStore") as Node3D
	var front := town.get_node("Map facades/FURNITURE") as Node3D
	Unseen.trim(town, [store, front])
	Unseen.gather(town, store)
	Unseen.split(town, front.find_child("Baked shell 2", true, false), 2, 228.4)
