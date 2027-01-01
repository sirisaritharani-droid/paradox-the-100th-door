class_name StillRoom
extends TimeRoom
## Door 064: someone still. Each time you come back to now, a figure in a yellow raincoat stands nearer.
## It only ever moves during a swap, and it never touches. The third time it is gone.
## Children: Core0 (near), Core1 (far), FarDoor, Present (with Figure and Rabbit), Past.

const GONE := "figure_gone"
const CLUE := "evidence_rabbit_ear"
const SPOTS := [-11.6, -5.0]      ## where the figure stands on the first and second time back

var returns := 0
var last := -1

func _ready() -> void:
	if GameState.has_flag(GONE):
		returns = 3
	super()

func show_time() -> void:
	super()
	_dress()

func _dress() -> void:
	var figure: Node3D = get_node("Present/Figure")
	figure.visible = returns in [1, 2]
	if figure.visible:
		figure.position.z = SPOTS[returns - 1]
	var gone := GameState.has_flag(GONE)
	_show(get_node("Present/Rabbit"), gone)
	_show(get_node("FarDoor"), not gone)

func _show(node: Node3D, on: bool) -> void:
	node.visible = on
	for shape: CollisionShape3D in node.find_children("*", "CollisionShape3D", true, false):
		shape.disabled = not on or (node.get_parent() is TimeGroup and past)

func prompt_for(what: String) -> String:
	if what == "rabbit":
		return "Look at the rabbit" if GameState.has_flag(GONE) and not past else ""
	if what.begins_with("core"):
		if not GameState.has_flag(GONE) and int(what.right(1)) == last:
			return "It is quiet. Try the other one."
		return super("core")
	return ""

func press(what: String) -> void:
	var said := prompt_for(what)
	if said == "":
		return
	if what == "rabbit":
		Audio.sfx("paper")
		EventBus.open_document.emit(CLUE)
		Journal.add(CLUE)
	elif said != "It is quiet. Try the other one.":
		last = int(what.right(1))
		if past and not GameState.has_flag(GONE):
			returns += 1
			if returns >= 3:
				GameState.set_flag(GONE)
			else:
				Audio.sfx("still_note", -8.0)
		swap()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + GONE:
		return {}
	return _cross("core1" if last == 0 else "core0")
