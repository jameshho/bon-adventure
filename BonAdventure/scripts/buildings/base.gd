extends RefCounted
## Base world own script (docs/guides/MODULAR_TOWN.md, "Changing the base world"): code steps for
## everything that is not a building unit, saved in scenes/town/base.scn: ground, roads,
## garden, zoo, trees, vehicles, coast, street furniture, and the layout data on the base
## (game.reference_layout: sites, site_bounds, roads, entries, details, spawn_point).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- base
##   const STEPS := ["add_bench", ...]          # applied in this order, each exactly once
##   func add_bench(town: Node3D, game) -> void # town = Main's Apartment, scale 1.3, town coords
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["solid_roofs", "remove_bird", "tulip_beds", "plaza_fountains", "bronze_statue", "statue_blueprint", "statue_traced", "statue_traced_refit", "statue_reference", "statue_reference_finish", "statue_angular_portrait", "statue_temple_hair", "statue_hair_relief_fit", "statue_single_bronze", "bench_placement", "statue_patina", "statue_patina_warm", "toy_scooter", "toy_scooter_full_size", "statue_town_bronze", "mystery_house_site", "coplanar_gaps", "coplanar_gaps_2", "lion_blueprint_display", "lion_clay_display", "lion_clay_face_rework", "lion_clay_ears_fit", "lion_clay_eyes_mane", "lion_clay_ears_mane_two_layers", "giraffe_clay_display", "giraffe_clay_colours", "giraffe_clay_refine", "elephant_clay_display", "red_panda_clay_display", "elephant_clay_colours", "panda_clay_display", "cow_clay_display", "gorilla_clay_display", "panda_clay_face", "gorilla_clay_refine", "cow_clay_colours_eyes", "deer_clay_display", "cow_clay_muzzle", "gorilla_clay_eyelids", "deer_clay_eyes_ears", "cow_clay_lower_lip", "cow_clay_muzzle_reverted", "kangaroo_clay_display", "lion_clay_second_pass", "lion_crawl_display", "lion_crawl_colours", "lion_mix_display", "lion_temp_marks", "lion_temp_marks_lower", "rhino_clay_display", "zebra_clay_display", "lion_clay_roams", "lion_designs_removed", "black_bear_clay_display", "black_bear_clay_front_row", "black_bear_clay_soles", "flamingo_clay_display", "flamingo_clay_colours", "black_bear_cub_beside_bear", "black_bear_cub_clear_of_zebra", "flamingo_clay_back_feathers", "black_bear_cub_body", "golden_retriever_clay_display", "black_bear_cub_body_reverted", "black_bear_adult_clay_display", "black_bears_front_row_pair", "black_bear_cub_baby", "black_bear_cub_young_face", "golden_retriever_clay_coat", "duck_clay_display", "black_bear_cub_lighter_fur", "pig_clay_display", "clay_animals_roam", "clay_animals_spacing", "animals_bigger", "zoo_zones", "chapel_old_outline", "home_expansion_ground", "home_side_pad_trim", "statue_word", "clay_animals_unpacked", "parked_vehicles", "warehouse_entrance_walk", "spawn_clear_car", "clay_meshes_external", "pig_clay_walks", "clay_animals_walk", "rooster_clay_display", "capybara_clay_display", "tiger_clay_walks", "monkey_clay_display", "horse_clay_walks", "capybara_clay_walks", "chick_clay_display", "tutorial_lot_clear", "fish_under_water", "zoo_plaza_benches_removed", "zoo_welcome_sign_removed", "zoo_food_booth", "hen_clay_display", "zoo_food_booth_sign_fit", "hen_clay_roams", "monkey_sheep_clay_roam", "pastel_ground", "school_campus_site", "hospital_warehouse_lots", "school_library_lots", "school_library_room", "fewer_cars", "outdoor_dressing", "gazebo_roof", "outdoor_cleanup", "park_sign_label", "drive_stems", "flower_bed_off_walk", "garden_bench3_off_walk", "gazebo_roof_word", "garden_bench_backs_word", "road_lines", "planting_bed_cover", "sidewalk_planting", "sheep_sculpted_walks", "soft_benches", "seaside_ground", "moved_site_bounds", "blue_street_iron", "sailing_boats", "car_park_lemons", "wildflowers", "beach_life", "painted_airstrip", "zoo_ground", "soft_gazebo", "joined_paths", "boston_garden", "washington_new", "light_outdoors", "fence_corner", "cat_rabbit_mouse_walk", "turtle_snake_fish_clay"]
const Plaza = preload("res://scripts/buildings/monument_plaza.gd")

## Collision for the decorative gazebo roof cap (7 Nov 2026; scripts/buildings/roof_solids.gd).
func solid_roofs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/roof_solids.gd").add(town, ["Map facades/GAZEBO/Faceted roof cap"])

## The word "bird" was removed from the game (user request, 8 Nov 2026): the zoo's bird goes
## with its word entry, model scene and grammar example.
func remove_bird(town: Node3D, _game) -> void:
	var bird := town.get_node_or_null("ParkZoo/Bird")
	if bird:
		bird.get_parent().remove_child(bird)
		bird.free()

## Washington monument plaza art (user reference image, 8 Nov 2026; scripts/buildings/
## monument_plaza.gd): raised tulip lens beds and tulip borders replace the ball flowers and
## tropical crowns; stone baluster fountains with a bowl, spilling streams and a bronze child
## with a bird; a smooth bronze horse and rider with pedestal panel mouldings.
func tulip_beds(town: Node3D, _game) -> void:
	Plaza.tulip_beds(town)

func plaza_fountains(town: Node3D, _game) -> void:
	Plaza.plaza_fountains(town)

func bronze_statue(town: Node3D, _game) -> void:
	Plaza.bronze_statue(town)

## Washington statue to the user's "Character Blueprint" (8 Nov 2026; monument_plaza.gd):
## chunky olive-bronze horse and rider with gilt trim on a bronze plate, cream stone pedestal.
func statue_blueprint(town: Node3D, _game) -> void:
	Plaza.statue_blueprint(town)

## Second pass on the blueprint (8 Nov 2026, user: "does not look like it"): the statue is
## re-traced from the blueprint's side view (rider, head carriage, proportions) and stands on a
## wide stone cap; replaces the `statue_blueprint` figure.
func statue_traced(town: Node3D, _game) -> void:
	Plaza.statue_traced(town)

## Traced statue touch-up (8 Nov 2026): shorter horse ears so the rider's face shows, a smooth
## chest, softer bronze sheen. Rebuilds only the bronze mesh.
func statue_traced_refit(town: Node3D, _game) -> void:
	Plaza.traced_bronze(town.get_node("WashingtonStatue"))

## Refine the bronze and pedestal from the sculptural portrait supplied 8 November 2026.
func statue_reference(town: Node3D, _game) -> void:
	Plaza.statue_reference(town)

## Floating park signs removed (user request, 8 Nov 2026): the two bare sign posts and the green
## "Central Park sign" board beside the lake path.
func remove_park_signs(town: Node3D, _game) -> void:
	for sign_name in ["Park sign post", "Park sign post2", "Central Park sign"]:
		var node := town.get_node_or_null(sign_name)
		if node:
			node.get_parent().remove_child(node)
			node.free()

## Render follow-up: seat the facial relief and expose the corner pilasters.
func statue_reference_finish(town: Node3D, _game) -> void:
	Plaza.statue_reference(town)

## User follow-up: angular head and textured wig curls, 8 November 2026.
func statue_angular_portrait(town: Node3D, _game) -> void:
	Plaza.statue_reference(town)

## User follow-up: uniform bronze portrait, temple hair, wider and shorter face.
func statue_temple_hair(town: Node3D, _game) -> void:
	Plaza.statue_reference(town)

## Close-up correction: fit strand relief to the curved hair surfaces.
func statue_hair_relief_fit(town: Node3D, _game) -> void:
	Plaza.statue_reference(town)

## User: remove the different colour across the entire statue, 9 November 2026.
func statue_single_bronze(town: Node3D, _game) -> void:
	Plaza.uniform_statue_bronze(town)

## Bench audit (user, 9 Nov 2026: "check if they are at an odd position ... fix them"). Town
## coordinates; ground heights measured with downward rays on the rolling park ground
## (docs/guides/FINAL_VERIFICATION.md, "Bench placement audit"):
## - park benches 5-8 and 25-28 (and Picnic table2 beside them) were sunk 0.3-0.5 m into the
##   raised park ground: lifted onto it;
## - garden bench 1 stood in the middle of the lagoon walk: moved onto the lawn, facing the water;
## - garden bench 4 straddled the zoo fence: moved to the lawn strip outside it, facing the walk;
## - garden benches 5 and 6 were inside the roped tulip lawns of the monument plaza, out of
##   reach: moved to the edges of the plaza walk, facing each other across it;
## - the bus stop bench was a bare seat plank inside a planting bed: given legs and a back
##   and moved beside the bus stop sign, facing the road.
## - removed (user, 9 Nov 2026): garden bench 2 on the slope north of the lagoon, and park bench
##   9-12 standing alone in a lawn facing a building wall.
func bench_placement(town: Node3D, game) -> void:
	for n in ["Park bench5", "Park bench6", "Park bench7", "Park bench8"]:
		town.get_node(n).position.y += 0.31
	for n in ["Park bench25", "Park bench26", "Park bench27", "Park bench28", "Picnic table2", "Picnic table legs3", "Picnic table legs4"]:
		town.get_node(n).position.y += 0.46
	_garden_bench(town, "", Vector3(7.75, 0.03, 106.3), 90.0)
	_garden_bench(town, "4", Vector3(-52.8, -0.035, 120.0), -90.0)
	_garden_bench(town, "5", Vector3(34.0, 0.12, 137.25), 180.0)
	_garden_bench(town, "6", Vector3(34.0, 0.14, 140.95), 0.0)
	for path in ["PublicGarden/Garden bench seat2", "PublicGarden/Garden bench back2", "PublicGarden/Garden bench leg3",
			"PublicGarden/Garden bench leg4", "Park bench9", "Park bench10", "Park bench11", "Park bench12"]:
		var node := town.get_node(path)
		node.get_parent().remove_child(node)
		node.free()
	var bench: Node3D = town.get_node("Bus stop bench")
	bench.position = Vector3(37.4, 0.52, 190.0)
	var plank: MeshInstance3D = bench.find_children("*", "MeshInstance3D", false, false)[0]
	var tint: Color = plank.material_override.albedo_color if plank.material_override is StandardMaterial3D else Color("a67f5b")
	for part in [["Bus stop bench back", Vector3(0, 0.38, -0.2), Vector3(1.8, 0.6, 0.1)],
			["Bus stop bench leg", Vector3(-0.75, -0.29, 0), Vector3(0.1, 0.46, 0.4)],
			["Bus stop bench leg2", Vector3(0.75, -0.29, 0), Vector3(0.1, 0.46, 0.4)]]:
		var node: Node3D = game.box(part[0], bench.position + part[1], part[2], tint, "", true)
		node.reparent(bench)

## Places a public-garden bench (seat, back 0.3 m behind it, legs 0.8 m to the sides) with its seat
## centre at `at` (x, z; y = ground), turned `degrees` about Y (0 faces -Z, like the originals).
func _garden_bench(town: Node3D, suffix: String, at: Vector3, degrees: float) -> void:
	var garden: Node3D = town.get_node("PublicGarden")
	var legs := ["", "2"] if suffix == "" else [str(int(suffix)*2-1), str(int(suffix)*2)]
	var turn := Basis(Vector3.UP, deg_to_rad(degrees))
	var parts := [["Garden bench seat"+suffix, Vector3(0, 0.55, 0)], ["Garden bench back"+suffix, Vector3(0, 0.95, 0.3)],
		["Garden bench leg"+legs[0], Vector3(0.8, 0.25, 0)], ["Garden bench leg"+legs[1], Vector3(-0.8, 0.25, 0)]]
	for part in parts:
		var node: Node3D = garden.get_node(part[0])
		var offset: Vector3 = turn*part[1]
		node.position = Vector3(at.x+offset.x, at.y+offset.y, at.z+offset.z)
		node.rotation.y = deg_to_rad(degrees)

## Cast-bronze finish from the user's Boston photograph (9 Nov 2026, "the color and the texture
## is a little off"): dark glossy bronze with continuous green-grey patina streaks, still one
## material for the whole statue (monument_plaza.gd, patina_bronze_material()).
func statue_patina(town: Node3D, _game) -> void:
	Plaza.patina_statue_bronze(town)


## Patina finish in town light (9 Nov 2026): brighter, warmer bronze and less metal so the
## statue reads brown rather than black and stops mirroring the blue sky.
func statue_patina_warm(town: Node3D, _game) -> void:
	Plaza.patina_statue_bronze(town)

## The restaurant-lot motorcycle becomes the toy-like scooter BonBon rides visibly (user, 9 Nov 2026;
## docs/guides/ZOO_VEHICLE_IMPLEMENTATION.md#scooter-and-rider--9-november-2026): an instance of scooter.tscn replaces the
## old motorcycle.tscn instance at the same path, transform and metas (word "motorcycle",
## zone override Vehicles/Motorcycle -> fine_dining).
func toy_scooter(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("Vehicles/Motorcycle")
	var scooter: Node3D = load("res://scenes/props/vehicles/scooter.tscn").instantiate()
	var parent := old.get_parent()
	var index := old.get_index()
	for meta in old.get_meta_list():
		scooter.set_meta(meta, old.get_meta(meta))
	var placed := old.transform
	parent.remove_child(old)
	old.free()
	scooter.name = "Motorcycle"
	parent.add_child(scooter)
	parent.move_child(scooter, index)
	scooter.transform = placed
	scooter.owner = town

## Same day (user): BonBon rides at her full size on a scooter scaled up around her, sitting on the
## cushion with her paws where she stands. The bake keeps its own copy of every scooter part, so
## a changed scooter.tscn is placed again (same path, transform and metas).
func toy_scooter_full_size(town: Node3D, game) -> void:
	toy_scooter(town, game)

## Statue finish in the town's style (user, 9 Nov 2026): one plain, non-metallic dark olive bronze
## replaces the triplanar patina of `statue_patina` / `statue_patina_warm` (monument_plaza.gd).
func statue_town_bronze(town: Node3D, _game) -> void:
	Plaza.town_statue_bronze(town)

## The Mystery House's plot south of the bank (9 Nov 2026; scripts/buildings/mystery.gd): a site
## bound, so the HUD names the place "Mystery House" (places.mystery_house), and its map label.
## Bake the mystery unit before this step (it needs the MysteryHouse node).
func mystery_house_site(town: Node3D, game) -> void:
	var house: Node3D = town.get_node_or_null("MysteryHouse")
	if house == null:
		push_error("base.gd mystery_house_site: the mystery unit is not baked or not loaded")
		return
	var layout = game.reference_layout
	# Town X 110..146 (front path to the rear wall), Z 68..96 (garden beds included).
	layout.site_bounds["MysteryHouse"] = AABB(Vector3(110.0, -0.5, 68.0), Vector3(36.0, 18.0, 28.0))
	layout.entries.append({"node": house, "title": "MYSTERY HOUSE", "color": Color(0.949, 0.8588, 0.7529)})

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "base")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "base", 2)

## The old flat-roofed chapel's runtime outline (eaves at 4.2 m and corner posts, saved as
## top-level "Building outline" pieces) ran across the rebuilt chapel's CHAPEL sign and walls
## (user, 12 Nov 2026; scripts/buildings/chapel.gd step `rebuild`). Removes the eight pieces on the
## chapel's footprint: eave41..44 and corner41..44.
func chapel_old_outline(town: Node3D, _game) -> void:
	var site: Node3D = town.get_node("RelocatedSites/Chapel")
	for kind in ["eave", "corner"]:
		for n in range(41, 45):
			var piece := town.get_node_or_null("Building outline %s%d" % [kind, n]) as Node3D
			if piece == null:
				push_error("base.gd chapel_old_outline: Building outline %s%d not found" % [kind, n])
				continue
			var at := site.to_local(piece.global_position)
			if at.x < 40.0 or at.x > 53.0 or at.z < 68.0 or at.z > 82.0:
				push_error("base.gd chapel_old_outline: %s is not on the chapel (%s)" % [piece.name, at])
				continue
			town.remove_child(piece)
			piece.free()

## Separate static study of the user's lion turnaround (10 Nov 2026); existing zoo animals stay intact.
func lion_blueprint_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/lion_blueprint.scn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-82.5, 0.10, 121.5)
	model.rotation.y = PI
	# Match the species display height (1.95 town units), not the house mascot scale.
	model.scale = Vector3.ONE * (1.95 / 2.55)
	model.owner = town

## Second, independent build of the same lion turnaround for comparison (user, 10 Nov 2026):
## scenes/animals/lion_clay.scn (scripts/characters/lion_clay.gd, smooth clay field meshes),
## static with a box footprint, mirrored across the wild-animal gate walk from
## LionBlueprintDisplay and facing the gate like it. No word, no wandering.
func lion_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/lion_clay.scn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-73.5, 0.12, 121.5)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay lion's meshes in base.scn, so a rebuilt lion_clay.scn only reaches the
## zoo through a step: face rework against the blueprint (user, 11 Nov 2026) swaps the saved
## display for the rebuilt scene, keeping its name and place.
func lion_clay_face_rework(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/LionClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/lion_clay.scn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Clay lion ears fitted to the blueprint's front view (user, 11 Nov 2026): same swap of the saved
## display for the rebuilt scene.
func lion_clay_ears_fit(town: Node3D, game) -> void:
	lion_clay_face_rework(town, game)

## Clay lion eyes and mane reworked against the user's high-res front view (11 Nov 2026): same
## swap of the saved display for the rebuilt scene.
func lion_clay_eyes_mane(town: Node3D, game) -> void:
	lion_clay_face_rework(town, game)

## Ears set back into the mane and the mane rebuilt as two layers (11 Nov 2026).
func lion_clay_ears_mane_two_layers(town: Node3D, game) -> void:
	lion_clay_face_rework(town, game)

## Whole clay lion re-measured against the sheet (user, 11 Nov 2026: eyes, face, mane lobes,
## body, legs, tail tuft): same swap of the saved display for the rebuilt scene.
func lion_clay_second_pass(town: Node3D, game) -> void:
	lion_clay_face_rework(town, game)

## Third, independent build of the user's lion turnaround (11 Nov 2026, reviewed by the user
## before placing): scenes/animals/lion_crawl.tscn (scripts/characters/lion_crawl.gd). Static with
## a box footprint, on the centre line inside the wild-animal gate, behind the two earlier lion
## displays and facing the gate like them. No word, no wandering. The bake stores its meshes in
## base.scn: a rebuilt lion_crawl.tscn reaches the zoo only through a later swap step.
func lion_crawl_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/lion_crawl.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-78.0, 0.12, 119.2)
	model.rotation.y = PI
	model.owner = town

## Crawl lion colours darkened for town sunlight (user, 11 Nov 2026: cream, muzzle, mane and
## ear pink washed out in daylight): swaps the saved display for the rebuilt scene, keeping its
## name and place.
func lion_crawl_colours(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/LionCrawlDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/lion_crawl.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Combined lion (user, 11 Nov 2026, reviewed before placing): the crawl lion's mane, body, paws,
## tail and ears with the clay lion's face, scenes/animals/lion_mix.tscn
## (scripts/characters/lion_mix.gd). Static with a box footprint, on the lawn beside the clay
## lion and facing the gate like it. No word, no wandering.
func lion_mix_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/lion_mix.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-68.5, 0.12, 122.8)
	model.rotation.y = PI
	model.owner = town

