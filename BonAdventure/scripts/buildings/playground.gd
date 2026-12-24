extends RefCounted
## Playground own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## playground unit (scenes/town/playground.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- playground
## Never rename or remove a baked step (add a new one that undoes it).
const STEPS := ["solid_roofs", "coplanar_gaps", "coplanar_gaps_2", "palette_snap", "sunny_ground", "soft_play"]

## Collision for the decorative roofs and canopies (7 Nov 2026; scripts/buildings/roof_solids.gd).
func solid_roofs(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/roof_solids.gd").add(town, [
		"RelocatedSites/Playground/Playground equipment/West play tower/Roof eave",
		"RelocatedSites/Playground/Playground equipment/West play tower/Hipped roof",
		"RelocatedSites/Playground/Playground equipment/East play tower/Roof eave",
		"RelocatedSites/Playground/Playground equipment/East play tower/Hipped roof",
	])

## Faces that shared a plane and flickered are set apart (10 Nov 2026,
## scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "playground")

## Second pass: faces a first move brought into a new plane, and labels widened for translated
## text (10 Nov 2026, scripts/buildings/coplanar_gaps.gd).
func coplanar_gaps_2(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/coplanar_gaps.gd").separate(town, "playground", 2)


## Colours snapped to the game palette with the hue guard (P3-22, decision D14: approved by the
## user 26 Nov 2026 after the library/police trial; scripts/buildings/palette_snap.gd,
## docs/evidence/pastel-20261125/).
func palette_snap(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/palette_snap.gd").snap(town, "playground")

## Warm play sand instead of dark brown bark, so the swings and slides stand out (23 Dec 2026). Colours only.
func sunny_ground(town: Node3D, _game) -> void:
	var ground := town.get_node("RelocatedSites/Playground/Playground equipment/Playground safety surface") as MeshInstance3D
	var sand := ground.material_override.duplicate() as ShaderMaterial
	for paint in [["base_color", "f0cf93"], ["light_color", "f7deae"], ["shade_color", "dfb87a"]]:
		sand.set_shader_parameter(paint[0], Color(paint[1]))
	ground.material_override = sand

## Rounded wood, rope and seaside colours for all the equipment, a sandbox with a castle, a striped tent and
## calmer sand (24 Dec 2026; scripts/buildings/soft_outdoors.gd, docs/evidence/soft-outdoors-20261223/).
func soft_play(town: Node3D, _game) -> void:
	preload("res://scripts/buildings/soft_outdoors.gd").playground(town)
