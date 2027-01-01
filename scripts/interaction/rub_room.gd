class_name RubRoom
extends FinalRoom
## Door 094: her big drawing with a steel door in it, and two paper figures. Whoever is moved into the doorway is rubbed
## out, line by line; the other steps out into the daylight, looks round, and cannot say what is missing. Try both.
## Children: His, Hers (RoomTaps, each with Paper and Lines), Doorway, Corner (RoomTaps).

const SOLVED := "rubbed_both"
const HOME := {"His": Vector3(-1.75, 0, -5.55), "Hers": Vector3(-0.95, 0, -5.55)}
const IN_DOOR := Vector3(0.25, 0, -5.86)
const OUTSIDE := Vector3(1.45, 0, -5.55)
const WHO := {"his": "His", "hers": "Hers"}

var held := ""      ## who is in the doorway: "his", "hers" or nobody
var busy := false

func prompt_for(what: String) -> String:
	if what == "corner":
		return "Read the corner" if GameState.has_flag("rubbed_one") else ""
	if busy:
		return ""
	if held != "":
		return "Move them back"
	if what == "his":
		return "Put him in the door"
	return "Put her in the door" if what == "hers" else ""

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "corner":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_rubbed")
		Journal.add("evidence_rubbed")
	elif held != "":
		_back()
	else:
		_put(what)

func _put(who: String) -> void:
	held = who
	busy = true
	var inside: Node3D = get_node(String(WHO[who]))
	var other: Node3D = get_node("Hers" if who == "his" else "His")
	Audio.sfx("paper", -8.0)
	var t := create_tween()
	t.tween_property(inside, "position", IN_DOOR, 0.7)
	t.parallel().tween_property(other, "position", OUTSIDE, 0.9)
	for line: Node3D in inside.get_node("Lines").get_children():
		t.tween_callback(func():
			line.visible = false
			Audio.sfx("rub_out", -12.0))
		t.tween_interval(0.16)
	t.tween_callback(func(): (inside.get_node("Paper") as Node3D).visible = false)
	for turn in [-55.0, 55.0, -35.0]:     # looking round for something
		t.tween_property(other, "rotation_degrees:y", turn, 0.45)
	t.tween_property(other, "rotation_degrees:y", 0.0, 0.4)
	t.tween_callback(_rubbed.bind(who))

func _rubbed(who: String) -> void:
	busy = false
	GameState.set_flag("rubbed_" + who)
	GameState.set_flag("rubbed_one")
	if GameState.has_flag("rubbed_his") and GameState.has_flag("rubbed_hers") and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		Narrative.say("eva_094")

func _back() -> void:
	busy = true
	held = ""
	Audio.sfx("paper", -8.0)
	var t := create_tween()
	for name in HOME:
		var figure: Node3D = get_node(name)
		(figure.get_node("Paper") as Node3D).visible = true
		for line: Node3D in figure.get_node("Lines").get_children():
			line.visible = true
		t.parallel().tween_property(figure, "position", HOME[name], 0.6)
	t.chain().tween_callback(func(): busy = false)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:rubbed_one" and goal != "flag:" + SOLVED:
		return {}
	if busy:
		return {"say": "Watch.", "frames": 40}
	if held != "":
		return {"say": "Move them back.", "at": StepHelp.tap_of(self, "doorway")}
	var who := "his" if not GameState.has_flag("rubbed_his") else "hers"
	return {"say": "Put %s in the door." % ("him" if who == "his" else "her"), "at": StepHelp.tap_of(self, who)}
