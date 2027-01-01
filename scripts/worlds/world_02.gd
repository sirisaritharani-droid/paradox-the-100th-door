extends Node3D
## Runs World 2, The Lost Civilization: the ruined hill of Mara's drawings, climbed in four terraces.
## Rooms come door by door. What is here is the landing, the first court, the rooms behind its arches and the way World 2 saves.

signal finished

## The rooms behind the arches. `rect` is the room's stair and floor in the arch's frame (x from, x to, z from, z to).
## A room with a puzzle has the flag that says it is done; "eva" is the line said on the way in.
const ROOMS := {
	22: {"node": "Room022_Lamps", "solved": "lamps_lit", "eva": "eva_022"},
	23: {"node": "Room023_Gate", "solved": "stone_free", "eva": "eva_023"},
	24: {"node": "Room024_Watchers", "solved": "watchers_passed", "eva": "eva_024", "rect": [-4.0, 22.0, -16.0, 3.0]},
	25: {"node": "Room025_Boats", "rect": [-4.0, 4.0, -30.0, 3.0]},
	26: {"node": "Room026_Mural", "solved": "mural_done", "eva": "eva_026"},
	27: {"node": "Room027_Gallery", "solved": "gallery_crossed", "eva": "eva_027", "rect": [-4.0, 64.0, -16.0, 3.0]},
	28: {"node": "Room028_Ferry", "solved": "ferry_done", "eva": "eva_028"},
	29: {"node": "Room029_Square", "solved": "figure_found", "rect": [-4.0, 31.0, -16.0, 3.0]},
	30: {"node": "Room030_Rolling", "solved": "stone_in_bowl", "eva": "eva_030"},
	31: {"node": "Room031_Narrowing", "solved": "narrow_crossed", "eva": "eva_031", "rect": [-4.0, 34.0, -16.0, 3.0]},
	32: {"node": "Room032_Seesaw", "solved": "heavy_found", "eva": "eva_032"},
	33: {"node": "Room033_Garden", "solved": "flower_placed", "eva": "eva_033"},
	34: {"node": "Room034_OneLine", "solved": "house_drawn", "eva": "eva_034"},
	35: {"node": "Room035_Rings", "solved": "rings_moved", "eva": "eva_035"},
	36: {"node": "Room036_Crayons", "solved": "stub_taken", "eva": "eva_036"},
	37: {"node": "Room037_Calling", "solved": "voice_followed", "eva": "eva_037", "rect": [-4.0, 48.0, -16.0, 3.0]},
	38: {"node": "Room038_TwoWalls", "solved": "differences_found", "eva": "eva_038"},
	39: {"node": "Room039_Pinned", "solved": "sheet_pinned", "eva": "eva_039"},
	40: {"node": "Room040_Guardian", "eva": "eva_040", "rect": [-4.0, 18.0, -52.0, 3.0]},
}
const ROOM_RECT := [-4.0, 18.0, -16.0, 3.0]
const TERRACE_REACH := [45.0, 45.0, 55.0, 55.0]      ## a court is drawn while the player is this near its middle

@onready var environment: Environment = $WorldEnvironment.environment
var player: Player
var _autosave := {}
var _moonlight := Vector2.ZERO    ## the usual ambient and moon strength
var _eyes: Array = []     ## the eye over each arch: lit once that door is open

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	environment = environment.duplicate()     # Door 027 darkens it, and the scene's own copy must stay as built
	$WorldEnvironment.environment = environment
	_moonlight = Vector2(environment.ambient_light_energy, $Sky/MoonLight.light_energy)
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

## 0 is the usual moonlight, 1 is no light at all (Door 027's gallery).
func set_darkness(k: float) -> void:
	environment.ambient_light_energy = lerpf(_moonlight.x, 0.006, k)
	$Sky/MoonLight.light_energy = lerpf(_moonlight.y, 0.0, k)

## Walking up to the first arch counts as finding it.
func _physics_process(_delta: float) -> void:
	var first: Node3D = $Terrace1_OuterCourt/Door021
	if not GameState.has_flag(SunGate.ENTERED) and player.global_position.distance_to(first.global_position) < 4.5:
		GameState.set_flag(SunGate.ENTERED)
	$Sky.position = Vector3(player.global_position.x, 0, player.global_position.z)     # the moon never gets any nearer
	for n in ROOMS:
		_room(n, ROOMS[n])
	_terraces()

## A room is only drawn once its arch is open and the player is at the arch or beyond it. Coming in, E.V.A. speaks.
## Walking back up to the court with the puzzle done finishes the door.
func _room(n: int, data: Dictionary) -> void:
	var room: Node3D = get_node(data.node)
	var at := room.to_local(player.global_position)     # x along the court wall, -z outward
	var rect: Array = data.get("rect", ROOM_RECT)       # this room's own stair and floor, no other's
	var near: bool = at.x > rect[0] and at.x < rect[1] and at.z > rect[2] and at.z < rect[3]
	var entered := GameState.has_flag("door_%03d_entered" % n)
	room.visible = entered and near
	if not entered or not near:
		return
	if data.has("eva") and at.x > 3.75 and at.y < -2.0 and not GameState.has_flag(data.eva + "_said"):
		GameState.set_flag(data.eva + "_said")
		Narrative.say(data.eva)
	if data.has("solved") and at.z > 0.6 and absf(at.x) < 3.0 and at.y > -0.5 and GameState.has_flag(data.solved):
		GameState.set_flag("door_%03d_open" % (n + 1))

## Only the courts near the player are drawn, and each not before the way to it has been opened.
func _terraces() -> void:
	var open := [true, GameState.has_flag("door_026_open") or GameState.has_flag("door_025_entered"), GameState.has_flag("door_031_open"), GameState.has_flag("door_036_open")]
	var courts: Array[Node3D] = [$Terrace1_OuterCourt, $Terrace2_RiverTerrace, $Terrace3_MovingHalls, $Terrace4_Archive]
	for i in courts.size():
		var flat := player.global_position - courts[i].global_position
		courts[i].visible = open[i] and Vector2(flat.x, flat.z).length() < TERRACE_REACH[i]

func _on_flag(flag: String) -> void:
	_light_eyes()
	if _autosave.has(flag) and not Replay.active:
		SaveManager.save_game(player)

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	for n in ROOMS:
		if goal == "flag:door_%03d_open" % (n + 1) and ROOMS[n].has("solved") and GameState.has_flag(ROOMS[n].solved):
			var room: Node3D = get_node(ROOMS[n].node)
			return {"say": "Walk back up to the court.", "at": room.to_global(Vector3(0.0, 0.05, 1.6))}
	return {}
