extends RefCounted
## Hospital own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## hospital unit (scenes/town/hospital.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- hospital
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["solid_roofs", "coplanar_gaps", "coplanar_gaps_2", "rename_doctor_plush", "palette_snap", "doctor_li_outside", "bed_meshes_once", "moved_west", "exterior_pass", "shared_doors", "facade_word", "side_windows", "therapy_bar_solids", "seaside_front", "hospital_redraw", "soft_roof"]

## Collision for the decorative roofs and canopies (7 Nov 2026; scripts/buildings/roof_solids.gd).
func solid_roofs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/roof_solids.gd").add(town, [
		"Map facades/HOSPITAL/Hospital single canopy",
		"Map facades/HOSPITAL/Hospital canopy soffit",
	])

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "hospital")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "hospital", 2)

## Baked on 16 Nov 2026 (BonBon rename, user): gave the doctor plush named after the player
## character's old name its current name, "BonBonDoctor". The old name is no longer kept in
## the code (user: no trace of it), so a new run does nothing; nothing looks it up by name.
func rename_doctor_plush(_town: Node3D, _game) -> void:
	pass


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "hospital")

## Dr. Li stands outside, so she must be there while the hospital itself is not loaded (14 Dec 2026,
## closed-door buildings, docs/guides/MODULAR_TOWN.md): the NPC registry now makes her in the base
## world (data/npcs.json `dr_li`, node Buildings/DrLi) and her baked copy goes.
func doctor_li_outside(town: Node3D, _game) -> void:
	var baked := town.get_node_or_null("Buildings/Hospital/DrLi")
	if baked != null:
		baked.get_parent().remove_child(baked)
		baked.free()

## Four hospital beds were drawn twice: the merged copy of their pieces was saved, but the beds
## (prefabs inside the building's prefab) came back whole at every load (14 Dec 2026;
## tools/shell_bake.gd _retire()). Their own meshes are emptied here; the merged copy stays.
func bed_meshes_once(town: Node3D, game) -> void:
	var bake = load("res://tools/shell_bake.gd").new()
	bake.town = town
	bake.doors = game.doors
	bake._find_references()
	bake._find_script_names()
	var hospital := town.get_node("Buildings/Hospital")
	var pieces: Array[MeshInstance3D] = []
	bake._gather(hospital, hospital, pieces)
	for piece in pieces:
		if piece.owner != null and piece.owner.scene_file_path.ends_with("hospital_bed.tscn"):
			bake._retire(piece)

## The hospital moves 9 m west (+X), away from the school, which grows into the room (14 Dec 2026,
## bigger school; docs/guides/TOWN_DESIGN_BRIEF.md). Its lot, cars and crossing move in the base
## step `hospital_warehouse_lots`; its NPC spots in data/npcs.json moved with it.
const SHIFT := Vector3(9, 0, 0)

