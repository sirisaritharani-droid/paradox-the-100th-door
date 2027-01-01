class_name SecurityHall
extends Node3D
## Door 020, part 1: the security hall. The floor is a grid of plates and the player steps by tapping them (see CameraRoute for the
## rules). Cameras turn one notch per click, the plates that will be watched after the next click are tinted, and the booth monitor
## can show the cameras further ahead. Being seen sends the player back to the start plate. The node stands at the world origin.
## Children it uses: Plates (HallPlate, each with Glow and Danger), Cameras (Cam0.., each with a Lamp), Monitor (Cell_c_r),
## PreviewLabel, Core (SecurityCore), Hum (RoomAmbience), Booth light.

const CROSSED := "hall_crossed"
const CZ := -69.8
const COL0 := 4.0                   ## x of the first column of plates
const HALL := AABB(Vector3(3.6, 0.0, CZ - 2.5), Vector3(6.8, 3.0, 5.0))
const ALL := AABB(Vector3(1.8, 0.0, CZ - 3.3), Vector3(15.4, 3.0, 6.6))
const YAW := [180.0, -90.0, 0.0, 90.0]     ## camera notch to yaw: south, east, north, west

var route := CameraRoute.new()
var dim := 0.22                      ## the ambient light in the hall and the core (the core lowers it at the end)
var in_grid := false
var busy := false
var _preview := 0
var _dimmed := false
var _player: Player
var _world: Node
var _alarm_told := false
var _glow: StandardMaterial3D
var _danger: StandardMaterial3D
var _mats := {}
@onready var plates: Node3D = $Plates
@onready var cameras: Node3D = $Cameras
@onready var monitor: Node3D = $Monitor
@onready var preview_label: Label3D = $PreviewLabel

func _ready() -> void:
	add_to_group("security_hall")
	_player = get_tree().get_first_node_in_group("player")
	_world = owner
	_glow = _flat(Color(0.55, 0.85, 1.0, 0.28))
	_danger = _flat(Color(1.0, 0.12, 0.08, 0.38))
	for p in plates.get_children():
		if p.has_node("Glow"):
			p.get_node("Glow").material_override = _glow
			p.get_node("Danger").material_override = _danger
	for i in cameras.get_child_count():
		var lamp: MeshInstance3D = cameras.get_child(i).get_node("Lamp")
		lamp.material_override = _lamp_material(Color(0.2, 1.0, 0.3))
	for key in ["floor", "console", "desk", "watched", "here", "goal"]:
		_mats[key] = _flat(_cell_colour(key), true)
	_turn_cameras(false)
	_refresh()
	if crossed():
		_set_lamps(Color(0.2, 1.0, 0.3))

func _flat(c: Color, emissive := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _lamp_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.3
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 3.0
	return m

func _cell_colour(key: String) -> Color:
	return {"floor": Color(0.16, 0.2, 0.22), "console": Color(0.36, 0.42, 0.50), "desk": Color(0.62, 0.50, 0.36), "watched": Color(0.95, 0.15, 0.10),
		"here": Color(1, 1, 1), "goal": Color(0.35, 0.8, 0.55)}[key]

func crossed() -> bool:
	return GameState.has_flag(CROSSED)

func plate_pos(c: Vector2i) -> Vector3:
	return Vector3(COL0 + c.x, 0.02, CZ - 2.0 + c.y)

# --- what the player can do ----------------------------------------------------------------------------------------------

func prompt_for(cell: Vector2i) -> String:
	if crossed() or busy or not in_grid or GameState.cutscene:
		return ""
	if cell == Vector2i(-1, 2):
		return "Step back out of the hall" if route.pos == route.start else ""
	if cell == route.pos:
		return "Wait one click"
	return "Step here" if route.can_step(cell) else ""

func plate_used(cell: Vector2i) -> void:
	if busy or crossed() or not in_grid:
		return
	if cell == Vector2i(-1, 2):
		if route.pos == route.start:
			_back_out()
		return
	var before := route.clicks
	var result := ""
	if cell == route.pos:
		result = route.wait()
	elif route.can_step(cell):
		result = route.step(cell)
	if result == "":
		return
	busy = true
	var at := before + 1
	Audio.at("plate_step", plate_pos(cell), -4.0)
	if cell != _last_cell:
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(_player, "global_position", plate_pos(cell), 0.3)
	_last_cell = cell
	await _wait(0.35)
	_turn_cameras(true, at)
	_refresh(at)
	await _wait(0.45)
	if result == "seen":
		await _caught(at, cell)
	elif result == "goal":
		_set_lamps(Color(0.2, 1.0, 0.3))
		GameState.set_flag(CROSSED)
		_let_go()      # now, not on the next frame: nothing may find the hall crossed and the player still held
	busy = false
	_refresh()

var _last_cell := Vector2i(0, 2)

func _caught(at: int, cell: Vector2i) -> void:
	for i in cameras.get_child_count():
		if _sees_after(i, at, cell):
			cameras.get_child(i).get_node("Lamp").material_override = _lamp_material(Color(1.0, 0.1, 0.05))
			EventBus.puzzle_failed.emit()
			Audio.at("camera_alarm", cameras.get_child(i).global_position, 0.0)
	if not _alarm_told:
		_alarm_told = true
		Narrative.think("A light turns red. Back to the start. Nothing else is lost.")
	await _wait(1.1)
	_set_lamps(Color(0.2, 1.0, 0.3))
	_last_cell = route.start
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_player, "global_position", plate_pos(route.start), 0.5)
	_turn_cameras(true, 0)
	_refresh()
	await _wait(0.6)

