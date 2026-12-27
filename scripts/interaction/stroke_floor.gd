class_name StrokeFloor
extends Node3D
## Door 034: the house on the floor. Children: Point0 to Point4 (StrokePoint), Line0 to Line8 (the lit strokes), Here.
## The player comes in facing +x, so "up" in the drawing is +x and "across" is +z.

const DONE := "house_drawn"
const SIDE := 2.6
const BOTTOM := 6.3          ## the house's lower edge, in the room's x
const MID := -7.5

var puzzle := OneStroke.new()

## A point of the drawing, on the floor, in the room's frame.
static func spot(p: Vector2) -> Vector3:
	return Vector3(BOTTOM + p.y * SIDE, -3.0, MID + (p.x - 0.5) * SIDE)

func _ready() -> void:
	_show()

func _show() -> void:
	var done := GameState.has_flag(DONE)
	for i in puzzle.lines.size():
		get_node("Line%d" % i).visible = done or puzzle.drawn(i)
	$Here.position = spot(puzzle.points[puzzle.here()]) + Vector3(0, 0.035, 0)
	$Here.visible = not done

func prompt_for(point: int) -> String:
	if GameState.has_flag(DONE):
		return ""
	if puzzle.is_back(point):
		return "Take the last line back"
	return "Draw a line to here" if puzzle.can_go(point) else ""

func tap(point: int) -> void:
	if GameState.has_flag(DONE):
		return
	var backwards := puzzle.is_back(point)
	if not puzzle.go(point):
		return
	Audio.at("crayon_scratch", to_global(spot(puzzle.points[point])), -8.0, 0.75 if backwards else randf_range(0.92, 1.1))
	if puzzle.solved():
		GameState.set_flag(DONE)
		Audio.sfx("long_note", -6.0)
	_show()
