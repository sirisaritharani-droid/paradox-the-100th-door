extends Node3D
## Runs World 2, The Lost Civilization: the ruined hill of Mara's drawings, climbed in four terraces.
## Rooms come door by door. What is here is the landing, the first court and the way World 2 saves.

signal finished

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}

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
	if not GameState.has_flag("world2_arrived"):
		_arrive()

func _arrive() -> void:
	GameState.set_flag("world2_arrived")
	await _wait(3.0)
	Narrative.say("eva_arrival")

func _on_flag(flag: String) -> void:
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
