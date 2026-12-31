class_name Profiles
extends RefCounted
## The people who play on this computer. The list is in profiles.json; each has a save of their own, player_<id>.json.
## The one playing is SaveManager.player. Settings are not here: everyone shares them.

const NAME_LIMIT := 16

static var ask := false     ## the menu should show "Who's playing?" when it next opens

static func _file() -> String:
	return SaveManager.root + "profiles.json"

static func save_file(id: int) -> String:
	return SaveManager.root + "player_%d.json" % id

## {"next": the id the next new player gets, "players": [{"id", "name", "seen": what they have been shown (Guide), if anything}]}
static func _read() -> Dictionary:
	if FileAccess.file_exists(_file()):
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(_file())) == OK and json.data is Dictionary and json.data.get("players") is Array:
			return json.data
		DirAccess.rename_absolute(_file(), _file() + ".bad")     # kept, in case it can be mended by hand
	return _rebuild()

## With no list, every save that is there gets its player back.
static func _rebuild() -> Dictionary:
	var ids: Array = []
	for f in DirAccess.get_files_at(SaveManager.root):
		if f.begins_with("player_") and f.ends_with(".json"):
			ids.append(int(f.trim_prefix("player_")))
	ids.sort()
	var data := {"next": 1, "players": []}
	for id in ids:
		data.players.append({"id": id, "name": "Player %d" % id})
		data.next = id + 1
	return data

static func _write(data: Dictionary) -> bool:
	var file := FileAccess.open(_file() + ".tmp", FileAccess.WRITE)
	if file == null:
		push_error("Could not write the list of players")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return DirAccess.rename_absolute(_file() + ".tmp", _file()) == OK

## A game saved before there were players becomes Player 1's. Safe to call every time the menu opens.
static func migrate() -> void:
	if FileAccess.file_exists(_file()):
		return
	var old := SaveManager.root + "save_0.json"
	if FileAccess.file_exists(old) and not FileAccess.file_exists(save_file(1)):
		DirAccess.rename_absolute(old, save_file(1))
	_write(_rebuild())

## [{"id": int, "name": String}] in the order they were made.
static func list() -> Array:
	return _read().players.map(func(p): return {"id": int(p.id), "name": String(p.name)})

static func name_of(id: int) -> String:
	for p in list():
		if p.id == id:
			return p.name
	return ""

## What is wrong with a name, or nothing. `except` is the player being renamed.
static func name_problem(text: String, except := 0) -> String:
	var wanted := text.strip_edges()
	if wanted == "":
		return "Type a name."
	if wanted.length() > NAME_LIMIT:
		return "A name can be %d characters at most." % NAME_LIMIT
	if list().any(func(p): return p.id != except and p.name.to_lower() == wanted.to_lower()):
		return "There is already a player called that."
	return ""

## The new player's id, or 0 if the name will not do. Ids are never used twice, so nobody inherits a deleted game.
static func add(text: String) -> int:
	if name_problem(text) != "":
		return 0
	var data := _read()
	var id := int(data.next)
	while FileAccess.file_exists(save_file(id)):
		id += 1
	data.players.append({"id": id, "name": text.strip_edges()})
	data.next = id + 1
	return id if _write(data) else 0

## Whether the one playing has been shown this once-only thing: "intro" or "tip_<id>". It is kept here and not in the save,
## so a New game does not show it again. With nobody playing (a test, a tool) there is nothing to show.
static func has_seen(what: String) -> bool:
	if SaveManager.player == 0:
		return true
	for p in _read().players:
		if int(p.id) == SaveManager.player:
			return what in p.get("seen", [])
	return true

static func mark_seen(what: String) -> void:
	if has_seen(what):
		return
	var data := _read()
	for p in data.players:
		if int(p.id) == SaveManager.player:
			p["seen"] = p.get("seen", []) + [what]
	_write(data)

static func rename(id: int, text: String) -> bool:
	if name_problem(text, id) != "":
		return false
	var data := _read()
	for p in data.players:
		if int(p.id) == id:
			p.name = text.strip_edges()
			return _write(data)
	return false

## Removes this player and their save, and nothing else.
static func remove(id: int) -> void:
	var data := _read()
	data.players = data.players.filter(func(p): return int(p.id) != id)
	if not _write(data):
		return
	for f in [save_file(id), save_file(id) + ".tmp"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	if SaveManager.player == id:
		SaveManager.player = 0
		SaveManager.new_game()

## Makes this the player and loads their game (a fresh one if they have none yet).
## False if their save is there but cannot be read: it is left alone, and nobody is playing.
static func choose(id: int) -> bool:
	Replay.restore()
	SaveManager.player = id
	ask = false
	if SaveManager.load_game():
		return true
	SaveManager.new_game()
	if FileAccess.file_exists(save_file(id)):
		SaveManager.player = 0
		return false
	return true

## For a player's card, read without loading: {"door": the door they are on, "done": all doors finished, "time": seconds, "damaged": bool, "endings": how many seen}
static func summary(id: int) -> Dictionary:
	var out := {"door": 1, "done": false, "time": 0.0, "damaged": false, "endings": 0}
	var data := SaveManager.read(save_file(id))
	if data.is_empty():
		out.damaged = FileAccess.file_exists(save_file(id))
		return out
	out.time = float(data.play_time)
	out.endings = data.endings.size()
	var flags := {}
	for f in data.flags:
		flags[f] = true
	for level in LevelManager.levels:
		out.door = int(level.id)
		if not Replay.level_done(level, flags, data["items"]):
			return out
	out.done = true
	return out
