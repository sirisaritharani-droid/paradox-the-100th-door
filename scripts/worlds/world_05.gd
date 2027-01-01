extends Node3D
## Runs World 5, The Final Reality: the last corridor, the lab's own, with the other worlds grown into it.
## Rooms come door by door. What is here is the corridor, the arrival and the way World 5 saves.

signal finished

var fade := Color(1, 0.98, 0.94)     ## what the last scene fades to before the final card (Door 100 sets it)

## The rooms behind the doors. "solved" is the flag that says it is done: coming back out to the hall then finishes the door.
## "size" is [width, depth] of the room; "eva" is said a few steps in.
const ROOMS := {
	81: {"node": "Room081", "solved": "doors_asleep", "size": [8.0, 6.0], "eva": "eva_081"},
	82: {"node": "Room082", "solved": "threads_free", "size": [7.0, 6.0], "eva": "eva_082"},
	83: {"node": "Room083", "solved": "room_emptied", "size": [7.0, 8.0]},
	84: {"node": "Room084", "solved": "court_crossed", "size": [7.0, 6.0], "eva": "eva_084"},
	85: {"node": "Room085", "solved": "marbles_sorted", "size": [7.0, 6.0], "eva": "eva_085"},
	86: {"node": "Room086", "solved": "tin_closed", "size": [6.0, 6.0], "eva": "eva_086"},
	87: {"node": "Room087", "solved": "snow_matched", "size": [7.0, 6.0], "eva": "eva_087"},
	88: {"node": "Room088", "solved": "mirror_reached", "size": [4.0, 14.0]},
	89: {"node": "Room089", "solved": "duck_walked", "size": [7.0, 6.0], "eva": "eva_089"},
	90: {"node": "Room090", "solved": "tea_laid", "size": [7.0, 6.0], "eva": "eva_090"},
	91: {"node": "Room091", "solved": "kite_home", "size": [7.0, 6.0], "eva": "eva_091"},
	92: {"node": "Room092", "solved": "chairs_passed", "size": [4.0, 16.0]},
	93: {"node": "Room093", "solved": "ring_closed", "size": [8.0, 6.0], "eva": "eva_093"},
	94: {"node": "Room094", "solved": "rubbed_both", "size": [7.0, 6.0]},
	95: {"node": "Room095", "solved": "last_passed", "size": [4.0, 16.0]},
	96: {"node": "Room096", "solved": "rabbit_down", "size": [7.0, 6.0], "eva": "eva_096"},
	97: {"node": "Room097", "solved": "home_lit", "size": [7.0, 6.0], "eva": "eva_097"},
	98: {"node": "Room098", "solved": "basket_reached", "size": [7.0, 6.0], "eva": "eva_098"},
	99: {"node": "Room099", "solved": "waited_for", "size": [7.0, 6.0], "eva": "eva_099"},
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
	Audio.ambience("final_hum", -12.0, 4.0)
	# World 5 saves whenever a flag that any of its doors asks for is set, so a new door cannot forget to.
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 5:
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
	if not GameState.has_flag("world5_arrived"):
		_arrive()

func _arrive() -> void:
	GameState.set_flag("world5_arrived")
	await get_tree().create_timer(3.0, false).timeout
	Narrative.say("eva_arrival5")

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
