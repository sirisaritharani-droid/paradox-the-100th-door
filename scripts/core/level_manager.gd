extends Node
## Loads data/levels/door_XXX.json and works out the current door and objective.
## Adding a door means adding a JSON file and a room, not another manager script.

var levels: Array[Dictionary] = []
var _last := ""

func _ready() -> void:
	var i := 1
	while FileAccess.file_exists("res://data/levels/door_%03d.json" % i):
		levels.append(read_json("res://data/levels/door_%03d.json" % i))
		i += 1
	EventBus.flag_set.connect(func(_f): refresh())
	EventBus.item_added.connect(func(_i): refresh())

static func read_json(path: String) -> Dictionary:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		return data
	push_error("Could not read " + path)
	return {}

## The first door not finished, if it is in the world the player is in. At the end of a world there is none until they go on.
func current_level() -> Dictionary:
	for level in levels:
		if not GameState.check(level.complete):
			return level if Worlds.of_door(int(level.id)) == Worlds.current() else {}
	return {}

func current_objective() -> Dictionary:
	for objective in current_level().get("objectives", []):
		if not GameState.check(objective.done):
			return objective
	return {}

func refresh(force := false) -> void:
	var text: String = current_objective().get("text", "")
	if text != _last or force:
		_last = text
		EventBus.objective_changed.emit(text)
