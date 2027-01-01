extends Node3D
## Runs World 1: power, E.V.A.'s timing, the figure in the corridor and the way out.

signal finished

## The way out at the end of what is built so far: the flag it needs, and where to stand in the save it makes.
const EXIT_NEEDS := "door_020_open"
const EXIT_SAVE_AT := Vector3(-3.4, 0.02, -69.8)
const EXIT_SAVE_YAW := 1.57

@onready var environment: Environment = $WorldEnvironment.environment
@onready var stranger: Node3D = $Stranger
var player: Player
var _power := 0.0
var _leaving := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	stranger.visible = false
	if has_node("Exit"):
		$Exit.body_entered.connect(_on_exit)
	EventBus.flag_set.connect(_on_flag)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(environment))
	Settings.apply_environment(environment)
	Audio.ambience("drone", -13.0, 4.0)
	if GameState.has_flag("power_on"):
		_power = 1.0
		_power_ambience()
	_apply_power()
	if not GameState.has_flag("intro"):
		_intro()
	elif GameState.has_flag("clocks_solved") and not GameState.has_flag("stranger_seen"):
		stranger.visible = true

func _apply_power() -> void:
	RenderingServer.global_shader_parameter_set("facility_power", _power)
	environment.ambient_light_energy = lerpf(0.22, 0.75, _power)
	environment.volumetric_fog_density = lerpf(0.022, 0.014, _power)

func _power_ambience() -> void:
	Audio.ambience("hum", -27.0)
	Audio.ambience("servers", -30.0)

func _intro() -> void:
	GameState.set_flag("intro")
	await _wait(2.2)
	Audio.at("knock", Vector3(0, 1.2, -0.3), 5.0)
	await _wait(2.6)
	Narrative.think("Someone knocked. From the other side.")

func _on_flag(flag: String) -> void:
	match flag:
		"power_on":
			create_tween().tween_method(func(v): _power = v; _apply_power(), 0.0, 1.0, 1.2)
			_power_ambience()
			Narrative.say("eva_power")
			_refresh_probes()
		"door_001_open":
			Narrative.say("eva_corridor")
		"door_003_open":
			Narrative.say("eva_archive")
		"breakers_solved":
			_breakers_balanced()
		"clocks_solved":
			_blackout()
		"rabbit_solved":
			_rabbit_line()
		"knock_solved":
			_say_later("eva_knock", 2.5)
		"hiding_found":
			_say_later("eva_found", 1.0)
		"card_decoded":
			_say_later("eva_card", 10.5)
		"dollhouse_solved":
			_say_later("eva_glass", 1.2)
		"pairs_solved":
			_say_later("eva_pairs", 2.2)
		"coat_seen":
			_say_later("eva_coat", 2.5)
		"marble_home":
			_say_later("eva_marble", 4.0)
		"orrery_aligned":
			_say_later("eva_planets", 3.5)
		"hand_matched":
			_say_later("eva_concrete", 6.5)
		"mirror_covered":
			_say_later("eva_mirror", 2.5)
	if flag in ["power_on", "lab_login", "door_001_open", "door_002_open", "relay_solved", "door_003_open", "stranger_seen", "door_004_open", "fuse_cupboard_open", "breakers_solved", "door_005_open", "pools_solved", "door_006_open", "rabbit_solved", "door_007_open", "door_007_entered", "knock_solved", "door_008_open", "door_008_entered", "hiding_found", "door_009_open", "door_009_entered", "card_decoded", "door_010_open", "door_010_entered", "dollhouse_solved", "door_011_open", "door_011_entered", "visitor_signed", "turnstile_passed", "door_012_open", "door_012_entered", "pairs_solved", "door_013_open", "door_013_entered", "coat_seen", "door_014_open", "door_014_entered", "marble_home", "door_015_open", "door_015_entered", "orrery_aligned", "door_016_open", "door_016_entered", "hand_matched", "door_017_open", "door_017_entered", "mirror_covered", "door_018_open", "door_018_entered", "station_0_found", "station_1_found", "station_2_found", "stations_found", "door_019_open", "door_019_entered", "evening_sat", "evening_seen", "door_020_open", "door_020_entered", "hall_crossed", "badge_refused", "hand_scanned", "record_read", "world1_complete", "door_021_open"]:
		autosave.call_deferred()

