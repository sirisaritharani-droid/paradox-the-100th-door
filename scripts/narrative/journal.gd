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
		var w := int(catalog[id].get("world", 1))
		EventBus.toast.emit("Evidence found: %d of %d" % [evidence_count(w), evidence_total(w)])
	else:
		EventBus.toast.emit("Added to journal")

## Evidence found, in one world (1, 2, ...), or in all of them with 0. A clue belongs to World 1 unless data/clues.json says "world".
func evidence_count(world := 0) -> int:
	return found.filter(func(id): return _counts(id, world)).size()

func evidence_total(world := 0) -> int:
	return catalog.keys().filter(func(id): return _counts(id, world)).size()

func _counts(id: String, world: int) -> bool:
	var c: Dictionary = catalog[id]
	return c.get("evidence", false) and (world == 0 or int(c.get("world", 1)) == world)
