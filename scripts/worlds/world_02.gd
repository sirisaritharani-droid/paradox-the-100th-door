extends Node3D
## Runs World 2, The Lost Civilization: the ruined hill of Mara's drawings, climbed in four terraces.
## Rooms come door by door. What is here is the landing, the first court, the rooms behind its arches and the way World 2 saves.

signal finished

## The rooms behind the arches: the group, the flag that says the room's puzzle is done, and the line E.V.A. says on the way in.
const ROOMS := {
	22: {"node": "Room022_Lamps", "solved": "lamps_lit", "eva": "eva_022"},
	23: {"node": "Room023_Gate", "solved": "stone_free", "eva": "eva_023"},
	24: {"node": "Room024_Watchers", "solved": "watchers_passed", "eva": "eva_024", "far": 22.0},
}

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}
var _eyes: Array = []     ## the eye over each arch: lit once that door is open

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	EventBus.flag_set.connect(_on_flag)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(environment))
	Settings.apply_environment(environment)
	Audio.ambience("ruin_wind", -12.0, 4.0)
	# World 2 saves whenever a flag that any of its doors asks for is set, so a new door cannot forget to.
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) != 2:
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
	if not GameState.has_flag("world2_arrived"):
		_arrive()

func _arrive() -> void:
	GameState.set_flag("world2_arrived")
	await _wait(3.0)
	Narrative.say("eva_arrival")

func _light_eyes() -> void:
	for eye in _eyes:
		var n := int(eye.get_meta("number"))
		var lit := GameState.has_flag("door_%03d_open" % n)
		eye.material_override = load("res://assets/materials/ruin_eye_%s.tres" % ("on" if lit else "off"))
		for c in eye.get_parent().get_children():
			if c is Label3D:
				c.modulate.a = 0.95 if lit else 0.35

## Walking up to the first arch counts as finding it.
func _physics_process(_delta: float) -> void:
	var first: Node3D = $Terrace1_OuterCourt/Door021
	if not GameState.has_flag(SunGate.ENTERED) and player.global_position.distance_to(first.global_position) < 4.5:
		GameState.set_flag(SunGate.ENTERED)
	for n in ROOMS:
		_room(n, ROOMS[n])

## A room is only drawn once its arch is open and the player is at the arch or beyond it. Coming in, E.V.A. speaks.
## Walking back up to the court with the puzzle done finishes the door.
func _room(n: int, data: Dictionary) -> void:
	var room: Node3D = get_node(data.node)
	var at := room.to_local(player.global_position)     # x along the court wall, -z outward and down
	var entered := GameState.has_flag("door_%03d_entered" % n)
	var near: bool = at.x > -4.0 and at.x < data.get("far", 18.0) and at.z > -16.0 and at.z < 3.0     # this room's own stair and floor, no other's
	room.visible = entered and near
	if not entered or not near:
		return
	if at.x > 3.75 and at.y < -2.0 and not GameState.has_flag(data.eva + "_said"):
		GameState.set_flag(data.eva + "_said")
		Narrative.say(data.eva)
	if at.z > 0.6 and absf(at.x) < 3.0 and at.y > -0.5 and GameState.has_flag(data.solved):
		GameState.set_flag("door_%03d_open" % (n + 1))

func _on_flag(flag: String) -> void:
	_light_eyes()
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