func _sees_after(camera: int, at: int, cell: Vector2i) -> bool:
	return route.sees(camera, at, cell)

## The hall stays busy until the player is outside it: they start inside, and it would take them straight back.
func _back_out() -> void:
	busy = true
	in_grid = false
	_refresh()
	var out := create_tween().set_trans(Tween.TRANS_SINE)
	out.tween_property(_player, "global_position", Vector3(3.0, 0.02, CZ), 0.4)
	await out.finished
	busy = false
	_let_go()
	_refresh()

func _let_go() -> void:
	in_grid = false
	_player.move_locked = false

func preview(by: int) -> void:
	_preview = 0 if by == 0 else (_preview + 1) % 4
	Audio.sfx("key", -8.0)
	_refresh()

# --- showing it ------------------------------------------------------------------------------------------------------------

func _set_lamps(c: Color) -> void:
	for i in cameras.get_child_count():
		cameras.get_child(i).get_node("Lamp").material_override = _lamp_material(c)

func _turn_cameras(animated: bool, at := -1) -> void:
	var k := route.clicks if at < 0 else at
	for i in cameras.get_child_count():
		_turn_camera(i, route.notch(i, k), animated)

func _turn_camera(i: int, notch: int, animated: bool) -> void:
	var n: Node3D = cameras.get_child(i)
	var target := deg_to_rad(YAW[notch])
	if not animated:
		n.rotation.y = target
		return
	var from := n.rotation.y
	create_tween().tween_method(func(t): n.rotation.y = lerp_angle(from, target, t), 0.0, 1.0, 0.4)
	Audio.at("camera_turn", n.global_position, -10.0)

func _refresh(at := -1) -> void:
	var k := route.clicks if at < 0 else at
	var next: Array = route.watched(k + 1) if not crossed() else []
	for p in plates.get_children():
		if not p is HallPlate or not p.has_node("Glow"):
			continue
		var c: Vector2i = p.cell
		p.get_node("Glow").visible = in_grid and not busy and not crossed() and route.can_step(c)
		p.get_node("Danger").visible = next.has(c)
	# the booth monitor: the hall from above, now or a few clicks ahead
	var shown := route.watched(k + _preview)
	for c in monitor.get_children():
		if not c.name.begins_with("Cell_"):
			continue
		var cell := Vector2i(int(c.name.get_slice("_", 1)), int(c.name.get_slice("_", 2)))
		var key := "floor"
		if cell == route.desk:
			key = "desk"
		elif route.consoles.has(cell):
			key = "console"
		elif cell == route.goal:
			key = "goal"
		if shown.has(cell):
			key = "watched"
		if cell == route.pos and _preview == 0:
			key = "here"
		c.material_override = _mats[key]
	preview_label.text = "NOW" if _preview == 0 else "%d CLICK%s AHEAD" % [_preview, "" if _preview == 1 else "S"]

# --- the player enters and leaves the grid -------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _player == null:
		return
	var here := HALL.has_point(_player.global_position + Vector3.UP)
	if here and not in_grid and not crossed() and not busy and not GameState.cutscene:
		in_grid = true
		_player.move_locked = true
		_player.global_position = plate_pos(route.pos)
		_last_cell = route.pos
		_player.look_toward(plate_pos(Vector2i(route.goal.x, route.goal.y)) + Vector3(0, 1.3, 0))
		_refresh()
	if crossed() and _player.move_locked:
		_let_go()
		_refresh()
	_ambient(delta)

func _ambient(delta: float) -> void:
	if not (_world and _world.get("environment") and GameState.has_flag("power_on")):
		return
	var env: Environment = _world.environment
	var inside := ALL.has_point(_player.global_position + Vector3.UP)
	if inside:
		_dimmed = true
		env.ambient_light_energy = move_toward(env.ambient_light_energy, dim, delta * 1.2)
	elif _dimmed:
		env.ambient_light_energy = move_toward(env.ambient_light_energy, 0.75, delta * 1.5)
		_dimmed = env.ambient_light_energy < 0.75

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + CROSSED:
		return {}
	if busy:
		return {"say": "Wait a moment."}
	if not in_grid:
		return {"say": "Walk onto the first plate of the hall.", "at": plate_pos(route.pos)}
	var here := [route.pos, route.clicks % 4]
	var came := {here: null}
	var queue: Array = [[route.pos, route.clicks]]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		for d in [Vector2i.ZERO] + CameraRoute.DIRS:
			var to: Vector2i = s[0] + d
			var k: int = s[1] + 1
			if d != Vector2i.ZERO and not route.can_step(to, s[0]):
				continue
			if route.seen_at(k, to) or came.has([to, k % 4]):
				continue
			var first: Vector2i = came[[s[0], s[1] % 4]] if came[[s[0], s[1] % 4]] != null else to
			came[[to, k % 4]] = first
			if to == route.goal:
				var plate := StepHelp.find(plates, func(n): return n is HallPlate and n.cell == first)
				return {"say": "Wait one click: tap your own plate." if first == route.pos else "Step onto this plate.", "at": plate, "key": "hall%d%s" % [route.clicks, route.pos]}
			queue.append([to, k])
	return {"say": "Wait one click: tap your own plate.", "at": StepHelp.find(plates, func(n): return n is HallPlate and n.cell == route.pos), "key": "hall%d%s" % [route.clicks, route.pos]}
