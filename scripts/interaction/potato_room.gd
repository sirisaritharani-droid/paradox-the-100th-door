class_name PotatoRoom
extends TimeRoom
## Door 074: potato prints. The stamps are on the table then; her picture is on the wall both times.
## Children: Core, Cell0-15 (the paper), Past (Stamp0-3, Undo, Again).

const SOLVED := "potatoes_printed"
const COLOURS := [Color(0.62, 0.11, 0.09), Color(0.09, 0.2, 0.55), Color(0.1, 0.38, 0.16), Color(0.38, 0.1, 0.48)]

var prints := PotatoPrints.new()

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		prints.order.assign(PotatoPrints.ANSWER)
	super()
	_dress()

static func ink(stamp: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = COLOURS[stamp]
	m.roughness = 0.9
	return m

func _dress() -> void:
	var paper := PotatoPrints.paint(prints.order)
	for cell in 16:
		var square: MeshInstance3D = get_node("Cell%d" % cell)
		square.visible = paper[cell] >= 0
		if square.visible:
			square.material_override = ink(paper[cell])
	for s in 4:
		(get_node("Past/Stamp%d" % s) as Node3D).visible = s not in prints.order

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("stamp"):
		return "Print" if not done and int(what.right(1)) not in prints.order else ""
	if what == "undo":
		return "" if done or prints.order.is_empty() else "Undo"
	if what == "again":
		return "" if done or prints.order.is_empty() else "Start again"
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "core":
		super(what)
		return
	if what == "undo":
		prints.undo()
	elif what == "again":
		EventBus.puzzle_failed.emit()
		prints.again()
	else:
		prints.stamp(int(what.right(1)))
	Audio.sfx("potato_stamp", -6.0)
	_dress()
	if prints.solved():
		GameState.set_flag(SOLVED)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "potato%s" % [prints.order]
	for i in prints.order.size():
		if prints.order[i] != PotatoPrints.ANSWER[i]:
			return _tap("undo", "Undo.", key)
	if prints.order.size() >= PotatoPrints.ANSWER.size():
		return _tap("undo", "Undo.", key)
	return _tap("stamp%d" % PotatoPrints.ANSWER[prints.order.size()], "Print with this potato.", key)
