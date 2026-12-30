class_name BeadTurns
extends RefCounted
## Rules for Door 054, with no drawing code. A 4 by 4 tray of beads and nine knobs where they meet. A knob moves the four
## beads round it a quarter turn clockwise. Done when every row is its own colour. Data in data/bead_turns.json.

const SIZE := 4

var rows: Array = []      ## the material of each colour, top row first
var back: Array = []      ## the knobs turned backwards to make the start
var beads: Array = []     ## colour number, row by row
var taken: Array = []     ## knobs turned since the start, for Undo

func _init() -> void:
	var data: Dictionary = LevelManager.read_json("res://data/bead_turns.json")
	rows = data.rows
	back = data.back.map(func(k): return Vector2i(int(k[0]), int(k[1])))
	reset()

func reset() -> void:
	finish()
	for knob in back:
		_move(knob, false)
	taken = []

func finish() -> void:
	beads = []
	for y in SIZE:
		for x in SIZE:
			beads.append(y)
	taken = []

## The four squares round a knob, in clockwise order.
func round_knob(knob: Vector2i) -> Array:
	return [knob, knob + Vector2i(1, 0), knob + Vector2i(1, 1), knob + Vector2i(0, 1)]

func at(cell: Vector2i) -> int:
	return beads[cell.y * SIZE + cell.x]

func _move(knob: Vector2i, clockwise: bool) -> void:
	var cells := round_knob(knob)
	var was: Array = cells.map(func(c): return at(c))
	for i in 4:
		var cell: Vector2i = cells[(i + (1 if clockwise else 3)) % 4]
		beads[cell.y * SIZE + cell.x] = was[i]

func turn(knob: Vector2i) -> void:
	if not solved():
		_move(knob, true)
		taken.append(knob)

func undo() -> bool:
	if taken.is_empty() or solved():
		return false
	_move(taken.pop_back(), false)
	return true

func solved() -> bool:
	for i in beads.size():
		if beads[i] != i / SIZE:
			return false
	return true
