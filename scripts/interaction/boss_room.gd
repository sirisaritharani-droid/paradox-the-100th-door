class_name BossRoom
extends Node3D
## Door 055: the copy of his office. Sit in the chair that is far too big, ask nicely, take the paper badge.
## Children: Chair, Please and Badge (RoomTaps), Picture (the child's lock on the screen, with its Shackle).

const SOLVED := "badge_taken"
const SAT := "sat_in_chair"
const ASKED := "asked_nicely"
const CLUE := "evidence_boss_badge"
const SEAT := Vector3(8.3, 0.0, -7.5)     ## where the player sits
const STAND := Vector3(8.4, 0.02, -9.0)   ## and where they get up to
const EYE := 1.2

var sitting := false

func _ready() -> void:
	_show()
	_sit_again.call_deferred()

## A game saved in the chair comes back in the chair.
func _sit_again() -> void:
	var player := _player()
	if GameState.has_flag(SAT) and not GameState.has_flag(SOLVED) and to_local(player.global_position).distance_to(SEAT) < 0.8:
		_sit()

func _player() -> Player:
	return get_tree().get_first_node_in_group("player")

func _solid(off: bool) -> void:
	for shape in get_node("Chair").find_children("*", "CollisionShape3D", true, false):
		shape.disabled = off

func _sit() -> void:
	var player := _player()
	sitting = true
	_solid(true)
	player.move_locked = true
	player.eye_override = EYE
	player.velocity = Vector3.ZERO
	player.global_position = to_global(SEAT)
	player.look_toward(to_global(Vector3(10.8, 1.3, -7.5)))
	_show()

func _stand() -> void:
	var player := _player()
	sitting = false
	player.global_position = to_global(STAND)
	player.move_locked = false
	player.eye_override = -1.0
	_solid(false)

func _show() -> void:
	var asked := GameState.has_flag(ASKED)
	(get_node("Picture") as Node3D).visible = sitting or GameState.has_flag(SAT)
	(get_node("Please") as Node3D).visible = sitting and not asked
	(get_node("Badge") as Node3D).visible = asked and not GameState.has_flag(SOLVED)
	var shackle: Node3D = get_node("Picture/Shackle")
	shackle.position.y = 0.06 if asked else 0.0

func prompt_for(what: String) -> String:
	match what:
		"chair":
			return "" if sitting or GameState.has_flag(SOLVED) else "Sit in the big chair"
		"please":
			return "Please" if sitting else ""
	return "Take the badge" if sitting else ""

func press(what: String) -> void:
	if prompt_for(what) == "" or not (get_node(what.capitalize()) as Node3D).visible:
		return
	match what:
		"chair":
			Audio.at("chair_creak", to_global(SEAT), 0.0)
			GameState.set_flag(SAT)
			_sit()
		"please":
			GameState.set_flag(ASKED)
			Audio.at("child_giggle", to_global(Vector3(10.8, 1.6, -7.5)), 0.0)
			Audio.at("lock_click", to_global(Vector3(10.8, 1.6, -7.5)), -2.0)
			Narrative.say("eva_055")
			_show()
		"badge":
			Audio.sfx("paper")
			EventBus.open_document.emit(CLUE)
			Journal.add(CLUE)
			GameState.set_flag(SOLVED)
			_stand()
			_show()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if GameState.has_flag(SOLVED) or not (goal == "flag:" + SAT or (goal == "flag:door_056_open" and GameState.has_flag(SAT))):
		return {}
	if not sitting:
		return {"say": "Sit in the big chair.", "at": StepHelp.tap_of(self, "chair")}
	if not GameState.has_flag(ASKED):
		return {"say": "Say please.", "at": StepHelp.tap_of(self, "please")}
	return {"say": "Take the badge.", "at": StepHelp.tap_of(self, "badge")}
