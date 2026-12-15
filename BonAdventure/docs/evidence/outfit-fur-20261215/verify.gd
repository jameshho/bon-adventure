extends SceneTree
## Fur back after a hat (15 Dec 2026, user bug report and phone video): a player whose avatar has
## fur or spikes under hats (lion mane pressed, sheep wool pressed, crocodile spikes hidden; data
## plush_costumes.json "species") lost them for good after a hat outfit, even in an outfit without
## a hat or in their own look. Sits a lion player in the clothing-store cabin, tries Teacher, Pilot
## (cap), Teacher again and the own look, and checks the mane against a fresh Teacher and the bare
## sculpt; then the same for the crocodile's spikes and the sheep's wool. Also checks that every
## outfit in the picker has a name (the phone video showed the raw "electronics_shopkeeper").
## With a window it saves the mirror views to this folder as <VT_SHOT_TAG>_<step>.png.
## Uses Main and writes user://settings.json: run with an isolated HOME (README).
## HOME=<scratch>/home VT_FOCUS=clothing VT_SPAWN=none VT_SHOT_TAG=after godot --path . --audio-driver Dummy --resolution 1200x900 --script res://docs/evidence/outfit-fur-20261215/verify.gd
const PlushCostume := preload("res://scripts/characters/plush_costume.gd")
const BoothScript := preload("res://scripts/world/fitting_booth.gd")
const OutfitPicker := preload("res://scripts/ui/outfit_picker.gd")
const UiText := preload("res://scripts/language/ui_text.gd")
const DIR := "res://docs/evidence/outfit-fur-20261215/"
const MANE := ["Mane/Front", "Mane/Back"]
var failures := 0
var checks := 0
var game
var booth
var seat: Dictionary

func _initialize(): run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", label)

func frames(n: int) -> void:
	for i in range(n): await process_frame

func snap(step: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await frames(20)
	RenderingServer.force_draw(false)
	var tag := OS.get_environment("VT_SHOT_TAG")
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(DIR + (tag if tag != "" else "view") + "_" + step + ".png"))

func model() -> Node3D:
	return game.player.get_node("Visual/BonBon")

func dress(id: String) -> void:
	PlushCostume.dress_player(game.player, id)
	await frames(3)

## Highest point of the parts at `paths` in the model's space (the top of the mane or wool).
func top(paths: Array) -> float:
	var wearer := model()
	var best := -INF
	for path in paths:
		var node := wearer.get_node_or_null(NodePath(path)) as MeshInstance3D
		if node == null or node.mesh == null:
			continue
		var t: Transform3D = wearer.global_transform.affine_inverse() * node.global_transform
		for surface in node.mesh.get_surface_count():
			for v in node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				best = maxf(best, (t * v).y)
	return best

func meshes(paths: Array) -> Array:
	return paths.map(func(p): return (model().get_node(NodePath(p)) as MeshInstance3D).mesh)

func sit() -> void:
	game.player.global_position = seat.point + seat.forward * 0.9
	game.player.velocity = Vector3.ZERO
	await frames(4)
	check(game.interaction.activate_focus(), "sits on the cabin pouf")
	for i in range(240):
		await process_frame
		if booth.active: break
	check(booth.active, "picker opens once seated")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(10)
	for node in game.apartment.find_children("*", "Node3D", true, false):
		if node.get_script() == BoothScript:
			booth = node
			break
	if booth != null:
		for s in game.seating.seats:
			if s.node == booth.pouf:
				seat = s
	check(booth != null and not seat.is_empty(), "a fitting cabin with a seat is in the clothing store")
	if seat.is_empty():
		finish()
		return

	# 0. Every outfit the picker lists has a name in the phrases (not its raw id).
	for id in PlushCostume.outfit_ids():
		check(UiText.has("outfits." + UiText.slug("BonBon's own look" if id == "" else id)), "outfit '%s' has a name" % id)

	# 1. The lion, as in the phone video: Teacher, Pilot (cap), Teacher again, own look.
	game.player.set_avatar(load("res://scenes/characters/lion_plush.tscn"))
	await frames(4)
	var bare_top := top(MANE)
	var bare_meshes := meshes(MANE)
	await sit()
	await snap("1_lion_own")
	await dress("teacher")
	var teacher_top := top(MANE)
	await snap("2_lion_teacher")
	await dress("pilot")
	var pilot_top := top(MANE)
	await snap("3_lion_pilot")
	check(pilot_top < teacher_top - 0.03, "the pilot's cap presses the mane (%.3f under %.3f)" % [pilot_top, teacher_top])
	await dress("teacher")
	await snap("4_lion_teacher_again")
	check(absf(top(MANE) - teacher_top) < 0.002, "Teacher after Pilot: the mane is back to its height (%.3f, fresh %.3f)" % [top(MANE), teacher_top])
	await dress("gardener")
	await dress("")
	await snap("5_lion_own_again")
	check(meshes(MANE) == bare_meshes and absf(top(MANE) - bare_top) < 0.0001, "own look after hats: the bare mane is back")
	booth.cancel()
	for i in range(240):
		await process_frame
		if not game.player.seated and not game.player.sit_transition: break

	# 2. The crocodile's spikes (hidden under hats) and the sheep's wool (pressed).
	game.player.set_avatar(load("res://scenes/characters/crocodile_plush.tscn"))
	await frames(4)
	var spikes := model().get_node("Head/Spikes") as Node3D
	await dress("police")
	check(not spikes.visible, "the police cap hides the crocodile's spikes")
	await dress("teacher")
	check(spikes.visible, "Teacher after Police: the spikes are back")
	game.player.set_avatar(load("res://scenes/characters/sheep_plush.tscn"))
	await frames(4)
	var wool_bare := top(["Torso/Visual"])
	await dress("chef")
	var wool_chef := top(["Torso/Visual"])
	await dress("")
	check(wool_chef < wool_bare - 0.03 and absf(top(["Torso/Visual"]) - wool_bare) < 0.0001, "the sheep's wool comes back after the chef's hat (%.3f, %.3f, %.3f)" % [wool_bare, wool_chef, top(["Torso/Visual"])])
	finish()

func finish() -> void:
	print("outfit fur: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