## TEMPORARY (user, 11 Nov 2026: "a temporary mark on each lion so I can tell them apart and
## direct my agent"): a big coloured number floating over each of the four lion displays, always
## turned to the camera. 1 = LionBlueprintDisplay, 2 = LionClayDisplay, 3 = LionCrawlDisplay,
## 4 = LionMixDisplay. Text meshes, not Label3D, so the sign translation leaves them alone.
## Remove with a later step that frees ParkZoo/TempLionMark1..4.
func lion_temp_marks(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var marks := [["LionBlueprintDisplay", Color("e53935")], ["LionClayDisplay", Color("1e88e5")],
		["LionCrawlDisplay", Color("2e9d48")], ["LionMixDisplay", Color("8e24aa")]]
	for i in marks.size():
		var lion: Node3D = zoo.get_node(marks[i][0])
		var text := TextMesh.new()
		text.text = str(i + 1)
		text.font_size = 160
		text.pixel_size = 0.01
		text.depth = 0.08
		var mat := StandardMaterial3D.new()
		mat.albedo_color = marks[i][1]
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.billboard_keep_scale = true
		var mark := MeshInstance3D.new()
		mark.name = "TempLionMark%d" % (i + 1)
		mark.mesh = text
		mark.material_override = mat
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.set_meta("temporary", true)
		zoo.add_child(mark)
		mark.position = lion.position + Vector3(0, 3.0, 0)
		mark.owner = town

## TEMPORARY marks lowered to just above each mane (they floated 3 units up and, seen from
## above, looked attached to the animals behind).
func lion_temp_marks_lower(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var lions := ["LionBlueprintDisplay", "LionClayDisplay", "LionCrawlDisplay", "LionMixDisplay"]
	for i in lions.size():
		var mark: Node3D = zoo.get_node("TempLionMark%d" % (i + 1))
		mark.position = (zoo.get_node(lions[i]) as Node3D).position + Vector3(0, 2.5, 0)

## Static study of the user's giraffe turnaround (11 Nov 2026): scenes/animals/giraffe_clay.tscn
## (scripts/characters/giraffe_clay.gd), on the wild-animal lawn behind the two lion displays and
## facing the gate like them, at the zoo giraffe's display height. No word, no wandering; the
## existing zoo giraffe stays as it is.
func giraffe_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/giraffe_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-78.0, 0.12, 113.0)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay giraffe's meshes in base.scn, so a rebuilt giraffe_clay.tscn only
## reaches the zoo through a step: colours deepened for the town's daylight (11 Nov 2026) swaps
## the saved display for the rebuilt scene, keeping its name and place.
func giraffe_clay_colours(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/GiraffeClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/giraffe_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Clay giraffe refined against the sheet (user, 11 Nov 2026: crisper patch edges, shorter
## muzzle, legs tapering straight into the hooves; then eyes reworked from the sheet's close-ups:
## round with a white sliver, winged lid line and lashes, one catch-light): same swap of the saved display.
func giraffe_clay_refine(town: Node3D, game) -> void:
	giraffe_clay_colours(town, game)

## Static study of the user's cow turnaround (11 Nov 2026): scenes/animals/cow_clay.tscn
## (scripts/characters/cow_clay.gd), on the wild-animal lawn east of the other clay displays and facing
## the gate like them, at the zoo cow's display height (1.55). No word, no wandering; the farm's cow
## stays as it is.
func cow_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/cow_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-65.0, 0.12, 116.0)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay cow's meshes in base.scn, so a rebuilt cow_clay.tscn only reaches the
## zoo through a step: colours deepened for the town's daylight, muzzle lowered clear of the eyes
## and cleaner iris edges (11 Nov 2026) swap the saved display for the rebuilt scene, keeping its
## name and place.
func cow_clay_colours_eyes(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/CowClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/cow_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Clay cow's muzzle reshaped against the sheet (user, 11 Nov 2026: rounder, slimmer lower lip,
## drawn mouth line that dips and turns up into the smile): same swap of the saved display.
func cow_clay_muzzle(town: Node3D, game) -> void:
	cow_clay_colours_eyes(town, game)

## Lower lip brought forward and the mouth line darkened (11 Nov 2026); a parallel bake had
## already applied `cow_clay_muzzle` with the build before that tweak. Same swap.
func cow_clay_lower_lip(town: Node3D, game) -> void:
	cow_clay_colours_eyes(town, game)

## Muzzle put back as it was before `cow_clay_muzzle` (user, 11 Nov 2026: "revert to the
## previous version") and the smile lines on the cheeks removed. Same swap.
func cow_clay_muzzle_reverted(town: Node3D, game) -> void:
	cow_clay_colours_eyes(town, game)

## Static study of the user's elephant turnaround (11 Nov 2026): scenes/animals/elephant_clay.tscn
## (scripts/characters/elephant_clay.gd), on the wild-animal lawn beside the clay giraffe and
## facing the gate like it, at the zoo elephant's display height. No word, no wandering; the
## existing zoo elephant stays as it is. A rebuilt prefab needs a swap step like the giraffe's.
func elephant_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/elephant_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-70.5, 0.12, 112.5)
	model.rotation.y = PI
	model.owner = town

## Static study of the user's red panda turnaround (11 Nov 2026): scenes/animals/red_panda_clay.tscn
## (scripts/characters/red_panda_clay.gd), on the wild-animal lawn between the clay lion and the
## clay giraffe, turned toward the gate walk, 0.9 town units tall. No word, no wandering.
func red_panda_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/red_panda_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-74.5, 0.12, 117.5)
	model.rotation.y = PI - 0.5
	model.owner = town

## Clay elephant colours deepened for the town's daylight (11 Nov 2026): swaps the saved display
## for the rebuilt scene, keeping its name and place.
func elephant_clay_colours(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/ElephantClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/elephant_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's panda turnaround (11 Nov 2026): scenes/animals/panda_clay.tscn
## (scripts/characters/panda_clay.gd), on the wild-animal lawn on the far side of the clay
## giraffe from the elephant and red panda displays, facing the gate like them, 1.6 town units
## tall. No word, no wandering.
func panda_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/panda_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-85.5, 0.12, 115.5)
	model.rotation.y = PI
	model.owner = town

## Static study of the user's gorilla turnaround (11 Nov 2026): scenes/animals/gorilla_clay.tscn
## (scripts/characters/gorilla_clay.gd), on the wild-animal lawn left of the clay giraffe (seen
## from the gate) and facing the gate like it, 2.1 town units tall on its knuckles. No word, no
## wandering. A rebuilt prefab needs a swap step like the giraffe's.
func gorilla_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/gorilla_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-82.3, 0.12, 111.0)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay gorilla's meshes in base.scn, so a rebuilt gorilla_clay.tscn only
## reaches the zoo through a step: eyelids moved to the matte face mesh and colours cooled for
## the town's daylight (11 Nov 2026) swaps the saved display, keeping its name and place.
func gorilla_clay_refine(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/GorillaClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/gorilla_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Clay gorilla eyes end under the lid line, so no white shows outside it (user, 11 Nov 2026):
## same swap of the saved display for the rebuilt scene.
func gorilla_clay_eyelids(town: Node3D, game) -> void:
	gorilla_clay_refine(town, game)

## The bake stores the clay panda's meshes in base.scn, so a rebuilt panda_clay.tscn only reaches
## the zoo through a step: matte eye rims and a smooth one-piece nose (11 Nov 2026) swap the
## saved display for the rebuilt scene, keeping its name and place.
func panda_clay_face(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/PandaClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/panda_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's deer turnaround (11 Nov 2026): scenes/animals/deer_clay.tscn
## (scripts/characters/deer_clay.gd), on the wild-animal lawn between the clay lion and the clay
## cow and facing the gate like them, 2.0 town units to the antler tips. No word, no wandering.
func deer_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/deer_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-69.5, 0.12, 119.0)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay deer's meshes in base.scn, so a rebuilt deer_clay.tscn only reaches
## the zoo through a step: eyes and ears reworked against the sheet's close-ups (user, 11 Nov
## 2026) swaps the saved display for the rebuilt scene, keeping its name and place.
func deer_clay_eyes_ears(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/DeerClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/deer_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's kangaroo turnaround (11 Nov 2026): scenes/animals/kangaroo_clay.tscn
## (scripts/characters/kangaroo_clay.gd), on the wild-animal lawn west of the visitor walk,
## behind the blueprint lion and facing the gate like the other displays. No word, no wandering.
## The bake stores its meshes in base.scn, so a later rebuild of the prefab needs a swap step
## (see giraffe_clay_colours).
func kangaroo_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/kangaroo_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-81.5, 0.12, 117.5)
	model.rotation.y = PI
	model.owner = town

## Static study of the user's rhino turnaround (approved 11 Nov 2026): scenes/animals/rhino_clay.tscn
## (scripts/characters/rhino_clay.gd), on the wild-animal lawn behind the clay giraffe and
## elephant and facing the gate like them, as built (about 1.95 town units to the ear tips). No
## word, no wandering. A rebuilt prefab needs a swap step like the giraffe's.
func rhino_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/rhino_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-75.0, 0.12, 108.0)
	model.rotation.y = PI
	model.owner = town

## Static study of the user's zebra turnaround (approved 11 Nov 2026): scenes/animals/zebra_clay.tscn
## (scripts/characters/zebra_clay.gd), on the wild-animal lawn south-east of the other clay
## displays (between the clay cow and the clay rhino's row) and facing the gate like them, as
## built (1.7 town units). No word, no wandering. A rebuilt prefab needs a swap step like the
## giraffe's.
func zebra_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/zebra_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-65.0, 0.12, 110.5)
	model.rotation.y = PI
	model.owner = town

