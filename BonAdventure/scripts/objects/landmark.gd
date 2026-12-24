extends Node3D
## A landmark that stays visible to the edge of the view: render_culling.gd hides every mesh above
## HEAVY_TRIANGLES beyond 40 m, but skips what is marked as already ranged.
func _enter_tree() -> void:
	for view in find_children("*", "GeometryInstance3D", true, false): view.set_meta("range_trimmed", true)
