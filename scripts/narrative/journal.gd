extends Node
## Clues and evidence the player has read. Text lives in data/clues.json.

var found: Array = []
var catalog: Dictionary = {}

func _ready() -> void:
	catalog = LevelManager.read_json("res://data/clues.json")

func add(id: String) -> void:
	if id in found:
		return
	found.append(id)
	EventBus.clue_added.emit(id)
	if catalog[id].get("evidence", false):
		EventBus.toast.emit("Evidence found: %d of %d" % [evidence_count(), evidence_total()])
	else:
		EventBus.toast.emit("Added to journal")

func evidence_count() -> int:
	return found.filter(func(id): return catalog[id].get("evidence", false)).size()

func evidence_total() -> int:
	return catalog.values().filter(func(c): return c.get("evidence", false)).size()
