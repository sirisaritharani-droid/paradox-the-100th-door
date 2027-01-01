class_name LastTime
extends FinalRoom
## Door 095: the last corridor in emergency light, with Door 100 drawn at its end. Speakers play the player's own voice
## from earlier runs as they are passed, and screens show that back walking away. The last speaker says nothing and waits.
## Walking past it is all there is to do. Nothing here can hurt. Children: Screen0-3 (each with Back), Waiting (its lamp),
## Label (RoomTap), Light.

const SOLVED := "last_passed"
const SPEAKERS := [-2.6, -5.2, -7.8, -10.4, -13.0]
const LINES := ["last_no", "last_not_yet", "last_shut", "last_forget"]

var passed := 0
var _walking: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _clock := 0.0

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		passed = SPEAKERS.size()
		for i in 4:
			(get_node("Screen%d/Back" % i) as Node3D).visible = false

func tick(delta: float) -> void:
	var z := player_at().z
	var calm: bool = Settings.values.calm_scares
	# each voice starts a little before its speaker is reached
	while passed < SPEAKERS.size() and z < SPEAKERS[passed] + 0.6:
		if passed < LINES.size():
			Audio.sfx("tape_hiss", -20.0 if calm else -12.0)
			Narrative.say(LINES[passed])
			_walking[passed] = 0.001
		passed += 1
	for i in 4:     # the back on the screen goes away, getting smaller
		if _walking[i] > 0.0 and _walking[i] < 1.0:
			_walking[i] = minf(1.0, _walking[i] + delta / 4.0)
			var back: Node3D = get_node("Screen%d/Back" % i)
			back.scale = Vector3.ONE * lerpf(1.0, 0.25, _walking[i])
			back.position.y = lerpf(0.0, 0.12, _walking[i])
			back.visible = _walking[i] < 1.0
	_clock += delta
	(get_node("Waiting") as Node3D).scale = Vector3.ONE * (1.0 if calm else 1.0 + 0.25 * sin(_clock * 2.0))     # slow, never a flash
	(get_node("Light") as OmniLight3D).light_energy = 1.0 if calm else 1.3
	if z < SPEAKERS[4] - 0.9 and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		Narrative.say("eva_095")

func prompt_for(what: String) -> String:
	return "Read the tape label" if what == "label" else ""

func press(what: String) -> void:
	if what == "label":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_runs")
		Journal.add("evidence_runs")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	return {"say": "Walk on to the end of the hall.", "at": to_global(Vector3(0.0, 0.05, SPEAKERS[4] - 1.4)), "frames": 30}