## Door 004. The light comes on, and E.V.A. says one true thing and leaves the rest out.
func _breakers_balanced() -> void:
	await _wait(1.6)
	Narrative.think("Somewhere in the corridor, a motor starts to turn.")
	await _wait(3.2)
	Narrative.say("eva_light")

## Door 005. E.V.A. says one true thing about the sea and leaves out whose it is.
func _tide_line() -> void:
	await _wait(1.2)
	Narrative.say("eva_tide")

## Door 006. E.V.A. says one true thing and leaves out what the record says.
func _rabbit_line() -> void:
	await _wait(2.0)
	Narrative.say("eva_rabbit")

## Doors 007 to 010. E.V.A. speaks once the room has had its moment.
func _say_later(id: String, seconds: float) -> void:
	await _wait(seconds)
	Narrative.say(id)

## Show me the next step: the walks that belong to no one object.
func help_step(goal: String) -> Dictionary:
	if goal == "flag:stranger_seen":
		return {"say": "Wait, and look down the corridor." if stranger.visible and player.global_position.z < -1.0 and absf(player.global_position.x) < 1.45 else "Go back out into the corridor.",
			"at": Vector3(0.0, 0.02, -8.0)}
	return {}

func autosave() -> void:
	SaveManager.save_game(player)

## Reflections are captured once, so take them again when the lights change.
func _refresh_probes() -> void:
	var probes := find_children("*", "ReflectionProbe", true, false)
	for p in probes:
		p.update_mode = ReflectionProbe.UPDATE_ALWAYS
	await _wait(2.6)
	for p in probes:
		p.update_mode = ReflectionProbe.UPDATE_ONCE

func _blackout() -> void:
	_set_dark(true)
	Audio.sfx("power_down", 2.0)
	await _wait(2.4)
	Audio.sfx("sting", -4.0)
	stranger.visible = true
	_set_dark(false)
	Audio.sfx("flicker", -2.0)
	await _wait(1.2)
	Narrative.say("eva_stay")
	autosave()

func _set_dark(dark: bool) -> void:
	get_tree().call_group("fixtures", "set", "forced_off", dark)
	environment.ambient_light_energy = 0.1 if dark else 0.75

func _process(_delta: float) -> void:
	if not GameState.has_flag("house_seen") and player.global_position.x > 2.0 and player.global_position.x < 7.4 and player.global_position.z < -28.4 and player.global_position.z > -33.3:
		GameState.set_flag("house_seen")
		Narrative.say("count_hundred")
	if not GameState.has_flag("tide_room_seen") and player.global_position.x < -2.6 and absf(player.global_position.z + 24.6) < 2.4:
		GameState.set_flag("tide_room_seen")
		_tide_line()
	if stranger.visible and not GameState.has_flag("stranger_seen") and not _leaving:
		var p := player.global_position
		if absf(p.x) < 1.45 and p.z < -1.0:
			_leaving = true
			_stranger_leaves()

## The figure stays until the player has had a real look, or six seconds at most.
func _stranger_leaves() -> void:
	var looked := 0.0
	var waited := 0.0
	while looked < 1.6 and waited < 6.0:
		await get_tree().physics_frame
		var step := get_physics_process_delta_time()
		waited += step
		var to := (stranger.global_position + Vector3.UP * 1.3 - player.camera.global_position).normalized()
		if to.dot(-player.camera.global_basis.z) > 0.94:
			looked += step
	_set_dark(true)
	Audio.sfx("flicker", 0.0)
	Narrative.say("stranger_whisper")
	await _wait(1.5)
	stranger.visible = false
	_set_dark(false)
	Audio.sfx("flicker", -3.0)
	GameState.set_flag("stranger_seen")
	await _wait(1.0)
	Narrative.say("eva_four")

func _on_exit(body: Node3D) -> void:
	if body != player or GameState.cutscene or not GameState.has_flag(EXIT_NEEDS):
		return
	GameState.cutscene = true
	GameState.set_flag("prototype_complete")
	# Save in the room, so Continue does not start inside the light.
	player.global_position = EXIT_SAVE_AT
	player.rotation.y = EXIT_SAVE_YAW
	SaveManager.save_game(player)
	Audio.sfx("white_out", 0.0)
	finished.emit()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
