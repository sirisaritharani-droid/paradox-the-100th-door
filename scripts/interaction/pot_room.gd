class_name PotRoom
extends TimeRoom
## Door 063: plant then, look now. Tap a seed, tap a pot; the vines must make stairs up to the shelf.
## Children: Core, Past (Seed1-3, Pot0-3 with Sprout1-3, Again), Present (Vine0-3 with V1-3, Peg), Shelf.

const SOLVED := "peg_taken"
const NAMES := ["", "one-leaf", "two-leaf", "three-leaf"]

var held := 0
var planted := [0, 0, 0, 0]

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		planted = BeanPots.ANSWER.duplicate()
	super()
	_dress()

func _dress() -> void:
	for i in 4:
		for s in range(1, 4):
			(get_node("Past/Pot%d/Sprout%d" % [i, s]) as Node3D).visible = planted[i] == s
			(get_node("Present/Vine%d/V%d" % [i, s]) as Node3D).visible = planted[i] == s
	(get_node("Present/Peg") as Node3D).visible = not GameState.has_flag(SOLVED)

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("seed"):
		var s := int(what.right(1))
		return "" if done or held == s else "Take the %s seed" % NAMES[s]
	if what.begins_with("pot"):
		if done:
			return ""
		if held == 0:
			return "Pick a seed first"
		return "Plant the %s seed here" % NAMES[held]
	if what == "again":
		return "" if done or planted == [0, 0, 0, 0] else "Start again"
	if what == "peg":
		if done:
			return ""
		return "Take the peg" if BeanPots.solved(planted) else "Too high to reach"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said in ["", "Pick a seed first", "Too high to reach"]:
		return
	if what.begins_with("seed"):
		held = int(what.right(1))
		Audio.sfx("seed_pat", -12.0)
	elif what.begins_with("pot"):
		planted[int(what.right(1))] = held
		held = 0
		Audio.sfx("seed_pat", -4.0)
		_dress()
	elif what == "again":
		planted = [0, 0, 0, 0]
		held = 0
		Audio.sfx("seed_pat", -6.0)
		_dress()
	elif what == "peg":
		GameState.set_flag(SOLVED)
		Audio.sfx("peg_lift", -4.0)
		_dress()
	else:
		super(what)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if BeanPots.solved(planted):
		return _tap("peg", "Take the peg.")
	var key := "pot%s%d" % [planted, held]
	for i in 4:
		var want: int = BeanPots.ANSWER[i]
		if planted[i] == want:
			continue
		if want == 0:
			return _tap("again", "Start again.", key)
		if held != want:
			return _tap("seed%d" % want, "Take the %s seed." % NAMES[want], key)
		return _tap("pot%d" % i, "Plant it in this pot.", key)
	return {}
