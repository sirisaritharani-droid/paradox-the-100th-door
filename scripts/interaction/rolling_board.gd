class_name RollingBoard
extends Node3D
## Door 030: the stone board on the wall. The node's frame is the room group's; the player faces +x, so +z is their right.
## Children: Slot<c>_<r> (RollingSlot), Piece0 to Piece3 (RollingPiece), Ball, Bowl, Knob (RollingKnob), carved pieces.

const SOLVED := "stone_in_bowl"
const WALL := 11.6           ## the face of the far wall
const CELL := 0.36
const BOTTOM := 0.72         ## the board's lower edge, above the floor
const FLOOR := -3.0
const STEP_SECONDS := 0.45

var puzzle := RollingStone.new()
var held := -1
var rolling := false
var at_cell: Array = [null, null, null, null]     ## where each loose piece is on the board, or null
@onready var ball: MeshInstance3D = $Ball

## The middle of a cell, in the room's frame. Row `height` is below the board.
static func spot(cell: Vector2i) -> Vector3:
	return Vector3(WALL - 0.14, FLOOR + BOTTOM + CELL * (4.5 - cell.y), -7.5 + CELL * (cell.x - 2.5))

## Where loose piece i waits: in a rack to the left of the board.
static func rack_spot(i: int) -> Vector3:
	return Vector3(WALL - 0.14, FLOOR + 1.9 - 0.34 * i, -7.5 - CELL * 3.0 - 0.3)

func start_spot() -> Vector3:
	return spot(Vector2i.ZERO) + Vector3(0, CELL * 0.55, 0)

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		ball.position = spot(Vector2i(puzzle.bowl, puzzle.height))

func _piece(i: int) -> Node3D:
	return get_node("Piece%d" % i)

func _move(i: int, to: Vector3) -> void:
	create_tween().tween_property(_piece(i), "position", to, 0.2).set_trans(Tween.TRANS_SINE)

func busy() -> bool:
	return rolling or GameState.has_flag(SOLVED)

## A tap on a loose piece: take it in hand, put it down again, or take it off the board.
func tap_piece(i: int) -> void:
	if busy():
		return
	if at_cell[i] != null:
		puzzle.take(at_cell[i])
		at_cell[i] = null
		_move(i, rack_spot(i))
	else:
		var before := held
		if before >= 0:
			_move(before, rack_spot(before))
		held = -1 if before == i else i
		if held >= 0:
			_move(held, rack_spot(held) + Vector3(-0.08, 0.04, 0))
	Audio.at("ramp_clack", _piece(i).global_position, -12.0, 1.2)

func tap_slot(cell: Vector2i) -> void:
	if busy() or held < 0 or not puzzle.place(cell, puzzle.tray[held]):
		return
	at_cell[held] = cell
	_move(held, spot(cell))
	Audio.at("ramp_clack", get_node("Slot%d_%d" % [cell.x, cell.y]).global_position, -6.0)
	held = -1

## Lets the stone go.
func roll() -> void:
	if busy():
		return
	rolling = true
	var result := puzzle.run()
	ball.position = start_spot()
	var t := create_tween()
	var path: Array = result.path
	for k in path.size():
		var to := spot(path[k])
		if k > 0:
			to.y += CELL * 0.15
		t.tween_callback(func(): Audio.at("ball_roll", ball.global_position, -10.0, randf_range(0.9, 1.15)))
		t.tween_property(ball, "position", to, STEP_SECONDS)
	if result.home:
		t.tween_callback(func():
			Audio.at("bowl_ring", ball.global_position, 0.0)
			GameState.set_flag(SOLVED)
			rolling = false)
	else:
		t.tween_interval(0.8)
		t.tween_callback(func():
			ball.position = start_spot()
			rolling = false)
