class_name WatchRoom
extends Node3D
## Door 048: a tilted board of 7 by 7 squares, tall blocks, and three dolls with lamp eyes. Tap a doll, then a square.
## This node is the board: x runs across it, -z up it. Children: Tile_<c>_<r> (RoomTaps), Doll0..2 (RoomTaps), Again.

const SOLVED := "all_watched"
const SQUARE := 0.26
const RACK_X := 1.16

var puzzle := WatchLines.new()
var picked := -1

static func spot(cell: Vector2i) -> Vector3:
	return Vector3((cell.x - 3) * SQUARE, 0.0, (cell.y - 3) * SQUARE)

static func rack(i: int) -> Vector3:
	return Vector3(RACK_X, 0.0, (i - 1) * 0.34)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		var cells: Array = puzzle.solutions()[0]
		for i in 3:
			puzzle.place(i, cells[i])
	_show()

func _cell(what: String) -> Vector2i:
	var parts := what.split("_")
	return Vector2i(int(parts[0]), int(parts[1]))

func prompt_for(what: String) -> String:
	if GameState.has_flag(SOLVED):
		return ""
	if what == "again":
		return "Start again"
	if what.begins_with("doll"):
		var i := int(what.trim_prefix("doll"))
		if puzzle.at[i] != WatchLines.AWAY:
			return "Pick up the doll"
		return "Put it back" if i == picked else "Take this doll"
	var cell := _cell(what)
	if puzzle.doll_at(cell) >= 0:
		return "Pick up the doll"
	return "Set the doll here" if picked >= 0 else ""

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		picked = -1
		Audio.at("switch", global_position, -6.0, 0.7)
	else:
		var doll := int(what.trim_prefix("doll")) if what.begins_with("doll") else puzzle.doll_at(_cell(what))
		if doll >= 0 and puzzle.at[doll] != WatchLines.AWAY:
			puzzle.take(doll)
			picked = doll
			Audio.at("lamp_click", global_position, -6.0, 0.8)
		elif doll >= 0:
			picked = -1 if doll == picked else doll
			Audio.at("lamp_click", global_position, -6.0)
		elif picked >= 0 and puzzle.place(picked, _cell(what)):
			picked = -1
			Audio.at("doll_set", to_global(spot(_cell(what))), 0.0)
		else:
			return
	_show()
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		var t := create_tween()
		t.tween_interval(0.5)
		t.tween_callback(func(): Audio.at("all_clear", global_position, 2.0))

func _show() -> void:
	var lit := puzzle.lit()
	for cell in puzzle.open_squares():
		get_node("Tile_%d_%d/Face" % [cell.x, cell.y]).material_override = load("res://assets/materials/prison_%s.tres" % ("screen" if lit.has(cell) else "dark"))
	for i in 3:
		var doll: Node3D = get_node("Doll%d" % i)
		if puzzle.at[i] != WatchLines.AWAY:
			doll.position = spot(puzzle.at[i]) + Vector3(0, 0.02, 0)
		else:
			doll.position = rack(i) + Vector3(-0.1 if i == picked else 0.0, 0.08 if i == picked else 0.02, 0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var best: Array = []
	var kept := -1
	for answer in puzzle.solutions():
		var same: int = puzzle.at.filter(func(c): return c in answer).size()
		if same > kept:
			kept = same
			best = answer
	var key := "watch%s%d" % [puzzle.at, picked]
	var at_cell := func(c: Vector2i): return StepHelp.tap_of(self, "%d_%d" % [c.x, c.y])
	for i in puzzle.at.size():
		if puzzle.at[i] != WatchLines.AWAY and not puzzle.at[i] in best:
			return {"say": "Pick up this doll.", "at": at_cell.call(puzzle.at[i]), "key": key}
	if picked < 0:
		var doll: int = puzzle.at.find(WatchLines.AWAY)
		return {"say": "Take this doll.", "at": StepHelp.tap_of(self, "doll%d" % doll), "key": key}
	for cell in best:
		if puzzle.doll_at(cell) < 0:
			return {"say": "Set the doll here.", "at": at_cell.call(cell), "key": key}
	return {}
