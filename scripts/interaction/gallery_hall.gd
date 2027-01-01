class_name GalleryHall
extends Node3D
## Door 027: the black gallery. Children: Line (chalk strokes), Edges, Tall, PaleDoor. The node's frame is the room group's.
## Inside, there is no light but the chalk. Whispers pass, and twice something tall crosses ahead. Nothing comes closer.

const CROSSED := "gallery_crossed"
const DOOR_X := 61.4
## Where the tall one walks: once the player is past `at`, from one place to another, well off the line.
const PASSES := [{"at": 18.0, "from": Vector2(27.0, -11.6), "to": Vector2(33.0, -12.4)},
	{"at": 38.0, "from": Vector2(50.0, -2.6), "to": Vector2(45.0, -2.4)}]

var line := ChalkLine.new()
var passes := 0
var inside := false
var _dark := 0.0
var _chalk: StandardMaterial3D
var _torch := false
var _whisper := 3.0
var _time := 0.0

func _ready() -> void:
	for stroke in $Line.get_children():
		if _chalk == null:
			_chalk = stroke.material_override.duplicate()     # its own copy: Mara's other marks stay as they are
		stroke.material_override = _chalk

## How brightly the chalk burns just now.
func glow() -> float:
	return _chalk.emission_energy_multiplier

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var at := to_local(player.global_position)
	var here: bool = at.x > 4.2 and at.x < DOOR_X + 0.5 and absf(at.z + 7.5) < 6.2 and at.y < -2.0
	if here != inside:
		_enter(player, here)
	var before := _dark
	_dark = move_toward(_dark, 1.0 if inside else 0.0, delta * 1.6)
	if _dark != before:
		owner.set_darkness(_dark)
	if not inside:
		return
	_time += delta
	_chalk.emission_energy_multiplier = lerpf(glow(), line.brightness(line.distance(Vector2(at.x, at.z))), 1.0 - exp(-6.0 * delta))
	for i in $Edges.get_child_count():
		$Edges.get_child(i).visible = sin(_time * 0.6 + i * 2.1) > 0.45
	_whisper -= delta
	if _whisper <= 0.0:
		_whisper = randf_range(4.0, 7.0)
		var beside := Vector3(at.x + randf_range(1.0, 4.0), -1.4, at.z + (3.0 if randf() < 0.5 else -3.0))
		Audio.at("gallery_whisper", to_global(beside), -12.0, randf_range(0.85, 1.15))
	if passes < PASSES.size() and at.x > PASSES[passes].at:
		_pass(PASSES[passes])
		passes += 1

func _enter(player: Player, here: bool) -> void:
	inside = here
	player.light_out = here
	$"../StairLight".visible = not here
	if here:
		_torch = player.light.visible
		player.light.visible = false
		Audio.at("far_door", to_global(Vector3(-1.0, -1.0, -7.5)), -6.0)
		if _torch:
			Audio.sfx("switch", -10.0, 0.7)
	else:
		player.light.visible = _torch
		$Tall.visible = false

func _pass(walk: Dictionary) -> void:
	var tall: Node3D = $Tall
	tall.position = Vector3(walk.from.x, tall.position.y, walk.from.y)
	tall.visible = true
	var t := create_tween()
	t.tween_property(tall, "position", Vector3(walk.to.x, tall.position.y, walk.to.y), 3.2)
	t.tween_callback(func(): tall.visible = false)
	for i in 4:
		get_tree().create_timer(0.7 * i, false).timeout.connect(func(): Audio.at("dry_step", tall.global_position + Vector3.UP * 0.2, -6.0, randf_range(0.9, 1.05)))
	Audio.sfx("gallery_breath", -16.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + CROSSED:
		return {}
	var player: Player = get_tree().get_first_node_in_group("player")
	var along := to_local(player.global_position).x
	for p in line.points:
		if p.x > along + 1.5:
			return {"say": "Follow the glowing chalk line.", "at": to_global(Vector3(p.x, -2.95, p.y))}
	return {"say": "Go through the pale door.", "at": StepHelp.find(self, func(n): return n is GalleryDoor), "frames": 90}
