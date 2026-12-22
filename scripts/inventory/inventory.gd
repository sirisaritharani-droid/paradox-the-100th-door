extends Node
## Items the player carries. Names and descriptions live in data/items.json.

var items: Array = []
var catalog: Dictionary = {}

func _ready() -> void:
	catalog = LevelManager.read_json("res://data/items.json")

func has(id: String) -> bool:
	return id in items

func add(id: String) -> void:
	if has(id):
		return
	items.append(id)
	EventBus.item_added.emit(id)
	EventBus.toast.emit("Picked up: " + catalog[id].name)

## Take an item out of the bag once it has been used (Door 017's coat).
func remove(id: String) -> void:
	items.erase(id)
	LevelManager.refresh()
