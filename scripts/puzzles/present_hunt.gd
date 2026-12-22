class_name PresentHunt
extends RefCounted
## Door 009: three small presents are hidden low around the party room. Each holds a slip of her writing.
## Found presents are flags ("present_<id>"), so there is nothing here to save.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/presents.json")
	return _data

static func presents() -> Array:
	return data().presents

static func ids() -> Array:
	return presents().map(func(p): return p.id)

static func flag_for(id: String) -> String:
	return "present_" + id

static func slip(id: String) -> String:
	return presents().filter(func(p): return p.id == id)[0].slip

static func is_found(id: String) -> bool:
	return GameState.has_flag(flag_for(id))

static func found_count() -> int:
	return ids().filter(is_found).size()

static func left() -> int:
	return presents().size() - found_count()

static func solved() -> bool:
	return left() == 0

## The slips in order, joined: what the card says once all three are found.
static func message() -> String:
	return " ".join(presents().map(func(p): return p.slip))
