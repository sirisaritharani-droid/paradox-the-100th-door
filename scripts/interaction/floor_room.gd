class_name FloorRoom
extends TimeRoom
## Door 062: the floor is water. Gaps you cannot step into differ in the two times; swap at a stand to get across.
## Children: Core0-2 (RoomTaps), Past and Present, each with a Gaps node.

const SOLVED := "floor_crossed"

var _cell := TwoFloors.START

func _ready() -> void:
	stranded_z = -999.0 if GameState.has_flag(SOLVED) else -1.0
	super()
	if GameState.has_flag(SOLVED):
		_mend()

## The floor is whole again, so nobody can be caught on the far side.
func _mend() -> void:
	for half in ["Past", "Present"]:
		var gaps := get_node_or_null(half + "/Gaps")
		if gaps:
			gaps.free()

## The tile under a point in the room.
static func cell_at(at: Vector3) -> Vector2i:
	if at.z > -1.0:
		return TwoFloors.START
	if at.z <= -10.0:
		return TwoFloors.GOAL
	return Vector2i(clampi(floori(at.x + 2.5), 0, 4), floori(-at.z - 1.0))

static func cell_centre(cell: Vector2i) -> Vector3:
	if cell == TwoFloors.START:
		return Vector3(0, 0, -0.6)
	if cell == TwoFloors.GOAL:
		return Vector3(0, 0, -10.5)
	return Vector3(cell.x - 2.0, 0, -1.5 - cell.y)

func prompt_for(what: String) -> String:
	if what.begins_with("core"):
		if not GameState.has_flag(SOLVED) and cell_at(player_at()) != TwoFloors.STANDS[int(what.right(1))]:
			return "Step onto its tile"
		return super("core")
	return ""

func press(what: String) -> void:
	if what.begins_with("core") and prompt_for(what) not in ["", "Step onto its tile"]:
		swap()

func _process(_delta: float) -> void:
	if not is_visible_in_tree() or GameState.has_flag(SOLVED):
		return
	var at := player_at()
	if absf(at.x) > 2.8 or at.z > 0.0:
		return
	var cell := cell_at(at)
	if cell == _cell:
		return
	_cell = cell
	if cell == TwoFloors.GOAL:
		GameState.set_flag(SOLVED)
		Audio.sfx("cushion_thump", -6.0)
		_mend()
	elif cell != TwoFloors.START:
		Audio.sfx("plank_creak", -14.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	return _floor_step(TwoFloors, cell_at(player_at()), cell_centre)
