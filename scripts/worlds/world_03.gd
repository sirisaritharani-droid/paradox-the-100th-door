extends Node3D
## Runs World 3, The Digital Prison: rings of cell doors round a tower with one lens.
## Rooms come door by door. What is here is the block itself, the arrival and the way World 3 saves.

signal finished

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}
var _eyes: Array = []     ## the lamp over each cell door: lit once that door is open

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	environment = environment.duplicate()     # settings change it, and the scene's own copy must stay as built
	$WorldEnvironment.environment = environment
	EventBus.flag_set.connect(_on_flag)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(environment))
	Settings.apply_environment(environment)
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

func _on_flag(flag: String) -> void:
	_light_eyes()
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)
