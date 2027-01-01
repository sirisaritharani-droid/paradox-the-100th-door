class_name NightRoom
extends TimeRoom
## Door 073: the night before. A passage of clocks running backwards. Walking on swaps the room by itself,
## after a chime. At the end the last clock stops them all at the same minute. Nothing here can hurt.
## Children: LastClock (RoomTap), Past and Present (each with Clock0..11, each with Hour and Minute).

const SOLVED := "clocks_stopped"
const CLUE := "evidence_backwards"
const MARKS := [-4.0, -8.0, -12.0]    ## walking past one of these, for the first time, brings a swap
const WARNING := 2.0                  ## seconds from the chime to the swap
const MINUTE := [11.0, 47.0]          ## the minute they all stop at

var passed := 0
var _due := 0.0
var _hands: Array = []                ## [hour node, minute node]

func _ready() -> void:
	for half in ["Past", "Present"]:
		for i in 12:
			var clock: Node3D = get_node("%s/Clock%d" % [half, i])
			_hands.append([clock.get_node("Hour"), clock.get_node("Minute")])
	_hands.append([get_node("LastClock/Hour"), get_node("LastClock/Minute")])
	super()
	if GameState.has_flag(SOLVED):
		passed = MARKS.size()
		_stop()

func _stop() -> void:
	for pair in _hands:
		(pair[0] as Node3D).rotation.z = -TAU * (MINUTE[0] + MINUTE[1] / 60.0) / 12.0
		(pair[1] as Node3D).rotation.z = -TAU * MINUTE[1] / 60.0

func prompt_for(what: String) -> String:
	return "Look at the clock" if what == "clock" else ""

func press(what: String) -> void:
	if what != "clock":
		return
	if not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		_due = 0.0
		_stop()
		Audio.sfx("clocks_stop", -6.0)
	Journal.add(CLUE)
	EventBus.open_document.emit(CLUE)

func _process(delta: float) -> void:
	if not is_visible_in_tree() or GameState.has_flag(SOLVED):
		return
	for i in _hands.size():       # backwards, each at its own pace
		(_hands[i][1] as Node3D).rotate_z(delta * (0.9 + 0.13 * (i % 5)))
		(_hands[i][0] as Node3D).rotate_z(delta * 0.08)
	var at := player_at()
	if passed < MARKS.size() and absf(at.x) < 3.2 and at.z < MARKS[passed]:
		passed += 1
		_due = WARNING
		Audio.sfx("night_chime", -12.0 if Settings.values.calm_scares else -5.0)
	if _due > 0.0:
		_due -= delta
		if _due <= 0.0:
			swap()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return _tap("clock", "Look at the clock at the far end.") if goal == "flag:" + SOLVED else {}
