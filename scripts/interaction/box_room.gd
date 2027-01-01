class_name BoxRoom
extends Node3D
## Door 056: up to five boxes on a long table, and her rabbit. Press to watch it go in and the boxes change places,
## then tap the box it is in. Children: Box0..4 (RoomTaps, each with a Lid), Rabbit, Show (a RoomTap), Done0..2.

const SOLVED := "rabbit_followed"
const SPACE := 0.55
const TOP := 0.85            ## the top of the table
const SWAP := 0.9            ## seconds for two boxes to change places

var puzzle := BoxSwap.new()
var busy := false            ## something is moving: nothing can be tapped
var watched := false         ## this round has been shown

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.finish()
		watched = true
	_lay_out()

func _box(i: int) -> Node3D:
	return get_node("Box%d" % i)

func place(i: int) -> Vector3:
	return Vector3(9.5, TOP, -7.5 + (i - (puzzle.boxes() - 1) * 0.5) * SPACE)

## The boxes of this round in their places, shut; the rabbit out of sight (but for the end).
func _lay_out() -> void:
	for i in 5:
		var box := _box(i)
		box.visible = i < puzzle.boxes() and (not puzzle.solved() or i == 2)
		box.position = place(i)
		_lid(i, puzzle.solved())
	var rabbit: Node3D = get_node("Rabbit")
	rabbit.visible = puzzle.solved()
	rabbit.position = place(2) + Vector3(0, 0.2, 0)
	for i in 3:
		get_node("Done%d" % i).material_override = load("res://assets/materials/prison_lamp_%s.tres" % ("on" if puzzle.turn > i else "off"))

func _lid(i: int, open: bool) -> void:
	var lid: Node3D = _box(i).get_node("Lid")
	lid.position = Vector3(0.2, 0.3, 0) if open else Vector3(0, 0.25, 0)
	lid.rotation.z = -1.1 if open else 0.0

func prompt_for(what: String) -> String:
	if busy or puzzle.solved():
		return ""
	if what == "show":
		return "Show me again" if watched else "Show me"
	return "This one" if watched else ""

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "show":
		play()
		return
	busy = true
	var i := int(what)
	var right := i == puzzle.where()
	var rabbit: Node3D = get_node("Rabbit")
	Audio.at("box_lid", _box(i).global_position, -2.0)
	_lid(i, true)
	if right:
		rabbit.position = place(i) + Vector3(0, 0.2, 0)
		rabbit.visible = true
		Audio.at("toy_squeak", _box(i).global_position, 0.0)
	else:
		Audio.at("soft_wrong", _box(i).global_position, -6.0)
	await _wait(1.3)
	puzzle.tap(i)
	_lay_out()
	busy = false
	if puzzle.solved():
		GameState.set_flag(SOLVED)
	else:
		play()      # the next round, or the same one with new swaps

## The rabbit goes in, the lids shut, the boxes change places. Boxes look alike, so after each swap they are put back.
func play() -> void:
	if busy or puzzle.solved():
		return
	busy = true
	watched = false
	_lay_out()
	var rabbit: Node3D = get_node("Rabbit")
	_lid(puzzle.first, true)
	rabbit.position = place(puzzle.first) + Vector3(0, 0.45, 0)
	rabbit.visible = true
	await _wait(1.1)
	var drop := create_tween()
	drop.tween_property(rabbit, "position", place(puzzle.first) + Vector3(0, 0.02, 0), 0.6).set_trans(Tween.TRANS_SINE)
	await drop.finished
	rabbit.visible = false
	_lid(puzzle.first, false)
	Audio.at("box_lid", _box(puzzle.first).global_position, -4.0)
	await _wait(0.7)
	for pair in puzzle.swaps:
		var a := _box(pair.x)
		var b := _box(pair.y)
		var from := place(pair.x)
		var to := place(pair.y)
		Audio.at("box_slide", (a.global_position + b.global_position) * 0.5, -4.0)
		var t := create_tween()
		t.tween_method(func(k: float):
			var e := smoothstep(0.0, 1.0, k)
			var out := Vector3(sin(e * PI) * 0.42, 0, 0)     # one goes round the back, one round the front
			a.position = from.lerp(to, e) + out * 0.5
			b.position = to.lerp(from, e) - out, 0.0, 1.0, SWAP)
		await t.finished
		a.position = from
		b.position = to
		await _wait(0.2)
	watched = true
	busy = false

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if busy:
		return {"say": "Watch the boxes.", "frames": 40}
	var key := "box%d%s%s" % [puzzle.turn, watched, puzzle.swaps]
	if not watched:
		return {"say": "Ask to be shown.", "at": StepHelp.tap_of(self, "show"), "key": key}
	return {"say": "Tap this box.", "at": StepHelp.tap_of(self, str(puzzle.where())), "key": key}
