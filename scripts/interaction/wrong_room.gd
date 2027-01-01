class_name WrongRoom
extends Node3D
## Door 053: a copy of a bedroom that copies itself again as the player moves, one more thing wrong each time, three
## times over. A man sits with his back to them and never turns. The doorway stays as it was, and walking out is all
## there is to do. Nothing here can hurt or shut anyone in.
## Children: Bed, Change1..3, Clocks (every "Hand" under them runs backwards) and the note.

const SOLVED := "wrong_room_left"
const CHANGES := 3
const MOVE := 1.2        ## the player has moved this far
const WAIT := 2.5        ## and this long has passed

var changes := 0
var _inside := false
var _deep := false
var _mark := Vector3.ZERO
var _since := 0.0

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		changes = CHANGES
		_inside = true
	_show()

func _show() -> void:
	for i in range(1, CHANGES + 1):
		(get_node("Change%d" % i) as Node3D).visible = changes >= i
	(get_node("Bed") as Node3D).scale.x = 1.35 if changes >= 1 else 1.0

func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	for hand in find_children("Hand*", "Node3D", true, false):
		hand.rotation.x += delta * (1.4 if hand.name.begins_with("HandLong") else 0.12)
	if GameState.has_flag(SOLVED):
		return
	var at := to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)
	if not _inside:
		if at.x > 4.2 and at.z < -5.0:
			_inside = true
			_mark = at
			Narrative.say("wrong_goodnight_1")
			Narrative.say("eva_053")
		return
	_since += delta
	_deep = _deep or at.x > 5.8
	if _deep and at.x < 3.3:
		GameState.set_flag(SOLVED)
	elif changes < CHANGES and at.x > 3.9 and _since >= WAIT and at.distance_to(_mark) >= MOVE:
		changes += 1
		_since = 0.0
		_mark = at
		_show()
		Audio.at("clock_skip", to_global(Vector3(11.5, 2.4, -8.6)), 0.0)
		Audio.at("chair_creak", to_global(Vector3(9.4, 0.6, -6.0)), -6.0)
		Narrative.say("wrong_goodnight_%d" % (changes + 1))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if not _deep:
		return {"say": "Walk further into the room.", "at": to_global(Vector3(6.6, 0.05, -7.5)), "frames": 30}
	return {"say": "This is not her room. Walk back out of it.", "at": to_global(Vector3(2.6, 0.05, -7.5)), "frames": 30}
