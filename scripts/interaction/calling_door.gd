class_name CallingDoorRoom
extends TimeRoom
## Door 077: one door, and a voice behind it: a child's then, a grown woman's now. Nothing here can fail or hurt.
## The door is opened once in each time, in either order; then there is the label from a recording.
## Children: Core, Call (AudioStreamPlayer3D), Past (DoorThen, SwingThen), Present (DoorNow, SwingNow).

const SOLVED := "voices_heard"
const CLUE := "evidence_same_call"
const SIDES := {"door_then": "called_then", "door_now": "called_now"}
const LINES := {"door_then": "child_daddy", "door_now": "grown_daddy"}
const NEAR := -2.0       ## she calls while the player is further in than this
const GAP := 6.0         ## seconds between calls
const OPEN := 100.0      ## degrees

var calls := 0
var _wait := 0.8

func _ready() -> void:
	super()
	for what in SIDES:
		if GameState.has_flag(SIDES[what]):
			_swing(what).rotation_degrees.y = OPEN

func _swing(what: String) -> Node3D:
	return get_node("Past/SwingThen" if what == "door_then" else "Present/SwingNow")

func _side() -> String:
	return "door_then" if past else "door_now"

func swap() -> void:
	super()
	$Call.stop()
	_wait = 0.8

func prompt_for(what: String) -> String:
	if SIDES.has(what):
		if not GameState.has_flag(SIDES[what]):
			return "Open the door"
		return "Read the label" if GameState.has_flag(SOLVED) else ""
	return super(what)

func press(what: String) -> void:
	if not SIDES.has(what):
		super(what)
		return
	if prompt_for(what) == "":
		return
	if not GameState.has_flag(SIDES[what]):
		GameState.set_flag(SIDES[what])
		$Call.stop()
		Audio.at("door_creak", ($Call as Node3D).global_position, -6.0)
		create_tween().tween_property(_swing(what), "rotation_degrees:y", OPEN, 1.6).set_trans(Tween.TRANS_SINE)
		if not SIDES.values().all(func(f): return GameState.has_flag(f)):
			return
		GameState.set_flag(SOLVED)
	Journal.add(CLUE)
	EventBus.open_document.emit(CLUE)

func _process(delta: float) -> void:
	if not is_visible_in_tree() or GameState.ui_open or GameState.has_flag(SIDES[_side()]):
		return
	var at := player_at()
	if absf(at.x) > 3.0 or at.z > NEAR or at.z < -12.0:
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = GAP
		call_out()

func call_out() -> void:
	calls += 1
	var line: String = LINES[_side()]
	$Call.stream = load("res://assets/audio/voice/%s.ogg" % line)
	$Call.play()
	EventBus.subtitle.emit(Narrative.lines[line].speaker, Narrative.lines[line].text, 2.4)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	for side in SIDES:
		if not GameState.has_flag(SIDES[side]):
			return _tap(side, "Open this door.")
	return {}
