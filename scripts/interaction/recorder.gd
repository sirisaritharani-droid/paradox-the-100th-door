class_name Recorder
extends Interactable
## A tape machine. It can be played as often as the player likes.

@export var line := ""
@export var clue := ""
var _until := 0.0

func prompt_text() -> String:
	return "" if Time.get_ticks_msec() < _until else prompt

func _process(delta: float) -> void:
	if Time.get_ticks_msec() < _until:
		for reel in [$ReelA, $ReelB]:
			reel.rotate_object_local(Vector3.UP, -2.4 * delta)

func use(_player: Player) -> void:
	var seconds: float = load("res://assets/audio/voice/%s.ogg" % line).get_length() + 1.0
	_until = Time.get_ticks_msec() + seconds * 1000.0
	Audio.at("switch", global_position, 2.0)
	Audio.ambience("tape", -24.0, 0.3)
	Narrative.say(line)
	Journal.add(clue)
	GameState.set_flag("tape_heard")
	await get_tree().create_timer(seconds, false).timeout
	Audio.stop_ambience("tape")
	Audio.at("switch", global_position, 2.0)
