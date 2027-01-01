class_name ShadowRoom
extends Node3D
## The shadow room in Door 006. This node stands at the middle of the pale wall, and everything below it is measured from there:
## x is minus the distance from the wall, y is height, z is along the wall. The rules are in ShadowPuzzle.
## Turning a cut-out or moving the lamp, in the room or from the assist view, both come through here.

signal changed

const SOLVED := "rabbit_solved"
const OPEN := "door_007_open"
var puzzle := ShadowPuzzle.new()
var _solving := false
@onready var lamp: Node3D = $Lamp
@onready var screen: Node3D = $Screen
@onready var meter_fill: Node3D = $Meter/Pivot
@onready var meter_text: Label3D = $Meter/Percent
var pieces: Array[Node3D] = []

func _ready() -> void:
	for i in ShadowPuzzle.piece_count():
		pieces.append(get_node("Piece%d" % i))
	if GameState.has_flag(SOLVED):
		puzzle.set_solution()
		screen.position.y -= 2.4
	_place(false)
	EventBus.flag_set.connect(_on_flag)

static func spot_position(spot: Vector2i) -> Vector3:
	var l := ShadowPuzzle.lamp_at(spot)
	return Vector3(-l.z, 0.0, l.x)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func move_lamp(spot: Vector2i) -> bool:
	if solved() or not puzzle.move_lamp(spot):
		return false
	Audio.at("lamp_slide", to_global(spot_position(spot) + Vector3.UP), -4.0)
	_changed()
	return true

func turn_piece(i: int, direction := 1) -> void:
	if solved():
		return
	puzzle.turn(i, direction)
	Audio.at("cutout_turn", pieces[i].global_position, -2.0, 0.9 + 0.1 * i)
	_changed()

## Put everything where the puzzle says, for example after Start again.
func refresh() -> void:
	_place(true)
	changed.emit()

func _changed() -> void:
	_place(true)
	changed.emit()
	if puzzle.solved() and not _solving:
		_solving = true
		_finish()

func _finish() -> void:
	await get_tree().create_timer(1.3, false).timeout       # long enough to see the rabbit
	GameState.set_flag(SOLVED)

func _place(animate: bool) -> void:
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT) if animate else null
	var spot := spot_position(puzzle.lamp)
	if t:
		t.tween_property(lamp, "position", spot, 0.5)
	else:
		lamp.position = spot
	for i in pieces.size():
		var angle := -TAU * float(puzzle.rolls[i]) / ShadowPuzzle.steps()
		var turned := Vector3(angle, 0, 0)
		if t:
			# turn the short way round
			var from: float = pieces[i].rotation.x
			var to := from + wrapf(angle - from, -PI, PI)
			t.tween_property(pieces[i], "rotation:x", to, 0.22)
		else:
			pieces[i].rotation = turned
	var pct := puzzle.match_percent()
	meter_fill.scale.y = maxf(0.001, pct / 100.0)
	meter_text.text = "%d%%" % pct

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	puzzle.set_solution()
	_place(true)
	Audio.at("panel_slide", to_global(Vector3(0, 1.0, 0)), 2.0)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(0.8)
	t.tween_property(screen, "position:y", screen.position.y - 2.4, 3.2)
	t.tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + SOLVED:
		return {"say": "Use the lamp.", "at": StepHelp.find(self, func(n): return n is ShadowLamp)}
	if goal == "flag:" + OPEN:
		return {"say": "Wait a moment. The wall is opening."}
	return {}
