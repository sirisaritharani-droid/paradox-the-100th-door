extends Node3D
## Runs World 3, The Digital Prison: rings of cell doors round a tower with one lens.
## Rooms come door by door. What is here is the block itself, the arrival and the way World 3 saves.

signal finished

## The rooms behind the cell doors. "solved" is the flag that says it is done: coming back out to the ring then finishes the door.
## "dark" is how dark the room is before and after that (0 the usual light, 1 none); "eva" is said on the way in.
const ROOMS := {
	41: {"node": "Room041_SwitchOn", "solved": "switched_on", "dark": [0.93, 0.35]},
	42: {"node": "Room042_Copycat", "solved": "walkers_home", "dark": [0.55, 0.55], "eva": "eva_042", "rect": [-4.0, 16.0, -14.0, 3.0]},
	43: {"node": "Room043_LiveFeed", "solved": "feed_passed", "dark": [0.85, 0.85], "eva": "eva_043", "rect": [-4.0, 31.0, -11.0, 3.0]},
	44: {"node": "Room044_TidyUp", "solved": "toys_tidied", "dark": [0.5, 0.4], "eva": "eva_044"},
	45: {"node": "Room045_KeepThisOne", "solved": "recording_played", "dark": [0.6, 0.45]},
	46: {"node": "Room046_SpiltPaint", "solved": "floor_one_colour", "dark": [0.5, 0.45], "eva": "eva_046"},
	47: {"node": "Room047_Birthdays", "solved": "frame_pressed", "dark": [0.6, 0.5], "eva": "eva_047", "rect": [-4.0, 18.0, -11.0, 3.0]},
	48: {"node": "Room048_KeepingWatch", "solved": "all_watched", "dark": [0.55, 0.45], "eva": "eva_048"},
	49: {"node": "Room049_Deleting", "solved": "walk_crossed", "dark": [0.85, 0.85], "eva": "eva_049", "rect": [-4.0, 26.0, -11.0, 3.0]},
	50: {"node": "Room050_NeverHappened", "solved": "fake_found", "dark": [0.6, 0.45], "eva": "eva_050"},
	51: {"node": "Room051_Original", "solved": "original_taken", "dark": [0.55, 0.5], "eva": "eva_051"},
	52: {"node": "Room052_CopyPaste", "solved": "bridge_mended", "dark": [0.55, 0.45], "eva": "eva_052"},
	53: {"node": "Room053_WrongGoodnight", "solved": "wrong_room_left", "dark": [0.78, 0.7]},
	54: {"node": "Room054_BeadTray", "solved": "beads_sorted", "dark": [0.55, 0.45], "eva": "eva_054"},
	55: {"node": "Room055_BossChair", "solved": "badge_taken", "dark": [0.6, 0.45]},
	56: {"node": "Room056_WhichRabbit", "solved": "rabbit_followed", "dark": [0.55, 0.45], "eva": "eva_056"},
	57: {"node": "Room057_Lockdown", "solved": "lockdown_walked", "dark": [0.82, 0.8], "eva": "eva_057", "rect": [-4.0, 30.0, -11.0, 3.0]},
	58: {"node": "Room058_EndOverEnd", "solved": "block_in_hole", "dark": [0.55, 0.45], "eva": "eva_058"},
	59: {"node": "Room059_LastFile", "solved": "file_played", "dark": [0.72, 0.68], "rect": [-4.0, 25.0, -15.0, 3.0]},
	60: {"node": "Room060_Administrator", "solved": "world3_complete", "dark": [0.0, 0.0], "eva": "eva_060", "rect": [-4.0, 16.0, -14.0, 3.0]},
}
const ROOM_RECT := [-4.0, 14.0, -13.0, 3.0]     ## a room's passage and floor in its door's frame (x from, x to, z from, z to)

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}
var _eyes: Array = []     ## the lamp over each cell door: lit once that door is open
var _usual := 0.0          ## the usual ambient light
var _dark := 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	environment = environment.duplicate()     # settings change it, and the scene's own copy must stay as built
	$WorldEnvironment.environment = environment
	EventBus.flag_set.connect(_on_flag)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(environment))
	Settings.apply_environment(environment)
	_usual = environment.ambient_light_energy
	Audio.ambience("prison_hum", -12.0, 4.0)
	# World 3 saves whenever a flag that any of its doors asks for is set, so a new door cannot forget to.
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 3:
			continue
		for o in level.objectives:
			for part in String(o.done).split(",", false):
				if part.begins_with("flag:"):
					_autosave[part.trim_prefix("flag:")] = true
		for part in String(level.complete).split(",", false):
			if part.begins_with("flag:"):
				_autosave[part.trim_prefix("flag:")] = true
	_eyes = find_children("Eye*", "MeshInstance3D", true, false)
	_light_eyes()
	if not GameState.has_flag("world3_arrived"):
		_arrive()

