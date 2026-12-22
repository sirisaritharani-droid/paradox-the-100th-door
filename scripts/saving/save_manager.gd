extends Node
## Writes one JSON file per slot. Bump VERSION and extend _upgrade() when the format changes.

const VERSION := 1
var slot := 0

func path(s := slot) -> String:
	return "user://save_%d.json" % s

func exists() -> bool:
	return not _read().is_empty()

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
	var data := _read()
	if data.is_empty():
		return false
	new_game()
	for flag in data.flags:
		GameState.flags[flag] = true
	Inventory.items = data["items"].filter(func(i): return Inventory.catalog.has(i))
	Journal.found = data["clues"].filter(func(c): return Journal.catalog.has(c))
	GameState.play_time = data.play_time
	GameState.player_transform = data.player
	return true

func new_game() -> void:
	GameState.reset()
	Inventory.items = []
	Journal.found = []
	Narrative.clear()

func _read() -> Dictionary:
	if not FileAccess.file_exists(path()):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path())) != OK or not json.data is Dictionary:
		return {}
	for key in ["version", "flags", "items", "clues", "play_time", "player"]:
		if not json.data.has(key):
			return {}
	return _upgrade(json.data)

func _upgrade(data: Dictionary) -> Dictionary:
	return data if int(data.version) <= VERSION else {}
