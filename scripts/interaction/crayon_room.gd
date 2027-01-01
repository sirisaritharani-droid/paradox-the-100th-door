class_name CrayonRoom
extends Node3D
## Door 036: the crayon box. Children: Stub (CrayonStub) and Drawings, whose strokes are shown one at a time.

const TAKEN := "stub_taken"
const STEP := 0.2            ## seconds between one stroke and the next

var drawing := false

func _ready() -> void:
	var had := GameState.has_flag(TAKEN)
	$Stub.visible = not had
	if had:
		$Stub.disable_collision()
	for s in $Drawings.get_children():
		s.visible = had

func take() -> void:
	GameState.set_flag(TAKEN)
	$Stub.visible = false
	$Stub.disable_collision()
	Audio.at("pickup", $Stub.global_position, -4.0)
	Inventory.add("crayon_stub")
	Journal.add("evidence_crayon_stub")
	Audio.at("crayon_roll", $Stub.global_position, -6.0)
	_draw()

## The big crayons draw on the walls by themselves, slowly, and then stop.
func _draw() -> void:
	drawing = true
	var t := create_tween()
	t.tween_interval(1.2)
	var i := 0
	for s in $Drawings.get_children():
		t.tween_callback(func(): s.visible = true)
		if i % 3 == 0:
			t.tween_callback(func(): Audio.at("wax_stroke", s.global_position, -4.0, randf_range(0.85, 1.15)))
		t.tween_interval(STEP)
		i += 1
	t.tween_callback(func(): drawing = false)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Take the yellow stub.", "at": $Stub} if goal == "flag:" + TAKEN else {}