func moved_west(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/site_move.gd").move_unit(town, "hospital", SHIFT)

## Exterior pass (15 Dec 2026, one base / one roof edge / one sign height for the civic buildings;
## docs/guides/BUILDING_DESIGN_BLUEPRINT.md "Exterior pass", docs/evidence/exterior-civic-20261215/).
## The roof terrace's dark parapet copings become the shared trim coping (on the same parapet runs);
## the eave strips hidden inside the parapets go, and the two eaves still showing at the stair
## opening take the trim colour. Adds the stone plinth round the main block, the annex and the lift
## tower (stopping at the entrance); the entrance sign board and lettering go up 0.12 so the board
## sits 0.4 above the canopy (top 3.84). Rectangles were measured before `moved_west` (+9 X).
func exterior_pass(town: Node3D, game) -> void:
	var parts := preload("res://scripts/buildings/exterior_parts.gd")
	var trim := preload("res://scripts/buildings/exterior_trim.gd")
	var b := "Buildings/Hospital/"
	var odd := [b + "MainEave", b + "MainEave2", b + "MainEave4", b + "MainEave5", b + "AnnexEave2", b + "Azotea/ParapetCoping"]
	for i in range(2, 9):
		odd.append(b + "Azotea/ParapetCoping%d" % i)
	var gone: int = parts.remove(town, game, odd)
	var root := town.get_node("Buildings/Hospital") as Node3D
	# Eaves that show where the stair comes up to the terrace (no parapet there): same box, trim colour.
	var recoloured := 0
	for eave_name in ["MainEave3", "AnnexEave", "AnnexEave3"]:
		var eave := town.get_node_or_null(b + eave_name)
		if eave == null:
			push_warning("exterior pass: no node %s%s" % [b, eave_name])
			continue
		var box: AABB = parts.town_aabb(town, eave)
		parts.remove(town, game, [b + eave_name])
		var piece: Node3D = game.box(eave_name, Vector3.ZERO, box.size, preload("res://scripts/core/game_palette.gd").TRIM, "", false)
		piece.reparent(root, false)
		piece.transform = root.global_transform.affine_inverse() * town.global_transform * Transform3D(Basis.IDENTITY, box.get_center())
		piece.owner = town
		recoloured += 1
	trim.coping(game, root, parts.moved([
		[46.69, 220.70, 65.31, 221.20], [46.69, 252.90, 65.31, 253.40],     # front, back
		[46.70, 221.20, 47.20, 230.40], [46.70, 236.00, 47.20, 252.90],     # west, either side of the lift tower
		[64.80, 221.20, 65.30, 231.15], [64.80, 245.40, 65.30, 252.90],     # east
		[65.30, 244.90, 71.70, 245.40], [71.70, 236.00, 72.20, 245.40]], SHIFT.x), 18.12)  # annex
	trim.plinth(game, root, parts.moved([
		[47.17, 220.85, 54.20, 220.91], [57.80, 220.85, 64.83, 220.91],     # front, either side of the entrance
		[46.85, 220.82, 46.91, 230.24], [46.85, 236.16, 46.91, 253.25],     # west
		[41.34, 230.30, 41.40, 236.10], [41.34, 230.24, 46.91, 230.30], [41.34, 236.10, 46.91, 236.16],  # lift tower
		[46.91, 253.19, 65.09, 253.25],                                     # back
		[65.09, 220.82, 65.15, 231.11], [65.15, 231.05, 72.15, 231.11],     # east, annex end
		[72.09, 231.11, 72.15, 245.35], [65.15, 245.29, 72.09, 245.35], [65.09, 245.29, 65.15, 253.25]], SHIFT.x))
	var moved: int = parts.shift(town, ["Map facades/HOSPITAL/Hospital entrance fascia", "Map facades/HOSPITAL/Facade lettering"], Vector3(0, 0.12, 0))
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "hospital", 5)
	print("HOSPITAL exterior_pass: removed %d, recoloured %d eaves, moved %d sign parts, coping and plinth added" % [gone, recoloured, moved])

## The pharmacy door and the roof door become the shared door components (15 Dec 2026,
## docs/guides/DOORS.md; helpers in scripts/buildings/shared_doors.gd). The lift keeps its own
## doors (hospital_elevator.gd) and the entrance is the closed building's loading entrance.
## Component roots keep the old names (the old node was the leaf's pivot); the leaves are
## "PharmacyDoor leaf left/right" and "RoofDoor leaf", word "door".
## - PharmacyDoor (Pharmacy coordinates): the shopfront opening z 5.1..6.9 in the wall plane
##   x = 2.0, up to the shopfront frame at 2.95. The one 1.8 wide glass leaf becomes a glazed
##   double door; both leaves swing into the pharmacy (+x), as the old leaf did.
## - RoofDoor (Azotea coordinates): the stair house opening x 13.5..15.55 in the wall plane
##   z = 2.75 (0.3 thick), up to the wall head at 2.9. The old slab left 0.05 to 0.1 open at each
##   side; the door now fills the opening. Hinged at high x and swinging into the stair house
##   (-z), as before.
const HOSPITAL_DOOR_LEAF := Color("789993")
const HOSPITAL_DOOR_FRAME := Color("6c8989")

