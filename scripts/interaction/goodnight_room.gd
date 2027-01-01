class_name GoodnightRoom
extends FinalRoom
## Door 081: eight little doors, one for each door she said goodnight to. Seven are put to bed; the last stays lit.
## Children: Little0-7 (RoomTaps), each with a Glow.

const SOLVED := "doors_asleep"
const DOORS := 8

var off: Array = []

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		off = range(DOORS - 1)
	_dress()

func _dress() -> void:
	for i in DOORS:
		(get_node("Little%d/Glow" % i) as Node3D).visible = not i in off

func prompt_for(what: String) -> String:
	var i := int(what.right(1))
	if i == DOORS - 1:
		return "Read the chalk" if GameState.has_flag(SOLVED) else "Say goodnight to the others first"
	return "" if i in off else "Say goodnight"

func press(what: String) -> void:
	var i := int(what.right(1))
	if i == DOORS - 1:
		if GameState.has_flag(SOLVED):
			Audio.sfx("paper")
			EventBus.open_document.emit("evidence_goodnight")
			Journal.add("evidence_goodnight")
		return
	if i in off:
		return
	off.append(i)
	Audio.sfx("goodnight_latch", -6.0)
	_dress()
	if off.size() == DOORS - 1:
		GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	for i in DOORS - 1:
		if not i in off:
			return {"say": "Say goodnight here.", "at": StepHelp.tap_of(self, "little%d" % i)}
	return {}
