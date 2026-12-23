extends Node
## "Play a door again". A replay starts from the flags that came before the door was first opened, so its puzzle is fresh,
## while the real progress is kept in `_backup` and put back exactly when the replay ends (door finished, or Back to my game).
## Nothing is written to the save file while a replay runs. The only thing kept from a replay is evidence.
## Where each door starts is in data/replay.json.

signal left               ## emitted by leave(false), after the real progress is back (tests use it)
var active := false
var door := 0
var headless := false     ## tests: do not change scene when the replay ends
var finish_delay := 6.0   ## seconds between finishing the door and going back (the last lines play out)
var _backup := {}
var _leaving := false
var _data := {}

func _ready() -> void:
	_data = LevelManager.read_json("res://data/replay.json").get("doors", {})
	EventBus.flag_set.connect(_on_flag)

func info(n: int) -> Dictionary:
	return _data.get(str(n), {})

# --- what the doors screen shows ------------------------------------------------------------------------------------

## The player's real progress, even while a replay is running.
func real_flags() -> Dictionary:
	return _backup.flags if active else GameState.flags

func real_items() -> Array:
	return _backup.items if active else Inventory.items

static func level_done(level: Dictionary, flags: Dictionary, items: Array) -> bool:
	for part in String(level.complete).split(",", false):
		var bits: PackedStringArray = part.strip_edges().split(":")
		if bits.size() != 2:
			return false
		if bits[0] == "flag" and not flags.has(bits[1]):
			return false
		if bits[0] == "item" and not items.has(bits[1]):
			return false
	return true

## "done", "current" or "locked" for door n (1-based), judged from the real progress.
func tile_state(n: int) -> String:
	var flags := real_flags()
	var items := real_items()
	for level in LevelManager.levels:
		if level_done(level, flags, items):
			if int(level.id) == n:
				return "done"
		else:
			return "current" if int(level.id) == n else "locked"
	return "done" if n <= LevelManager.levels.size() else "locked"

# --- starting and ending a replay -------------------------------------------------------------------------------------

## The flags a replay of door n starts from: every real flag set before the door was first opened.
func start_flags(n: int, real: Dictionary) -> Dictionary:
	var out := {}
	var entry: String = info(n).get("entry", "")
	if entry == "":
		return out
	for f in real:
		if f == entry:
			break
		out[f] = true
	return out

## The items a replay of door n starts with: the real ones, except what is found in door n or any door after it.
func start_items(n: int, real: Array) -> Array:
	var gone := []
	for k in _data:
		if int(k) >= n:
			gone.append_array(_data[k].get("items", []))
	return real.filter(func(i): return not i in gone)

func start_transform(n: int) -> Array:
	var d := info(n)
	if d.has("at"):     # World 2 doors: where the arch is, and the way to face it (degrees)
		return [d.at[0], d.at[1], d.at[2], deg_to_rad(d.get("yaw", 0.0))]
	if not d.has("z"):
		return []       # Door 001 starts at the spawn point
	return [0.0, 0.02, d.z, 1.5708 if d.side == "west" else -1.5708]

## From the pause menu pass the player (so the place is kept). From the main menu, leave it out: the saved game is used.
func start(n: int, player: Node3D = null, go := true) -> void:
	if not active:
		if player == null:
			if not SaveManager.load_game():
				SaveManager.new_game()
		elif player:
			var p := player.global_position
			GameState.player_transform = [p.x, p.y, p.z, player.rotation.y]
		_backup = {"flags": GameState.flags.duplicate(), "items": Inventory.items.duplicate(), "clues": Journal.found.duplicate(),
			"time": GameState.play_time, "at": GameState.player_transform.duplicate()}
	else:
		_keep_evidence()
	active = true
	_leaving = false
	door = n
	GameState.flags = start_flags(n, _backup.flags)
	Inventory.items = start_items(n, _backup.items)
	Journal.found = _backup.clues.duplicate()
	GameState.player_transform = start_transform(n)
	GameState.cutscene = false
	GameState.ui_open = false
	if go:
		SceneManager.start_game()

func _keep_evidence() -> void:
	for id in Journal.found:
		if Journal.catalog[id].get("evidence", false) and not id in _backup.clues:
			_backup.clues.append(id)

## Puts the real progress back, with any evidence found during the replay.
func restore() -> void:
	if not active:
		return
	_keep_evidence()
	GameState.flags = _backup.flags
	Inventory.items = _backup.items
	Journal.found = _backup.clues
	GameState.play_time = _backup.time
	GameState.player_transform = _backup.at
	GameState.cutscene = false
	GameState.ui_open = false
	get_tree().paused = false
	active = false
	door = 0
	_backup = {}

## Ends the replay and goes back to the real game, at the place the player left it.
func leave(go := true) -> void:
	if not active:
		return
	restore()
	SaveManager.save_game()
	if go:
		SceneManager.start_game()
	else:
		left.emit()

func _on_flag(_f: String) -> void:
	if not active or _leaving or door < 1 or door > LevelManager.levels.size():
		return
	if not GameState.check(LevelManager.levels[door - 1].complete):
		return
	_leaving = true
	EventBus.toast.emit("Door %03d replayed. Going back." % door)
	await get_tree().create_timer(finish_delay, false).timeout
	if active:
		leave(not headless)
