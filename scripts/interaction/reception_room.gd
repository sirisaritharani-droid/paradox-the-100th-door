class_name ReceptionRoom
extends Node3D
## Door 011: the reception on the day the facility opened. Take a badge, sign the book, go through the turnstile.
## When the turnstile turns, the voices stop and the sunlight goes grey, and Door 012 opens a few seconds later.
## Children it uses: Sun (SpotLight3D), Ambience (RoomAmbience).

const PASSED := "turnstile_passed"
const OPEN := "door_012_open"
const SEEN := "reception_seen"
const SUN := 2.6
const VOICES := -17.0
## The room, for E.V.A.'s line when the player first walks in.
const INSIDE := AABB(Vector3(-7.4, 0.0, -47.5), Vector3(5.5, 3.0, 5.0))

@onready var sun: SpotLight3D = $Sun
@onready var ambience: RoomAmbience = $Ambience
var _player: Node3D

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	var over := GameState.has_flag(PASSED)
	sun.light_energy = 0.25 if over else SUN
	ambience.loudness = -80.0 if over else VOICES
	EventBus.flag_set.connect(_on_flag)

func _process(_delta: float) -> void:
	if GameState.has_flag(SEEN) or _player == null:
		return
	if INSIDE.has_point(_player.global_position + Vector3.UP):
		GameState.set_flag(SEEN)
		var t := create_tween()
		t.tween_interval(1.5)
		t.tween_callback(Narrative.say.bind("eva_opening"))

func _on_flag(f: String) -> void:
	if f != PASSED:
		return
	var t := create_tween().set_parallel()
	t.tween_property(ambience, "loudness", -80.0, 3.5)
	t.tween_property(sun, "light_energy", 0.25, 4.0)
	t.chain().tween_callback(func(): Narrative.think("The voices have stopped. It is only a room again."))
	t.chain().tween_interval(1.5)
	t.chain().tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Wait a moment. The day is ending."} if goal == "flag:" + OPEN and GameState.has_flag(PASSED) else {}
