class_name ChairRow
extends FinalRoom
## Door 092: eleven coats sitting upright on eleven chairs, and a twelfth chair pulled out. Each coat turns a little to
## follow the player. Walking past the empty chair is all there is to do. Nothing here can hurt.
## Children: Seat0-10 (each with Coat), Card (RoomTap on the eleventh chair).

const SOLVED := "chairs_passed"
const COATS := 11
const FIRST := -1.8          ## the first chair, going in
const GAP := 1.1
const EMPTY := -14.0         ## the twelfth
const TURN := 40.0           ## degrees, at most
const CALM_TURN := 18.0

var passed := 0

static func chair_z(i: int) -> float:
	return FIRST - GAP * i

func tick(delta: float) -> void:
	var at := player_at()
	while passed < COATS and at.z < chair_z(passed):
		passed += 1
		Audio.sfx("chair_creak" if passed % 3 == 0 else "coat_turn", -18.0 if Settings.values.calm_scares else -11.0)
	var limit := deg_to_rad(CALM_TURN if Settings.values.calm_scares else TURN)
	for i in COATS:
		var coat: Node3D = get_node("Seat%d/Coat" % i)
		var toward: Vector3 = coat.get_parent().to_local(player().global_position)
		var want := clampf(atan2(toward.x, toward.z), -limit, limit)
		coat.rotation.y = move_toward(coat.rotation.y, want, delta * 0.7)
	if at.z < EMPTY - 0.6 and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		Narrative.say("eva_092")

func prompt_for(what: String) -> String:
	return "Read the card" if what == "card" else ""

func press(what: String) -> void:
	if what == "card":
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_chairs")
		Journal.add("evidence_chairs")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	return {"say": "Walk on past the chairs.", "at": to_global(Vector3(0.0, 0.05, EMPTY - 1.0)), "frames": 30}
