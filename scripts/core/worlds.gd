class_name Worlds
extends RefCounted
## The list of worlds (data/worlds.json) and which one the player is in. The world is never stored: it is worked out from the flags,
## so a replay of a World 1 door from a World 2 save loads World 1 by itself, and putting the real flags back loads World 2 again.

static var _data := {}

static func _read() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/worlds.json").get("worlds", {})
	return _data

static func ids() -> Array:
	var out := []
	for k in _read():
		out.append(int(k))
	out.sort()
	return out

static func info(id: int) -> Dictionary:
	return _read().get(str(id), {})

## true if the world is listed and its scene is built
static func exists(id: int) -> bool:
	var scene: String = info(id).get("scene", "")
	return scene != "" and ResourceLoader.exists(scene)

## The world the player is in: the highest one whose entry flag is set.
static func current() -> int:
	var out := 1
	for id in ids():
		var entry: String = info(id).get("entry_flag", "")
		if entry != "" and GameState.has_flag(entry):
			out = id
	return out

static func scene(id: int) -> String:
	return info(id).get("scene", info(1).scene)

## The world whose end card is due: its last door is done and the player has not gone on yet. 0 if none.
static func card_pending() -> int:
	var all := ids()
	all.reverse()
	for id in all:
		var done: String = info(id).get("done_flag", "")
		if done != "" and GameState.has_flag(done):
			var entry: String = info(id + 1).get("entry_flag", "")
			return 0 if entry != "" and GameState.has_flag(entry) else id
	return 0

## Which world a door belongs to.
static func of_door(n: int) -> int:
	for id in ids():
		if n >= int(info(id).get("first_door", 0)) and n <= int(info(id).get("last_door", 0)):
			return id
	return 1

## Goes on to a world: sets its entry flag, stands the player at the arrival spot and writes the first save of the world there.
static func begin(id: int, go := true) -> void:
	var d := info(id)
	GameState.world_starts[str(id)] = GameState.play_time
	GameState.set_flag(d.entry_flag)
	GameState.player_transform = d.get("arrival", [])
	SaveManager.save_game()
	if go:
		SceneManager.start_game()
