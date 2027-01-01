extends Node3D
## Runs World 4, The Broken Timeline: one long hallway with a room behind each door.
## Rooms come door by door. What is here is the hall, the arrival and the way World 4 saves.

signal finished

## The rooms behind the doors. "solved" is the flag that says it is done: coming back out to the hall then finishes the door.
## "size" is [width, depth] of the room; "eva" is said a few steps in.
const ROOMS := {
	61: {"node": "Room061", "solved": "drawing_taken", "size": [7.0, 8.0], "eva": "eva_061"},
	62: {"node": "Room062", "solved": "floor_crossed", "size": [5.4, 12.0], "eva": "eva_062"},
	63: {"node": "Room063", "solved": "peg_taken", "size": [7.0, 7.0], "eva": "eva_063"},
	64: {"node": "Room064", "solved": "figure_gone", "size": [6.0, 14.0], "eva": "eva_064"},
	65: {"node": "Room065", "solved": "treasures_safe", "size": [7.0, 7.0], "eva": "eva_065"},
	66: {"node": "Room066", "solved": "marks_seen", "size": [5.0, 6.0], "eva": "eva_066"},
	67: {"node": "Room067", "solved": "train_ordered", "size": [7.0, 6.0], "eva": "eva_067"},
	68: {"node": "Room068", "solved": "wardrobe_seen", "size": [7.0, 8.0], "eva": "eva_068"},
	69: {"node": "Room069", "solved": "clock_running", "size": [6.0, 6.0], "eva": "eva_069"},
	70: {"node": "Room070", "solved": "photo_found", "size": [7.0, 6.0], "eva": "eva_070"},
	71: {"node": "Room071", "solved": "plates_stacked", "size": [6.0, 6.0], "eva": "eva_071"},
	72: {"node": "Room072", "solved": "sky_mixed", "size": [6.0, 6.0]},
	73: {"node": "Room073", "solved": "clocks_stopped", "size": [6.0, 16.0], "eva": "eva_073"},
	74: {"node": "Room074", "solved": "potatoes_printed", "size": [6.0, 6.0], "eva": "eva_074"},
	75: {"node": "Room075", "solved": "long_drawing_seen", "size": [6.0, 12.0], "eva": "eva_075"},
	76: {"node": "Room076", "solved": "button_won", "size": [6.0, 6.0], "eva": "eva_076"},
	77: {"node": "Room077", "solved": "voices_heard", "size": [6.0, 10.0], "eva": "eva_077"},
	78: {"node": "Room078", "solved": "shed_tidied", "size": [6.0, 6.0], "eva": "eva_078"},
	79: {"node": "Room079", "solved": "wet_coat_touched", "size": [6.0, 6.0], "eva": "eva_079"},
	80: {"node": "Room080", "solved": "world4_complete", "size": [9.0, 18.0], "eva": "eva_080"},
}

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}
var _lamps: Array = []     ## the lamp over each door: lit once that door is open

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	environment = environment.duplicate()     # settings change it, and the scene's own copy must stay as built
	$WorldEnvironment.environment = environment
	EventBus.flag_set.connect(_on_flag)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(environment))
	Settings.apply_environment(environment)
	Audio.ambience("timeline_hum", -12.0, 4.0)
	# World 4 saves whenever a flag that any of its doors asks for is set, so a new door cannot forget to.
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 4:
			continue
		for o in level.objectives:
			for part in String(o.done).split(",", false):
				if part.begins_with("flag:"):
					_autosave[part.trim_prefix("flag:")] = true
		for part in String(level.complete).split(",", false):
			if part.begins_with("flag:"):
				_autosave[part.trim_prefix("flag:")] = true
	_lamps = find_children("DoorLamp*", "MeshInstance3D", true, false)
	_light_lamps()
	if not GameState.has_flag("world4_arrived"):
		_arrive()

func _arrive() -> void:
	GameState.set_flag("world4_arrived")
	await get_tree().create_timer(3.0, false).timeout
	Narrative.say("eva_arrival4")

func _light_lamps() -> void:
	for lamp in _lamps:
		var n := int(lamp.get_meta("number"))
		var lit := GameState.has_flag("door_%03d_open" % n)
		lamp.material_override = load("res://assets/materials/time_lamp_%s.tres" % ("on" if lit else "off"))
		for c in lamp.get_parent().get_children():
			if c is Label3D:
				c.modulate.a = 0.95 if lit else 0.35

func _physics_process(_delta: float) -> void:
	for n in ROOMS:
		_room(n, ROOMS[n])

## A room is only drawn once its door is open and the player is at it or in it. Going back into the hall with it done
## finishes the door.
func _room(n: int, data: Dictionary) -> void:
	var room: Node3D = get_node(data.node)
	var at := room.to_local(player.global_position)     # x along the hall, -z into the room, +z out in the hall
	var size: Array = data.size
	var near: bool = absf(at.x) < size[0] * 0.5 + 0.5 and at.z > -size[1] - 1.0 and at.z < 4.5
	var entered := GameState.has_flag("door_%03d_entered" % n)
	room.visible = entered and near
	if not entered or not near:
		return
	if data.has("eva") and at.z < -1.5 and not GameState.has_flag(data.eva + "_said"):
		GameState.set_flag(data.eva + "_said")
		Narrative.say(data.eva)
	if GameState.has_flag(data.solved) and at.z > 0.9 and absf(at.x) < 3.0:
		GameState.set_flag("door_%03d_open" % (n + 1))

func _on_flag(flag: String) -> void:
	_light_lamps()
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	for n in ROOMS:
		if goal == "flag:door_%03d_open" % (n + 1) and GameState.has_flag(ROOMS[n].solved):
			return {"say": "Walk back out into the hall.", "at": get_node(ROOMS[n].node).to_global(Vector3(0.0, 0.05, 1.6))}
	return {}
