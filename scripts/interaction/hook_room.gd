class_name HookRoom
extends TimeRoom
## Door 079: the raincoat hook. Then: hang the small coat on the low hook. Now: a grown coat, still wet.
## Children: Core, Past (Coat, Hook, HungCoat), Present (WetCoat).

const HUNG := "little_coat_hung"
const SOLVED := "wet_coat_touched"
const CLUE := "evidence_wet_coat"

var carrying := false

func _ready() -> void:
	super()
	_dress()

func _dress() -> void:
	var done := GameState.has_flag(HUNG)
	(get_node("Past/Coat") as Node3D).visible = not done and not carrying
	(get_node("Past/HungCoat") as Node3D).visible = done

func prompt_for(what: String) -> String:
	if what == "coat":
		return "" if carrying or GameState.has_flag(HUNG) else "Take the coat"
	if what == "hook":
		return "Hang it up" if carrying else ""
	if what == "wet":
		return "Touch the coat" if GameState.has_flag(HUNG) else ""
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "coat":
		carrying = true
		Audio.sfx("coat_rustle", -8.0)
	elif what == "hook":
		carrying = false
		GameState.set_flag(HUNG)
		Audio.sfx("coat_rustle", -6.0)
	elif what == "wet":
		GameState.set_flag(SOLVED)
		Audio.sfx("coat_drip", -4.0)
		Journal.add(CLUE)
		EventBus.open_document.emit(CLUE)
	else:
		super(what)
		return
	_dress()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if GameState.has_flag(HUNG):
		return _tap("wet", "Touch the coat.")
	if carrying:
		return _tap("hook", "Hang it up.")
	return _tap("coat", "Take the coat.")
