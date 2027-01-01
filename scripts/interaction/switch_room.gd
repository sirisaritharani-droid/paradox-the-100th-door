class_name SwitchRoom
extends Node3D
## Door 041: the big computer. Pressing its button wakes the screen, then the lamps, then the ring outside.
## Children: Button (a SwitchButton), Screen (the glass), Drawing (her picture, a ScreenPicture), Strips, and the room's lights.

const ON := "switched_on"
const LIT := 1.4      ## the room lamp once awake

@onready var lamp: OmniLight3D = $"../RoomLight"

func _ready() -> void:
	if GameState.has_flag(ON):
		_wake_screen()
		_wake_lamps()
	else:
		$Drawing.visible = false
		$Strips.visible = false
		lamp.light_energy = 0.12

func press() -> void:
	if GameState.has_flag(ON):
		return
	GameState.set_flag(ON)
	Audio.at("button_clunk", $Button.global_position, 0.0)
	var down := create_tween()
	down.tween_property($Button/Cap, "position:y", -0.05, 0.12)
	down.tween_property($Button/Cap, "position:y", 0.0, 0.3)
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_callback(func(): Audio.at("hum_rise", global_position + Vector3.UP * 2.0, -2.0))
	t.tween_interval(1.0)
	t.tween_callback(func():
		Audio.at("startup_chime", $Screen.global_position, 0.0)
		_wake_screen())
	t.tween_interval(0.8)
	t.tween_callback(_wake_lamps)
	t.tween_property(lamp, "light_energy", LIT, 1.2).from(0.12)
	t.tween_callback(func(): Narrative.say("eva_041"))

func _wake_screen() -> void:
	$Screen.material_override = load("res://assets/materials/prison_screen.tres")
	$Drawing.visible = true

func _wake_lamps() -> void:
	$Strips.visible = true
	lamp.light_energy = LIT

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + ON and not GameState.has_flag("door_041_entered"):
		return {"say": "Open the cell door.", "at": StepHelp.find(owner, func(n): return n is CellDoor and n.number == 41)}
	return {"say": "Press the big button.", "at": StepHelp.find(self, func(n): return n is SwitchButton)} if goal == "flag:" + ON else {}