func _arrive() -> void:
	GameState.set_flag("world3_arrived")
	await get_tree().create_timer(3.0, false).timeout
	Narrative.say("eva_arrival3")

func _light_eyes() -> void:
	for eye in _eyes:
		var n := int(eye.get_meta("number"))
		var lit := GameState.has_flag("door_%03d_open" % n)
		eye.material_override = load("res://assets/materials/prison_lamp_%s.tres" % ("on" if lit else "off"))
		for c in eye.get_parent().get_children():
			if c is Label3D:
				c.modulate.a = 0.95 if lit else 0.35

## The lens at the top of the tower turns slowly to the player, wherever they are.
func _process(delta: float) -> void:
	var lens: Node3D = $Tower/Lens
	var to := Basis.looking_at(player.global_position - lens.global_position, Vector3.UP, true)
	lens.basis = lens.basis.slerp(to, 1.0 - exp(-delta * 0.6)).orthonormalized()

func _physics_process(delta: float) -> void:
	var first: Node3D = $Ring1_Saved/Cell041
	if not GameState.has_flag("door_041_near") and GameState.has_flag("door_041_open") and player.global_position.distance_to(first.global_position) < 3.0:
		GameState.set_flag("door_041_near")
	var want := 0.0
	for n in ROOMS:
		want = maxf(want, _room(n, ROOMS[n]))
	_dark = move_toward(_dark, want, delta * 1.2)
	environment.ambient_light_energy = lerpf(_usual, 0.02, _dark)
	$Ring1_Saved/Wake.visible = GameState.has_flag("switched_on")

## A room is only drawn once its door is open and the player is at it or in it. Going back out with it done finishes the door.
## Gives back how dark the player's place should be.
func _room(n: int, data: Dictionary) -> float:
	var room: Node3D = get_node(data.node)
	var at := room.to_local(player.global_position)     # x along the ring wall, -z outward
	var rect: Array = data.get("rect", ROOM_RECT)
	var near: bool = at.x > rect[0] and at.x < rect[1] and at.z > rect[2] and at.z < rect[3] and absf(at.y) < 4.0
	var entered := GameState.has_flag("door_%03d_entered" % n)
	room.visible = entered and near
	if not entered or not near:
		return 0.0
	if data.has("eva") and at.x > 4.2 and not GameState.has_flag(data.eva + "_said"):
		GameState.set_flag(data.eva + "_said")
		Narrative.say(data.eva)
	var done := GameState.has_flag(data.solved)
	if done and at.z > 0.6 and absf(at.x) < 3.0:
		GameState.set_flag("door_%03d_open" % (n + 1))
	if at.z > -1.0:
		return 0.0
	return data.dark[1 if done else 0]

func _on_flag(flag: String) -> void:
	_light_eyes()
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:door_041_near":
		return {"say": "Walk to the cell marked 041.", "at": $Ring1_Saved/Cell041.global_position}
	for n in ROOMS:
		if goal == "flag:door_%03d_open" % (n + 1) and GameState.has_flag(ROOMS[n].solved):
			return {"say": "Walk back out to the ring.", "at": get_node(ROOMS[n].node).to_global(Vector3(0.0, 0.05, 1.6))}
	return {}
