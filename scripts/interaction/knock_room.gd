class_name KnockRoom
extends Node3D
## The study door in Door 007. It knocks, the player knocks back (in KnockView), and four rounds draw the bolt.
## This node stands at the middle of the door. Its leaf hangs from Pivot, and the bolt is Bolt.

signal changed
signal beat(index: int)       ## the door knocked; the view flashes its ring

const SOLVED := "knock_solved"
const OPEN := "door_008_open"
var puzzle := RhythmPuzzle.new()
var playing := false
var _run := 0
var _replied := false
@onready var pivot: Node3D = $Pivot
@onready var bolt: Node3D = $Bolt

func _ready() -> void:
	if solved():
		puzzle.round = RhythmPuzzle.rounds()
		pivot.rotation.y = deg_to_rad(100.0)
		bolt.position.x -= 0.14

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

## The door knocks this round's pattern.
func play() -> void:
	if playing or solved():
		return
	playing = true
	_run += 1
	var run := _run
	changed.emit()
	await _wait(0.5)
	var times := RhythmPuzzle.times(puzzle.round)
	var start := Time.get_ticks_msec()
	for i in times.size():
		var left: float = times[i] - (Time.get_ticks_msec() - start) / 1000.0
		if left > 0.0:
			await _wait(left)
		if run != _run:
			return
		Audio.at("knock_hit", to_global(Vector3(0, 1.3, 0.1)), 2.0)
		beat.emit(i)
	await _wait(0.4)
	playing = false
	changed.emit()

func submit(taps: Array) -> bool:
	if solved() or playing:
		return false
	var ok := puzzle.submit(taps)
	changed.emit()
	if ok and puzzle.done():
		_finish()
	elif ok:
		if not _replied:
			_replied = true
			Narrative.say("knock_reply")
		_later_play(1.4)
	else:
		EventBus.puzzle_failed.emit()
		Audio.sfx("error", -8.0)
		_later_play(1.0)
	return ok

func _later_play(seconds: float) -> void:
	await _wait(seconds)
	play()

func _finish() -> void:
	GameState.set_flag(SOLVED)
	await _wait(0.6)
	Audio.at("bolt", to_global(Vector3(0.3, 1.1, 0.1)), 2.0)
	create_tween().tween_property(bolt, "position:x", bolt.position.x - 0.14, 0.4)
	await _wait(1.0)
	Audio.at("door_open", to_global(Vector3(0, 1.2, 0)), 0.0)
	var shape: CollisionShape3D = $Pivot/Leaf/Shape
	shape.disabled = true
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(pivot, "rotation:y", deg_to_rad(100.0), 1.7)
	t.tween_callback(func():
		shape.disabled = false
		GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + SOLVED:
		return {"say": "Use the knocker.", "at": StepHelp.find(self, func(n): return n is Knocker)}
	if goal == "flag:" + OPEN:
		return {"say": "Wait a moment. The door is opening."}
	return {}
