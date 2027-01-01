class_name HideRoom
extends TimeRoom
## Door 065: safe places. Hide the three treasures then, and see which are still there now.
## Children: Core, Past (Treasure0-2, Place0-5, Again), Present (Kept0-2).

const SOLVED := "treasures_safe"

var held := -1
var at := [-1, -1, -1]
var _homes: Array = []

func _ready() -> void:
	for t in 3:
		_homes.append((get_node("Past/Treasure%d" % t) as Node3D).position)
	if GameState.has_flag(SOLVED):
		at = SafePlaces.ANSWER.duplicate()
	super()

func show_time() -> void:
	super()
	_dress()

func _dress() -> void:
	for t in 3:
		var where: Vector3 = _homes[t] if at[t] < 0 else (get_node("Past/Place%d" % at[t]) as Node3D).position
		(get_node("Past/Treasure%d" % t) as Node3D).position = where
		var kept: Node3D = get_node("Present/Kept%d" % t)
		kept.position = where
		kept.visible = at[t] >= 0 and SafePlaces.SURVIVES[at[t]]

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("treasure"):
		var t := int(what.right(1))
		return "" if done or held == t else "Pick up the %s" % SafePlaces.TREASURES[t]
	if what.begins_with("place"):
		var p := int(what.right(1))
		if done or held < 0:
			return ""
		if p in at and at[held] != p:
			return "Something is hidden there"
		if not SafePlaces.fits(held, p):
			return "Too small for the %s" % SafePlaces.TREASURES[held]
		return "Hide the %s here" % SafePlaces.TREASURES[held]
	if what == "again":
		return "" if done or (at == [-1, -1, -1] and held < 0) else "Start again"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said == "" or said == "Something is hidden there" or said.begins_with("Too small"):
		return
	if what.begins_with("treasure"):
		held = int(what.right(1))
		Audio.sfx("toy_lift", -10.0)
	elif what.begins_with("place"):
		at[held] = int(what.right(1))
		held = -1
		Audio.sfx("toy_stow", -6.0)
		_dress()
	elif what == "again":
		at = [-1, -1, -1]
		held = -1
		Audio.sfx("toy_stow", -8.0)
		_dress()
	else:
		super(what)
		if not past and not GameState.has_flag(SOLVED) and SafePlaces.safe(at):
			held = -1
			GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "hide%s%d" % [at, held]
	for t in 3:
		var want: int = SafePlaces.ANSWER[t]
		if at[t] == want:
			continue
		if want in at:
			return _tap("again", "Start again.", key)
		if held != t:
			return _tap("treasure%d" % t, "Pick up the %s." % SafePlaces.TREASURES[t], key)
		return _tap("place%d" % want, "Hide the %s here." % SafePlaces.TREASURES[t], key)
	return _cross()
