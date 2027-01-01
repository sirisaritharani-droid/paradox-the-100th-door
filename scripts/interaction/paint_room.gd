class_name PaintRoom
extends Node3D
## Door 046: a floor of painted squares, three pots, a counter, Undo and Start again.
## Children: Tile0..Tile24, Pot0..Pot2 (RoomButtons), Press_undo, Press_again and Count (with a label below it).

const SOLVED := "floor_one_colour"
const NAMES := ["blue", "green", "pink"]
const SQUARE := 0.9
const MIDDLE := Vector3(11.1, 0.0, -7.5)

var puzzle := ColourFlood.new()

## The middle of a square, in the room's own frame (the player comes in along +x).
static func spot(square: int, size := 5) -> Vector3:
	var column := square % size
	var row := square / size
	return MIDDLE + Vector3((2 - row) * SQUARE, 0.0, (column - 2) * SQUARE)

static func paint(colour: int) -> Material:
	return load("res://assets/materials/prison_paint_%s.tres" % NAMES[colour])

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		for colour in puzzle.solution():
			puzzle.pour(colour)
	_show(false)

func press(what: String) -> void:
	if GameState.has_flag(SOLVED):
		return
	if what == "again":
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		Audio.at("switch", global_position, -6.0, 0.7)
		_show(false)
	elif what == "undo":
		if puzzle.undo():
			Audio.at("switch", global_position, -6.0, 0.9)
			_show(false)
	elif puzzle.pour(int(what)):
		Audio.at("paint_pour", get_node("Pot%s" % what).global_position, 0.0)
		Audio.at("paint_ripple", to_global(spot(puzzle.start)), -2.0)
		_show(true)
		if puzzle.solved():
			GameState.set_flag(SOLVED)
			var t := create_tween()
			t.tween_interval(1.0)
			t.tween_callback(func(): Audio.at("paint_chime", to_global(MIDDLE + Vector3.UP), 2.0))

## Colours the floor. After a pour the colour runs outwards from where the spill began.
func _show(ripple: bool) -> void:
	var from := spot(puzzle.start)
	var spill := puzzle.spill()
	for square in puzzle.at.size():
		var tile: MeshInstance3D = get_node("Tile%d" % square)
		var look := paint(puzzle.at[square])
		if ripple and square in spill and tile.material_override != look:
			var t := create_tween()
			t.tween_interval(spot(square).distance_to(from) * 0.12)
			t.tween_callback(func(): tile.material_override = paint(puzzle.at[square]))
		else:
			tile.material_override = look
	$Count.find_children("*", "Label3D", true, false)[0].text = "Pours: %d" % puzzle.pours()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var way := puzzle.solution()
	if way.is_empty():
		return {}
	return {"say": "Pour the %s paint." % NAMES[way[0]], "at": StepHelp.tap_of(self, str(way[0])), "key": "paint%s" % [puzzle.at]}
