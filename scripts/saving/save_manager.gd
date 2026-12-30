extends Node
## Writes one JSON file per player (see profiles.gd). Bump VERSION and extend _upgrade() when the format changes.

const VERSION := 3
var root := "user://"     ## the folder saves live in: the tests and the picture tool use their own
var player := 0           ## whose game this is (Profiles). 0: nobody, and the numbered slot is used
var slot := 0

func path() -> String:
	return root + ("player_%d.json" % player if player > 0 else "save_%d.json" % slot)

func exists() -> bool:
	return not read().is_empty()

func save_game(player: Node3D = null) -> bool:
	if Replay.active:      # a replay never writes to the real save
		return false
	if player:
		var p := player.global_position
		GameState.player_transform = [p.x, p.y, p.z, player.rotation.y]
	var data := {
		"version": VERSION,
		"flags": GameState.flags.keys(),
		"items": Inventory.items,
		"clues": Journal.found,
		"play_time": GameState.play_time,
		"world_starts": GameState.world_starts,
		"endings": GameState.endings,
		"last_ending": GameState.last_ending,
		"player": GameState.player_transform,
	}
	# Write to a second file first, so a crash part-way cannot destroy the old save.
	var file := FileAccess.open(path() + ".tmp", FileAccess.WRITE)
	if file == null:
		push_error("Could not write the save file")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return DirAccess.rename_absolute(path() + ".tmp", path()) == OK

func load_game() -> bool:
	var data := read()
	if data.is_empty():
		return false
	new_game()
	for flag in data.flags:
		GameState.flags[flag] = true
	Inventory.items = data["items"].filter(func(i): return Inventory.catalog.has(i))
	Journal.found = data["clues"].filter(func(c): return Journal.catalog.has(c))
	GameState.play_time = data.play_time
	GameState.world_starts = data.world_starts.duplicate()
	GameState.endings = data.endings.duplicate()
	GameState.last_ending = data.last_ending
	GameState.player_transform = data.player
	return true

func new_game() -> void:
	GameState.reset()
	Inventory.items = []
	Journal.found = []
	Narrative.clear()

## A save file's contents, or nothing if it is not there or cannot be read.
func read(file := path()) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file)) != OK or not json.data is Dictionary:
		return {}
	for key in ["version", "flags", "items", "clues", "play_time", "player"]:
		if not json.data.has(key):
			return {}
	return _upgrade(json.data)

func _upgrade(data: Dictionary) -> Dictionary:
	if int(data.version) > VERSION:
		return {}
	if not data.get("world_starts") is Dictionary:      # version 1: nobody had noted when a world was begun
		data["world_starts"] = {}
	if not data.get("endings") is Array:      # versions 1 and 2: there were no endings to reach yet
		data["endings"] = []
	if not data.get("last_ending") is String:
		data["last_ending"] = ""
	data["version"] = VERSION
	return data
