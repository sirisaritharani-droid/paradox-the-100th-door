class_name ClockRoom
extends TimeRoom
## Door 069: the kitchen clock. Fit the gears then, and come back to now to see it go.
## Children: Core, Drive, HandWheel, Hands, Past (Gear0-3, Peg0-3), Present (Copy0-3).

const SOLVED := "clock_running"
const NAMES := ["small", "middle", "large", "biggest"]
const BOARD := Vector3(0, 1.35, -5.86)

var held := -1
var at := [-1, -1, -1, -1]
var _trays: Array = []

func _ready() -> void:
	for g in 4:
		_trays.append((get_node("Past/Gear%d" % g) as Node3D).position)
	if GameState.has_flag(SOLVED):
		at = GearTrain.ANSWER.duplicate()
	super()

func show_time() -> void:
	super()
	_dress()

static func on_board(p: Vector2) -> Vector3:
	return BOARD + Vector3(p.x, p.y, 0)

func _dress() -> void:
	for g in 4:
		var gear: Node3D = get_node("Past/Gear%d" % g)
		var copy: Node3D = get_node("Present/Copy%d" % g)
		if at[g] < 0:
			gear.position = _trays[g] + Vector3.UP * (0.12 if held == g else 0.0)
			gear.rotation.x = -PI * 0.5      # lying flat
		else:
			gear.position = on_board(GearTrain.PEGS[at[g]])
			gear.rotation.x = 0.0
		copy.position = gear.position
		copy.rotation.x = gear.rotation.x

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("gear"):
		var g := int(what.right(1))
		if done or held == g:
			return ""
		return "Take it off" if at[g] >= 0 else "Pick up the %s gear" % NAMES[g]
	if what.begins_with("peg"):
		if done:
			return ""
		if held < 0:
			return "Pick up a gear first"
		return "Fit the gear here" if GearTrain.fits(at, held, int(what.right(1))) else "No room for it there"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said in ["", "Pick up a gear first", "No room for it there"]:
		return
	if what.begins_with("gear"):
		var g := int(what.right(1))
		if at[g] >= 0:
			at[g] = -1
			held = -1
		else:
			held = g
		Audio.sfx("gear_click", -10.0)
		_dress()
	elif what.begins_with("peg"):
		at[held] = int(what.right(1))
		held = -1
		Audio.sfx("gear_click", -4.0)
		_dress()
	else:
		super(what)
		if not past and not GameState.has_flag(SOLVED) and GearTrain.joined(at):
			held = -1
			GameState.set_flag(SOLVED)
			Audio.sfx("clock_start", -6.0)

func _process(delta: float) -> void:
	var running := not past and GameState.has_flag(SOLVED)
	if not running or not is_visible_in_tree():
		return
	var turn := delta * 0.8
	(get_node("Drive") as Node3D).rotate_z(turn)
	(get_node("HandWheel") as Node3D).rotate_z(-turn * GearTrain.DRIVE_R / GearTrain.HANDS_R)
	for g in 4:
		if at[g] >= 0:
			var way := -1.0 if at[g] == 0 else 1.0
			(get_node("Present/Copy%d/Turn" % g) as Node3D).rotate_z(way * turn * GearTrain.DRIVE_R / GearTrain.RADII[g])
	(get_node("Hands/Minute") as Node3D).rotate_z(-delta * 0.5)
	(get_node("Hands/Hour") as Node3D).rotate_z(-delta * 0.04)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "clock%s%d" % [at, held]
	for g in 4:
		var want: int = GearTrain.ANSWER[g]
		if at[g] == want:
			continue
		if at[g] >= 0:
			return _tap("gear%d" % g, "Take this gear off.", key)
		if want < 0:
			continue
		var there := at.find(want)
		if there >= 0:
			return _tap("gear%d" % there, "Take this gear off.", key)
		if held != g:
			return _tap("gear%d" % g, "Pick up the %s gear." % NAMES[g], key)
		return _tap("peg%d" % want, "Fit the gear here.", key)
	return _cross()
