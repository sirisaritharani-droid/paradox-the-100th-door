class_name JumpRoom
extends Node3D
## Door 044: a low table with four toys on it, and a tin bin. Tap a toy, then a lit square.
## Children: Square_<column>_<row> (JumpSquare), Toy0..Toy3, Bin, Press_undo and Press_again.

const SOLVED := "toys_tidied"
const NAMES := ["ball", "block", "spinning top", "drum"]
const SQUARE := 0.34
const TOP := 0.66                             ## the table top
const MIDDLE := Vector3(8.0, TOP, -7.5)

var puzzle := JumpBoard.new()
var picked := -1

## The top of a square, in the room's own frame (the player comes in along +x).
static func spot(cell: Vector2i) -> Vector3:
	return MIDDLE + Vector3((1.5 - cell.y) * SQUARE, 0.0, (cell.x - 1.5) * SQUARE)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		for step in puzzle.solution():
			puzzle.jump(step[0], step[1])
	_place(0.0)

func square(cell: Vector2i) -> Node3D:
	return get_node("Square_%d_%d" % [cell.x, cell.y])

func tap(cell: Vector2i) -> void:
	if GameState.has_flag(SOLVED):
		return
	var toy := puzzle.toy_at(cell)
	if toy >= 0:
		picked = -1 if toy == picked else toy
		Audio.at("key", square(cell).global_position, -4.0)
		_place(0.12)
		return
	var binned := puzzle.jump(picked, cell) if picked >= 0 else -1
	if binned < 0:
		return
	var jumper := picked
	picked = -1
	Audio.at("toy_hop", square(cell).global_position, 0.0)
	var from: Vector3 = get_node("Toy%d" % jumper).position
	var to := spot(cell)
	create_tween().tween_method(func(k: float): get_node("Toy%d" % jumper).position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 0.3, 0.0, 1.0, 0.35)
	_place(0.45, [jumper])
	var t := create_tween()
	t.tween_interval(0.45)
	t.tween_callback(func(): Audio.at("bin_drop", $Bin.global_position, -2.0))
	if puzzle.solved():
		GameState.set_flag(SOLVED)

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	picked = -1
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
	elif not puzzle.undo():
		return
	Audio.at("switch", global_position, -6.0, 0.8)
	_place(0.25)

## Puts every toy where the rules say it is, and lights the squares the picked one can reach.
func _place(seconds: float, skip := []) -> void:
	var reach := puzzle.targets(picked)
	for row in puzzle.size:
		for column in puzzle.size:
			var cell := Vector2i(column, row)
			var node := square(cell)
			node.get_node("Glow").visible = cell in reach
			(node as JumpSquare).occupied(puzzle.toy_at(cell) >= 0)
	for i in puzzle.at.size():
		if i in skip:
			continue
		var toy: Node3D = get_node("Toy%d" % i)
		var goal: Vector3 = $Bin.position + Vector3((i % 2) * 0.12 - 0.06, 0.12 + i * 0.05, (i / 2) * 0.12 - 0.06)
		if puzzle.at[i] != JumpBoard.BINNED:
			goal = spot(puzzle.at[i]) + Vector3(0, 0.07 if i == picked else 0.0, 0)
		if seconds <= 0.0:
			toy.position = goal
		else:
			create_tween().tween_property(toy, "position", goal, seconds).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var way := puzzle.solution()
	var key := "jump%s%d" % [puzzle.at, picked]
	if way.is_empty():
		return {"say": "Take the last jump back.", "at": StepHelp.tap_of(self, "undo"), "key": key} if not puzzle.history.is_empty() else {}
	var toy: int = way[0][0]
	var cell: Vector2i = way[0][1] if picked == toy else puzzle.at[toy]
	var say: String = "Jump here." if picked == toy else "Pick up the %s." % NAMES[toy]
	return {"say": say, "at": square(cell), "key": key}
