class_name FrameHall
extends Node3D
## Door 047: photographs down a narrow hall, one for each birthday. Each comes up as the player reaches it.
## Children: Frame1..Frame8, each with a Photo (Frame8 has none), and Eight (a RoomTap over the empty frame).

const SOLVED := "frame_pressed"
const CLUE := "evidence_frame_eight"
const AHEAD := 1.5     ## a photograph comes up when the player is this far short of it

var filled := 0

func _ready() -> void:
	for n in range(1, 8):
		_photo(n).visible = false
	if GameState.has_flag(SOLVED):
		filled = 7
		for n in range(1, 8):
			_photo(n).visible = true

func _photo(n: int) -> Node3D:
	return get_node("Frame%d/Photo" % n)

func _physics_process(_delta: float) -> void:
	if filled >= 7 or not is_visible_in_tree():
		return
	var at := to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)
	var frame: Node3D = get_node("Frame%d" % (filled + 1))
	if at.x > frame.position.x - AHEAD and at.x > 4.0 and at.z < -5.0:
		filled += 1
		_photo(filled).visible = true
		Audio.at("shutter", frame.global_position, -6.0)

func prompt_for(_what: String) -> String:
	if filled < 7:
		return ""
	return "Look at the empty frame" if GameState.has_flag(SOLVED) else "Press the empty frame"

func press(_what: String) -> void:
	if filled < 7:
		return
	Audio.sfx("paper")
	EventBus.open_document.emit(CLUE)
	Journal.add(CLUE)
	GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if filled < 7:
		var frame: Node3D = get_node("Frame%d" % (filled + 1))
		return {"say": "Walk on to the next photograph.", "at": to_global(Vector3(frame.position.x - 0.5, 0.05, -7.5)), "key": "frame%d" % filled}
	return {"say": "Press the empty frame.", "at": StepHelp.find(self, func(n): return n is Interactable)}
