extends Node
## The single source of truth: story flags, play time, and whether a screen is open.
## World objects rebuild themselves from these flags after a load.

var flags: Dictionary = {}
var play_time := 0.0
var world_starts: Dictionary = {}   ## world number (as text) -> play_time when the player went on to it
var endings: Array = []      ## names of the endings this player has seen: kept through replays
var last_ending := ""
var ui_open := false          ## a menu, document or terminal has the keyboard
var cutscene := false
var player_transform: Array = []   ## [x, y, z, yaw] from a save, empty for a new game

func _process(delta: float) -> void:
	if not get_tree().paused:
		play_time += delta

func reset() -> void:
	flags.clear()
	play_time = 0.0
	world_starts = {}
	endings = []
	last_ending = ""
	ui_open = false
	cutscene = false
	player_transform = []

func set_flag(flag: String) -> void:
	if flag == "" or flags.has(flag):
		return
	flags[flag] = true
	EventBus.flag_set.emit(flag)

func has_flag(flag: String) -> bool:
	return flags.has(flag)

## Conditions used in data files: "flag:power_on", "item:power_cell", or several joined with ",".
func check(condition: String) -> bool:
	for part in condition.split(",", false):
		var bits := part.strip_edges().split(":")
		if bits.size() != 2:
			push_error("Bad condition: " + condition)
			return false
		if bits[0] == "flag" and not has_flag(bits[1]):
			return false
		if bits[0] == "item" and not Inventory.has(bits[1]):
			return false
	return true
