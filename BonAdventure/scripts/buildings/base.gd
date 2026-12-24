extends RefCounted
## Own script of the base world (scenes/town/base.scn; docs/guides/MODULAR_TOWN.md, "Changing the base world").
## Finished steps are retired (tools/retired_steps.json).
const STEPS := ["leafy_squares"]

## Car parks as small leafy squares (24 Dec 2026, docs/evidence/leafy-squares-20261224/).
func leafy_squares(town: Node3D, game) -> void:
	preload("res://scripts/buildings/leafy_squares.gd").new().build(town, game)
