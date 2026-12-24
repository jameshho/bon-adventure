extends RefCounted
## No limit on frames per second while a loading screen is up (the phone's 30, render_culling.gd, only
## makes it wait), and the limit back afterwards, whatever happens (24 Dec 2026): it is bound to the
## screen's node, so it also comes back when loading is broken off (the town left, the scene reloaded).
## A limit someone sets meanwhile stays. Several screens at once: back when the last one is done.
static var _limit := 0
static var _screens := {}

## No limit until `screen` is let go or leaves the tree.
static func lift(screen: Node) -> void:
	var id := screen.get_instance_id()
	if _screens.has(id):
		return
	if _screens.is_empty():
		_limit = Engine.max_fps
		Engine.max_fps = 0
	_screens[id] = true
	if not screen.tree_exiting.is_connected(_done.bind(id)):
		screen.tree_exiting.connect(_done.bind(id), CONNECT_ONE_SHOT)

## Loading is done (the screen itself still fades out).
static func restore(screen: Node) -> void:
	_done(screen.get_instance_id())

static func _done(id: int) -> void:
	if not _screens.erase(id) or not _screens.is_empty():
		return
	if Engine.max_fps == 0:
		Engine.max_fps = _limit
