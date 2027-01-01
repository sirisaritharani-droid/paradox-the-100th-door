class_name PhotoHall
extends FinalRoom
## Door 088: a hallway of photographs of the two of them. As each is passed the man in it goes pale, then blank, and the child
## turns to look for him. At the end, the mirror is a moment late.
## Children: Photo0-3 (each with Man, Child/Head), Mirror/Self, Back (RoomTap under the last frame). Nothing here can hurt.

const SOLVED := "mirror_reached"
const AT := [-2.5, -5.0, -7.5, -10.0]
const LATE := 1.2

var passed := 0
var _waited := 0.0

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		passed = AT.size()
		for i in AT.size():
			_blank(i, true)
		(get_node("Mirror/Self") as Node3D).visible = true

## The man leaves a picture: pale first, then nothing.
func _blank(i: int, at_once := false) -> void:
	var man: Node3D = get_node("Photo%d/Man" % i)
	var head: Node3D = get_node("Photo%d/Child/Head" % i)
	head.rotation.y = deg_to_rad(70.0)
	if at_once:
		man.visible = false
		return
	for part: MeshInstance3D in man.find_children("*", "MeshInstance3D", true, false):
		part.material_override = load("res://assets/materials/final_cream.tres")
	get_tree().create_timer(1.6, false).timeout.connect(func(): man.visible = false)

func tick(delta: float) -> void:
	var z := player_at().z
	if passed < AT.size() and z < AT[passed] - 0.3:
		_blank(passed)
		Audio.sfx("frame_creak", -10.0)
		passed += 1
		if passed == 2 and not GameState.has_flag("daddy_called"):
			GameState.set_flag("daddy_called")
			Narrative.say("child_daddy")
	if not GameState.has_flag(SOLVED) and passed == AT.size() and z < -11.2:
		_waited += delta
		if _waited >= LATE:
			(get_node("Mirror/Self") as Node3D).visible = true
			Audio.sfx("mirror_late", -6.0)
			GameState.set_flag(SOLVED)
			Narrative.say("eva_088")

func prompt_for(what: String) -> String:
	return "Look behind the frame" if what == "back" and passed == AT.size() else ""

func press(what: String) -> void:
	if prompt_for(what) != "":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_who")
		Journal.add("evidence_who")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if passed < AT.size():
		return {"say": "Walk on to the next photograph.", "at": to_global(Vector3(0.0, 0.05, AT[passed] - 0.6)), "key": "photo%d" % passed, "frames": 30}
	return {"say": "Stand before the mirror and wait.", "at": to_global(Vector3(0.0, 0.05, -11.8)), "frames": 40}
