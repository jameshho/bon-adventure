extends Node3D
## Clay beach crab (word "crab"). The body is one shared mesh with painted colours, eyes included, built by
## tools/build_water_animals_clay.gd (24 Dec 2026), so each crab costs a single draw call.
## It faces local +Z and scuttles sideways along local X on a short line, pausing between
## runs; `home` is the centre of that line, as for the other wandering animals.
## Saved in the base world (first placed by the deleted coast.gd); the picking Area3D is a child of this word root.

const MESH := preload("res://scenes/animals/clay_meshes/crab/crab.res")

var home := Vector3.ZERO
var clock := 0.0
@export_range(0.0, 3.0) var radius := 0.7
@export_range(0.0, 3.0) var speed := 0.5
var _body: MeshInstance3D
var _player: Node3D

func _ready() -> void:
    set_meta("word_key", "crab")
    set_meta("display_size", Vector3(.62, .4, .4))
    _body = MeshInstance3D.new()
    _body.name = "Body"
    _body.mesh = MESH
    add_child(_body)
    var area := Area3D.new()
    area.name = "VocabularyArea"
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(.72, .42, .5)
    shape.shape = box
    shape.position = Vector3(0, .2, .06)
    area.add_child(shape)
    add_child(area)
    home = position
    clock = float(get_index()) * 2.3 + position.x * .37

func _process(delta: float) -> void:
    # Crabs are solid to the player (house_characters.gd FigureBlocker): wait rather than
    # scuttle into the learner and shove them.
    var next_clock := clock + delta * speed
    var next := home + basis.x.normalized() * sin(next_clock) * radius
    if not is_instance_valid(_player):
        _player = get_tree().get_first_node_in_group("player") as Node3D
    var player := _player
    if player != null and is_inside_tree() and get_parent() is Node3D:
        var gap: Vector3 = (get_parent() as Node3D).to_global(next) - player.global_position
        if absf(gap.y) < 2.5 and Vector2(gap.x, gap.z).length() < 1.4 and Vector2(gap.x, gap.z).length() < Vector2(global_position.x - player.global_position.x, global_position.z - player.global_position.z).length():
            return
    clock = next_clock
    # Runs and pauses: the sideways offset eases to rest at both ends of every swing.
    var swing := sin(clock)
    var moving := absf(cos(clock))
    position = next
    _body.position.y = absf(sin(clock * 14.0)) * .012 * moving
    _body.rotation.z = sin(clock * 14.0) * .03 * moving