func shared_doors(town: Node3D, game) -> void:
	var Doors := preload("res://scripts/buildings/shared_doors.gd")
	var Palette := preload("res://scripts/core/game_palette.gd")
	var pharmacy: Node3D = town.get_node("Buildings/Hospital/Floor1/Pharmacy")
	var roof: Node3D = town.get_node("Buildings/Hospital/Azotea")
	var gone: int = Doors.remove(game, pharmacy, ["PharmacyDoor"]) + Doors.remove(game, roof, ["RoofDoor"])
	# Local +X = -z, front (+Z) = +x: into the pharmacy.
	Doors.place(pharmacy, Doors.DOUBLE, "PharmacyDoor", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(2.0, 0, 6.0)), {
		"width": 1.8, "height": 2.95, "wall_thickness": 0.14,
		"leaf_name": "PharmacyDoor leaf", "leaf_color": HOSPITAL_DOOR_LEAF, "frame_color": HOSPITAL_DOOR_FRAME, "handle_color": Palette.IRON,
		"vision_glass": true, "swing_to_front": true})
	Doors.place(roof, Doors.HINGED, "RoofDoor", Transform3D(Basis.IDENTITY, Vector3(14.525, 0, 2.75)), {
		"width": 2.05, "height": 2.9, "wall_thickness": 0.3,
		"leaf_name": "RoofDoor leaf", "leaf_color": HOSPITAL_DOOR_LEAF, "leaf_thickness": 0.08, "frame_color": HOSPITAL_DOOR_FRAME, "handle_color": Palette.IRON,
		"hinge": 1, "swing_to_front": false, "open_angle": 1.6})   # hinge RIGHT (high x), -z: into the stair house
	print("HOSPITAL shared_doors: %d old doors replaced" % gone)

## A click on the hospital's glass fronts shows the word "hospital" (15 Dec 2026). The solid
## bodies of the front and rear facade pieces (glass, sills, piers, lintels, headers, centre
## panels on all three floors) stand in front of the HOSPITAL map facade and carried no word,
## so the pick stopped on them (check map_facades, "street ray picks new facade HOSPITAL", known
## since 28 Oct). They now carry `exterior_word`, as the wall pieces of the shops do. The meta is
## on the body, not on the mesh node, so the bake still merges the meshes into the shell.
func facade_word(town: Node3D, _game) -> void:
	var hospital: Node3D = town.get_node("Buildings/Hospital")
	var word := String(town.get_node("Map facades/HOSPITAL").get_meta("exterior_word", "hospital"))
	var tagged := 0
	for floor_name in ["Floor1", "Floor2", "Floor3"]:
		for piece in hospital.get_node(floor_name).get_children():
			var title := String(piece.name)
			if not ["FacadeGlass", "FacadeSill", "FacadePier", "FacadeLintel", "FacadeHeader", "FacadeCenter"].any(func(prefix): return title.begins_with(prefix)):
				continue
			for body in piece.find_children("*", "StaticBody3D", false, false):
				body.set_meta("exterior_word", word)
				tagged += 1
	print("HOSPITAL facade_word: %d facade bodies show the word %s" % [tagged, word])

## The side windows match the front (16 Dec 2026, docs/evidence/cleanup-pizza-hospital-20261216/).
## The ward windows on the west and east faces (Floor1..3 "Glass*", 5.2 wide) had their mullions
## inside the glass in near-white, so they read as bare openings, and a pale grey sill bar
## (2ee21aa3, d6e2df, 7.7 wide, from the floor to the glass) under each. The front windows have a
## teal frame (6c8989) outside the glass and wall colour below. So: the sill bars take the wall
## colour (edf0e8) in the merged shell, or by material on a sill that kept its own mesh, and each
## side window gets the front's frame outside the glass: a rail along the top and bottom and a bar
## at each side and in the middle, written into the Baked shell (exterior_sides.gd piece(): no
## new node or draw).
const SIDE_FRAME := 0.1
const SIDE_WALL := Color("edf0e8")
const SIDE_SILL := Color("d6e2df")

