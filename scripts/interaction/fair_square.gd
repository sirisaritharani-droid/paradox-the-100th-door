class_name FairSquare
extends Node3D
## Door 029: the square of stone people. Finding the small one lifts the player's eyes above the crowd, and they stay
## up there until the player leaves the square. The node's frame is the room group's. Children: Crowd, Child, StairLamps.

const FOUND := "figure_found"
const CHILD := Vector2(22.0, -10.4)    ## where the small one stands (x, z)
const HIGH := 2.4                      ## the eye, once lifted
const NEAR := 1.5
const LIFT_SECONDS := 2.6

var _up := 0.0        ## 0 standing, 1 lifted
var _was_up := false

func _ready() -> void:
	$StairLamps.visible = GameState.has_flag(FOUND)

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var at := to_local(player.global_position)
	var here := at.x > 3.75 and at.x < 29.75 and absf(at.z + 7.5) < 6.0 and at.y < -2.0
	if here and not GameState.has_flag(FOUND) and Vector2(at.x, at.z).distance_to(CHILD) < NEAR:
		GameState.set_flag(FOUND)
		$StairLamps.visible = true
	var want := here and GameState.has_flag(FOUND)
	if want and not _was_up:
		Audio.sfx("cloth_rise", -6.0)
		if not GameState.has_flag("eva_029_said"):
			GameState.set_flag("eva_029_said")
			Narrative.say("eva_029")
	_was_up = want
	var before := _up
	_up = move_toward(_up, 1.0 if want else 0.0, delta / LIFT_SECONDS)
	if _up > 0.0:
		player.eye_override = lerpf(Player.EYE, HIGH, smoothstep(0.0, 1.0, _up))
	elif before > 0.0:
		player.eye_override = -1.0

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + FOUND:
		return {}
	return {"say": "Walk over to the small figure.", "at": to_global(Vector3(CHILD.x - 0.8, -2.95, CHILD.y))}
