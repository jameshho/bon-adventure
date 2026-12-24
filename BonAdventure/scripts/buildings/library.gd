extends RefCounted
## Library own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the
## library unit (scenes/town/library.scn).
## RETIRED 14 Dec 2026: the library moved into the school (scripts/buildings/school.gd step
## `library_move`); its nodes are now parts of the school unit and library.scn is deleted. These
## steps are kept as the record of how it was built; they no longer run. Change the library with a
## new step in school.gd.
## Bake (until 14 Dec 2026):  godot --headless --path . --script res://tools/bake_unit.gd -- library
## Finished steps are taken out by tools/retire_steps.py; git history has their code.
const STEPS := []

const FIGURE_LAYER: int = preload("res://scripts/characters/house_characters.gd").FIGURE_LAYER
const F := .04
const TIERS := [.14, .78, 1.42, 2.06]
## Categories (six since 16 Nov 2026, user: easier for 7-year-olds; Space, Geography, History and
## Stories were dropped, Travel and Nature added; 17 Nov 2026, user: Animals, Sports, Music, Food,
## Vehicles, Plants, each in the colour of the category it replaces, so no book fits two shelves):
## west wall front to back (three), then east wall back to front (three), all in the front three
## CASE_Z slots. id, sign text (English source, translated by data/sign_translations.json), colour,
## vocabulary word (data/words.json; the header is that word's object, step new_titles).
const CATEGORIES := [
	["animals", "ANIMALS", "4e8f3a", "animal"],
	["sports", "SPORTS", "d4572a", "sport"],
	["music", "MUSIC", "b2437e", "music"],
	["food", "FOOD", "c98d14", "food"],
	["vehicles", "VEHICLES", "2f6fb5", "vehicle"],
	["plants", "PLANTS", "3f9a6a", "plant"],
]
const CREAM := "f6efdf"
## The 18 picture books to sort (titles chosen by the user, 11, 16 and 17 Nov 2026), three per
## category; English source text, translated like signs (data/sign_translations.json).
const BOOKS := {
	"animals": ["Dogs", "Cats", "Elephants"],
	"sports": ["Soccer", "Basketball", "Tennis"],
	"music": ["Guitar", "Piano", "Drums"],
	"food": ["Pizza", "Cookies", "Cake"],
	"vehicles": ["Cars", "Trains", "Airplanes"],
	"plants": ["Flowers", "Trees", "Cactus"],
}
## Each title's vocabulary word (data/words.json; 17 Nov 2026, user: the book topics and the
## category names are tracked words). The display's and the cart's books carry it as word_key, and
## Library Helper records it (scripts/learning/library_session.gd; tools/vocabulary_report.gd).
const BOOK_WORDS := {
	"Dogs": "dog", "Cats": "cat", "Elephants": "elephant",
	"Soccer": "soccer", "Basketball": "basketball", "Tennis": "tennis",
	"Guitar": "guitar", "Piano": "piano", "Drums": "drum",
	"Pizza": "pizza", "Cookies": "cookie", "Cake": "cake",
	"Cars": "car", "Trains": "train", "Airplanes": "airplane",
	"Flowers": "flower", "Trees": "tree", "Cactus": "cactus",
}
const LIBRARIAN := "Librarian"

func _group(parent: Node3D, title: String, p := Vector3.ZERO, yaw := 0.0) -> Node3D:
	var node := Node3D.new()
	node.name = title
	parent.add_child(node, true)
	node.position = p
	node.rotation.y = yaw
	return node

## A word root drawn with the mesh kit: the word, the mesh and pick areas (layer 2, like the
## vocabulary prefabs); `picks` lists AABBs, empty = the whole mesh.
func item(parent: Node3D, title: String, word: String, mesh: ArrayMesh, p: Vector3, yaw: float, picks: Array = []) -> Node3D:
	var root := _group(parent, title, p, yaw)
	root.set_meta("word_key", word)
	root.set_meta("learning_object", true)
	var view := MeshInstance3D.new()
	view.name = "Model"
	view.mesh = mesh
	root.add_child(view)
	if picks.is_empty():
		picks = [mesh.get_aabb().grow(.01)]
	for k in picks.size():
		pick_area(root, picks[k], "Interaction" if k == 0 else "Interaction%d" % (k + 1))
	return root

func pick_area(root: Node3D, bounds: AABB, title := "Interaction") -> void:
	var area := Area3D.new()
	area.name = title
	area.collision_layer = 2
	area.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cube := BoxShape3D.new()
	cube.size = bounds.size
	shape.shape = cube
	shape.position = bounds.get_center()
	area.add_child(shape)
	root.add_child(area)

## A body that stops the player only (FIGURE_LAYER), so the pointer reaches what is on and in it.
func blocker(root: Node3D, bounds: AABB) -> void:
	var body := StaticBody3D.new()
	body.name = "Blocker"
	body.collision_layer = FIGURE_LAYER
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cube := BoxShape3D.new()
	cube.size = bounds.size
	shape.shape = cube
	shape.position = bounds.get_center()
	body.add_child(shape)
	root.add_child(body)

## A sign Label3D (English source text; sign_language.gd translates it at load) facing -Z.
func label(parent: Node3D, title: String, text: String, p: Vector3, height: float, tint: String) -> Label3D:
	var sign := Label3D.new()
	sign.name = title
	sign.text = text
	sign.font_size = 64
	sign.pixel_size = height / 64.0
	sign.outline_size = 8
	sign.outline_modulate = Color(Color(tint).darkened(.55), .8)
	sign.modulate = Color(CREAM)
	sign.position = p
	sign.rotation.y = PI
	parent.add_child(sign)
	return sign
const CART_LEAN := .18

# =============================================================================================
# rear_display (17 Nov 2026, user's marked-up top view): the two computer desks at the rear
# corners go (desks, chairs, monitors, keyboards); the NEW BOOKS display (with its book drop)
# moves back against the rear wall at DISPLAY_SPOT, east of the help desk; Rosa and the return
# cart stay beside it (ROSA_SPOT, CART_SPOT_2) with clear walks round them. The east framed print,
# which the display would hide, moves to the west end of the rear wall.
# =============================================================================================
const DISPLAY_SPOT := Vector3(-12.3, F, 51.885)
const ROSA_SPOT := Vector3(-14.5, F, 49.9)
const CART_SPOT_2 := Vector3(-16.9, F, 49.25)
