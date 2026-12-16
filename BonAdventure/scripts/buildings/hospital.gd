extends RefCounted
## Hospital own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## hospital unit (scenes/town/hospital.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- hospital
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["solid_roofs", "coplanar_gaps", "coplanar_gaps_2", "rename_doctor_plush", "palette_snap", "doctor_li_outside", "bed_meshes_once", "moved_west", "exterior_pass"]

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
