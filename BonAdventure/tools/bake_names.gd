extends RefCounted
## Names for the pieces a bake adds, and the guard that no saved piece gets lost (24 Dec 2026).
## Godot names an unnamed node, or one whose name is taken, "@MeshInstance3D@4475" from a counter that
## starts low in every run and does not look at names a loaded scene brought along. Two children
## with one name push each other out: the home's bake lost its flowers and blue band that way
## (docs/evidence/soft-interiors-20261223/README.md). Used by tools/bake_unit.gd:
##   start()   automatic names go on above every number saved in the town
##   add()     a merged piece gets the first free plain name ("Baked room 7")
##   watch()   remembers nodes; missing() names those that dropped out without being removed,
##             saved merged pieces the loaded town lacks, and children that share a name

var _watched := {}
var _at_load: Array[String] = []

## Adds `piece` under `parent` as "<title>", "<title> 2" and so on: never the name of a node that is there.
static func add(parent: Node, piece: Node, title: String) -> void:
	var taken := {}
	for child in parent.get_children(true):
		taken[String(child.name)] = true
	var free := title
	var number := 1
	while taken.has(free):
		number += 1
		free = "%s %d" % [title, number]
	piece.name = free
	parent.add_child(piece)

## Moves the counter for automatic names past every number in the town.
static func start(town: Node) -> void:
	var top := 0
	for node in town.find_children("@*", "", true, false):
		top = maxi(top, String(node.name).get_slice("@", 2).to_int())
	var holder := Node.new()
	town.add_child(holder)
	var last := 0
	while last <= top:
		var probe := Node.new()
		holder.add_child(probe)
		last = String(probe.name).get_slice("@", 2).to_int()
		probe.free()
	town.remove_child(holder)
	holder.free()

## The merged pieces saved in the unit scene at `path` must be in the loaded town.
func compare_saved(town: Node, path: String, parts: Array) -> void:
	if not ResourceLoader.exists(path):
		return
	var places := {}
	for part in parts:
		places[String(part).replace("/", "__")] = String(part)
	var state: SceneState = (load(path) as PackedScene).get_state()
	for i in state.get_node_count():
		for j in state.get_node_property_count(i):
			if state.get_node_property_name(i, j) != "metadata/baked_merge":
				continue
			var saved := String(state.get_node_path(i)).trim_prefix("./")
			var first := saved.get_slice("/", 0)
			var place: String = places.get(first, first) + saved.substr(first.length())
			if town.get_node_or_null(NodePath(place)) == null:
				_at_load.append("%s (saved in %s, not in the loaded town)" % [place, path.get_file()])

## Remembers `top` and everything under it.
func watch(top: Node) -> void:
	for node in [top] + top.find_children("*", "", true, false):
		if not _watched.has(node.get_instance_id()):
			_watched[node.get_instance_id()] = String(node.name) if node == top else "%s/%s" % [top.name, top.get_path_to(node)]

## What is wrong now (internal nodes, such as a skeleton's, are listed too), one line each; empty when all is well. A node that was freed or taken out of its
## parent was removed on purpose; one that still has a parent which does not list it was pushed out.
func missing(tops: Array) -> Array[String]:
	var wrong := _at_load.duplicate()
	var lists := {}
	for id in _watched:
		var node := instance_from_id(id) as Node
		if node == null or node.is_queued_for_deletion() or node.get_parent() == null:
			continue
		var parent := node.get_parent()
		if not lists.has(parent):
			var children := {}
			for child in parent.get_children(true):
				children[child] = true
			lists[parent] = children
		if not lists[parent].has(node):
			wrong.append("%s (pushed out by another \"%s\")" % [_watched[id], node.name])
	for top: Node in tops:
		for parent in [top] + top.find_children("*", "", true, false):
			var names := {}
			for child in parent.get_children(true):
				if names.has(child.name):
					wrong.append("%s/%s (two children with this name)" % [top.name if parent == top else "%s/%s" % [top.name, top.get_path_to(parent)], child.name])
				names[child.name] = true
	return wrong
