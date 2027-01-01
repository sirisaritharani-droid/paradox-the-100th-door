class_name Lockdown
extends Node3D
## Door 057: a long row of cells at closing time. Their shutters come down one at a time, ahead of the player and behind,
## each taking its light with it. A red lens comes down once, looks, and goes. The door at the end stays lit; by it a
## screen shows someone walking away. Nothing here ever blocks the way or hurts.
## Children: Cell0..9 (each with Shutter and Lamp), Lens, Figure, Look (a RoomTap on the screen).

const SOLVED := "lockdown_walked"
const CLUE := "evidence_still"
const GAP := 1.5            ## seconds between one shutter and the next
const DOWN := 1.35          ## a shutter's middle when shut
const LOOK_AT := 13.0       ## the lens comes when the player is this far in
const END := 20.5           ## and the screen wakes here

var shut := 0
var lens_done := false
var _wait := 0.6
var _ahead := true

func _ready() -> void:
	(get_node("Lens") as Node3D).visible = false
	if GameState.has_flag(SOLVED):
		lens_done = true
		for i in 10:
			_close(i, false)
		_figure(1.0)
	else:
		(get_node("Figure") as Node3D).visible = false

func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var at := to_local((get_tree().get_first_node_in_group("player") as Node3D).global_position)
	if at.x < 4.6 or at.z > -5.0:
		return
	_wait -= delta
	if _wait <= 0.0 and shut < 10:
		_wait = GAP
		_slam(at.x)
	if not lens_done and at.x > LOOK_AT:
		lens_done = true
		_look()
	if at.x > END and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		_walk_away()

func _open(i: int) -> bool:
	return (get_node("Cell%d/Shutter" % i) as Node3D).position.y > 3.0

## The open cell nearest a spot ahead of the player, or one behind, turn about.
func _slam(x: float) -> void:
	var aim := x + (4.5 if _ahead else -3.0)
	_ahead = not _ahead
	var best := -1
	for i in 10:
		if _open(i) and (best < 0 or absf(get_node("Cell%d" % i).position.x - aim) < absf(get_node("Cell%d" % best).position.x - aim)):
			best = i
	if best >= 0:
		_close(best, true)

func _close(i: int, slowly: bool) -> void:
	shut += 1
	var shutter: Node3D = get_node("Cell%d/Shutter" % i)
	(get_node("Cell%d/Lamp" % i) as MeshInstance3D).material_override = load("res://assets/materials/prison_lamp_off.tres")
	if not slowly:
		shutter.position.y = DOWN
		return
	Audio.at("slam_soft" if Settings.values.calm_scares else "steel_slam", get_node("Cell%d" % i).global_position + Vector3.UP, -4.0)
	shutter.position.y = 2.95      # it counts as shut from now; it falls the rest of the way
	create_tween().tween_property(shutter, "position:y", DOWN, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

func _look() -> void:
	var lens: Node3D = get_node("Lens")
	lens.position = Vector3(LOOK_AT + 4.5, 5.6, -7.5)
	lens.visible = true
	Audio.at("motor_whine", to_global(lens.position), -6.0)
	var t := create_tween()
	t.tween_property(lens, "position:y", 3.5, 1.4).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): Audio.at("held_tone", to_global(lens.position), -8.0))
	t.tween_interval(3.0)
	t.tween_property(lens, "position:y", 5.6, 1.4).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): lens.visible = false)

## 0 is close by, 1 is far off.
func _figure(k: float) -> void:
	var figure: Node3D = get_node("Figure")
	figure.visible = true
	figure.scale = Vector3.ONE * lerpf(1.0, 0.3, k)
	figure.position.y = lerpf(1.25, 1.75, k)

func _walk_away() -> void:
	_figure(0.0)
	create_tween().tween_method(func(k: float):
		_figure(k)
		(get_node("Figure") as Node3D).position.y += absf(sin(k * 26.0)) * 0.03 * (1.0 - k), 0.0, 1.0, 5.0)

func prompt_for(_what: String) -> String:
	return "Look at the picture" if GameState.has_flag(SOLVED) else ""

func press(_what: String) -> void:
	if not GameState.has_flag(SOLVED):
		return
	Audio.sfx("paper")
	EventBus.open_document.emit(CLUE)
	Journal.add(CLUE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	return {"say": "Walk on to the far end.", "at": to_global(Vector3(END + 0.6, 0.05, -7.5)), "frames": 60}