func side_windows(town: Node3D, game) -> void:
	var Trim := preload("res://scripts/buildings/exterior_trim.gd")
	var hospital: Node3D = town.get_node("Buildings/Hospital")
	var roots := [hospital]
	var sides = preload("res://scripts/buildings/exterior_sides.gd").new(town, game, roots, hospital)
	var middle_x: float = (Trim._to_town(town, hospital) * Vector3.ZERO).x
	var wall_finish: Material = load("res://materials/palette/4132660a29e6ed35.tres")
	var windows := 0
	var recoloured := 0
	var own_sills := 0
	for floor_name in ["Floor1", "Floor2", "Floor3"]:
		var level: Node3D = hospital.get_node(floor_name)
		var floor_y: float = (Trim._to_town(town, level) * Vector3.ZERO).y
		for glass in level.get_children():
			if not glass is MeshInstance3D or not String(glass.name).begins_with("Glass") or glass.mesh == null:
				continue
			var box: AABB = Trim._to_town(town, glass) * (glass as MeshInstance3D).get_aabb()
			if box.size.x > 0.2 or box.size.z < 3.0:
				continue   # only the side faces' wide panes
			var face: float = box.get_center().x
			var out := 1.0 if face > middle_x else -1.0
			var z0 := box.position.z
			var z1 := box.end.z
			var y0 := box.position.y
			var y1 := box.end.y
			# The sill bar: same box as the window, 1.3 wider each side, from the floor to the glass.
			var sill := AABB(Vector3(face - 0.2, floor_y - 0.05, z0 - 1.35), Vector3(0.4, y0 - floor_y + 0.1, z1 - z0 + 2.7))
			recoloured += Trim.edit_shell(town, roots, SIDE_SILL, sill, "recolour", SIDE_WALL)
			var sill_node := level.get_node_or_null(String(glass.name).replace("Glass", "Sill"))
			if sill_node is MeshInstance3D and sill_node.mesh != null and (sill_node as MeshInstance3D).get_aabb().size.length() > 0.01:
				(sill_node as MeshInstance3D).material_override = wall_finish
				own_sills += 1
			sides.wall("x", face, out)
			var f := SIDE_FRAME * 0.5
			var d0 := box.size.x * 0.5
			var d1 := d0 + 0.06
			sides.piece(z0 - f, z1 + f, y0 - f, y0 + f, d0, d1, HOSPITAL_DOOR_FRAME)
			sides.piece(z0 - f, z1 + f, y1 - f, y1 + f, d0, d1, HOSPITAL_DOOR_FRAME)
			for u in [z0, (z0 + z1) * 0.5, z1]:
				sides.piece(u - f, u + f, y0 + f, y1 - f, d0, d1, HOSPITAL_DOOR_FRAME)
			windows += 1
	var counts: Dictionary = sides.commit()
	print("HOSPITAL side_windows: %d windows framed (%d boxes), %d sill triangles and %d own sills in wall colour" % [windows, counts.boxes, recoloured, own_sills])

## The third-floor therapy room's parallel bars (two rails on four posts) get thin collision
## (16 Dec 2026, user: the player walked through rails;
## docs/evidence/rails-collision-20261216/NOTES.md). Boxes in world metres as the rails scan
## measured them (floor 14.56); the 2.6 m walk between the bars stays open.
func therapy_bar_solids(town: Node3D, _game) -> void:
	var Solids := preload("res://scripts/buildings/roof_solids.gd")
	var room: Node3D = town.get_node("Buildings/Hospital/Floor3/Room3")
	var count := 0
	for x in [[76.05, "TherapyRail1", "TherapyPost3", "TherapyPost4"], [78.65, "TherapyRail-1", "TherapyPost", "TherapyPost2"]]:
		Solids.add_box(room.get_node(x[1]), "Therapy bar", AABB(Vector3(x[0] - .05, 15.925, 322.08), Vector3(.10, .13, 3.90)))
		for post in [[x[2], 325.85], [x[3], 322.20]]:
			Solids.add_box(room.get_node(post[0]), "Therapy bar post", AABB(Vector3(x[0] - .05, 14.56, post[1] - .05), Vector3(.10, 1.43, .10)))
		count += 3
	print("HOSPITAL therapy_bar_solids: %d boxes" % count)

## A friendlier front in the Seaside village colours (user, 22 Dec 2026): mint walls, coral bands and a coral entrance roof on white columns
## (scripts/buildings/seaside_fronts.gd).
func seaside_front(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/seaside_fronts.gd").new().hospital(town)

## The three floors redrawn inside: lower walls in each room's colour with a wooden handrail, quiet
## floors, plain ceilings, cabinets and plants (23 Dec 2026, scripts/buildings/hospital_redraw.gd).
func hospital_redraw(town: Node3D, game) -> void:
	preload("res://scripts/buildings/hospital_redraw.gd").new().build(town, game)

## Soft tiled roof in the town's roof colours (24 Dec 2026; scripts/buildings/town_roofs.gd).
func soft_roof(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/town_roofs.gd").unit(town, "hospital")
