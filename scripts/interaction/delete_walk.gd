class_name DeleteWalk
extends Node3D
## Door 049: a walkway over the dark that is rubbed out behind the player, only as they walk and never nearer than
## three steps. Nothing here can fail: the floor under the dark is solid, a rail stops the way back at the gap, and the
## far door is always open. Children: Piece0..PieceN, Wall (moves to the gap) and FarDoor.

const DONE := "walk_crossed"
const FIRST_X := 4.25        ## where the first piece begins; each is a metre long
const PIECES := 18
const SHORT := 2.6           ## how far behind the player the rubbing out stops

var gone := 0
var _time := 0.0

func _ready() -> void:
	_block(false)

func _block(on: bool) -> void:
	for shape in $Wall.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", not on)

func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var at := to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)
	var inside := at.z < -5.0 and at.x > 4.0
	_time += delta
	# pieces ahead fade a little and come back, slowly: they hold
	for i in range(gone, PIECES):
		var piece: MeshInstance3D = get_node("Piece%d" % i)
		var ahead: bool = piece.position.x > at.x + 2.0 and not Settings.values.calm_scares and not GameState.has_flag(DONE)
		piece.transparency = maxf(0.0, sin(_time * 1.6 + i * 2.1)) * 0.55 if ahead else 0.0
	if not inside or GameState.has_flag(DONE):
		return
	while gone < PIECES and FIRST_X + gone + 1.0 < at.x - SHORT:
		var piece: Node3D = get_node("Piece%d" % gone)
		piece.visible = false
		Audio.at("delete_click", piece.global_position, -4.0)
		if gone % 5 == 4:
			Audio.at("hollow_drop", piece.global_position + Vector3.DOWN * 2.0, -8.0)
		gone += 1
		$Wall.position.x = FIRST_X + gone
		_block(true)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	return {"say": "Walk on to the far door and go through it.", "at": StepHelp.find(get_parent(), func(n): return n is FeedDoor), "frames": 60}
