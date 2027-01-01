class_name PinnedRoom
extends Node3D
## Door 039: the hall of pinned drawings. Children: Ledge and Pin (PinnedSpot), and Sheet, the one that was blank.
## Sheet has a Drawing under it, and is moved from the ledge to the empty pin.

const TAKEN := "sheet_taken"
const DRAWN := "line_drawn"
const PINNED := "sheet_pinned"

@export var on_ledge := Transform3D.IDENTITY
@export var on_wall := Transform3D.IDENTITY

func _ready() -> void:
	var pinned := GameState.has_flag(PINNED)
	$Sheet.transform = on_wall if pinned else on_ledge
	$Sheet.visible = pinned or GameState.has_flag(DRAWN) or not GameState.has_flag(TAKEN)
	$Sheet/Drawing.visible = GameState.has_flag(DRAWN)

## What a press on a spot would do now. Empty: nothing.
func prompt_at(spot: String) -> String:
	if spot == "Pin":
		return "Pin it up" if GameState.has_flag(DRAWN) and not GameState.has_flag(PINNED) else ""
	if not GameState.has_flag(TAKEN):
		return "Take the blank sheet"
	return "" if GameState.has_flag(DRAWN) else "Use the stub"

func press(spot: String) -> void:
	if prompt_at(spot) == "":
		return
	var here: Vector3 = get_node(spot).get_child(0).global_position
	if spot == "Pin":
		Inventory.remove("blank_sheet")
		GameState.set_flag(PINNED)
		Journal.add("evidence_pinned")
		Audio.at("paper_flutter", here, -6.0)
		var t := create_tween()
		t.tween_property($Sheet, "transform", on_wall, 0.9).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func(): Audio.at("pin_press", here, -2.0))
	elif not GameState.has_flag(TAKEN):
		Inventory.add("blank_sheet")
		GameState.set_flag(TAKEN)
		$Sheet.visible = false
		Audio.at("paper_flutter", here, -4.0)
	elif Inventory.has("crayon_stub"):
		GameState.set_flag(DRAWN)
		$Sheet.visible = true
		$Sheet/Drawing.visible = true
		Audio.at("crayon_scratch", here, -2.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + PINNED:
		return {}
	var pin := GameState.has_flag(DRAWN)
	var at := StepHelp.find(self, func(n): return n is PinnedSpot and (String(n.name) == "Pin") == pin)
	if pin:
		return {"say": "Pin the drawing on the wall.", "at": at}
	return {"say": "Use the stub on the sheet." if GameState.has_flag(TAKEN) else "Take the blank sheet.", "at": at}
