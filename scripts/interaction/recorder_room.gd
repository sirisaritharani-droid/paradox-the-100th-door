class_name RecorderRoom
extends Node3D
## Door 045: a grey block where a recorder was deleted. Press it and the recorder comes back; press play and a child hums,
## and the lift starts. Children: Ghost (a RoomButton), Recorder, Press_play (a RoomButton) and Card (her file).

const BACK := "recorder_back"
const PLAYED := "recording_played"

func _ready() -> void:
	_restored(GameState.has_flag(BACK))
	$Card.visible = GameState.has_flag(PLAYED)
	if not $Card.visible:
		$Card.disable_collision()

func press(what: String) -> void:
	if what == "restore" and not GameState.has_flag(BACK):
		GameState.set_flag(BACK)
		Audio.at("restore_shimmer", $Recorder.global_position, 0.0)
		_restored(true)
		$Recorder.scale = Vector3(1.0, 0.02, 1.0)
		create_tween().tween_property($Recorder, "scale", Vector3.ONE, 1.0).set_trans(Tween.TRANS_SINE)
	elif what == "play" and GameState.has_flag(BACK) and not GameState.has_flag(PLAYED):
		GameState.set_flag(PLAYED)
		Audio.at("tape_button", $Press_play.global_position, 0.0)
		var t := create_tween()
		t.tween_interval(0.6)
		t.tween_callback(func(): Audio.at("child_hum", $Recorder.global_position + Vector3.UP * 0.3, 2.0))
		for reel in [$Recorder/Reel0, $Recorder/Reel1]:
			create_tween().tween_property(reel, "rotation:y", -TAU * 4.0, 8.0)
		var after := create_tween()
		after.tween_interval(8.5)
		after.tween_callback(_heard)

## After the humming: her file comes up, E.V.A. speaks, and somewhere outside the lift wakes.
func _heard() -> void:
	$Card.visible = true
	for shape in $Card.find_children("*", "CollisionShape3D", true, false):
		shape.disabled = false
	Narrative.say("eva_045")
	Audio.at("lift_start", $Press_play.global_position + Vector3.UP * 2.0, -4.0)

func _restored(yes: bool) -> void:
	$Ghost.visible = not yes
	$Recorder.visible = yes
	$Press_play.visible = yes
	for shape in $Ghost.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", yes)
	for shape in $Press_play.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", not yes)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + PLAYED:
		return {}
	if not GameState.has_flag(BACK):
		return {"say": "Bring the recorder back.", "at": StepHelp.tap_of(self, "restore")}
	return {"say": "Press play on the recorder.", "at": StepHelp.tap_of(self, "play")}
