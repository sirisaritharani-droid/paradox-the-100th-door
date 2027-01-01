class_name CallingHall
extends Node3D
## Door 037: two walls of three arches, a bridge over a drop, and a lit door. A child's voice calls from the way on.
## Nothing here can fail or hurt. Children: Gate<wall>_<arch> (stone in each arch), Figure, Call (AudioStreamPlayer3D).
## The node's frame is the room group's.

const DONE := "voice_followed"
const MID := -7.5
const WALLS := [12.75, 21.75]          ## the dividing walls, in x
const ARCH_Z := [-10.8, -7.5, -4.2]
const WAY := [0, 2]                    ## which arch of each wall is the way on
const FAR_END := 44.2                  ## this far along is at the lit door
const SEEN_AT := 29.0                  ## on the bridge: the figure is there
const SEEN_FOR := 3.0
const GAP := 6.0                       ## seconds between calls

var reached := 0              ## walls the player has passed: the voice calls from the next place
var calls := 0
var shown := false            ## the figure has been seen (it only happens once)
var _wait := 1.0
var _open := [false, false]
var _groaned := false

func _ready() -> void:
	$Figure.visible = false
	if GameState.has_flag(DONE):
		for w in 2:
			_open[w] = true
			gate(w, WAY[w]).position.y = -2.6

func gate(wall: int, arch: int) -> Node3D:
	return get_node("Gate%d_%d" % [wall, arch])

## Where the voice is now, in the room's frame: behind the next arch, or across the bridge.
func calling_from() -> Vector3:
	if reached < 2:
		return Vector3(WALLS[reached] + 1.0, -2.0, ARCH_Z[WAY[reached]])
	return Vector3(FAR_END + 1.0, -2.0, MID)

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if player == null or GameState.ui_open:
		return
	var at := to_local(player.global_position)
	var light: Node3D = get_parent().get_node("RoomLight")      # the hall is long and has one lamp: it keeps with the player
	light.position.x = clampf(at.x + 1.5, 6.0, 44.0)
	if at.x < 3.75 or at.x > 46.0 or at.y > -2.0 or absf(at.z - MID) > 6.2 or GameState.has_flag(DONE):
		return
	while reached < 2 and at.x > WALLS[reached] + 0.6:
		reached += 1
		_wait = 1.2
		Audio.at("wet_steps", to_global(calling_from()), -4.0)
	if reached < 2 and not _open[reached]:
		_open_gate(reached)
	_wait -= delta
	if _wait <= 0.0:
		_wait = GAP
		_call()
	if not _groaned and at.x > 32.0:
		_groaned = true
		Audio.at("bridge_groan", to_global(Vector3(34.0, -3.6, MID)), 0.0)
	if not shown and at.x > SEEN_AT:
		_show_figure()
	if at.x > FAR_END:
		GameState.set_flag(DONE)

func _call() -> void:
	calls += 1
	var line: String = ["child_daddy", "child_where", "child_daddy"][mini(reached, 2)]
	$Call.position = calling_from()
	$Call.stream = load("res://assets/audio/voice/%s.ogg" % line)
	$Call.play()
	EventBus.subtitle.emit(Narrative.lines[line].speaker, Narrative.lines[line].text, 2.4)

func _open_gate(wall: int) -> void:
	_open[wall] = true
	var stone := gate(wall, WAY[wall])
	Audio.at("gate_grind", stone.global_position, -8.0)
	create_tween().tween_property(stone, "position:y", -2.6, 2.2).set_trans(Tween.TRANS_SINE)

## For a moment there is someone at the far end, with their back to the player. Then they step out of view.
func _show_figure() -> void:
	shown = true
	$Figure.visible = true
	var t := create_tween()
	t.tween_interval(SEEN_FOR)
	t.tween_callback(func(): Audio.at("wet_steps", $Figure.global_position, -6.0))
	t.tween_property($Figure, "position:z", MID + 2.6, 0.9)
	t.tween_callback(func(): $Figure.visible = false)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + DONE:
		return {}
	var player: Player = get_tree().get_first_node_in_group("player")
	var along := to_local(player.global_position).x
	for w in 2:
		if along < WALLS[w] + 0.6:
			return {"say": "Follow the voice through this arch.", "at": to_global(Vector3(WALLS[w] + 1.2, -2.95, ARCH_Z[WAY[w]])), "frames": 60}
	return {"say": "Walk on to the lit door.", "at": to_global(Vector3(FAR_END + 0.5, -2.95, MID))}
