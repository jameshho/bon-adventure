extends RefCounted
## Home own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## home unit (scenes/town/home.scn).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- home
## Finished steps are taken out by tools/retire_steps.py; git history has their code.
const STEPS := []

## Plush scale, like the oak dining table (top 1.06, chairs 1.85 from the centre, seats 0.55): the
## seated plush players are about 1.7 tall.
const MAHJONG_TOP := 1.0
const MAHJONG_SEAT := 0.55
const MAHJONG_SEATS := [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)]
