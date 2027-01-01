class_name TeaRoom
extends FinalRoom
## Door 090: lay the table. Three cups: his, hers and the rabbit's. When all are down, the big one slides across to the grown
## woman's chair, and there is no cup at his place. Children: Cup0-2 (RoomTaps), Saucer (RoomTap).

const SOLVED := "tea_laid"
const CUPS := ["the big cup", "the small cup", "the rabbit's cup"]
const TOP := 0.77
const PLACES := [Vector3(-0.55, TOP, -2.75), Vector3(-0.15, TOP, -3.25), Vector3(-0.6, TOP, -3.25)]
const HERS := Vector3(0.55, TOP, -2.85)     ## where the big cup goes, in front of the pulled-out chair

var set_down: Array = []
var _from: Array = []

func _ready() -> void:
	for i in 3:
		_from.append((get_node("Cup%d" % i) as Node3D).position)
	if GameState.has_flag(SOLVED):
		set_down = [0, 1, 2]
	_dress()

func _dress() -> void:
	for i in 3:
		var cup: Node3D = get_node("Cup%d" % i)
		cup.position = PLACES[i] if i in set_down else _from[i]
	if GameState.has_flag(SOLVED):
		(get_node("Cup0") as Node3D).position = HERS

func prompt_for(what: String) -> String:
	if what == "saucer":
		return "Look under the saucer" if GameState.has_flag(SOLVED) else ""
	var i := int(what.right(1))
	return "" if i in set_down else "Put out %s" % CUPS[i]

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "saucer":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_tea")
		Journal.add("evidence_tea")
		return
	var i := int(what.right(1))
	set_down.append(i)
	Audio.sfx("cup_down", -6.0)
	_dress()
	if set_down.size() == 3:
		GameState.set_flag(SOLVED)
		var cup: Node3D = get_node("Cup0")
		var t := create_tween()
		t.tween_interval(1.0)
		t.tween_callback(Audio.sfx.bind("cup_slide", -6.0))
		t.tween_property(cup, "position", HERS, 1.6).set_trans(Tween.TRANS_SINE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	for i in 3:
		if not i in set_down:
			return {"say": "Put out %s." % CUPS[i], "at": StepHelp.tap_of(self, "cup%d" % i)}
	return {}
