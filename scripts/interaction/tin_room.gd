class_name TinRoom
extends FinalRoom
## Door 086: her tin of things that must not get lost. One thing from each world goes in, then the lid goes on.
## Children: Thing0-3 (RoomTaps), Tin (RoomTap), Lid, Inside (RoomTap on the raised lid).

const SOLVED := "tin_closed"
const THINGS := ["the marble", "the clay sun", "the paper badge", "the wooden rabbit"]
const SOUNDS := ["marble_in", "tin_clay", "tin_paper", "tin_wood"]
const TIN := Vector3(0, 0.86, -3.2)

var held: Array = []
var _from: Array = []

func _ready() -> void:
	for i in THINGS.size():
		_from.append((get_node("Thing%d" % i) as Node3D).position)
	if GameState.has_flag(SOLVED):
		held = range(THINGS.size())
	_dress()

static func slot(i: int) -> Vector3:
	return TIN + Vector3(-0.12 if i % 2 == 0 else 0.12, 0.02, -0.09 if i < 2 else 0.09)

func _dress() -> void:
	var shut := GameState.has_flag(SOLVED)
	for i in THINGS.size():
		var thing: Node3D = get_node("Thing%d" % i)
		thing.position = slot(i) if i in held else _from[i]
		thing.scale = Vector3.ONE * (0.6 if i in held else 1.0)
		thing.visible = not shut
		for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = i in held     # once in, only the tin itself is tapped
	var lid: Node3D = get_node("Lid")
	lid.position = TIN + (Vector3(0, 0.15, 0) if shut else Vector3(0, 0.34, -0.25))
	lid.rotation.x = 0.0 if shut else deg_to_rad(80.0)
	var under: Node3D = get_node("Inside")
	under.visible = not shut
	for shape: CollisionShape3D in under.find_children("*", "CollisionShape3D", true, false):
		shape.disabled = shut

func prompt_for(what: String) -> String:
	if GameState.has_flag(SOLVED):
		return ""
	if what == "inside":
		return "Read inside the lid"
	if what == "tin":
		return "Close the lid" if held.size() == THINGS.size() else "Something is still out"
	var i := int(what.right(1))
	return "" if i in held else "Put %s in" % THINGS[i]

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "inside":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_tin")
		Journal.add("evidence_tin")
		return
	if what == "tin":
		if held.size() < THINGS.size():
			return
		Audio.sfx("tin_lid", -6.0)
		GameState.set_flag(SOLVED)
	else:
		var i := int(what.right(1))
		held.append(i)
		Audio.sfx(SOUNDS[i], -6.0)
	_dress()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	for i in THINGS.size():
		if not i in held:
			return {"say": "Put %s in the tin." % THINGS[i], "at": StepHelp.tap_of(self, "thing%d" % i)}
	return {"say": "Close the lid.", "at": StepHelp.tap_of(self, "tin")}
