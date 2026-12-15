extends RefCounted
## Hospital own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## hospital unit (scenes/town/hospital.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- hospital
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["solid_roofs", "coplanar_gaps", "coplanar_gaps_2", "rename_doctor_plush", "palette_snap", "doctor_li_outside", "bed_meshes_once", "moved_west"]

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
