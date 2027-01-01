class_name WaitingRoom
extends TimeRoom
## Door 068: waiting up. Two knocks from the wardrobe, and a wait. Knock once; then look inside it in the other time.
## Children: Core, Past (Open, Inside), Present (Door, Knock).

const KNOCKED := "knocked_back"
const SOLVED := "wardrobe_seen"
const CLUE := "evidence_one_more"
const PAUSE := 4.5       ## seconds between one pair of knocks and the next

var knocks := 0          ## knocks heard, for the test
var _wait := 1.5
var _second := false

func show_time() -> void:
	super()
	_dress()

func _dress() -> void:
	var open := GameState.has_flag(KNOCKED)
	(get_node("Past/Shut") as Node3D).visible = not open
	(get_node("Past/Open") as Node3D).visible = open

func prompt_for(what: String) -> String:
	if what == "knock":
		return "Knock once" if not GameState.has_flag(KNOCKED) else ""
	if what == "inside":
		return "Look inside" if GameState.has_flag(KNOCKED) else ""
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "knock":
		GameState.set_flag(KNOCKED)
		_knock()
		_dress()
	elif what == "inside":
		Audio.sfx("paper")
		GameState.set_flag(SOLVED)
		Journal.add(CLUE)
		EventBus.open_document.emit(CLUE)
	else:
		super(what)

func _knock() -> void:
	Audio.at("wardrobe_knock", (get_node("Body") as Node3D).global_position + Vector3.UP, -10.0 if Settings.values.calm_scares else -3.0)

func _process(delta: float) -> void:
	if past or GameState.has_flag(KNOCKED) or not is_visible_in_tree() or player_at().z > -0.5 or absf(player_at().x) > 3.5:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	knocks += 1
	_knock()
	_second = not _second
	_wait = 0.55 if _second else PAUSE

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if not GameState.has_flag(KNOCKED):
		return _tap("knock", "Knock once.")
	return _tap("inside", "Look inside.")
