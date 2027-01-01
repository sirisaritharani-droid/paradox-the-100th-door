class_name LampRoom
extends Node3D
## Door 022: nine great lamps in the floor. Children: Lamp0 to Lamp8 (each a FloorLamp with a Fire).
## The node stands at the middle lamp. The far row, as the player comes in, is row 0.

const SOLVED := "lamps_lit"
const GAP := 2.4

var puzzle := LampGrid.new()

## Where lamp i stands, in the room group's own frame (the player comes in along +x).
static func lamp_pos(i: int) -> Vector3:
	return Vector3(9.75 + GAP * (1 - i / 3), 0.0, -7.5 + GAP * (i % 3 - 1))

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		puzzle.lit.fill(true)
	_show()

func _show() -> void:
	for i in puzzle.lit.size():
		get_node("Lamp%d/Fire" % i).visible = puzzle.lit[i]

func press(i: int) -> void:
	if GameState.has_flag(SOLVED):
		return
	var flipped := puzzle.press(i)
	Audio.at("lamp_whoomph", get_node("Lamp%d" % i).global_position, -4.0, 1.0 if puzzle.lit[i] else 0.75)
	_show()
	for j in flipped:
		var fire: Node3D = get_node("Lamp%d/Fire" % j)
		if fire.visible:
			fire.scale = Vector3.ONE * 0.2
			create_tween().tween_property(fire, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if puzzle.solved():
		GameState.set_flag(SOLVED)
		var t := create_tween()
		t.tween_interval(0.6)
		t.tween_callback(func(): Audio.at("fork_chime", global_position + Vector3.UP, 0.0))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var way := puzzle.solution()
	if way.is_empty():
		return {}
	return {"say": "Press this lamp.", "at": StepHelp.usable(get_node("Lamp%d" % way[0])), "key": "lamp%s" % [puzzle.lit]}