## Lion design finalised (user, 11 Nov 2026): the roaming zoo lion ParkZoo/Lion takes the clay
## lion's body (#2, scenes/animals/lion_clay.scn). Same name, home, facing, word, picking area
## and park_animals.gd wandering; scaled to the species display height (1.95 town units) with
## its soles where the old lion's were. The clay model faces -Z, so it turns half round inside
## the wanderer (authored animals face +Z); its Footprint body is switched off, or the wander
## probe would hit the lion itself. The other designs went next (`lion_designs_removed`).
func lion_clay_roams(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("Lion")
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_bounds: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_bounds.position.y * old.scale.y
	var basis_y: float = old.rotation.y
	var index := old.get_index()
	zoo.remove_child(old)
	old.free()
	var lion := Node3D.new()
	lion.name = "Lion"
	lion.set_script(preload("res://scripts/world/park_animals.gd"))
	lion.set_meta("word_key", "lion")
	var model: Node3D = load("res://scenes/animals/lion_clay.scn").instantiate()
	model.name = "ClayLion"
	model.rotation.y = PI
	lion.add_child(model)
	var footprint := model.get_node("Footprint") as CollisionObject3D
	footprint.collision_layer = 0
	footprint.collision_mask = 0
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var part: AABB = model.transform * mesh.transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	var size := 1.95 / box.size.y
	var area := Area3D.new()
	area.name = "VocabularyArea"
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = box.size
	shape.shape = bounds
	shape.position = box.get_center()
	area.add_child(shape)
	lion.add_child(area)
	lion.scale = Vector3.ONE * size
	lion.position = Vector3(home.x, sole_y - box.position.y * size, home.z)
	lion.rotation.y = basis_y
	lion.set_meta("display_size", box.size * size)
	zoo.add_child(lion)
	zoo.move_child(lion, index)
	lion.set("home", lion.position)
	for node: Node in [lion, model, area, shape]:
		node.owner = town
	print("LION CLAY ROAMS: scale %.4f position %s size %s" % [size, lion.position, box.size * size])

## Lion design settled (user, 11 Nov 2026, after the in-game check of `lion_clay_roams`): the four
## numbered study displays and their temporary numbers leave the zoo. Their prefabs, sources and
## build tools (lion_blueprint, lion_crawl, lion_mix) and the old prefab scenes/animals/lion.tscn
## were deleted the same day, so the baked steps above that load them never run again.
## lion_clay.scn stays: ParkZoo/Lion instances it.
func lion_designs_removed(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	for name in ["LionBlueprintDisplay", "LionClayDisplay", "LionCrawlDisplay", "LionMixDisplay",
			"TempLionMark1", "TempLionMark2", "TempLionMark3", "TempLionMark4"]:
		var node := zoo.get_node(name)
		zoo.remove_child(node)
		node.free()

## Static study of the user's black bear turnaround (11 Nov 2026): scenes/animals/black_bear_clay.tscn
## (scripts/characters/black_bear_clay.gd), on the wild-animal lawn in the clay rhino's row,
## between it and the clay zebra, facing the gate like them, 1.5 town units to the ear tops. No
## word, no wandering. A rebuilt prefab needs a swap step like the giraffe's.
func black_bear_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/black_bear_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-70.0, 0.12, 108.0)
	model.rotation.y = PI
	model.owner = town

## The clay black bear moves to the front of the lawn, where the clay lion study stood until
## `lion_designs_removed` (11 Nov 2026: its first place was crowded by the clay elephant and lay
## in the roaming bear's path), and takes the rebuilt prefab (straight legs, smaller paws).
func black_bear_clay_front_row(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/BlackBearClayDisplay")
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/black_bear_clay.tscn").instantiate()
	zoo.add_child(model)
	model.position = Vector3(-73.5, 0.12, 121.5)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay bear's meshes in base.scn, so a rebuilt black_bear_clay.tscn only
## reaches the zoo through a step: the leg cores of `black_bear_clay_front_row` reached below
## the soles (11 Nov 2026); this swaps the saved display for the rebuilt scene, keeping its place.
func black_bear_clay_soles(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/BlackBearClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/black_bear_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's flamingo turnaround (11 Nov 2026): scenes/animals/flamingo_clay.tscn
## (scripts/characters/flamingo_clay.gd), on the open east side of the wild-animal lawn (6.5 units
## east of the clay cow, 4.5 from the east fence) and facing the gate like the other displays, as
## built (1.4 town units). No word, no wandering. A rebuilt prefab needs a swap step like the
## giraffe's.
func flamingo_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/flamingo_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-58.5, 0.12, 117.0)
	model.rotation.y = PI
	model.owner = town

## The bake stores the clay flamingo's meshes in base.scn, so a rebuilt flamingo_clay.tscn only
## reaches the zoo through a step: the first colours washed out to pale peach in daylight
## (11 Nov 2026); this swaps the saved display for the rebuilt scene, keeping its place.
func flamingo_clay_colours(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/FlamingoClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/flamingo_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## The clay black bear is a cub (user, 11 Nov 2026): the display is renamed
## ParkZoo/BlackBearCubClayDisplay and moves beside the roaming zoo bear's home, 2.6 town units
## to its side, still facing the gate. Size unchanged (user: hold off).
func black_bear_cub_beside_bear(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var cub: Node3D = zoo.get_node("BlackBearClayDisplay")
	var bear: Node3D = zoo.get_node("Bear")
	var home: Vector3 = bear.get("home") if bear.get("home") is Vector3 and bear.get("home") != Vector3.ZERO else bear.position
	cub.name = "BlackBearCubClayDisplay"
	cub.position = Vector3(home.x + 2.6, 0.12, home.z)
	print("BLACK BEAR CUB: bear home %s, cub %s" % [home, cub.position])

## `black_bear_cub_beside_bear` put the cub on the clay zebra (-65.0, 110.5); the clay elephant
## stands on the bear's other side, so the cub goes just behind the bear's home instead
## (11 Nov 2026), 3.2 town units from it and clear of the zebra, elephant and rhino.
func black_bear_cub_clear_of_zebra(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var bear: Node3D = zoo.get_node("Bear")
	var home: Vector3 = bear.get("home") if bear.get("home") is Vector3 and bear.get("home") != Vector3.ZERO else bear.position
	var cub: Node3D = zoo.get_node("BlackBearCubClayDisplay")
	cub.position = Vector3(home.x, 0.12, home.z - 3.2)
	print("BLACK BEAR CUB: bear home %s, cub %s" % [home, cub.position])

## Painted rows of feathers on the clay flamingo's back and a straightened tail (user asked to
## refine the feathers, 11 Nov 2026). Same swap as `flamingo_clay_colours`.
func flamingo_clay_back_feathers(town: Node3D, game) -> void:
	flamingo_clay_colours(town, game)

## Clay bear cub's body reshaped against the sheet (user, 11 Nov 2026: pear-shaped torso, round
## shoulders and hips, tapering legs, flat-soled paws; head and face untouched). The bake stores
## its meshes in base.scn, so the saved display is swapped for the rebuilt scene, keeping its
## name and place.
func black_bear_cub_body(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/BlackBearCubClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/black_bear_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's golden retriever turnaround (11 Nov 2026, approved after the ninth
## pass): scenes/animals/golden_retriever_clay.tscn (scripts/characters/golden_retriever_clay.gd),
## at the front of the wild-animal lawn between the clay kangaroo and the clay red panda, facing
## the gate like them, 0.8 town units tall (the zoo dog's height). No word, no wandering; the
## meadow's dog stays as it is. A rebuilt prefab needs a swap step like the gorilla's.
func golden_retriever_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/golden_retriever_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-78.0, 0.12, 120.0)
	model.rotation.y = PI
	model.owner = town

## The cub's body goes back to how it was before `black_bear_cub_body` (user, 11 Nov 2026: the
## body changes were meant for the adult bear). Same swap of the saved display.
func black_bear_cub_body_reverted(town: Node3D, game) -> void:
	black_bear_cub_body(town, game)

## Adult clay black bear (user, 11 Nov 2026): scenes/animals/black_bear_adult_clay.tscn
## (scripts/characters/black_bear_adult_clay.gd: the cub's head on a reshaped body, 2.1 town
## units to the ear tops), 2.9 town units to the cub's right-hand side as seen from the gate so
## the two can be compared, facing the gate like it. No word, no wandering. A rebuilt prefab
## needs a swap step like `black_bear_cub_body`.
func black_bear_adult_clay_display(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var cub: Node3D = zoo.get_node("BlackBearCubClayDisplay")
	var model: Node3D = load("res://scenes/animals/black_bear_adult_clay.tscn").instantiate()
	zoo.add_child(model)
	model.position = cub.position + Vector3(-2.9, 0, 0)
	model.rotation = cub.rotation
	model.owner = town
	print("BLACK BEAR ADULT: cub %s, adult %s" % [cub.position, model.position])

## Both clay black bears move to the open front of the wild-animal lawn, where the lion studies
## stood until `lion_designs_removed`, side by side for comparison (user, 11 Nov 2026): behind
## the roaming bear's home the zebra, the elephant and the bear itself hid them. Adult on the
## left as seen from the gate, cub 3 town units to its right, both facing the gate.
func black_bears_front_row_pair(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	(zoo.get_node("BlackBearAdultClayDisplay") as Node3D).position = Vector3(-72.5, 0.12, 122.0)
	(zoo.get_node("BlackBearCubClayDisplay") as Node3D).position = Vector3(-69.5, 0.12, 122.0)

## The cub gets baby proportions (user, 11 Nov 2026): the same head on a shorter, smaller body
## with shorter legs (`_body_squash` in black_bear_clay.gd). Same swap of the saved display.
func black_bear_cub_baby(town: Node3D, game) -> void:
	black_bear_cub_body(town, game)

## The cub gets a younger face (user, 11 Nov 2026): bigger eyes set a little lower and wider,
## bigger ears, a shorter muzzle (`_face_youth` in black_bear_clay.gd; the adult keeps the
## sheet's face). Same swap of the saved display.
func black_bear_cub_young_face(town: Node3D, game) -> void:
	black_bear_cub_body(town, game)

## The bake stores the clay retriever's meshes in base.scn, so a rebuilt prefab only reaches the
## zoo through a step: coat deepened for the town's daylight (user, 11 Nov 2026: it read pale
## and yellow there) swaps the saved display for the rebuilt scene, keeping its name and place.
func golden_retriever_clay_coat(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("ParkZoo/GoldenRetrieverClayDisplay")
	var place := old.transform
	var zoo := old.get_parent()
	zoo.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/golden_retriever_clay.tscn").instantiate()
	zoo.add_child(model)
	model.transform = place
	model.owner = town

## Static study of the user's duck turnaround (11 Nov 2026, approved after the bill passes):
## scenes/animals/duck_clay.tscn (scripts/characters/duck_clay.gd), at the front of the
## wild-animal lawn between the clay cow and the clay flamingo, facing the gate like them,
## 0.45 town units tall (the zoo duck's height). No word, no wandering; the zoo's own ducks stay
## as they are. A rebuilt prefab needs a swap step like the gorilla's.
func duck_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/duck_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-62.0, 0.12, 119.5)
	model.rotation.y = PI
	model.owner = town

## The cub's fur becomes a lighter black (user, 11 Nov 2026; `_fur` in black_bear_clay.gd, the
## adult keeps the sheet's colour). Same swap of the saved display.
func black_bear_cub_lighter_fur(town: Node3D, game) -> void:
	black_bear_cub_body(town, game)

## Static study of the user's black and white pig turnaround (11 Nov 2026, approved after the
## head, eye and body passes): scenes/animals/pig_clay.tscn (scripts/characters/pig_clay.gd), at
## the front of the wild-animal lawn between the clay deer and the clay duck, in front of the
## clay cow, facing the gate like them, 0.95 town units tall (the zoo pig's height). No word,
## no wandering; the zoo's own pigs stay as they are. A rebuilt prefab needs a swap step like
## the gorilla's.
func pig_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/pig_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-65.5, 0.12, 120.5)
	model.rotation.y = PI
	model.owner = town

## The clay animals join the zoo (user, 11 Nov 2026), set up like the clay lion in `lion_clay_roams`:
## each becomes a wandering ParkZoo animal with a word, a fitted VocabularyArea and its species
## display height from park_animals.gd ANIMAL_HEIGHTS (the small-animal minimum still applies).
## Seven take the place of the old animal of their species (same node name, home, facing, child
## index and word; the old model and the static clay copy go): giraffe, adult black bear (Bear),
## elephant, cow, pig, duck and golden retriever (Dog). Nine new species roam from where their
## static display stood, facing the gate as before, with new words: panda, red panda, gorilla,
## deer, kangaroo, rhinoceros, zebra, bear cub and flamingo. The old prefabs in scenes/animals/
## stay on disk (the legacy park_zoo.tscn and its check use them); a rebuilt clay prefab reaches
## the zoo through the instance, with no swap step.
const CLAY_REPLACEMENTS := {"Giraffe": ["giraffe", "GiraffeClayDisplay"],
	"Bear": ["black_bear_adult", "BlackBearAdultClayDisplay"], "Elephant": ["elephant", "ElephantClayDisplay"],
	"Cow": ["cow", "CowClayDisplay"], "Pig": ["pig", "PigClayDisplay"], "Duck": ["duck", "DuckClayDisplay"],
	"Dog": ["golden_retriever", "GoldenRetrieverClayDisplay"]}
const CLAY_NEW_SPECIES := {"Panda": ["panda", "PandaClayDisplay", "panda"],
	"Red Panda": ["red_panda", "RedPandaClayDisplay", "red panda"], "Gorilla": ["gorilla", "GorillaClayDisplay", "gorilla"],
	"Deer": ["deer", "DeerClayDisplay", "deer"], "Kangaroo": ["kangaroo", "KangarooClayDisplay", "kangaroo"],
	"Rhinoceros": ["rhino", "RhinoClayDisplay", "rhinoceros"], "Zebra": ["zebra", "ZebraClayDisplay", "zebra"],
	"Bear Cub": ["black_bear", "BlackBearCubClayDisplay", "bear cub"], "Flamingo": ["flamingo", "FlamingoClayDisplay", "flamingo"]}

func clay_animals_roam(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	for name: String in CLAY_REPLACEMENTS:
		var old: Node3D = zoo.get_node(name)
		var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
		var sole_y: float = home.y + (old.call("_visible_bounds") as AABB).position.y * old.scale.y
		var place := Vector3(home.x, sole_y, home.z)
		_clay_roamer(zoo, name, str(old.get_meta("word_key")), CLAY_REPLACEMENTS[name][0], place, old.rotation.y, old.get_index(), [old, zoo.get_node(CLAY_REPLACEMENTS[name][1])])
	for name: String in CLAY_NEW_SPECIES:
		var spec: Array = CLAY_NEW_SPECIES[name]
		var display: Node3D = zoo.get_node(spec[1])
		# The display turns the -Z-facing model; inside the wanderer the model is already half round.
		_clay_roamer(zoo, name, spec[2], spec[0], display.position, wrapf(display.rotation.y + PI, -PI, PI), display.get_index(), [display])

## One wandering clay animal: root `name` (park_animals.gd, word meta), child model turned half
## round (the clay models face -Z, wanderers +Z) with its Footprint body off (the wander probe
## would hit the animal itself), a VocabularyArea fitted to the visible meshes, uniform scale to
## the species height, the model's ground (local y 0) at `place`. `replaced` nodes are freed.
func _clay_roamer(zoo: Node3D, name: String, word: String, prefab: String, place: Vector3, facing: float, index: int, replaced: Array) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	for node: Node in replaced:
		zoo.remove_child(node)
		node.free()
	var animal := Node3D.new()
	animal.name = name
	animal.set_script(Animals)
	animal.set_meta("word_key", word)
	var model: Node3D = load("res://scenes/animals/%s_clay.tscn" % prefab).instantiate()
	model.name = "Clay" + name.replace(" ", "")
	model.rotation.y = PI
	animal.add_child(model)
	var footprint := model.get_node("Footprint") as CollisionObject3D
	footprint.collision_layer = 0
	footprint.collision_mask = 0
	var box := AABB()
	var first := true
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not mesh.visible or mesh.mesh == null:
			continue
		var part: AABB = model.transform * _local_to(model, mesh) * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	var height: float = maxf(Animals.ANIMAL_HEIGHTS[name], Animals.MIN_ANIMAL_WORLD_HEIGHT / zoo.global_basis.get_scale().y)
	var size := height / box.size.y
	var area := Area3D.new()
	area.name = "VocabularyArea"
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = box.size
	shape.shape = bounds
	shape.position = box.get_center()
	area.add_child(shape)
	animal.add_child(area)
	animal.scale = Vector3.ONE * size
	animal.position = place
	animal.rotation.y = facing
	animal.set_meta("display_size", box.size * size)
	zoo.add_child(animal)
	zoo.move_child(animal, mini(index, zoo.get_child_count() - 1))
	animal.set("home", animal.position)
	for node: Node in [animal, model, area, shape]:
		node.owner = zoo.get_parent()
	print("CLAY ROAMS: %s (%s) scale %.4f position %s size %s" % [name, word, size, animal.position, box.size * size])

## Wanderers keep their footprints apart, and the deer and bear cub displays stood on the
## tiger's home, so after `clay_animals_roam` none of the three could move (11 Nov 2026, found by
## docs/evidence/clay-zoo-20261111/check.gd). The deer moves to the open east side of the wild-animal lawn,
## the cub beside its mother (the adult Bear), and the zebra a little clear of the Bear.
func clay_animals_spacing(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	for move in [["Deer", Vector2(-60.5, 104.0)], ["Bear Cub", Vector2(-71.5, 113.5)], ["Zebra", Vector2(-62.5, 109.0)]]:
		var animal: Node3D = zoo.get_node(move[0])
		animal.position = Vector3(move[1].x, animal.position.y, move[1].y)
		animal.set("home", animal.position)

## All zoo, farm and meadow animals bigger (user, 11 Nov 2026): every ParkZoo animal named in
## park_animals.gd ANIMAL_HEIGHTS is rescaled uniformly to its display_height() (species height
## or minimum, times DISPLAY_SCALE 1.25; the rhinoceros and gorilla also got higher species
## heights and the bear cub a lower one), about its home, soles kept at the same level. Its
## VocabularyArea scales with it. Fish and turtle (SMALL_ANIMAL_LENGTHS) and the coast crabs
## are not changed.
func animals_bigger(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	for key: String in Animals.ANIMAL_HEIGHTS:
		var animal: Node3D = zoo.get_node(key)
		var home: Vector3 = animal.get("home") if animal.get("home") is Vector3 and animal.get("home") != Vector3.ZERO else animal.position
		var box: AABB = animal.call("_visible_bounds")
		var sole_y: float = home.y + box.position.y * animal.scale.y
		var factor: float = Animals.display_height(key, zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
		animal.scale *= factor
		animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
		animal.set("home", animal.position)
		if animal.has_meta("display_size"):
			animal.set_meta("display_size", box.size * animal.scale)
		print("ANIMALS BIGGER: %s x%.3f height %.3f" % [key, factor, box.size.y * animal.scale.y])

## Themed zones from the user's zoo design (12 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md, "Zoo zones").
## The wild-animal lawn (x -102..-54, z 84..126, gate at x -78 on the z 126 side) splits into four
## fenced zones around a cross path with a cherry-tree plaza; a ZOO arch frames the gate and
## replaces the WILD ANIMALS board. Each zone fence has a 2-unit walk-in gap on the cross path,
## because animals are studied from within 12 m (interaction_controller.gd INTERACT_DISTANCE);
## the animals keep to their zone through park_animals.gd ZOO_LAWNS (the zone ground meshes,
## direct ParkZoo children). Scenery is plain boxes, spheres and cylinders (merged at runtime by
## render_culling.gd) plus the species tree/bush prefabs; the two waterfalls share one shader.
const ZOO_ZONES := {
	"SAVANNA": [Rect2(-101.6, 84.6, 21.0, 16.8), Color("c9c67c")],
	"FOREST": [Rect2(-75.4, 84.6, 21.0, 16.8), Color("86ab62")],
	"BAMBOO GROVE": [Rect2(-101.6, 106.6, 21.0, 15.9), Color("97c264")],
	"WILDLIFE PLAINS": [Rect2(-75.4, 106.6, 21.0, 15.9), Color("a9c46e")]}
## Animal homes (zoo-local x, z) by zone: savanna, forest, bamboo grove, wildlife plains.
const ZONE_HOMES := {
	"Giraffe": Vector2(-94.0, 89.0), "Rhinoceros": Vector2(-86.0, 95.0), "Deer": Vector2(-84.5, 89.5),
	"Kangaroo": Vector2(-96.5, 93.5), "Zebra": Vector2(-91.0, 97.0),
	"Bear": Vector2(-64.0, 93.0), "Bear Cub": Vector2(-58.5, 96.0), "Gorilla": Vector2(-70.5, 96.0),
	"Panda": Vector2(-94.0, 116.0), "Red Panda": Vector2(-86.0, 116.0), "Monkey": Vector2(-83.0, 119.5),
	"Elephant": Vector2(-66.0, 114.5), "Lion": Vector2(-72.0, 119.0), "Tiger": Vector2(-59.5, 119.0),
	"Flamingo": Vector2(-58.5, 111.0), "Snake": Vector2(-71.5, 110.5)}
const ZOO_PATH := Color("dfc3ab")
const ZOO_ROCKS := [Color("a29d96"), Color("b8b2a9"), Color("8f8a84")]
static var _zz_units := {}
static var _zz_falls: ShaderMaterial

func zoo_zones(town: Node3D, game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var root := Node3D.new()
	root.name = "ZooZones"
	zoo.add_child(root)
	var rail := zoo.get_node("Fence rail") as MeshInstance3D
	var wood: Color = rail.material_override.albedo_color if rail.material_override is StandardMaterial3D else Color("c8955c")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261112
	# Old pieces the design replaces: the WILD ANIMALS board over the gate, the savanna trough.
	for node in zoo.get_children():
		if node.name in ["Habitat sign", "Water trough2", "Water surface2"] or (node is Label3D
				and absf(node.position.x + 78.0) < 1.0 and absf(node.position.z - 126.24) < .5):
			zoo.remove_child(node)
			node.free()
	# Zone grounds (ParkZoo children, read as habitats), cross path and plaza.
	for title: String in ZOO_ZONES:
		var rect: Rect2 = ZOO_ZONES[title][0]
		var ground := _zz_part(zoo, "Zone ground " + title, "box", Vector3(rect.get_center().x, .13, rect.get_center().y), Vector3(rect.size.x, .01, rect.size.y), ZOO_ZONES[title][1], game)
		ground.name = "Zone ground " + title
	_zz_part(root, "Zoo path", "box", Vector3(-78.0, .14, 105.05), Vector3(4.0, .02, 41.9), ZOO_PATH, game)
	_zz_part(root, "Zoo cross path", "box", Vector3(-78.0, .14, 104.0), Vector3(47.68, .02, 4.0), ZOO_PATH, game)
	var layout = preload("res://scripts/world/natural_town_layout.gd").new()
	layout.game = game
	_zz_oval(layout, root, "Zoo plaza", Vector3(-78.0, .16, 104.0), 5.6, 5.6, Color("e8d0bb"))
	# Zone fences: the west zones, then the same lines mirrored about the path (x -> -156 - x).
	var west := [[Vector2(-101.84, 101.4), Vector2(-96.5, 101.4)], [Vector2(-94.5, 101.4), Vector2(-83.0, 101.4)],
		[Vector2(-83.0, 101.4), Vector2(-80.6, 99.0)], [Vector2(-80.6, 99.0), Vector2(-80.6, 84.0)],
		[Vector2(-101.84, 106.6), Vector2(-90.0, 106.6)], [Vector2(-88.0, 106.6), Vector2(-83.0, 106.6)],
		[Vector2(-83.0, 106.6), Vector2(-80.6, 109.0)], [Vector2(-80.6, 109.0), Vector2(-80.6, 122.5)],
		[Vector2(-80.6, 122.5), Vector2(-101.84, 122.5)]]
	for line in west:
		_zz_fence(root, game, line[0], line[1], wood)
		_zz_fence(root, game, Vector2(-156.0 - line[0].x, line[0].y), Vector2(-156.0 - line[1].x, line[1].y), wood)
	_zz_sign(root, game, "SAVANNA", Vector2(-88.0, 101.9))
	_zz_sign(root, game, "FOREST", Vector2(-68.0, 101.9))
	_zz_sign(root, game, "BAMBOO GROVE", Vector2(-92.0, 123.0))
	_zz_sign(root, game, "WILDLIFE PLAINS", Vector2(-64.0, 123.0))
	# Plaza: round planter with a cherry tree and roses, two benches facing the gate (removed by
	# zoo_plaza_benches_removed, 23 Nov 2026), four lamps.
	_zz_part(root, "Plaza planter", "cylinder", Vector3(-78.0, .36, 104.0), Vector3(5.0, .4, 5.0), Color("d8ccb8"), game)
	_zz_part(root, "Plaza planter grass", "cylinder", Vector3(-78.0, .38, 104.0), Vector3(4.6, .44, 4.6), Color("7aa84f"), game)
	_zz_solid(root, "Plaza planter solid", Vector3(-78.0, .4, 104.0), Vector3(5.0, .5, 5.0), 0.0, true)
	_zz_plant(root, "cherry_tree", Vector2(-78.0, 104.0), .6, .85)
	for i in range(8):
		var a := TAU * i / 8.0 + .2
		_zz_plant(root, "rose_bush", Vector2(-78.0 + cos(a) * 1.75, 104.0 + sin(a) * 1.75), .6, .6, a, i % 3)
	var before := town.get_child_count()
	layout.bench(Vector3(-79.95, .16, 108.7), PI)
	layout.bench(Vector3(-76.05, .16, 108.7), PI)
	for node in town.get_children().slice(before):
		node.reparent(root)
	for at in [Vector2(-80.3, 110.4), Vector2(-75.7, 110.4), Vector2(-80.3, 97.6), Vector2(-75.7, 97.6)]:
		_zz_lamp(root, game, at)
	# Entrance: cream pillars with paw plaques and lanterns, a wooden arch with the ZOO board,
	# rose planters beside the pillars (the side openings stay walkable), roses along the fronts.
	for side in [-1.0, 1.0]:
		var x: float = -78.0 + side * 2.5
		_zz_part(root, "Zoo arch plinth", "box", Vector3(x, .15, 126.0), Vector3(1.15, .3, 1.15), Color("d6c6aa"), game)
		_zz_part(root, "Zoo arch pillar", "box", Vector3(x, 1.5, 126.0), Vector3(.9, 2.7, .9), Color("efe4cf"), game)
		_zz_part(root, "Zoo arch cap", "box", Vector3(x, 2.9, 126.0), Vector3(1.05, .16, 1.05), Color("d6c6aa"), game)
		for face in [-1.0, 1.0]:
			_zz_part(root, "Zoo arch paw", "box", Vector3(x, 1.7, 126.0 + face * .465), Vector3(.46, .46, .03), Color("8a5f3c"), game)
		_zz_part(root, "Zoo arch lantern", "box", Vector3(-78.0 + side * 2.75, 3.12, 126.0), Vector3(.16, .28, .16), Color("3d3a36"), game)
		_zz_part(root, "Streetlight lamp", "sphere", Vector3(-78.0 + side * 2.75, 3.4, 126.0), Vector3(.34, .38, .34), Color("ffe6a8"), game)
		_zz_solid(root, "Zoo arch pillar solid", Vector3(x, 1.5, 126.0), Vector3(.9, 3.0, .9))
		var bed: float = -78.0 + side * 4.2
		_zz_part(root, "Zoo flower planter", "box", Vector3(bed, .2, 126.0), Vector3(2.2, .4, .9), Color("cdbb9c"), game)
		_zz_solid(root, "Zoo flower planter solid", Vector3(bed, .2, 126.0), Vector3(2.2, .4, .9))
		for k in range(3):
			_zz_plant(root, "rose_bush", Vector2(bed - .7 + .7 * k, 126.0), .4, .7, k * 1.3, k)
	var arch := []
	for i in range(9):
		var t := i / 8.0
		arch.append(Vector2(-80.3 + 4.6 * t, 2.85 + sin(PI * t)))
	for i in range(8):
		var a: Vector2 = arch[i]
		var b: Vector2 = arch[i + 1]
		var segment := _zz_part(root, "Zoo arch beam", "box", Vector3((a.x + b.x) * .5, (a.y + b.y) * .5, 126.0), Vector3(a.distance_to(b) + .06, .32, .5), Color("8a5a36"), game)
		segment.rotation.z = atan2(b.y - a.y, b.x - a.x)
	_zz_part(root, "Zoo arch board", "box", Vector3(-78.0, 3.5, 126.32), Vector3(3.0, .75, .1), Color("f3ead8"), game)
	_zz_label(root, "Zoo arch name", "THE ZOO", Vector3(-78.0, 3.5, 126.38), .5, Color("6b4226"), Color("f3ead8"))
	for at in [Vector2(-98.0, 123.6), Vector2(-85.0, 123.6), Vector2(-71.0, 123.6), Vector2(-57.5, 123.6)]:
		_zz_plant(root, "shrub", at, .135, .8, rng.randf() * TAU, rng.randi() % 3)
	for at in [Vector2(-95.5, 123.7), Vector2(-88.5, 123.7), Vector2(-67.5, 123.7), Vector2(-60.5, 123.7)]:
		_zz_plant(root, "rose_bush", at, .135, .8, rng.randf() * TAU, rng.randi() % 3)
	_zz_savanna(root, game, layout, rng)
	_zz_forest(root, game, rng)
	_zz_bamboo(root, game, rng)
	_zz_plains(root, game, layout, rng)
	# Animals to their zones, facing the visitors (+Z); soles on the zone ground.
	for name: String in ZONE_HOMES:
		var animal: Node3D = zoo.get_node(name)
		animal.position = Vector3(ZONE_HOMES[name].x, animal.position.y + .015, ZONE_HOMES[name].y)
		animal.rotation.y = 0.0
		animal.set("home", animal.position)
	print("ZOO ZONES: %d scenery nodes, %d animals placed" % [root.find_children("*", "", true, false).size(), ZONE_HOMES.size()])

## Savanna: two flat-crowned trees (oaks, low), the rock cave at the back, a pond with a
## waterfall at the front-west corner, grass tufts and rocks.
func _zz_savanna(root: Node3D, game, layout, rng: RandomNumberGenerator) -> void:
	for at in [Vector2(-99.3, 87.2), Vector2(-82.6, 86.4)]:
		_zz_plant(root, "oak", at, .135, .5, rng.randf() * TAU, 0)
	for rock in [[Vector3(-89.4, .9, 85.9), Vector3(3.0, 2.6, 2.6)], [Vector3(-85.9, 1.0, 85.7), Vector3(3.2, 3.0, 2.6)],
			[Vector3(-87.6, 1.9, 86.0), Vector3(2.8, 2.2, 2.2)]]:
		_zz_part(root, "Zoo cave rock", "sphere", rock[0], rock[1], ZOO_ROCKS[rng.randi() % 3], game, rng.randf() * TAU)
	_zz_part(root, "Zoo cave mouth", "sphere", Vector3(-87.6, .55, 87.1), Vector3(1.4, 1.6, .5), Color("3a332d"), game)
	_zz_solid(root, "Zoo cave solid", Vector3(-87.6, .8, 85.8), Vector3(5.2, 1.6, 2.4))
	_zz_pond(root, game, layout, Vector3(-98.4, .155, 98.8), 2.7, 2.1, rng)
	_zz_waterfall(root, game, Vector2(-99.6, 96.3), 1.1, 1.8, rng)
	for at in [Vector2(-90.0, 92.0), Vector2(-97.5, 90.0), Vector2(-83.5, 93.0), Vector2(-92.5, 100.3)]:
		_zz_rocks(root, game, at, 2, .9, rng)
	for at in [Vector2(-96.0, 86.2), Vector2(-90.5, 93.6), Vector2(-83.0, 91.0), Vector2(-94.5, 99.2), Vector2(-87.8, 100.4), Vector2(-100.6, 91.5)]:
		_zz_plant(root, "fern", at, .135, .8, rng.randf() * TAU, rng.randi() % 3)

## Forest: pines along the back, an oak, a fallen log, a stump, roses and ferns.
func _zz_forest(root: Node3D, game, rng: RandomNumberGenerator) -> void:
	for x in [-73.8, -70.0, -66.4, -62.5, -58.6, -55.6]:
		_zz_plant(root, "pine", Vector2(x, 85.9 + rng.randf_range(-.3, .3)), .135, rng.randf_range(.5, .62), rng.randf() * TAU, rng.randi() % 3)
	_zz_plant(root, "oak", Vector2(-56.2, 90.2), .135, .45, rng.randf() * TAU, 1)
	var log_node := _zz_part(root, "Forest log", "cylinder", Vector3(-62.0, .45, 100.0), Vector3(.64, 2.2, .64), Color("7a5236"), game)
	log_node.rotation.z = PI * .5
	var log_end := _zz_part(root, "Forest log end", "cylinder", Vector3(-60.88, .45, 100.0), Vector3(.5, .03, .5), Color("c79c6b"), game)
	log_end.rotation.z = PI * .5
	_zz_solid(root, "Forest log solid", Vector3(-62.0, .45, 100.0), Vector3(2.2, .64, .64))
	_zz_part(root, "Forest stump", "cylinder", Vector3(-73.6, .4, 89.0), Vector3(.9, .55, .9), Color("7a5236"), game)
	_zz_solid(root, "Forest stump solid", Vector3(-73.6, .4, 89.0), Vector3(.9, .55, .9), 0.0, true)
	for at in [Vector2(-74.6, 94.0), Vector2(-74.6, 91.4), Vector2(-55.2, 100.6), Vector2(-68.0, 100.7)]:
		_zz_plant(root, "rose_bush", at, .135, .8, rng.randf() * TAU, rng.randi() % 3)
	for at in [Vector2(-60.2, 87.8), Vector2(-71.5, 88.6), Vector2(-66.5, 99.9)]:
		_zz_plant(root, "fern", at, .135, .9, rng.randf() * TAU, rng.randi() % 3)
	_zz_rocks(root, game, Vector2(-55.6, 93.0), 3, 1.0, rng)

## Bamboo grove: dense stalks along the back and the west fence (clear of the walk-in gap and
## the animals' ranges), a wooden platform for the red panda, rocks and ferns.
func _zz_bamboo(root: Node3D, game, rng: RandomNumberGenerator) -> void:
	var spots := []
	for row in [107.2, 108.2, 109.1]:
		var x := -101.1
		while x < -81.8:
			if x < -91.3 or x > -86.7:
				spots.append(Vector2(x + rng.randf_range(-.15, .15), row + rng.randf_range(-.2, .2)))
			x += rng.randf_range(.5, .8)
	for column in [-101.1, -100.2]:
		var z := 110.0
		while z < 122.0:
			spots.append(Vector2(column + rng.randf_range(-.15, .15), z))
			z += rng.randf_range(.5, .8)
	var greens := [Color("9fc64e"), Color("8bb843"), Color("b0cf5e")]
	var leaves := [Color("6fa83a"), Color("7fb847"), Color("5f9a33")]
	for at: Vector2 in spots:
		var h := rng.randf_range(2.8, 4.4)
		_zz_part(root, "Bamboo stalk", "cylinder", Vector3(at.x, .13 + h * .5, at.y), Vector3(.13, h, .13), greens[rng.randi() % 3], game)
		# Upright leaf tufts: one crowning the stalk, two smaller ones on alternate sides lower down.
		var side := rng.randf() * TAU
		_zz_part(root, "Bamboo leaves", "sphere", Vector3(at.x, .13 + h - .15, at.y), Vector3(.5, .85, .5) * rng.randf_range(.85, 1.15), leaves[rng.randi() % 3], game, side)
		for k in range(2):
			var a := side + PI * k
			_zz_part(root, "Bamboo leaves", "sphere", Vector3(at.x + cos(a) * .22, .13 + h * (.72 - .17 * k), at.y + sin(a) * .22),
				Vector3(.42, .55, .3), leaves[rng.randi() % 3], game, -a)
	# Red panda platform (top 0.85).
	_zz_part(root, "Bamboo platform top", "box", Vector3(-84.6, .8, 112.0), Vector3(2.4, .1, 1.1), Color("a0714a"), game)
	for leg in [Vector2(-1.05, -.4), Vector2(1.05, -.4), Vector2(-1.05, .4), Vector2(1.05, .4)]:
		_zz_part(root, "Bamboo platform leg", "box", Vector3(-84.6 + leg.x, .45, 112.0 + leg.y), Vector3(.14, .65, .14), Color("8a5f3c"), game)
	_zz_solid(root, "Bamboo platform solid", Vector3(-84.6, .5, 112.0), Vector3(2.4, .7, 1.1))
	_zz_rocks(root, game, Vector2(-98.8, 121.0), 3, 1.2, rng)
	_zz_rocks(root, game, Vector2(-90.5, 121.4), 2, .8, rng)
	for at in [Vector2(-97.5, 111.0), Vector2(-82.0, 121.6), Vector2(-91.0, 110.8)]:
		_zz_plant(root, "fern", at, .135, 1.0, rng.randf() * TAU, rng.randi() % 3)

## Wildlife plains: pond with a waterfall at the back-east corner (the flamingo wades there),
## rocks, ferns, shrubs and roses along the fences.
func _zz_plains(root: Node3D, game, layout, rng: RandomNumberGenerator) -> void:
	_zz_pond(root, game, layout, Vector3(-58.8, .155, 110.5), 3.0, 2.1, rng)
	_zz_waterfall(root, game, Vector2(-57.4, 107.5), 1.1, 1.7, rng)
	for at in [Vector2(-74.0, 121.3), Vector2(-62.5, 108.0), Vector2(-74.2, 108.4)]:
		_zz_rocks(root, game, at, 2, 1.0, rng)
	for at in [Vector2(-55.3, 121.5), Vector2(-55.3, 116.0), Vector2(-69.8, 107.4), Vector2(-74.6, 114.5)]:
		_zz_plant(root, "fern", at, .135, 1.1, rng.randf() * TAU, rng.randi() % 3)
	for at in [Vector2(-74.6, 117.5), Vector2(-66.0, 121.8)]:
		_zz_plant(root, "shrub", at, .135, .9, rng.randf() * TAU, rng.randi() % 3)
	for at in [Vector2(-74.6, 111.5), Vector2(-62.0, 121.9)]:
		_zz_plant(root, "rose_bush", at, .135, .8, rng.randf() * TAU, rng.randi() % 3)

## One visible part under `parent`: a shared box mesh, or a unit sphere/cylinder scaled to `size`.
func _zz_part(parent: Node3D, label: String, kind: String, pos: Vector3, size: Vector3, tint: Color, game, turn := 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	if kind == "box":
		node.mesh = game.shared_box_mesh(size)
	else:
		if not _zz_units.has(kind):
			var unit: PrimitiveMesh
			if kind == "sphere":
				unit = SphereMesh.new()
				unit.radius = .5
				unit.height = 1.0
				unit.radial_segments = 14
				unit.rings = 7
			else:
				unit = CylinderMesh.new()
				unit.top_radius = .5
				unit.bottom_radius = .5
				unit.height = 1.0
				unit.radial_segments = 12
			_zz_units[kind] = unit
		node.mesh = _zz_units[kind]
		node.scale = size
	node.position = pos
	node.rotation.y = turn
	node.material_override = game.material_for(tint)
	parent.add_child(node, true)
	return node

## Invisible movement collision (box, or an upright cylinder of the box's x/y size).
func _zz_solid(parent: Node3D, label: String, pos: Vector3, size: Vector3, turn := 0.0, upright := false) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	body.rotation.y = turn
	var shape := CollisionShape3D.new()
	if upright:
		var cylinder := CylinderShape3D.new()
		cylinder.radius = size.x * .5
		cylinder.height = size.y
		shape.shape = cylinder
	else:
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
	body.add_child(shape)
	parent.add_child(body, true)

## Zone fence from a to b (zoo-local x, z): two rails, posts about every 2.5 units, one solid.
func _zz_fence(parent: Node3D, game, a: Vector2, b: Vector2, wood: Color) -> void:
	var d := b - a
	var turn := atan2(-d.y, d.x)
	var mid := (a + b) * .5
	for h in [.49, .99]:
		_zz_part(parent, "Zone fence rail", "box", Vector3(mid.x, h, mid.y), Vector3(d.length(), .1, .1), wood, game, turn)
	var posts := maxi(1, ceili(d.length() / 2.5))
	for i in range(posts + 1):
		var p := a + d * (float(i) / posts)
		_zz_part(parent, "Zone fence post", "box", Vector3(p.x, .6, p.y), Vector3(.16, 1.2, .16), wood.darkened(.12), game, turn)
	_zz_solid(parent, "Zone fence solid", Vector3(mid.x, .55, mid.y), Vector3(d.length(), 1.1, .24), turn)

## Zone name board on two posts, facing the visitors (+Z); English source text, translated at load.
func _zz_sign(parent: Node3D, game, text: String, at: Vector2) -> void:
	var width := 3.6
	_zz_part(parent, "Zone sign board", "box", Vector3(at.x, 1.3, at.y), Vector3(width, .78, .1), Color("6b4a2f"), game)
	for side in [-1.0, 1.0]:
		_zz_part(parent, "Zone sign post", "box", Vector3(at.x + side * (width * .5 - .3), .6, at.y - .1), Vector3(.12, 1.2, .12), Color("5a3d26"), game)
	_zz_label(parent, "Zone sign " + text, text, Vector3(at.x, 1.3, at.y + .065), .42, Color("fff3d6"), Color("3b2614"))

func _zz_label(parent: Node3D, label: String, text: String, pos: Vector3, height: float, tint: Color, outline: Color) -> void:
	var sign := Label3D.new()
	sign.name = label
	sign.text = text
	sign.font_size = 64
	sign.pixel_size = height / 64.0
	sign.outline_size = 10
	sign.outline_modulate = outline
	sign.modulate = tint
	sign.position = pos
	parent.add_child(sign, true)

## Lamp post with a globe named like the street lamps, so day_night.gd lights it at night.
func _zz_lamp(parent: Node3D, game, at: Vector2) -> void:
	_zz_part(parent, "Zoo lamp post", "cylinder", Vector3(at.x, 1.4, at.y), Vector3(.14, 2.6, .14), Color("3d3a36"), game)
	_zz_part(parent, "Zoo lamp cap", "box", Vector3(at.x, 3.0, at.y), Vector3(.36, .08, .36), Color("3d3a36"), game)
	_zz_part(parent, "Streetlight lamp", "sphere", Vector3(at.x, 2.8, at.y), Vector3(.32, .36, .32), Color("ffe6a8"), game)

func _zz_rocks(parent: Node3D, game, at: Vector2, count: int, size: float, rng: RandomNumberGenerator) -> void:
	for i in range(count):
		var s := size * rng.randf_range(.6, 1.0)
		var off := Vector2(rng.randf_range(-.6, .6), rng.randf_range(-.6, .6)) * size
		_zz_part(parent, "Zoo rock", "sphere", Vector3(at.x + off.x, .13 + s * .22, at.y + off.y), Vector3(s, s * .7, s * .85), ZOO_ROCKS[rng.randi() % 3], game, rng.randf() * TAU)

func _zz_plant(parent: Node3D, scene: String, at: Vector2, y: float, size: float, turn := 0.0, profile := -1) -> void:
	var node: Node3D = load("res://scenes/props/nature/species/%s.tscn" % scene).instantiate()
	node.position = Vector3(at.x, y, at.y)
	node.scale = Vector3.ONE * size
	node.rotation.y = turn
	if profile >= 0:
		node.set("profile", profile)
	parent.add_child(node, true)

## Flat water oval (no collision: animals may wade) with a ring of small rim rocks.
func _zz_pond(parent: Node3D, game, layout, centre: Vector3, rx: float, rz: float, rng: RandomNumberGenerator) -> void:
	_zz_oval(layout, parent, "Zoo pond", centre, rx, rz, Color("79c3dc"))
	for i in range(14):
		var a := TAU * i / 14.0 + rng.randf_range(-.1, .1)
		var s := rng.randf_range(.35, .6)
		_zz_part(parent, "Zoo pond rock", "sphere", Vector3(centre.x + cos(a) * (rx + .1), .15, centre.z + sin(a) * (rz + .1)), Vector3(s, s * .55, s * .8), ZOO_ROCKS[i % 3], game, a)

func _zz_oval(layout, parent: Node3D, label: String, centre: Vector3, rx: float, rz: float, tint: Color) -> void:
	var points := PackedVector3Array()
	var outline := PackedVector2Array()
	for i in range(40):
		var a := TAU * i / 40.0
		points.append(centre + Vector3(cos(a) * rx, 0, sin(a) * rz))
		outline.append(Vector2(points[i].x, points[i].z))
	var node: MeshInstance3D = layout.surface(label, points, Geometry2D.triangulate_polygon(outline), tint)
	node.reparent(parent)

## Rock pile with a falling-water sheet facing +Z (scrolling stripes, one shared shader) and foam.
func _zz_waterfall(parent: Node3D, game, at: Vector2, width: float, height: float, rng: RandomNumberGenerator) -> void:
	for i in range(4):
		var s := Vector3(rng.randf_range(1.1, 1.5), height * rng.randf_range(.8, 1.2), 1.4)
		_zz_part(parent, "Waterfall rock", "sphere", Vector3(at.x + (i - 1.5) * .75, s.y * .45, at.y - .55), s, ZOO_ROCKS[i % 3], game, rng.randf() * TAU)
	_zz_part(parent, "Waterfall rock", "sphere", Vector3(at.x, height + .1, at.y - .6), Vector3(1.6, .7, 1.2), ZOO_ROCKS[1], game)
	if _zz_falls == null:
		var shader := Shader.new()
		shader.code = "shader_type spatial;\nrender_mode cull_disabled;\nvoid fragment() {\n\tfloat s = fract(UV.y * 3.0 - TIME * 1.1 + sin(UV.x * 18.0) * 0.07);\n\tALBEDO = mix(vec3(0.42, 0.74, 0.9), vec3(0.93, 0.98, 1.0), smoothstep(0.55, 0.95, s));\n\tROUGHNESS = 0.2;\n}\n"
		_zz_falls = ShaderMaterial.new()
		_zz_falls.shader = shader
	var sheet := MeshInstance3D.new()
	sheet.name = "Waterfall"
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	sheet.mesh = quad
	sheet.material_override = _zz_falls
	sheet.position = Vector3(at.x, .15 + height * .5, at.y + .2)
	parent.add_child(sheet, true)
	for i in range(3):
		_zz_part(parent, "Waterfall foam", "sphere", Vector3(at.x + (i - 1) * .4, .17, at.y + .45), Vector3(.55, .16, .45), Color("eef8fb"), game)
	_zz_solid(parent, "Waterfall solid", Vector3(at.x, .8, at.y - .55), Vector3(3.0, 1.6, 1.4))

## Transform of `node` in `ancestor`'s space, out of the tree.
func _local_to(ancestor: Node3D, node: Node3D) -> Transform3D:
	var result := Transform3D.IDENTITY
	var current: Node = node
	while current != ancestor and current != null:
		result = (current as Node3D).transform * result
		current = current.get_parent()
	return result

## Bigger home (12 Nov 2026, home step `house_expansion`, scripts/buildings/home_expansion.gd): the
## pool moved POOL_SHIFT east, so the ground is cut under its new opening (the old opening is
## covered by the home's solid terrace slabs, hot tub and guest-suite floor); the Home site bounds
## grow east to the new wing (town x -11.72..26.72).
func home_expansion_ground(town: Node3D, game) -> void:
	var home: Node3D = town.get_node_or_null("RelocatedSites/Home")
	if home == null:
		push_error("base.gd home_expansion_ground: the home unit is not loaded")
		return
	var r: Rect2 = preload("res://scripts/buildings/home_expansion.gd").POOL_OPENING
	var corners := PackedVector3Array([Vector3(r.position.x, 0, r.position.y), Vector3(r.end.x, 0, r.position.y), Vector3(r.end.x, 0, r.end.y), Vector3(r.position.x, 0, r.end.y)])
	var changed: int = preload("res://scripts/buildings/ground_cut.gd").cut_layers(town, home, corners)
	var bounds: AABB = game.reference_layout.site_bounds["Home"]
	bounds.size.x = 26.72 - bounds.position.x
	game.reference_layout.site_bounds["Home"] = bounds
	print("home_expansion_ground: cut %d ground meshes; Home bounds %s" % [changed, bounds])

## A 5 x 2 grey street pad that led up to the old home's west side (town x -15..-10, z -0.87..1.13)
## now runs 0.9 under the guest-suite bathroom's outer wall and shows as a dark slab on its tiled
## floor (13 Nov 2026): shorten it to stop at the wall's outside face (x -11.09).
func home_side_pad_trim(town: Node3D, game) -> void:
	var home: Node3D = town.get_node_or_null("RelocatedSites/Home")
	var street: Node3D = town.get_node_or_null("Street")
	if home == null or street == null:
		push_error("base.gd home_side_pad_trim: the home unit or the street is not loaded")
		return
	var inv: Transform3D = home.global_transform.affine_inverse()
	var stop := -11.09
	var count := 0
	for mesh in street.find_children("*", "MeshInstance3D", true, false):
		var local: Transform3D = inv * (mesh as MeshInstance3D).global_transform
		var box: AABB = local * (mesh as MeshInstance3D).get_aabb()
		if not (box.size.y < .1 and absf(box.size.x - 5.0) < .1 and absf(box.size.z - 2.0) < .1): continue
		if not (absf(box.position.x + 15.0) < .1 and absf(box.position.z + .87) < .1): continue
		var k := (stop - box.position.x) / box.size.x
		var squeeze := Transform3D(Basis.from_scale(Vector3(k, 1, 1)), Vector3(box.position.x * (1.0 - k), 0, 0))
		(mesh as MeshInstance3D).global_transform = home.global_transform * squeeze * local
		count += 1
	print("home_side_pad_trim: trimmed %d pad(s) to x %.2f" % [count, stop])

## The Washington statue becomes the word "statue" (12 Nov 2026, PWA restructure phase 6: the
## welcome tutorial teaches it): the word on its root, so a click anywhere on the horse, rider
## or pedestal shows the card. Words already on its parts are listed (they would win a click).
func statue_word(town: Node3D, _game) -> void:
	var statue: Node3D = town.get_node("WashingtonStatue")
	statue.set_meta("word_key", "statue")
	for part in statue.find_children("*", "Node3D", true, false):
		if part.has_meta("word_key"):
			print("statue_word: %s keeps its word '%s'" % [statue.get_path_to(part), part.get_meta("word_key")])

## Clay zoo animals saved as plain nodes, not instances of scenes/animals/*_clay.* (13 Nov 2026,
## user: smaller web download). base.scn already stores each one's meshes and materials (the
## colour steps swap them in), so loading the clay scene only to replace its meshes cost the web
## pack 33 MB; tools/deploy_web.py leaves those files out (export_presets.cfg exclude_filter) and
## refuses a build whose town scenes still name one. A later step that places a clay scene must
## call unpack_clay_animals() too. Same nodes, names, transforms, meshes and Footprint bodies.
func clay_animals_unpacked(town: Node3D, _game) -> void:
	unpack_clay_animals(town)

static func unpack_clay_animals(town: Node3D) -> void:
	var count := 0
	for node in town.get_node("ParkZoo").find_children("*", "", true, false):
		var source: String = node.scene_file_path
		if not (source.begins_with("res://scenes/animals/") and source.get_file().get_basename().ends_with("_clay")):
			continue
		node.scene_file_path = ""
		for part in node.find_children("*", "", true, false):
			part.owner = town
		count += 1
		print("clay_animals_unpacked: %s (was %s)" % [town.get_path_to(node), source.get_file()])
	print("clay_animals_unpacked: %d clay animal(s) stored as plain nodes" % count)

## Parked vehicles (user, 14 Nov 2026; docs/guides/ZOO_VEHICLE_IMPLEMENTATION.md#more-parked-vehicles--14-november-2026):
## every front parking lot has at least one car and one motorcycle (the police car and the airport
## taxi count as the car there), plus five vehicles
## parked by the loop road. Each is a real DriveableVehicle prefab under Vehicles/, so Main
## registers it like the others. Lot spots are the painted bays next to each lot's entrance
## aisle (nose in toward the end line), found free of bodies, figures and other vehicles by a
## scratch scan (docs/evidence/town-checks/check_vehicle_arcade.gd checks them); road spots sit 4 town units off the centre line in the
## travel direction, away from crossings and drives. Positions are each body's centre (town
## coordinates); cars take one of a few paints (shared materials) so the lots don't all match.
const PARKED_VEHICLES := [
	# [name, prefab, body centre (town), yaw degrees, paint]
	["Parked car (hospital)", "car", Vector3(61.5, 0.055, 211.5), 90, "red"],
	["Parked motorcycle (hospital)", "motorcycle", Vector3(50.5, 0.055, 211.5), 90, ""],
	["Parked car (school)", "car", Vector3(15.5, 0.055, 213.5), 90, "silver"],
	["Parked motorcycle (school)", "motorcycle", Vector3(4.5, 0.055, 213.5), 90, ""],
	["Parked car (east delivery)", "car", Vector3(-127.5, 0.055, 123.5), 0, "white"],
	["Parked motorcycle (east delivery)", "motorcycle", Vector3(-127.5, 0.055, 106.5), 0, ""],
	["Parked motorcycle (police)", "motorcycle", Vector3(-128.0, 0.055, 79.5), 0, ""],
	["Parked motorcycle (airport)", "motorcycle", Vector3(-82.5, 0.055, 222.5), 90, ""],
	["Parked car (furniture)", "car", Vector3(131.5, 0.1, 219.5), 90, "green"],
	["Parked motorcycle (furniture)", "motorcycle", Vector3(120.5, 0.1, 219.5), 90, ""],
	["Parked car (sports)", "car", Vector3(101.5, 0.1, 223.5), 90, ""],
	["Parked motorcycle (sports)", "motorcycle", Vector3(90.5, 0.1, 223.5), 90, ""],
	["Parked car (bakery)", "car", Vector3(120.5, 0.1, 160.5), 180, "red"],
	["Parked motorcycle (bakery)", "motorcycle", Vector3(120.5, 0.1, 171.5), 180, ""],
	["Parked car (electronics)", "car", Vector3(119.5, 0.1, 131.5), 180, "black"],
	["Parked motorcycle (electronics)", "motorcycle", Vector3(119.5, 0.1, 142.5), 180, ""],
	["Parked car (bank)", "car", Vector3(120.5, 0.1, 102.5), 180, "silver"],
	["Parked motorcycle (bank)", "motorcycle", Vector3(120.5, 0.1, 113.5), 180, ""],
	["Parked car (clothing)", "car", Vector3(-124.5, 0.1, 169.5), 0, "white"],
	["Parked motorcycle (clothing)", "motorcycle", Vector3(-124.5, 0.1, 158.5), 0, ""],
	["Parked car (restaurants)", "car", Vector3(-50.5, 0.1, 47.5), -90, "green"],
	["Parked motorcycle (restaurants)", "motorcycle", Vector3(-39.5, 0.1, 47.5), -90, ""],
	["Parked car (library)", "car", Vector3(45.5, 0.1, 47.5), -90, "red"],
	["Parked motorcycle (library)", "motorcycle", Vector3(56.5, 0.1, 47.5), -90, ""],
	# Warehouse lot: the two west bays of the west group (warehouse-local x 11.5 and 5.5), clear of
	# the truck corridors from loading bays A and B (local x -8.2..2.6 with the apron), the drive
	# (local x -3.4..3.4) and the walk to the entrance (local x -12.2); redesign of 14 Nov 2026.
	["Parked car (warehouse)", "car", Vector3(-23.5, 0.06, 212.5), 90, "silver"],
	["Parked motorcycle (warehouse)", "motorcycle", Vector3(-29.5, 0.06, 212.5), 90, ""],
	["Road-side car (north east)", "car", Vector3(82.5, 0.06, 196.0), 0, "white"],
	["Road-side car (north west)", "car", Vector3(-55.5, 0.06, 196.0), 0, "black"],
	["Road-side car (west)", "car", Vector3(-108.0, 0.06, 106.38), -90, "silver"],
	["Road-side car (south)", "car", Vector3(-31.5, 0.06, 69.0), 180, ""],
	["Road-side motorcycle (east)", "motorcycle", Vector3(99.0, 0.06, 151.16), 90, ""],
]
## Car paints (car.tscn is "Blue metallic paint"; "" keeps it).
const PARKED_PAINTS := {"red": Color(0.66, 0.13, 0.12), "silver": Color(0.62, 0.64, 0.66), "white": Color(0.9, 0.9, 0.87), "green": Color(0.2, 0.4, 0.3), "black": Color(0.09, 0.1, 0.11)}

func parked_vehicles(town: Node3D, _game) -> void:
	var parent: Node3D = town.get_node("Vehicles")
	var paints := {}
	for spec in PARKED_VEHICLES:
		var vehicle: Node3D = load("res://scenes/props/vehicles/%s.tscn" % spec[1]).instantiate()
		vehicle.name = spec[0]
		# The body's centre (its StudyArea boxes, model units) goes on the spot.
		var bounds := AABB()
		var first := true
		for collider in vehicle.get_node("StudyArea").get_children():
			if collider is CollisionShape3D and collider.shape is BoxShape3D:
				var box: AABB = collider.transform * AABB(-collider.shape.size * 0.5, collider.shape.size)
				bounds = box if first else bounds.merge(box)
				first = false
		var basis := Basis(Vector3.UP, deg_to_rad(spec[3]))
		var centre: Vector3 = bounds.get_center()
		var spot: Vector3 = spec[2] - basis * Vector3(centre.x, 0, centre.z)
		vehicle.transform = parent.transform.affine_inverse() * Transform3D(basis, spot)
		# Paint before it enters the tree: _ready cuts the door shells from the painted body.
		if spec[4] != "":
			if not paints.has(spec[4]):
				var paint: StandardMaterial3D = null
				for mesh in vehicle.find_children("*", "MeshInstance3D", true, false):
					if mesh.material_override != null and mesh.material_override.resource_name == "Blue metallic paint":
						paint = mesh.material_override.duplicate()
						break
				paint.albedo_color = PARKED_PAINTS[spec[4]]
				paint.resource_name = String(spec[4]).capitalize() + " metallic paint"
				paints[spec[4]] = paint
			for mesh in vehicle.find_children("*", "MeshInstance3D", true, false):
				if mesh.material_override != null and mesh.material_override.resource_name == "Blue metallic paint":
					mesh.material_override = paints[spec[4]]
			# The lower body is a CSG shape painted through its own material.
			for shape in vehicle.find_children("*", "CSGShape3D", true, false):
				if shape.material != null and shape.material.resource_name == "Blue metallic paint":
					shape.material = paints[spec[4]]
		parent.add_child(vehicle)
		vehicle.owner = town
	print("parked_vehicles: %d vehicles added under Vehicles" % PARKED_VEHICLES.size())

## The walk from the warehouse lot to the entrance (map ribbon "Warehouse entrance connection",
## town x -36.6..-33.4) led to the old entrance at warehouse-local x 0, now loading bay B's apron.
## The warehouse redesign (14 Nov 2026, scripts/world/warehouse.gd ENTRANCE_X) put the glass
## entrance at local x -12.2 (town -47.2, the Warehouse root at town x -35, +X west), so the walk
## moves 12.2 east: straight from the lot's north edge to the entrance, between the canopy posts,
## clear of the loading apron and the truck corridors (local x -8.2..2.6).
const WAREHOUSE_WALK_SHIFT := -12.2

func warehouse_entrance_walk(town: Node3D, _game) -> void:
	var walk: MeshInstance3D = town.get_node("Warehouse entrance connection")
	var source: ArrayMesh = walk.mesh
	var moved := ArrayMesh.new()
	for surface in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in vertices.size():
			vertices[i].x += WAREHOUSE_WALK_SHIFT
		arrays[Mesh.ARRAY_VERTEX] = vertices
		moved.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays)
		moved.surface_set_material(surface, source.surface_get_material(surface))
	walk.mesh = moved
	print("warehouse_entrance_walk: ", walk.get_aabb())


## The east delivery lot's parked car stood 2 m (at its door) from the player's default start on
## the supermarket walk (main.gd spawn_position()), so the first E or tap boarded it (found by the
## touch-controls check, 14 Nov 2026). It moves one bay south in the same row: its door is then
## 5.6 m away, past the 5.2 m boarding reach (vehicle_controls.gd BOARD_DISTANCE); the next bays
## south are on the lot's drive or taken by the truck.
func spawn_clear_car(town: Node3D, _game) -> void:
	var car := town.get_node("Vehicles/Parked car (east delivery)") as Node3D
	var parent := car.get_parent() as Node3D
	var place := parent.transform * car.transform  # town frame, as in parked_vehicles()
	place.origin.z -= 3.4                         # town units: one bay
	car.transform = parent.transform.affine_inverse() * place

## Lighter clay zoo animals (16 Nov 2026, docs/guides/ANIMAL_SYSTEM.md#clay-file-sizes-16-nov-2026):
## the clay builds now write each part's mesh to its own compressed file
## (tools/clay_save.gd, scenes/animals/clay_meshes/<animal>/<part>.res: compressed vertex
## attributes, distance LODs). Each zoo model (`ParkZoo/<Name>/Clay<Name>`, plain nodes since
## `clay_animals_unpacked`) takes those meshes in place of the copies base.scn embedded, part by
## part by name; nodes, transforms, materials and bodies stay. base.scn then names the mesh files,
## so a rebuilt clay animal reaches the zoo without a new step.
func clay_meshes_external(town: Node3D, _game) -> void:
	var zoo: Node3D = town.get_node("ParkZoo")
	var animals := {"Lion": "lion"}
	for name: String in CLAY_REPLACEMENTS:
		animals[name] = CLAY_REPLACEMENTS[name][0]
	for name: String in CLAY_NEW_SPECIES:
		animals[name] = CLAY_NEW_SPECIES[name][0]
	for name: String in animals:
		var model: Node3D = zoo.get_node("%s/Clay%s" % [name, name.replace(" ", "")])
		var path := "res://scenes/animals/%s_clay.tscn" % animals[name]
		if not ResourceLoader.exists(path):
			path = path.get_basename() + ".scn"
		var source: Node3D = load(path).instantiate()
		var swapped := 0
		for part: MeshInstance3D in source.find_children("*", "MeshInstance3D", true, false):
			var target := model.get_node(source.get_path_to(part)) as MeshInstance3D
			assert(target != null and part.mesh.resource_path.begins_with("res://scenes/animals/clay_meshes/"))
			target.mesh = part.mesh
			swapped += 1
		source.free()
		print("clay_meshes_external: %s takes %d part meshes from %s" % [town.get_path_to(model), swapped, path.get_file()])

## The zoo pig walks with moving legs (user, 16 Nov 2026, approving the pilot in
## docs/guides/ANIMAL_SYSTEM.md#clay-animal-animation-pilot-16-nov-2026): its static clay model
## `ParkZoo/Pig/ClayPig` is replaced by the skinned rig scenes/animals/pig_clay_rigged.scn (same
## model space, name and transform; Footprint body off as in _clay_roamer). The rig stays an
## instance, so a rebuilt rig (tools/build_pig_clay_rig.gd) reaches the zoo without a new step; it
## is not a `*_clay` scene, so unpack_clay_animals() and the web export filter leave it alone.
## Its ClayAnimator walks it from park_animals.gd's movement; Main's clay_life blinks it.
func pig_clay_walks(town: Node3D, _game) -> void:
	_clay_walker(town, "Pig", "pig")

## Every other clay zoo animal walks too (user, 16 Nov 2026: "can you do it to all the other
## animals?"): the same swap as `pig_clay_walks` for the lion and the clay animals of
## `clay_animals_roam`, each to its rig scenes/animals/<prefab>_clay_rigged.scn (built by
## tools/build_<prefab>_clay_rig.gd; record in docs/guides/ANIMAL_SYSTEM.md).
func clay_animals_walk(town: Node3D, _game) -> void:
	var animals := {"Lion": "lion"}
	for name: String in CLAY_REPLACEMENTS:
		animals[name] = CLAY_REPLACEMENTS[name][0]
	for name: String in CLAY_NEW_SPECIES:
		animals[name] = CLAY_NEW_SPECIES[name][0]
	animals.erase("Pig")
	for name: String in animals:
		_clay_walker(town, name, animals[name])

## The approved clay tiger (user, 17 Nov 2026: "rig it first then replace the zoo tiger", the
## same height as the zoo tiger) takes the place of the wandering ParkZoo/Tiger, the last wild
## animal still built from pieces: same name, home in Wildlife Plains, facing, child index, word
## and park_animals.gd wandering, with its soles at the old tiger's level. Its model is the rig
## scenes/animals/tiger_clay_rigged.scn (tools/build_tiger_clay_rig.gd), so it walks and blinks
## like the other clay animals. _clay_roamer sizes it to the species height; the zoo shows every
## animal DISPLAY_SCALE bigger (animals_bigger), so it is brought to that here.
func tiger_clay_walks(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("Tiger")
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_box: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_box.position.y * old.scale.y
	print("TIGER CLAY WALKS: old tiger height %.3f, soles at %.3f" % [old_box.size.y * old.scale.y, sole_y])
	_clay_roamer(zoo, "Tiger", str(old.get_meta("word_key")), "tiger", Vector3(home.x, sole_y, home.z), old.rotation.y, old.get_index(), [old])
	var animal: Node3D = zoo.get_node("Tiger")
	var box: AABB = animal.call("_visible_bounds")
	var factor: float = Animals.display_height("Tiger", zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
	animal.scale *= factor
	animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * animal.scale)
	_clay_walker(town, "Tiger", "tiger")
	print("TIGER CLAY WALKS: height %.3f at %s" % [box.size.y * animal.scale.y, animal.position])

## The approved clay horse (user, 17 Nov 2026: "rig it and then replace the zoo horse", at the
## zoo horse's size, 2.4 town units: its species height times DISPLAY_SCALE) takes the place of
## the wandering ParkZoo/Horse on the farm, which was built from pieces: same name, home,
## facing, child index, word and park_animals.gd wandering, with its soles at the old horse's
## level. Its model is the rig scenes/animals/horse_clay_rigged.scn
## (tools/build_horse_clay_rig.gd), so it trots and blinks like the other clay animals. The same
## steps as `tiger_clay_walks`.
func horse_clay_walks(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("Horse")
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_box: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_box.position.y * old.scale.y
	print("HORSE CLAY WALKS: old horse height %.3f, soles at %.3f" % [old_box.size.y * old.scale.y, sole_y])
	_clay_roamer(zoo, "Horse", str(old.get_meta("word_key")), "horse", Vector3(home.x, sole_y, home.z), old.rotation.y, old.get_index(), [old])
	var animal: Node3D = zoo.get_node("Horse")
	var box: AABB = animal.call("_visible_bounds")
	var factor: float = Animals.display_height("Horse", zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
	animal.scale *= factor
	animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * animal.scale)
	_clay_walker(town, "Horse", "horse")
	print("HORSE CLAY WALKS: height %.3f at %s" % [box.size.y * animal.scale.y, animal.position])

## The clay capybara walks and blinks (user, 17 Nov 2026: "rig the capybara so it walks and
## blinks"; home: Wildlife Plains; a study word, `capybara`, added to data/words.json the same
## day). The still display ParkZoo/CapybaraClayDisplay on the strip inside the gate goes; a
## wandering ParkZoo/Capybara takes its place in Wildlife Plains, in the open front of the zone
## between the lion's and the tiger's homes, facing the gate, with its soles at the level of the
## zone's other animals. Its model is the rig scenes/animals/capybara_clay_rigged.scn
## (tools/build_capybara_clay_rig.gd). Shown at the species height times DISPLAY_SCALE like every
## zoo animal (about 0.975: park_animals.gd ANIMAL_HEIGHTS "Capybara"). The same steps as
## `tiger_clay_walks`.
func capybara_clay_walks(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("CapybaraClayDisplay")
	var index := old.get_index()
	var tiger: Node3D = zoo.get_node("Tiger")
	var tiger_box: AABB = tiger.call("_visible_bounds")
	var sole_y: float = tiger.position.y + tiger_box.position.y * tiger.scale.y
	var home := Vector3(-67.8, sole_y, 120.0)
	_clay_roamer(zoo, "Capybara", "capybara", "capybara", home, 0.0, index, [old])
	var animal: Node3D = zoo.get_node("Capybara")
	var box: AABB = animal.call("_visible_bounds")
	var factor: float = Animals.display_height("Capybara", zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
	animal.scale *= factor
	animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * animal.scale)
	_clay_walker(town, "Capybara", "capybara")
	print("CAPYBARA CLAY WALKS: height %.3f at %s, soles at %.3f" % [box.size.y * animal.scale.y, animal.position, sole_y])

## Replaces ParkZoo/<name>/Clay<Name>, a static clay model, with an instance of its skinned rig
## (same model space, so the same name and transform; Footprint body off as in _clay_roamer).
## The rig stays an instance and names its mesh files, so base.scn grows only by the overrides.
func _clay_walker(town: Node3D, name: String, prefab: String) -> void:
	var animal: Node3D = town.get_node("ParkZoo/" + name)
	var model_name := "Clay" + name.replace(" ", "")
	var old: Node3D = animal.get_node(model_name)
	var before: AABB = animal.call("_visible_bounds")
	var place := old.transform
	var index := old.get_index()
	animal.remove_child(old)
	old.free()
	var model: Node3D = load("res://scenes/animals/%s_clay_rigged.scn" % prefab).instantiate()
	model.name = model_name
	model.transform = place
	var footprint := model.get_node("Footprint") as CollisionObject3D
	footprint.collision_layer = 0
	footprint.collision_mask = 0
	animal.add_child(model)
	animal.move_child(model, index)
	model.owner = town
	print("clay walker %s: bounds %s -> %s" % [name, before, animal.call("_visible_bounds")])

## Static study of the user's rooster turnaround (approved 17 Nov 2026):
## scenes/animals/rooster_clay.tscn (scripts/characters/rooster_clay.gd), a new display on the
## farm lawn, right of the path from the farm gate and in front of the hen's home, facing the
## gate, 0.6 town units to the top of the comb (as built; user's choice). No word, no wandering,
## no animation; the farm's own animals stay as they are. Stored as plain nodes
## (unpack_clay_animals), because the web export leaves the clay prefab scenes out.
func rooster_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/rooster_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(72.5, 0.12, 103.5)
	model.rotation.y = PI
	model.owner = town
	unpack_clay_animals(town)

## Static study of the user's capybara turnaround (approved 17 Nov 2026 after the rebuild as
## lofted masses): scenes/animals/capybara_clay.tscn (scripts/characters/capybara_clay.gd), a new
## display on the wild-animal lawn (user's choice), on the grass strip just inside the gate,
## east of the gate walk and in front of the WILDLIFE PLAINS fence (outside the zones, so no
## wanderer meets its footprint), turned to face the gate, 0.95 town units to the top of the
## head (the zoo pig's height; user's choice). No word, no wandering, no animation. Stored as
## plain nodes (unpack_clay_animals), because the web export leaves the clay prefab scenes out.
func capybara_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/capybara_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-72.8, 0.12, 124.4)
	var to_gate := Vector3(-78.0, 0.12, 126.0) - model.position
	model.rotation.y = atan2(-to_gate.x, -to_gate.z)
	model.owner = town
	unpack_clay_animals(town)

## Static study of the user's monkey turnaround (approved 17 Nov 2026 after the head was rebuilt
## as one lofted mass): scenes/animals/monkey_clay.tscn (scripts/characters/monkey_clay.gd), a
## new display on the grass strip just inside the zoo gate, west of the gate walk and in front of
## the BAMBOO GROVE fence (the zoo monkey's zone; the capybara's spot mirrored across the walk,
## outside the zones, so no wanderer meets its footprint), turned to face the gate, 0.85 town
## units to the top of the tuft (the zoo monkey's species height, park_animals.gd). The zoo's
## own Monkey stays as it is. No word, no wandering, no animation. Stored as plain nodes
## (unpack_clay_animals), because the web export leaves the clay prefab scenes out.
func monkey_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/monkey_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(-83.2, 0.12, 124.4)
	var to_gate := Vector3(-78.0, 0.12, 126.0) - model.position
	model.rotation.y = atan2(-to_gate.x, -to_gate.z)
	model.owner = town
	unpack_clay_animals(town)

## Static study of the user's chick turnaround (approved 18 Nov 2026 after the head, body, crown
## and wings were rebuilt): scenes/animals/chick_clay.tscn (scripts/characters/chick_clay.gd), a
## new display on the farm lawn beside the clay rooster (user's choice), 0.8 town units toward
## the farm gate from it and a little forward, facing the gate like the rooster, 0.4 town units
## to the top of the crown feathers (as built; user's choice). No word, no wandering, no
## animation; the farm's own animals stay as they are. Stored as plain nodes
## (unpack_clay_animals), because the web export leaves the clay prefab scenes out.
func chick_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/chick_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(71.7, 0.12, 103.8)
	model.rotation.y = PI
	model.owner = town
	unpack_clay_animals(town)

## The clay hen (approved 24 Nov 2026): the clay rooster tweaked toward the user's hen
## turnaround, scenes/animals/hen_clay.tscn (scripts/characters/hen_clay.gd). One display on the
## farm lawn with the clay rooster and chick, 0.8 town units past the chick on the same row (the
## chick's spacing from the rooster), facing the gate like them, 0.5 town units to the top of the
## comb (as built). No word, no wandering, no animation; the farm's own hens stay as they are.
## Stored as plain nodes (unpack_clay_animals), because the web export leaves the clay prefab
## scenes out.
func hen_clay_display(town: Node3D, _game) -> void:
	var model: Node3D = load("res://scenes/animals/hen_clay.tscn").instantiate()
	town.get_node("ParkZoo").add_child(model)
	model.position = Vector3(70.9, 0.12, 103.6)
	model.rotation.y = PI
	model.owner = town
	unpack_clay_animals(town)

## The clay hen is the farm's hen (user, 25 Nov 2026: "the new hen should replace the old ones,
## remove all the old ones and related files"): the wandering ParkZoo/Hen, built from pieces
## (scenes/animals/hen.tscn, deleted the same day), takes the clay hen's body
## (scenes/animals/hen_clay.tscn) like `tiger_clay_walks`: same name, home, facing, child index,
## word and park_animals.gd wandering, the display height of every zoo hen (display_height("Hen")),
## soles where the old hen's were. The still display ParkZoo/HenClayDisplay goes (the hen now
## roams the farm). Not rigged yet, so it glides like the old hen. The barn step
## `roomier_hen_house` copies this hen for the hen house.
func hen_clay_roams(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("Hen")
	assert(old.scene_file_path == "res://scenes/animals/hen.tscn", "hen_clay_roams: ParkZoo/Hen is not the old hen")
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_box: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_box.position.y * old.scale.y
	print("HEN CLAY ROAMS: old hen height %.3f, soles at %.3f" % [old_box.size.y * old.scale.y, sole_y])
	_clay_roamer(zoo, "Hen", str(old.get_meta("word_key")), "hen", Vector3(home.x, sole_y, home.z), old.rotation.y, old.get_index(), [old, zoo.get_node("HenClayDisplay")])
	var animal: Node3D = zoo.get_node("Hen")
	var box: AABB = animal.call("_visible_bounds")
	var factor: float = Animals.display_height("Hen", zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
	animal.scale *= factor
	animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * animal.scale)
	unpack_clay_animals(town)
	print("HEN CLAY ROAMS: height %.3f at %s" % [box.size.y * animal.scale.y, animal.position])

## The clay monkey and the clay sheep are the zoo's monkey and the farm's sheep (user, 25 Nov 2026:
## "update the monkey and sheep"), like `hen_clay_roams`: ParkZoo/Monkey and ParkZoo/Sheep, built
## from pieces (scenes/animals/monkey.tscn, sheep.tscn), take the clay bodies
## (monkey_clay.tscn, sheep_clay.tscn) with the same name, home, facing, child index, word,
## park_animals.gd wandering and display height (display_height()), soles where the old ones'
## were. The still display ParkZoo/MonkeyClayDisplay inside the zoo gate goes (the monkey now
## roams the Bamboo Grove). Not rigged: park_animals.gd GAITS gives them a hop and sway.
func monkey_sheep_clay_roam(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	for spec in [["Monkey", "monkey", "MonkeyClayDisplay"], ["Sheep", "sheep", ""]]:
		var old: Node3D = zoo.get_node(spec[0])
		assert(old.scene_file_path == "res://scenes/animals/%s.tscn" % spec[1], "monkey_sheep_clay_roam: ParkZoo/%s is not the old one" % spec[0])
		var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
		var old_box: AABB = old.call("_visible_bounds")
		var sole_y: float = home.y + old_box.position.y * old.scale.y
		var old_height: float = old_box.size.y * old.scale.y
		var replaced: Array = [old]
		if spec[2] != "":
			replaced.append(zoo.get_node(spec[2]))
		_clay_roamer(zoo, spec[0], str(old.get_meta("word_key")), spec[1], Vector3(home.x, sole_y, home.z), old.rotation.y, old.get_index(), replaced)
		var animal: Node3D = zoo.get_node(spec[0])
		var box: AABB = animal.call("_visible_bounds")
		var factor: float = Animals.display_height(spec[0], zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
		animal.scale *= factor
		animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
		animal.set("home", animal.position)
		animal.set_meta("display_size", box.size * animal.scale)
		print("MONKEY SHEEP CLAY ROAM: %s old height %.3f, clay %.3f at %s" % [spec[0], old_height, box.size.y * animal.scale.y, animal.position])
	unpack_clay_animals(town)

## The supermarket's parking lot, where the welcome tutorial's market act starts (user, 18 Nov
## 2026): the white car moves south (to the player's right, clear of the store entrance): three
## bays from its first spot (spawn_clear_car already moved it one), since the next one is on the
## lot's drive (4.4 town units needed, 3 there); the delivery
## truck (Vehicles/Truck, a pickup) parks in the warehouse lot's west bay, half a unit west of the
## motorcycle's spot to clear the truck corridors,
## and every red motorcycle (motorcycle.tscn: the parked ones of parked_vehicles) leaves the map.
## BonBon's teal scooter (Vehicles/Motorcycle, scooter.tscn) stays: it is the town's motorcycle now.
const TRUCK_BAY := Vector3(-29.0, 0.06, 212.5)
const TRUCK_YAW := 90.0

func tutorial_lot_clear(town: Node3D, _game) -> void:
	var vehicles := town.get_node("Vehicles") as Node3D
	var car := vehicles.get_node("Parked car (east delivery)") as Node3D
	var place := vehicles.transform * car.transform
	place.origin.z -= 10.2
	car.transform = vehicles.transform.affine_inverse() * place
	# The truck's body centre goes on the bay the warehouse motorcycle used (as parked_vehicles()).
	var truck := vehicles.get_node("Truck") as Node3D
	var bounds := AABB()
	var first := true
	for collider in truck.get_node("StudyArea").get_children():
		if collider is CollisionShape3D and collider.shape is BoxShape3D:
			var box: AABB = collider.transform * AABB(-collider.shape.size * 0.5, collider.shape.size)
			bounds = box if first else bounds.merge(box)
			first = false
	var turn := Basis(Vector3.UP, deg_to_rad(TRUCK_YAW))
	var scale := (vehicles.transform * truck.transform).basis.get_scale()
	var centre := bounds.get_center() * scale
	# Its height above the ground stays; the lot is TRUCK_BAY.y above the old road spot.
	var spot := Vector3(TRUCK_BAY.x, (vehicles.transform * truck.transform).origin.y + TRUCK_BAY.y, TRUCK_BAY.z) - turn * Vector3(centre.x, 0, centre.z)
	truck.transform = vehicles.transform.affine_inverse() * Transform3D(turn.scaled(scale), spot)
	var removed := 0
	for vehicle in vehicles.get_children():
		if vehicle.scene_file_path == "res://scenes/props/vehicles/motorcycle.tscn":
			vehicles.remove_child(vehicle)
			vehicle.free()
			removed += 1
	print("tutorial_lot_clear: car moved, truck parked at the warehouse, %d motorcycles removed" % removed)

## The lagoon fish swims under the water (user, 23 Nov 2026): it sat on the surface and looked
## like an obstacle in the swan boat's way. Its highest point (dorsal fin) goes FISH_DIVE below the
## lagoon surface; the translucent lagoon shader (garden_water.gdshader) shows it through the water.
## The bed is 0.88 world units deep and the fish 1.01 tall, so the bottom of its belly sinks a
## little into the bed. Meta `figure_blocker` false keeps house_characters.gd solidify_figures()
## from giving it the solid FigureBlocker box that stopped the boat; its wander probe
## (park_animals.gd) now runs under the boat's hull, so neither stops the other.
const FISH_DIVE := 0.03

func fish_under_water(town: Node3D, _game) -> void:
	var fish := town.get_node("ParkZoo/Fish") as Node3D
	var water := town.get_node("PublicGarden/Public Garden lagoon") as MeshInstance3D
	var surface_y: float = (water.global_transform * water.get_aabb()).end.y
	var top_y := -INF
	for mesh: MeshInstance3D in fish.find_children("*", "MeshInstance3D", true, false):
		top_y = maxf(top_y, (mesh.global_transform * mesh.get_aabb()).end.y)
	var drop: float = (top_y - surface_y + FISH_DIVE) / fish.get_parent().global_basis.get_scale().y
	fish.position.y -= drop
	fish.set("home", fish.position)
	fish.set_meta("figure_blocker", false)
	print("fish_under_water: lowered %.3f (zoo units), top %.3f below the surface" % [drop, FISH_DIVE])

## The zoo plaza's two benches (zoo_zones, north of the cherry-tree planter) are removed (user,
## 23 Nov 2026). Each is four "Park bench*" boxes under ParkZoo/ZooZones; their colliders go with them.
func zoo_plaza_benches_removed(town: Node3D, _game) -> void:
	var root := town.get_node("ParkZoo/ZooZones")
	var removed := 0
	for node in root.get_children():
		if String(node.name).begins_with("Park bench") and node is Node3D \
				and absf(node.position.z - 108.7) < 1.0 and absf(node.position.x + 78.0) < 3.5:
			root.remove_child(node)
			node.free()
			removed += 1
	assert(removed == 8, "zoo_plaza_benches_removed: expected 8 bench parts, found %d" % removed)
	print("zoo_plaza_benches_removed: removed %d bench parts" % removed)

## The green "THE ZOO" welcome board on two posts outside the zoo, west of the entrance arch
## (user, 23 Nov 2026: remove it; the arch's own "THE ZOO" board names the zoo and keeps the
## sign_translations entry in use): the board, its label and both posts.
func zoo_welcome_sign_removed(town: Node3D, _game) -> void:
	var root := town.get_node("ParkZoo")
	var centre := Vector3(-87.0, 2.8, 129.0)
	var removed := 0
	for node in root.get_children():
		var title := String(node.name)
		# The board's own label is the only Label3D this close to it.
		var hit := title == "Zoo welcome" or title.begins_with("Welcome post") or node is Label3D
		if hit and node is Node3D and Vector2(node.position.x - centre.x, node.position.z - centre.z).length() < 3.0:
			root.remove_child(node)
			node.free()
			removed += 1
	assert(removed == 4, "zoo_welcome_sign_removed: expected 4 sign parts, found %d" % removed)
	print("zoo_welcome_sign_removed: removed %d sign parts" % removed)

## The zoo food booth (Feeding Time!, user design 24 Nov 2026; docs/guides/TOWN_DESIGN_BRIEF.md,
## "Zoo food booth and Feeding Time"): a small kiosk on the grass strip just inside the gate, west
## of the path in front of Wildlife Plains (zoo-local = town coordinates), its counter facing the
## path (-X). On the counter: a stack of paper bags ("Paper bags", the till's basket rack,
## data/shops.json store "zoo") and five open crates, one per food word (meat, apple, fish,
## carrot, bamboo), each a word root with its pick area, showing the supermarket's product
## models. A striped awning on four posts and an ANIMAL FOOD board (WorldSign). Nico stands
## behind the counter (a registry NPC, data/npcs.json nico, made at load, never baked).
## The zoo's footprint, fences, gate and planters are unchanged.
const BOOTH_FRONT := -75.35
const BOOTH_BACK := -73.0
const BOOTH_Z := Vector2(122.9, 125.45)
const BOOTH_FOODS := ["meat", "apple", "fish", "carrot", "bamboo"]

func zoo_food_booth(town: Node3D, game) -> void:
	var Art = preload("res://scripts/buildings/supermarket_products.gd")
	var Basket = preload("res://scripts/world/shopping_basket.gd")
	var WorldSign = preload("res://scripts/world/world_sign.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var ground := .12
	# Nothing of the zoo may stand where the booth goes (the lawn and zone grounds lie under it).
	var area := Rect2(BOOTH_FRONT - .3, BOOTH_Z.x, BOOTH_BACK - BOOTH_FRONT + .6, BOOTH_Z.y - BOOTH_Z.x)
	for node in zoo.find_children("*", "Node3D", true, false):
		var title := String(node.name)
		var local := zoo.to_local(node.global_position)
		if node is VisualInstance3D and not title.ends_with("lawn") and not title.begins_with("Zone ground") \
				and area.has_point(Vector2(local.x, local.z)):
			print("zoo_food_booth: in the way: %s at %s" % [zoo.get_path_to(node), zoo.to_local(node.global_position)])
	var root := Node3D.new()
	root.name = "ZooFoodBooth"
	zoo.add_child(root)
	var wood := Color("b5834f")
	var dark := Color("7a5232")
	var cream := Color("f3ead8")
	var green := Color("5f8f3a")
	var length := BOOTH_Z.y - BOOTH_Z.x
	var mid_z := (BOOTH_Z.x + BOOTH_Z.y) * .5
	# Counter: a wooden box with a cream band and a top slab overhanging the front.
	var top := ground + 1.0
	var counter_x := BOOTH_FRONT + .35
	_zz_part(root, "Booth counter", "box", Vector3(counter_x, (ground + top) * .5, mid_z), Vector3(.7, top - ground, length), wood, game)
	_zz_part(root, "Booth counter band", "box", Vector3(BOOTH_FRONT - .005, ground + .62, mid_z), Vector3(.02, .18, length - .1), green, game)
	_zz_part(root, "Booth counter top", "box", Vector3(counter_x - .05, top + .03, mid_z), Vector3(.86, .06, length + .1), Color("d9b07a"), game)
	_zz_solid(root, "Booth counter solid", Vector3(counter_x, ground + .6, mid_z), Vector3(.75, 1.2, length + .05))
	# Four posts and a back rail; a striped awning sloping down to the front.
	var roof_low := ground + 2.75
	var roof_high := ground + 3.15
	for x in [BOOTH_FRONT + .05, BOOTH_BACK - .05]:
		for z in [BOOTH_Z.x + .05, BOOTH_Z.y - .05]:
			var height: float = (roof_low if x < counter_x else roof_high) - ground
			_zz_part(root, "Booth post", "box", Vector3(x, ground + height * .5, z), Vector3(.1, height, .1), dark, game)
			_zz_solid(root, "Booth post solid", Vector3(x, ground + height * .5, z), Vector3(.14, height, .14))
	_zz_part(root, "Booth back rail", "box", Vector3(BOOTH_BACK - .05, ground + 1.0, mid_z), Vector3(.06, .08, length - .1), dark, game)
	_zz_solid(root, "Booth back solid", Vector3(BOOTH_BACK - .05, ground + 1.0, mid_z), Vector3(.12, 2.0, length - .1))
	for side in [-1.0, 1.0]:
		var z: float = BOOTH_Z.x + .05 if side < 0 else BOOTH_Z.y - .05
		_zz_solid(root, "Booth side solid", Vector3((counter_x + BOOTH_BACK) * .5, ground + 1.0, z), Vector3(BOOTH_BACK - counter_x, 2.0, .12))
	var depth := BOOTH_BACK - BOOTH_FRONT + .6
	var slope := atan2(roof_high - roof_low, BOOTH_BACK - BOOTH_FRONT)
	var stripes := 7
	for k in stripes:
		var z := BOOTH_Z.x - .15 + (length + .3) * (k + .5) / stripes
		var strip := _zz_part(root, "Booth awning", "box", Vector3((BOOTH_FRONT + BOOTH_BACK) * .5 - .15, (roof_low + roof_high) * .5 + .05, z),
				Vector3(depth / cos(slope), .05, (length + .3) / stripes), green if k % 2 == 0 else cream, game)
		strip.rotation.z = slope
	# The scalloped front edge of the awning.
	for k in stripes:
		var z := BOOTH_Z.x - .15 + (length + .3) * (k + .5) / stripes
		_zz_part(root, "Booth awning flap", "box", Vector3(BOOTH_FRONT - .45, roof_low - .06, z), Vector3(.03, .22, (length + .3) / stripes - .02), green if k % 2 == 0 else cream, game)
	# The board above the awning's front edge, lettered ANIMAL FOOD (translated at load).
	_zz_part(root, "Booth board", "box", Vector3(BOOTH_FRONT - .3, roof_low + .42, mid_z), Vector3(.06, .5, 2.1), cream, game)
	var label := WorldSign.make(root, "Booth sign", "ANIMAL FOOD", Vector3(BOOTH_FRONT - .34, roof_low + .42, mid_z), {"read": 9.0, "colour": Color("4f3a22"), "board": cream, "fit_width": 2.0})
	label.rotation.y = -PI / 2.0
	# The paper bags (the till's basket rack): a stack of folded bags and one standing open.
	var art = Art.new()
	var slots := []
	for i in 6:
		slots.append(BOOTH_Z.x + .25 + (length - .5) * i / 5.0)
	var bags := Node3D.new()
	bags.name = "Paper bags"
	bags.position = Vector3(counter_x - .05, top + .06, slots[0])
	root.add_child(bags)
	for i in 4:
		_zz_part(bags, "Folded bag", "box", Vector3(.05, .012 + i * .022, 0), Vector3(.22, .02, .32), Color("c9a477").darkened(.04 * (i % 2)), game)
	var open := MeshInstance3D.new()
	open.name = "Open bag"
	open.mesh = Basket.bag_mesh()
	open.position = Vector3(-.1, .1, 0)
	open.rotation.y = PI / 2.0
	open.scale = Vector3.ONE * 1.1
	bags.add_child(open)
	_pick_area(bags, Vector3(0, .25, 0), Vector3(.5, .55, .45))
	# The food crates, one word each.
	for i in BOOTH_FOODS.size():
		var key: String = BOOTH_FOODS[i]
		var crate := Node3D.new()
		crate.name = "Booth food " + key
		crate.position = Vector3(counter_x - .08, top + .06, slots[i + 1])
		crate.set_meta("word_key", key)
		crate.set_meta("learning_object", true)
		root.add_child(crate)
		_zz_part(crate, "Crate floor", "box", Vector3(0, .01, 0), Vector3(.36, .02, .36), Color("c8955c"), game)
		for side in [-1.0, 1.0]:
			_zz_part(crate, "Crate side", "box", Vector3(side * .17, .07, 0), Vector3(.02, .12, .36), Color("c8955c"), game)
			_zz_part(crate, "Crate side", "box", Vector3(0, .07, side * .17), Vector3(.36, .12, .02), Color("b07a45"), game)
		var mesh: ArrayMesh = art.model(key)
		var box := mesh.get_aabb()
		var grow := .17 / maxf(.001, maxf(box.size.x, maxf(box.size.y, box.size.z)))
		var spots := [Vector3(-.07, 0, -.07), Vector3(.07, 0, .06), Vector3(-.05, 0, .08), Vector3(.06, .05, -.05)]
		for j in spots.size():
			var item := MeshInstance3D.new()
			item.name = "%s %d" % [key, j + 1]
			item.mesh = mesh
			var turn := Basis(Vector3.UP, .9 * j + .3)
			var at: Vector3 = spots[j] + Vector3(0, .03 + j / 3 * .04, 0)
			item.transform = Transform3D(turn.scaled(Vector3.ONE * grow), at - turn * (Vector3(box.get_center().x, box.position.y, box.get_center().z) * grow))
			crate.add_child(item)
		_pick_area(crate, Vector3(0, .12, 0), Vector3(.38, .26, .38))
	print("zoo_food_booth: counter %.2f..%.2f x, %.2f..%.2f z; %d crates and the paper bags" % [BOOTH_FRONT, counter_x + .35, BOOTH_Z.x, BOOTH_Z.y, BOOTH_FOODS.size()])

## The booth board fits ANIMAL FOOD in every language (25 Nov 2026, check world_signs: English
## 2.09 m and COMIDA PARA ANIMALES 3.64 m over a 2.0 m fit width). zoo_food_booth gave the fit
## width in town units (the 2.1-unit board), but WorldSign takes world metres (town x 1.3): the
## board is 2.73 m wide, so the free width is 2.5 m. The sign keeps its 9 m letter height and may
## wrap to two lines (COMIDA PARA / ANIMALES); the board grows to two lines' height, its bottom
## edge staying on the awning's front edge. docs/guides/BUILDING_DESIGN_BLUEPRINT.md#sign-readability.
const BOOTH_BOARD_HEIGHT := .8

func zoo_food_booth_sign_fit(town: Node3D, game) -> void:
	var WorldSign = preload("res://scripts/world/world_sign.gd")
	var root: Node3D = town.get_node("ParkZoo/ZooFoodBooth")
	var board: MeshInstance3D = root.get_node("Booth board")
	var label: Label3D = root.get_node("Booth sign")
	var scale := label.global_transform.basis.get_scale().y
	var size: Vector3 = board.mesh.size
	var low := board.position.y - size.y * .5
	board.mesh = game.shared_box_mesh(Vector3(size.x, BOOTH_BOARD_HEIGHT, size.z))
	board.position.y = low + BOOTH_BOARD_HEIGHT * .5
	label.position.y = board.position.y
	var fit := (size.z - .16) * scale
	WorldSign.restyle(label, {"read": 9.0, "board": Color("f3ead8"), "fit_width": fit, "max_lines": 2})
	print("zoo_food_booth_sign_fit: board %.2f x %.2f m, sign em %.2f m, fit %.2f m, 2 lines" % [size.z * scale, BOOTH_BOARD_HEIGHT * scale, WorldSign.em_of(label), fit])

## A pick area (layer 2, as the basket's) so a click or a tap names the object.
func _pick_area(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var area := Area3D.new()
	area.name = "Pick area"
	area.collision_layer = 2
	area.collision_mask = 0
	area.monitoring = false
	area.position = at
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	area.add_child(shape)
	parent.add_child(area)

## Pastel ground tones (P3-23, decision D14: approved by the user 26 Nov 2026,
## docs/evidence/pastel-20261125/). Grass and sand are the shared files shaders/grass.tres and
## sand.tres (edited there); the road and paving materials are stored in this scene, one per old
## colour, and get a recoloured copy each (never changed in place).
const PASTEL_GROUND := {
	"road.gdshader": {"586b6e": Color("66767d"), "65777a": Color("72838a")},
	"paving.gdshader": {"d2cbb7": Color("e6dcc6"), "a8aba8": Color("c4c2bb"), "dbc8a6": Color("ead9b8")},
}

func pastel_ground(town: Node3D, _game) -> void:
	var copies := {}
	var count := 0
	for node: GeometryInstance3D in town.find_children("*", "GeometryInstance3D", true, false):
		var material := node.material_override as ShaderMaterial
		if material == null or material.shader == null:
			continue
		if not copies.has(material):
			copies[material] = null
			var table: Dictionary = PASTEL_GROUND.get(material.shader.resource_path.get_file(), {})
			var old = material.get_shader_parameter("base_color")
			if old is Color and table.has((old as Color).to_html(false)):
				var copy := material.duplicate() as ShaderMaterial
				copy.set_shader_parameter("base_color", table[(old as Color).to_html(false)])
				copies[material] = copy
		if copies[material] != null:
			node.material_override = copies[material]
			count += 1
	print("BASE pastel_ground: %d ground meshes, %d materials" % [count, copies.values().filter(func(c): return c != null).size()])


## School campus (6 Dec 2026, school steps campus_*): the School site bounds grow from the front
## block to the whole campus behind it, so room names (room_names.gd via site_at()) and the
## compact-layout binding say School anywhere on the campus. Measured from the baked unit.
func school_campus_site(town: Node3D, game) -> void:
	var school: Node3D = town.get_node_or_null("Buildings/School")
	if school == null or school.get_node_or_null("Campus") == null:
		push_error("base.gd school_campus_site: the school unit or its campus is not loaded")
		return
	var layout = game.reference_layout
	var whole: AABB = layout.bounds(school)
	var bounds: AABB = layout.site_bounds["School"]
	bounds = bounds.merge(AABB(Vector3(whole.position.x, bounds.position.y, whole.position.z), Vector3(whole.size.x, bounds.size.y, whole.size.z)))
	layout.site_bounds["School"] = bounds
	print("school_campus_site: School bounds %s" % bounds)

## The hospital (+9 x) and the warehouse (-8 x) moved outward to make room for the bigger school
## (14 Dec 2026; their own steps `moved_west` / `moved_east`). Their front lots, bay lines, parked
## vehicles, drives, entrance walks, the hospital's crossing, traffic light and street light, and the
## warehouse lot's tree go with them (scripts/buildings/site_move.gd; the road's centre line stays).
func hospital_warehouse_lots(town: Node3D, _game) -> void:
	var SiteMove := preload("res://scripts/buildings/site_move.gd")
	var hospital := SiteMove.move_area(town, [40.0, 199.95, 76.0, 222.0], 10.0, Vector3(9, 0, 0))
	var crossing := 0
	for i in range(2, 10):
		var stripe := town.get_node_or_null("Reference crossing%d" % i) as Node3D
		if stripe != null and not ("Reference crossing%d" % i) in hospital.map(func(line: String) -> String: return line.get_slice("  ", 0)):
			SiteMove.move(town, stripe, Vector3(9, 0, 0))
			crossing += 1
	var warehouse := SiteMove.move_area(town, [-64.0, 199.95, -18.0, 222.0], 10.0, Vector3(-8, 0, 0))
	print("BASE hospital_warehouse_lots: hospital %d + crossing %d, warehouse %d" % [hospital.size(), crossing, warehouse.size()])
	for line in hospital + warehouse:
		print("  moved ", line)

## The library moved into the bigger school (14 Dec 2026, scripts/buildings/school.gd step
## `library_move`): its old lot becomes lawn (user: "Remove it, leave lawn"). Its car park, bay lines,
## drive, entrance walk, parked car and its runtime outline (eave29..32, corner29..32)
## go; the lawn and Streetlight15 stay. The school's own outline (eave, eave2..4, corner,
## corner2..4) follows its ceilings and roof up 1.5 m (step `taller_ceilings`).
func school_library_lots(town: Node3D, game) -> void:
	var titles: Array = ["Library parking", "Library parking drive", "Library entrance connection",
		"Parking bay end line25", "Parking bay end line26", "Vehicles/Parked car (library)"]
	for n in range(83, 89):
		titles.append("Parking bay stripe%d" % n)
	for kind in ["eave", "corner"]:
		for n in range(29, 33):
			titles.append("Building outline %s%d" % [kind, n])
	var gone := 0
	for title in titles:
		var node := town.get_node_or_null(title) as Node3D
		if node == null:
			push_error("base.gd school_library_lots: %s not found" % title)
			continue
		# Drives and walks are built in place under a node at the origin: judge by their meshes.
		var at := town.to_local(node.global_position)
		var meshes: Array = node.find_children("*", "MeshInstance3D", true, false)
		if node is MeshInstance3D:
			meshes.append(node)
		if not meshes.is_empty():
			var box: AABB = meshes[0].global_transform * meshes[0].get_aabb()
			for mesh in meshes:
				box = box.merge(mesh.global_transform * mesh.get_aabb())
			at = town.global_transform.affine_inverse() * box.get_center()
		if at.x < 39.0 or at.x > 63.0 or at.z < 24.0 or at.z > 60.0:
			push_error("base.gd school_library_lots: %s is not on the library lot (%s)" % [title, at])
			continue
		node.get_parent().remove_child(node)
		node.free()
		gone += 1
	var raised := 0
	for kind in ["eave", "corner"]:
		for suffix in ["", "2", "3", "4"]:
			var piece := town.get_node_or_null("Building outline %s%s" % [kind, suffix]) as Node3D
			if piece == null:
				push_error("base.gd school_library_lots: Building outline %s%s not found" % [kind, suffix])
				continue
			var at := town.to_local(piece.global_position)
			if at.x < -3.0 or at.x > 23.0 or at.z < 220.0 or at.z > 240.0:
				push_error("base.gd school_library_lots: %s is not on the school (%s)" % [piece.name, at])
				continue
			if kind == "eave":
				piece.position.y += 1.5
			else:
				piece.scale.y *= 6.12 / 4.62
				piece.position.y *= 6.12 / 4.62
			raised += 1
	print("BASE school_library_lots: %d library pieces gone, %d school outline pieces raised" % [gone, raised])
	# The layout's Library site (its pivot pose for an absent unit, and the bounds that name the
	# HUD's place) moves with it, listed before the School so it wins inside the hall; the School's
	# bounds take in the sports hall (school.gd step `sports_hall`).
	var layout = game.reference_layout
	var move := Vector3(-19.5, 0, 235.84)
	var site: Dictionary = layout.sites["Library"]
	var pose: Transform3D = site.pose
	pose.origin += move
	site.pose = pose
	var bounds := {}
	for key in layout.site_bounds:
		if key == "Library":
			continue
		if key == "School":
			var library: AABB = layout.site_bounds["Library"]
			bounds["Library"] = AABB(library.position + move, library.size)
			var school: AABB = layout.site_bounds["School"]
			bounds["School"] = school.merge(AABB(Vector3(-17.5, school.position.y, 261.2), Vector3(55.0, school.size.y, 31.5)))
			continue
		bounds[key] = layout.site_bounds[key]
	layout.site_bounds = bounds
	print("BASE school_library_lots: Library site %s, School site %s" % [bounds["Library"], bounds["School"]])

## The school is rebuilt on one floor plan (15 Dec 2026, school.gd step `ground_up`): the library is
## the room x 25.57..37.5, z 242.2..257.5 (town) and its site's pose follows it; the School's bounds
## take in the whole new building. The school's old outline (eave, eave2..4, corner, corner2..4)
## traced the old front block and goes.
func school_library_room(town: Node3D, game) -> void:
	var gone := 0
	for kind in ["eave", "corner"]:
		for suffix in ["", "2", "3", "4"]:
			var piece := town.get_node_or_null("Building outline %s%s" % [kind, suffix]) as Node3D
			if piece == null:
				push_error("base.gd school_library_room: Building outline %s%s not found" % [kind, suffix])
				continue
			var at := town.to_local(piece.global_position)
			if at.x < -3.0 or at.x > 23.0 or at.z < 220.0 or at.z > 240.0:
				push_error("base.gd school_library_room: %s is not on the school (%s)" % [piece.name, at])
				continue
			piece.get_parent().remove_child(piece)
			piece.free()
			gone += 1
	var layout = game.reference_layout
	var site: Dictionary = layout.sites["Library"]
	var pose: Transform3D = site.pose
	var before := pose.origin
	pose.origin = Vector3(46.535, 0, 204.8)
	site.pose = pose
	var bounds := {}
	for key in layout.site_bounds:
		if key == "Library":
			continue
		if key == "School":
			var library: AABB = layout.site_bounds["Library"]
			bounds["Library"] = AABB(Vector3(25.57, library.position.y, 242.2), Vector3(11.93, library.size.y, 15.3))
			var school: AABB = layout.site_bounds["School"]
			bounds["School"] = school.merge(AABB(Vector3(-17.5, school.position.y, 221.0), Vector3(55.0, school.size.y, 72.5)))
			continue
		bounds[key] = layout.site_bounds[key]
	layout.site_bounds = bounds
	print("BASE school_library_room: %d outline pieces gone; Library pose %s -> %s, site %s, School site %s" % [gone, before, pose.origin, bounds["Library"], bounds["School"]])

## Fewer cars (user, 15 Dec 2026, phone lag: "check how many cars are there on the road, regular
## cars, not special ones, and cut it down by half"; "two school buses, remove one"; "in front of the
## warehouse a truck, a pickup and a regular car, and another one on the road: remove those two
## regular cars"). 16 regular cars become 8: the warehouse lot's car, all four road-side cars
## (the north-west one is the warehouse's road one) and the bank, electronics and furniture lots'
## cars go; the player's car and the hospital, school, east delivery, sports, bakery, clothing and
## restaurant lots keep theirs. Of the two yellow buses at the school, Vehicles/Bus goes and the
## SchoolBus stays. Special vehicles (taxi, police car, ambulance, fire truck, trucks) are kept.
const FEWER_CARS_REMOVE := ["Parked car (warehouse)", "Road-side car (north west)", "Road-side car (north east)",
	"Road-side car (west)", "Road-side car (south)", "Parked car (bank)", "Parked car (electronics)",
	"Parked car (furniture)", "Bus"]

func fewer_cars(town: Node3D, _game) -> void:
	var vehicles := town.get_node("Vehicles") as Node3D
	var gone := []
	for title in FEWER_CARS_REMOVE:
		var node := vehicles.get_node_or_null(title)
		if node == null:
			push_error("base.gd fewer_cars: Vehicles/%s not found" % title)
			continue
		vehicles.remove_child(node)
		node.free()
		gone.append(title)
	var cars := vehicles.get_children().filter(func(n): return str(n.get_meta("word_key", "")) == "car")
	print("fewer_cars: removed %s; %d regular cars left" % [gone, cars.size()])

## Outdoor dressing between the buildings (15 Dec 2026; scripts/buildings/outdoor_dressing.gd):
## kerbs round the car parks, paved forecourts, bollards, hedges, planting beds, street trees and
## tree groups, benches with bins and post lamps, all outside the loop road and clear of doors,
## drives, vehicles, minigame spots and the airfield. One `OutdoorDressing` node holds them.
func outdoor_dressing(town: Node3D, game) -> void:
	preload("res://scripts/buildings/outdoor_dressing.gd").build(town, game)

## Gazebo roof (15 Dec 2026; design brief "Outdoor dressing", open since the 25 Oct audit: "dark
## slivers visible around roof edge"). The eave under the eight-sided terracotta cap was a round
## disc (64 sides, radius 3.9) that bulged past the cap's flat sides and hung below it as a
## second, round roof, its top 0.1 above the cap's base. The disc becomes an eight-sided cream
## eave board with the cap's outline, centred over the deck with its top at the cap's base (the
## cap was already centred). Sizes, posts, the "roof" word area and both roof collisions stay.
func gazebo_roof(town: Node3D, game) -> void:
	var site := town.get_node("RelocatedSites/Gazebo")
	var cap := town.get_node("Map facades/GAZEBO/Faceted roof cap") as MeshInstance3D
	var eave: MeshInstance3D = null
	for child in site.get_node("Gazebo roof").get_children():
		if child is MeshInstance3D:
			eave = child
	var centre: Vector3 = (site.get_node("Gazebo deck").get_child(0) as Node3D).global_position
	var cone := cap.mesh as CylinderMesh
	var board := CylinderMesh.new()
	board.radial_segments = 8
	board.rings = 1
	board.height = (eave.mesh as CylinderMesh).height
	# Just inside the cap's lower edge, so the two never share an edge line.
	board.top_radius = cone.bottom_radius * 0.985
	board.bottom_radius = board.top_radius
	eave.mesh = board
	eave.material_override = game.material_for(preload("res://scripts/core/game_palette.gd").TRIM)
	var rise: float = town.global_transform.basis.get_scale().y
	var cap_moved := Vector2(centre.x - cap.global_position.x, centre.z - cap.global_position.z)
	var eave_moved := Vector2(centre.x - eave.global_position.x, centre.z - eave.global_position.z)
	cap.global_position = Vector3(centre.x, cap.global_position.y, centre.z)
	var base_y := cap.global_position.y - cone.height * 0.5 * rise
	eave.global_position = Vector3(centre.x, base_y - board.height * 0.5 * rise, centre.z)
	# Same turn as the cap, so the eight sides line up.
	eave.global_rotation = cap.global_rotation
	print("BASE gazebo_roof: eave board radius %.2f; cap moved %s, board moved %s (world), board top at the cap base, town y %.2f" % [
		board.top_radius, cap_moved, eave_moved, town.to_local(Vector3(centre.x, base_y, centre.z)).y])

## Outdoor clean-up (user list, 16 Dec 2026; docs/evidence/cleanup-outdoor-20261216/NOTES.md).
## Removed: the park's green "Central Park sign" board and its two posts on the lake path, and
## the cream "PARK" plaque floating at the lake edge (word "park") with its label; the stray
## crosswalk stripes, the grey "Street" slab (word "street"), the "MAIN STREET" street sign and
## pole and the bare traffic-light pole beside the home; the bench left of the school bus stop.
## The warehouse and clothing car parks stopped 2.4 m inside the loop road, 4 cm above the
## asphalt, leaving a raised grey step across the lanes: each pad now ends at the road's edge
## (z 205.4 / x -117.4), and its drive ribbon, which then showed as a strip in the road at a
## third height, is hidden (its collision and road metas stay for the map and checks).
const CLEANUP_NODES := ["Park sign post", "Park sign post2", "Central Park sign", "Park plaque",
	"PARK upgrade sign", "Crosswalk3", "Crosswalk4", "Crosswalk5", "Street", "Street Sign",
	"MAIN STREET upgrade sign", "Street sign pole", "Signal pole", "Signal lens", "Signal lens2",
	"Signal lens3", "Park bench13", "Park bench14", "Park bench15", "Park bench16"]

func outdoor_cleanup(town: Node3D, _game) -> void:
	var removed := 0
	for title in CLEANUP_NODES:
		var node := town.get_node_or_null(NodePath(title))
		if node == null:
			push_warning("outdoor_cleanup: %s not found" % title)
			continue
		node.get_parent().remove_child(node)
		node.free()
		removed += 1
	# [lot, drive, world axis, road-side edge, far edge]
	for lot in [["Warehouse parking", "Warehouse parking drive", "z", 205.4, 215.0],
			["Clothing parking", "Clothing parking drive", "x", -117.4, -127.0]]:
		var pad := town.get_node(NodePath(lot[0])) as Node3D
		var length: float = absf(float(lot[4]) - float(lot[3]))
		var centre: float = (float(lot[3]) + float(lot[4])) * .5
		# Both pads are turned 0 or -90 degrees: the world axis is local z or local x.
		var local_axis := 2 if absf(pad.basis.z[2 if lot[2] == "z" else 0]) > .5 else 0
		for child in pad.find_children("*", "", true, false):
			if child is MeshInstance3D and child.mesh is BoxMesh:
				var box := (child.mesh as BoxMesh).duplicate() as BoxMesh
				var size := box.size
				size[local_axis] = length
				box.size = size
				child.mesh = box
			elif child is CollisionShape3D and child.shape is BoxShape3D:
				var shape := (child.shape as BoxShape3D).duplicate() as BoxShape3D
				var extent := shape.size
				extent[local_axis] = length
				shape.size = extent
				child.shape = shape
		if lot[2] == "z":
			pad.position.z = centre
		else:
			pad.position.x = centre
		(town.get_node(NodePath(lot[1])) as Node3D).visible = false
		print("BASE outdoor_cleanup: %s now %.1f long on %s, centre %.2f; drive hidden" % [lot[0], length, lot[2], centre])
	print("BASE outdoor_cleanup: removed %d of %d nodes" % [removed, CLEANUP_NODES.size()])

## The "Central Park" board's text was a separate, unnamed Label3D in front of it, left floating
## over the lake path by outdoor_cleanup (render check, 16 Dec 2026): removed by its place.
func park_sign_label(town: Node3D, _game) -> void:
	var removed := 0
	for label in town.get_children():
		if label is Label3D and Vector2(label.position.x, label.position.z).distance_to(Vector2(-22.5, 84.0)) < .3:
			print("BASE park_sign_label: removing %s \"%s\"" % [label.name, label.text])
			town.remove_child(label)
			label.free()
			removed += 1
	if removed != 1:
		push_warning("park_sign_label: expected one label, removed %d" % removed)

## Raised drive stems (grey ground survey, 16 Dec 2026, docs/evidence/grey-ground-2-20261216/):
## each lot drive ribbon is 0.085 high, but five lots are 0.055 pads, so their drive ran on as a
## darker slab 3 cm proud across the lot (the airport's 6 m into it). Each drive now stops at the
## pad's road-side edge (where the pad shows past the sidewalk), the way outdoor_cleanup trimmed
## the warehouse and clothing lots: its vertices past that line move back onto it and drop to
## the pad's top, so the last stretch slopes gently down onto the pad. Mesh and collision change
## alike; the road crossing, sidewalk gap, metas and map points stay. The hospital drive already
## ends inside the sidewalk. The burger pad is in the burger unit (town z 46..56) and has no
## collision of its own (only an Area3D), so that drive's collision stays whole: it is the lot's
## floor for cars and the part2 drive check, 3 cm above the pad as before.
## [drive, world axis, edge (town), the side the road is on: -1 below the edge, +1 above,
##  trim the collision too]
const DRIVE_STEMS := [["Airport parking drive", "z", 213.0, -1, true], ["School parking drive", "z", 208.0, -1, true],
		["Police parking drive", "x", -120.5, 1, true], ["East delivery parking drive", "x", -120.0, 1, true],
		["Pizza and Burger parking drive", "z", 56.0, 1, false]]
const DRIVE_PAD_TOP := .055

func drive_stems(town: Node3D, _game) -> void:
	for stem in DRIVE_STEMS:
		var drive := town.get_node(NodePath(stem[0])) as MeshInstance3D
		var axis := 2 if stem[1] == "z" else 0
		# The ribbons are unrotated; convert the town edge into the drive's own frame.
		var edge: float = float(stem[2]) - drive.position[axis]
		var side: float = float(stem[3])
		var source: ArrayMesh = drive.mesh
		var trimmed := ArrayMesh.new()
		var moved := 0
		for surface in source.get_surface_count():
			var arrays := source.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			moved += _clamp_stem(vertices, axis, edge, side)
			arrays[Mesh.ARRAY_VERTEX] = vertices
			trimmed.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays)
			trimmed.surface_set_material(surface, source.surface_get_material(surface))
		drive.mesh = trimmed
		for shape_node in drive.find_children("*", "CollisionShape3D", true, false) if stem[4] else []:
			if shape_node.shape is ConcavePolygonShape3D:
				var shape := (shape_node.shape as ConcavePolygonShape3D).duplicate() as ConcavePolygonShape3D
				var faces := shape.get_faces()
				_clamp_stem(faces, axis, edge, side)
				shape.set_faces(faces)
				shape_node.shape = shape
		print("BASE drive_stems: %s ends at %s %.1f (%d vertices moved), aabb %s" % [stem[0], stem[1], stem[2], moved, drive.get_aabb()])

## Moves the points past the edge (on the far side from the road) back onto it, at the pad's top.
func _clamp_stem(points: PackedVector3Array, axis: int, edge: float, side: float) -> int:
	var moved := 0
	for i in points.size():
		if (points[i][axis] - edge) * side < -.001:
			points[i][axis] = edge
			points[i].y = DRIVE_PAD_TOP
			moved += 1
	return moved


## Town pass d (16 Dec 2026; docs/evidence/town-pass-d-20261216/NOTES.md). The lagoon's flower
## bed (Flower bed4 and its five blossoms 16-20, the only "flower" words in the park) lay under
## the Garden Charles walk and the rolling park ground that were laid over it later: the bed was
## buried and only the blossom tops poked through the walk, mostly unclickable. Bed and blossoms
## move 1.4 m south onto the lawn beside the walk and stand on the rolling ground, measured from
## its collision faces under each piece. Their words, sizes and spacing stay.
const FLOWER_BED_SHIFT := -1.4
func flower_bed_off_walk(town: Node3D, _game) -> void:
	var ground := _faces_in_town(town, "PublicGarden/Rolling park ground")
	var walk := _faces_in_town(town, "PublicGarden/Garden Charles walk")
	for name in ["Flower bed4", "Flower blossom16", "Flower blossom17", "Flower blossom18", "Flower blossom19", "Flower blossom20"]:
		var node := town.get_node(name) as Node3D
		var at := node.position + Vector3(0, 0, FLOWER_BED_SHIFT)
		var lift: float = _height_at(ground, at.x, at.z)
		assert(not is_nan(lift), "flower_bed_off_walk: no park ground under " + name)
		assert(is_nan(_height_at(walk, at.x, at.z)), "flower_bed_off_walk: still on the walk: " + name)
		# The originals stood on the old ground at y 0: keep their height above it.
		node.position = Vector3(at.x, at.y + lift, at.z)
		print("BASE flower_bed_off_walk: %s to %s (ground %.2f)" % [name, node.position.snappedf(0.01), lift])

## Garden bench 3 (north lawn of the lagoon) stood with its east leg on the edge of the Lagoon
## walk: the whole bench moves 0.8 m west onto the lawn; it keeps its facing and height.
func garden_bench3_off_walk(town: Node3D, _game) -> void:
	for name in ["Garden bench seat3", "Garden bench back3", "Garden bench leg5", "Garden bench leg6"]:
		(town.get_node("PublicGarden/" + name) as Node3D).position.x -= 0.8
	print("BASE garden_bench3_off_walk: seat at %s" % town.get_node("PublicGarden/Garden bench seat3").position)

## The gazebo's terracotta roof cap (Map facades/GAZEBO, made solid by solid_roofs) covers the
## "roof" word's eave board, so a click on the roof found the cap's RoofSolid, which has no word,
## and showed nothing: the gazebo journal chapter's "roof" could only be found from below. The
## cap's body now names the roof word root (vocabulary_root_path, read by
## interaction_controller.gd vocabulary_target); no mesh, collision or word changes.
func gazebo_roof_word(town: Node3D, _game) -> void:
	var roof := town.get_node("RelocatedSites/Gazebo/Gazebo roof")
	var bodies := town.get_node("Map facades/GAZEBO/Faceted roof cap").find_children("RoofSolid", "StaticBody3D", true, false)
	assert(bodies.size() == 1, "gazebo_roof_word: expected one RoofSolid under the cap")
	bodies[0].set_meta("vocabulary_root_path", bodies[0].get_path_to(roof))
	print("BASE gazebo_roof_word: %s -> %s" % [town.get_path_to(bodies[0]), bodies[0].get_meta("vocabulary_root_path")])

## Collision triangles (town coordinates) of every concave shape under `path`.
func _faces_in_town(town: Node3D, path: String) -> PackedVector3Array:
	var faces := PackedVector3Array()
	var to_town := town.global_transform.affine_inverse()
	for shape_node in town.get_node(path).find_children("*", "CollisionShape3D", true, false):
		if shape_node.shape is ConcavePolygonShape3D:
			var into: Transform3D = to_town * shape_node.global_transform
			for point in (shape_node.shape as ConcavePolygonShape3D).get_faces():
				faces.append(into * point)
	return faces

## Highest triangle top at town (x, z), or NAN where none lies above or below it.
func _height_at(faces: PackedVector3Array, x: float, z: float) -> float:
	var best := NAN
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(Vector3(x, 50, z), Vector3.DOWN, faces[i], faces[i + 1], faces[i + 2])
		if hit != null and (is_nan(best) or hit.y > best):
			best = hit.y
	return best

## The public garden's five benches carry the word "bench" on the seat plank only; the back
## board (the part seen first from behind) has a collider but no word, so a click on it showed
## nothing. Each back's body now names its own seat as the word root, as gazebo_roof_word does.
func garden_bench_backs_word(town: Node3D, _game) -> void:
	for suffix in ["", "3", "4", "5", "6"]:
		var seat := town.get_node("PublicGarden/Garden bench seat" + suffix)
		assert(str(seat.get_meta("word_key", "")) == "bench", "garden_bench_backs_word: seat%s has no bench word" % suffix)
		var bodies := town.get_node("PublicGarden/Garden bench back" + suffix).find_children("*", "StaticBody3D", true, false)
		assert(bodies.size() == 1, "garden_bench_backs_word: expected one body under back" + suffix)
		bodies[0].set_meta("vocabulary_root_path", bodies[0].get_path_to(seat))
	print("BASE garden_bench_backs_word: 5 bench backs name their seats")

## Painted road lines (user, 16 Dec 2026: "make sure all the roads are lined"). The loop road's
## own copy of road.gdshader paints an even dashed yellow centre line and a white line along each
## edge, stopped at every crossing and drive mouth (scripts/buildings/road_markings.gd). The 58
## separate yellow dash boxes it replaces go, so the road costs no extra draw calls.
func road_lines(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/road_markings.gd").build(town)

## The 22 planting beds of outdoor_dressing.gd read as bare brown slabs from farther than about
## 27 m, where render_culling hides their shrubs (plants draw nearer than pieces). Each soil slab
## becomes a low clipped ground cover in the shrubs' darker green, still one box and one range
## (PIECE_RANGE 120, as before), so the bed looks planted from the air and costs no extra draw.
## Up close the shrubs and roses rise out of it, lifted to stand on it.
func planting_bed_cover(town: Node3D, game) -> void:
	const COVER := Color("4f7a40")  # bush_species.gd's shrub green
	const HEIGHT := 0.3
	var beds := 0
	var plants := 0
	for root in town.get_node("OutdoorDressing").get_children():
		if not str(root.name).begins_with("Planting bed soil"):
			continue
		var mesh_node := root.get_child(0) as MeshInstance3D
		var size: Vector3 = (mesh_node.mesh as BoxMesh).size
		var inset := Vector3(0.2 if size.x > size.z else 0.3, 0.0, 0.3 if size.x > size.z else 0.2)
		var cover := Vector3(size.x - inset.x, HEIGHT, size.z - inset.z)
		mesh_node.mesh = game.shared_box_mesh(cover)
		mesh_node.material_override = game.material_for(COVER)
		root.position.y = HEIGHT * 0.5 - 0.02
		root.name = "Planting bed cover"
		beds += 1
		var area := AABB(root.position - size * 0.5 - Vector3(0, 1, 0), size + Vector3(0, 2, 0))
		for plant in town.get_node("OutdoorDressing").get_children():
			var title := str(plant.name)
			if (title.begins_with("Bed shrub") or title.begins_with("Bed rose bush")) and area.has_point(plant.position) and plant.position.y < 0.1:
				plant.position.y = HEIGHT - 0.12
				plants += 1
	assert(beds == 22, "planting_bed_cover: expected 22 planting beds, found %d" % beds)
	print("BASE planting_bed_cover: %d beds covered, %d shrubs lifted onto them" % [beds, plants])

## Hedges and shrubs along the loop road (user, 16 Dec 2026: "maybe some bushes", "make sure not to
## add too much stuff so that the game would be slow"; scripts/buildings/outdoor_dressing.gd
## plant_sidewalks()). Low groups on the lawn past the outer sidewalk, in the beds' greens and
## plant draw distance; record: TOWN_DESIGN_BRIEF.md "Road lines and planted beds".
func sidewalk_planting(town: Node3D, game) -> void:
	preload("res://scripts/buildings/outdoor_dressing.gd").plant_sidewalks(town, game)

## The sheep sculpted from the user's blueprint on 21 Dec 2026 ("add it to the game") takes the
## place of the 24 Nov clay sheep as ParkZoo/Sheep on the farm: same name, home, facing, child
## index, word, wandering and height. Its model is the rig scenes/animals/sheep_clay_rigged.scn
## (tools/build_sheep_clay.gd), so it walks on its legs, turns its head, bows to food and blinks
## like the other rigged animals. The same steps as `horse_clay_walks`.
func sheep_sculpted_walks(town: Node3D, _game) -> void:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node("Sheep")
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_box: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_box.position.y * old.scale.y
	_clay_roamer(zoo, "Sheep", str(old.get_meta("word_key")), "sheep", Vector3(home.x, sole_y, home.z), old.rotation.y, old.get_index(), [old])
	var animal: Node3D = zoo.get_node("Sheep")
	var box: AABB = animal.call("_visible_bounds")
	var factor: float = Animals.display_height("Sheep", zoo.global_basis.get_scale().y) / (box.size.y * animal.scale.y)
	animal.scale *= factor
	animal.position = Vector3(home.x, sole_y - box.position.y * animal.scale.y, home.z)
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * animal.scale)
	_clay_walker(town, "Sheep", "sheep")
	print("SHEEP SCULPTED WALKS: height %.3f at %s, soles at %.3f" % [box.size.y * animal.scale.y, animal.position, sole_y])

## The street and park benches (bench() in natural_town_layout.gd: a seat, a back and two legs, four
## "Park bench" word roots in a row) were plain planks: they get wooden slats on iron feet
## (22 Dec 2026, scripts/world/soft_kit.gd dress_bench()). Only the meshes change: names, words,
## colliders and seat tops stay, so sitting and clicking are as before.
func soft_benches(town: Node3D, _game) -> void:
	var kit = preload("res://scripts/world/soft_kit.gd").new()
	var dressed := 0
	for seat in town.find_children("Park bench*", "Node3D", true, false):
		if not _park_bench_part(seat, Vector3(2.0, .13, .55)):
			continue
		var at := seat.get_index()
		var row := seat.get_parent()
		var parts := [row.get_child(at + 1), row.get_child(at + 2), row.get_child(at + 3)]
		assert(_park_bench_part(parts[0], Vector3(2.0, .65, .12)), "soft_benches: no back after %s" % seat.name)
		for foot in [parts[1], parts[2]]:
			assert(_park_bench_part(foot, Vector3(.12, .46, .5)) and foot.position.distance_to(seat.position) < 1.0, "soft_benches: no legs after %s" % seat.name)
		kit.dress_bench(seat, parts[0], [parts[1], parts[2]])
		dressed += 1
	assert(dressed == 16, "soft_benches: expected 16 benches, found %d" % dressed)
	print("BASE soft_benches: %d benches with slats and iron feet" % dressed)

func _park_bench_part(node: Node, size: Vector3) -> bool:
	if not str(node.name).begins_with("Park bench"):
		return false
	var views := node.find_children("*", "MeshInstance3D", false, false)
	return views.size() == 1 and views[0].mesh is BoxMesh and (views[0].mesh as BoxMesh).size.is_equal_approx(size)

## Seaside village, first step (user, 22 Dec 2026: sky, sea, grass, streets and the home before any
## shop; docs/evidence/themes-20261222/README.md): sandy streets, car parks, walks and curbs, and a
## turquoise sea. Grass and sand are edited in shaders/grass.tres and sand.tres, the sky in
## data/day_night.json. The airport's runway and apron keep their grey.
func seaside_ground(town: Node3D, _game) -> void:
	var Seaside := preload("res://scripts/buildings/seaside.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var ground := Seaside.paint_ground(town, {
		"road.gdshader": {"66767d": Palette.SANDY_ROAD, "72838a": Palette.SANDY_ROAD.lightened(.06)},
		"paving.gdshader": {"e6dcc6": Palette.SANDY_PAVING, "ead9b8": Palette.SANDY_PAVING, "c4c2bb": Color("dccfb4")},
	}, {"road.gdshader": {"centre_paint": Palette.ROAD_PAINT, "edge_paint": Palette.ROAD_PAINT}})
	var sea := 0
	for path in ["Surrounding water", "Coastal shallows"]:
		sea += Seaside.paint_pieces(town.get_node(path), {"4f9eae": Palette.SEA, "8ccdc6": Palette.SEA_SHALLOWS})
	assert(ground > 0 and sea > 0, "seaside_ground: %d ground meshes, %d sea meshes" % [ground, sea])
	print("BASE seaside_ground: %d ground meshes, %d sea meshes" % [ground, sea])

## The hospital moved 9 m west and the warehouse 8 m east (hospital_warehouse_lots, 14 Dec 2026), but
## the stored site bounds stayed, so the place name under the player was wrong on one side of both.
func moved_site_bounds(_town: Node3D, game) -> void:
	var bounds: Dictionary = game.reference_layout.site_bounds
	for move in [["Hospital", 9.0], ["Warehouse", -8.0]]:
		var old: AABB = bounds[move[0]]
		bounds[move[0]] = AABB(old.position + Vector3(move[1], 0, 0), old.size)
	print("BASE moved_site_bounds: ", bounds["Hospital"], " ", bounds["Warehouse"])

## Outdoors round (approved by the user, 23 Dec 2026; docs/evidence/outdoors-20261223/README.md),
## all in scripts/buildings/seaside_outdoors.gd: street lamps, bins and bench feet in the seaside
## blue, three sailing boats off the south beach, lemon trees in blue pots along the car parks and
## wildflowers on the empty lawns.
func blue_street_iron(town: Node3D, game) -> void:
	preload("res://scripts/buildings/seaside_outdoors.gd").paint_iron(town, game)

func sailing_boats(town: Node3D, game) -> void:
	preload("res://scripts/buildings/seaside_outdoors.gd").new().boats(town, game)

func car_park_lemons(town: Node3D, game) -> void:
	preload("res://scripts/buildings/seaside_outdoors.gd").new().lemon_trees(town, game)

func wildflowers(town: Node3D, game) -> void:
	preload("res://scripts/buildings/seaside_outdoors.gd").new().wildflowers(town, game)

## Outdoors looks round (24 Dec 2026; docs/evidence/soft-outdoors-20261223/README.md), all in
## scripts/buildings/soft_outdoors.gd: parasols and planked piers on the beaches, a painted airstrip
## with lamps and a windsock, real ground and ponds in the zoo's pens, and a tiled gazebo.
func beach_life(town: Node3D, game) -> void:
	preload("res://scripts/buildings/soft_outdoors.gd").beach(town, game)

func painted_airstrip(town: Node3D, game) -> void:
	preload("res://scripts/buildings/soft_outdoors.gd").airstrip(town, game)

func zoo_ground(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_outdoors.gd").zoo(town)

func soft_gazebo(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_outdoors.gd").gazebo(town)

## Paths outside the park joined up (user, 24 Dec 2026: every path connected, no odd or extra ones).
func joined_paths(town: Node3D, game) -> void:
	preload("res://scripts/buildings/joined_paths.gd").build(town, game)

## The park as Boston's Public Garden (user, 23 Dec 2026; scripts/buildings/public_garden.gd): one joined
## network of walks, the statue's formal axis with bedding, two small fountains, lamps, benches, iron
## fence and gates, specimen trees and big willows at the water.
func boston_garden(town: Node3D, game) -> void:
	preload("res://scripts/buildings/public_garden.gd").new().build(town, game)

## The new Washington (user, 23 Dec 2026): everything of the old statue, its hidden parts included, makes
## way for scenes/landmarks/washington.tscn, which names the statue to show and brings its own solids.
## The word object WashingtonStatue ("statue") keeps its name, place and metas.
func washington_new(town: Node3D, _game) -> void:
	var old: Node3D = town.get_node("WashingtonStatue")
	var statue := Node3D.new()
	statue.transform = old.transform
	for meta in old.get_meta_list(): statue.set_meta(meta, old.get_meta(meta))
	var place := old.get_index()
	var parts := old.find_children("*", "", true, false).size()
	town.remove_child(old)
	old.free()
	statue.name = "WashingtonStatue"
	town.add_child(statue)
	town.move_child(statue, place)
	statue.add_child(load("res://scenes/landmarks/washington.tscn").instantiate())
	print("BASE washington_new: %d old parts gone, metas %s" % [parts, statue.get_meta_list()])

## Outdoors made lighter again (user, 24 Dec 2026: no lag) and the last odd paths put right: joined paving,
## simpler beach pieces, a crossing at the park's east gate (scripts/buildings/light_outdoors.gd).
func light_outdoors(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/light_outdoors.gd").build(town)

## The park fence's last bay off the pavement at the ring road's north-west bend.
func fence_corner(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/light_outdoors.gd").fence_corner(town)

## The last animals made of balls get clay models (user, 24 Dec 2026: "build the model for the cat and also
## few other alien looking animals that hasn't been upgraded"; docs/evidence/clay-small-animals-20261224/).
func cat_rabbit_mouse_walk(town: Node3D, _game) -> void:
	for spec in [["Cat", "cat"], ["Rabbit", "rabbit"], ["Field Mouse", "field_mouse"]]:
		_rigged_roamer(town, spec[0], spec[1])

## ParkZoo/<name> with the rig scenes/animals/<prefab>_clay_rigged.scn in place of its old model: same name,
## word, metas, home, facing, child index and shown size (display_height(), or `length` for an animal measured
## by its length), soles where the old ones were and a pick area round the new shape.
func _rigged_roamer(town: Node3D, name: String, prefab: String, length := 0.0) -> Node3D:
	var Animals = preload("res://scripts/world/park_animals.gd")
	var zoo: Node3D = town.get_node("ParkZoo")
	var old: Node3D = zoo.get_node(name)
	var home: Vector3 = old.get("home") if old.get("home") is Vector3 and old.get("home") != Vector3.ZERO else old.position
	var old_box: AABB = old.call("_visible_bounds")
	var sole_y: float = home.y + old_box.position.y * old.scale.y
	var facing := old.rotation.y
	var index := old.get_index()
	var animal := Node3D.new()
	animal.set_script(Animals)
	for meta in old.get_meta_list():
		if not str(meta).begins_with("compact_"): animal.set_meta(meta, old.get_meta(meta))
	zoo.remove_child(old)
	old.free()
	animal.name = name
	var model: Node3D = load("res://scenes/animals/%s_clay_rigged.scn" % prefab).instantiate()
	model.name = "Clay" + name.replace(" ", "")
	model.rotation.y = PI   # the clay models face -Z, wanderers +Z
	animal.add_child(model)
	zoo.add_child(animal)
	zoo.move_child(animal, index)
	var box: AABB = animal.call("_visible_bounds")
	var size: float = length / maxf(box.size.x, box.size.z) if length > 0.0 else Animals.display_height(name, zoo.global_basis.get_scale().y) / box.size.y
	animal.scale = Vector3.ONE * size
	animal.position = Vector3(home.x, sole_y - box.position.y * size, home.z)
	animal.rotation.y = facing
	animal.set("home", animal.position)
	animal.set_meta("display_size", box.size * size)
	var area := Area3D.new()
	area.name = "VocabularyArea"
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = box.size
	shape.position = box.get_center()
	area.add_child(shape)
	animal.add_child(area)
	for node: Node in [animal, model, area, shape]: node.owner = town
	print("RIGGED ROAMER: %s (%s) size %s at %s, was %s" % [name, prefab, box.size * size, animal.position, old_box.size * size])
	return animal


## The turtle and the fish have no species height: their `length` keeps them 0.78 high, as before.
const TURTLE_LENGTH := 1.2835
const FISH_LENGTH := 1.6459
## The old turtle stood on top of the lagoon: the clay one lies in it up to the belly, its legs paddling below.
const TURTLE_DIP := .235

## The clay turtle, snake and lagoon fish (24 Dec 2026, tools/build_water_animals_clay.gd,
## docs/evidence/clay-water-animals-20261224/). The fish's back fin stays as deep under the water as before
## (`fish_under_water`); the ten crabs change through scripts/world/crab.gd.
func turtle_snake_fish_clay(town: Node3D, _game) -> void:
	_rigged_roamer(town, "Snake", "snake")
	_rigged_roamer(town, "Fish", "fish", FISH_LENGTH)
	var turtle := _rigged_roamer(town, "Turtle", "turtle", TURTLE_LENGTH)
	turtle.position.y -= TURTLE_DIP
	turtle.set("home", turtle.position)
