class_name GuardianRoom
extends Node3D
## Door 040: the Guardian's hall. He sits with his lamp dark until the player crosses to him, and only ever turns and looks:
## he never comes toward anyone. Children: Guardian (Skirt, Torso/Head/Glow, LampLight under the head), Mirrors (MirrorStone
## 0 to 3), Stops (MirrorStop 0 to 4), Rails, Crystals (0 to 2), Pillar, Beam (thin white strips), Counter (a label).

const WOKEN := "guardian_woken"
const SOLVED := ["guardian_stage1", "guardian_stage2", "guardian_lit"]
const WAKE_Z := -15.5                 ## crossing this line wakes the lamp
const HIP := [0.7, 1.2, 2.0]          ## how high he is at each stage
const FACING := [0.0, 90.0, -90.0]    ## which way his head turns at each stage, in degrees: toward the door, right, left
const TURN := 0.35                    ## radians a second: always slowly
const CELL := 1.4
const CENTRE := 10.25                 ## the middle column's x
const FIRST_ROW_Z := -18.7            ## row 0, the one nearest the entrance
const FLOOR := -3.0

@onready var skirt: Node3D = $Guardian/Skirt
@onready var torso: Node3D = $Guardian/Torso
@onready var neck: Node3D = $Guardian/Torso/Head
@onready var glow: MeshInstance3D = $Guardian/Torso/Head/Glow
@onready var lamp: OmniLight3D = $Guardian/Torso/Head/LampLight

var player: Player
var puzzle := MirrorHall.new()
var chosen := -1
var busy := false                     ## something is sliding, or he is rising: nothing can be tapped

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	var done := solved_count()
	puzzle.start(mini(done, 2))
	if done == 3:
		for i in 4:
			puzzle.at[i] = int(puzzle.stages[2].solution[i])
	var woken := GameState.has_flag(WOKEN)
	_hip(HIP[mini(done, 2)])
	_light(woken, true)
	neck.rotation = Vector3(0, deg_to_rad(FACING[mini(done, 2)]), 0) if woken else Vector3(0.35, 0, 0)
	if done >= 2:
		_stare(true)
	_lay_out()
	_redraw()

static func solved_count() -> int:
	return SOLVED.filter(func(f): return GameState.has_flag(f)).size()

## A cell's place on the floor, in the room's frame.
static func spot(cell: Vector2i) -> Vector3:
	return Vector3(CENTRE + (cell.x - 3) * CELL, FLOOR, FIRST_ROW_Z - cell.y * CELL)

func playing() -> bool:
	return GameState.has_flag(WOKEN) and not GameState.has_flag(SOLVED[2]) and not busy

func _hip(h: float) -> void:
	torso.position.y = h
	skirt.scale.y = h + 0.15

func _light(on: bool, at_once := false) -> void:
	glow.material_override = load("res://assets/materials/%s.tres" % ("moon_fire" if on else "ruin_eye_off"))
	if at_once:
		lamp.light_energy = 1.4 if on else 0.0
	else:
		create_tween().tween_property(lamp, "light_energy", 1.4 if on else 0.0, 2.0)

## Where the player stands, in this room's frame.
func at() -> Vector3:
	return to_local(player.global_position)

func inside() -> bool:
	var p := at()
	return is_visible_in_tree() and p.x > 3.75 and p.y < -2.0

func _physics_process(delta: float) -> void:
	if not inside() or GameState.has_flag(WOKEN):
		return
	if at().z < WAKE_Z:
		wake()
	else:      # his head follows, very slowly
		neck.rotation.y = move_toward(neck.rotation.y, _toward(at()), TURN * delta)

func _toward(point: Vector3) -> float:
	var from: Vector3 = $Guardian.position
	return clampf(atan2(point.x - from.x, point.z - from.z), -1.0, 1.0)

func wake() -> void:
	GameState.set_flag(WOKEN)
	Audio.at("lamp_flame", glow.global_position, 0.0)
	Audio.at("guardian_move", glow.global_position, -4.0)
	_light(true)
	create_tween().tween_property(neck, "rotation", Vector3(0, deg_to_rad(FACING[0]), 0), 2.5).set_trans(Tween.TRANS_SINE)
	_redraw(true)

# --- the floor ---------------------------------------------------------------------------------------------------------

## Puts the mirrors, crystals, pillar and rails of this stage on the floor.
func _lay_out(slowly := false) -> void:
	chosen = -1
	var count: int = puzzle.mirrors().size()
	for i in 4:
		var mirror: Node3D = $Mirrors.get_child(i)
		var rail: Node3D = $Rails.get_child(i)
		mirror.visible = i < count
		rail.visible = i < count and not GameState.has_flag(SOLVED[2])
		mirror.get_node("Body/Shape").set_deferred("disabled", i >= count)
		if i >= count:
			continue
		var m: Dictionary = puzzle.mirrors()[i]
		var to := spot(puzzle.mirror_cell(i))
		if slowly:
			create_tween().tween_property(mirror, "position", to, 1.6).set_trans(Tween.TRANS_SINE)
		else:
			mirror.position = to
		mirror.get_node("Turn").rotation_degrees.y = 45.0 if m.kind == "/" else -45.0
		var first := spot(puzzle.cell(i, int(m.stops[0])))
		var last := spot(puzzle.cell(i, int(m.stops[-1])))
		rail.position = (first + last) * 0.5 + Vector3(0, 0.008, 0)
		rail.scale = Vector3(absf(last.x - first.x) + 0.1, 1, absf(last.z - first.z) + 0.1)
	var glass := puzzle.crystals()
	for i in 3:
		var crystal: Node3D = $Crystals.get_child(i)
		crystal.visible = i < glass.size()
		crystal.get_node("Body/Shape").set_deferred("disabled", i >= glass.size())
		if i < glass.size():
			crystal.position = spot(glass[i])
	var walls := puzzle.pillars()
	$Pillar.visible = not walls.is_empty()
	$Pillar/Body/Shape.set_deferred("disabled", walls.is_empty())
	if not walls.is_empty():
		$Pillar.position = spot(walls[0])
	_stops()

## The five plates show only for the chosen mirror.
func _stops() -> void:
	for n in 5:
		var plate: Node3D = $Stops.get_child(n)
		plate.visible = chosen >= 0
		plate.get_node("Body/Shape").set_deferred("disabled", chosen < 0)
		if chosen >= 0:
			plate.position = spot(puzzle.cell(chosen, _stop_of(n)))
	for i in 4:
		$Mirrors.get_child(i).get_node("Chosen").visible = i == chosen

func choose(i: int) -> void:
	if not playing():
		return
	chosen = i
	Audio.at("piece_lift", $Mirrors.get_child(i).global_position, -6.0)
	_stops()

func _stop_of(number: int) -> int:
	return int(puzzle.mirrors()[chosen].stops[number])

func can_slide_to(number: int) -> bool:
	return playing() and chosen >= 0 and _stop_of(number) != puzzle.at[chosen]

func slide_to(number: int) -> void:
	if not can_slide_to(number):
		return
	var i := chosen
	var stop := _stop_of(number)
	var to := spot(puzzle.cell(i, stop))
	var p := at()
	if Vector2(p.x - to.x, p.z - to.z).length() < 0.75:
		Narrative.think("I am standing where it would go.")
		return
	if not puzzle.slide(i, stop):
		Narrative.think("Another mirror is there.")
		return
	busy = true
	chosen = -1
	_stops()
	var mirror: Node3D = $Mirrors.get_child(i)
	mirror.get_node("Body/Shape").disabled = true
	Audio.at("mirror_slide", mirror.global_position, -4.0)
	EventBus.toast.emit("Moves %d.  Fewest possible %d." % [puzzle.moves, puzzle.par()])
	var t := create_tween()
	t.tween_property(mirror, "position", to, 0.8).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func():
		mirror.get_node("Body/Shape").disabled = false
		busy = false
		_redraw(true)
		if puzzle.solved():
			_advance())

# --- the light ---------------------------------------------------------------------------------------------------------

## The corners of the beam on the floor, from the foot of the dais to where it ends.
func beam_points() -> Array[Vector3]:
	var trace := puzzle.trace()
	var cells: Array = trace.points
	var first := spot(puzzle.entry() - puzzle.heading())      # just off the floor, on the side he faces
	var out: Array[Vector3] = [Vector3(CENTRE, FLOOR, -30.4)]
	if puzzle.heading().x != 0:
		out.append(Vector3(first.x, FLOOR, -30.4))
	out.append(first)
	for c in cells:
		out.append(spot(c))
	if not cells[-1] in puzzle.pillars():
		out[-1] = out[-1].move_toward(out[-2], CELL * 0.5)      # the step past the edge stops at the edge
	return out

## Draws the beam and lights the crystals it passes.
func _redraw(sound := false) -> void:
	var on := GameState.has_flag(WOKEN)
	$Beam.visible = on
	var points := beam_points()
	for k in $Beam.get_child_count():
		var strip: Node3D = $Beam.get_child(k)
		strip.visible = false
		if k + 1 >= points.size():
			continue
		var a: Vector3 = points[k] + Vector3(0, 0.025, 0)
		var b: Vector3 = points[k + 1] + Vector3(0, 0.025, 0)
		var length := a.distance_to(b)
		if length < 0.02:
			continue
		strip.visible = true
		strip.position = (a + b) * 0.5
		strip.basis = Basis(Vector3.UP, atan2(a.z - b.z, b.x - a.x)) * Basis.from_scale(Vector3(length + 0.06, 1, 1))
	var glass := puzzle.crystals()
	var lit_now: Array = puzzle.trace().lit
	for i in glass.size():
		var shine: MeshInstance3D = $Crystals.get_child(i).get_node("Shine")
		var lit: bool = on and glass[i] in lit_now
		var was: bool = shine.get_meta("lit", false)
		shine.set_meta("lit", lit)
		shine.material_override = load("res://assets/materials/%s.tres" % ("moon_fire" if lit else "ruin_tape"))
		if lit and not was and sound:
			Audio.at("crystal_chord", shine.global_position, -5.0, 1.0 + 0.12 * i)
	$Counter.text = "" if not on or GameState.has_flag(SOLVED[2]) else "STAGE %d OF 3\nMOVES %d\nFEWEST %d" % [puzzle.stage + 1, puzzle.moves, puzzle.par()]

# --- the Guardian ------------------------------------------------------------------------------------------------------

## The light has arrived: he rises, turns, and the mirrors are set out again.
func _advance() -> void:
	busy = true
	var n := puzzle.stage
	GameState.set_flag(SOLVED[n])
	Audio.at("guardian_move", glow.global_position, -2.0)
	if n == 2:
		_redraw()
		for rail in $Rails.get_children():
			rail.visible = false
		_finish()
		return
	await get_tree().create_timer(1.8, false).timeout
	Audio.at("guardian_move", glow.global_position, -2.0)
	var t := create_tween().set_parallel()
	t.tween_property(torso, "position:y", HIP[n + 1], 2.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(skirt, "scale:y", HIP[n + 1] + 0.15, 2.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(neck, "rotation:y", deg_to_rad(FACING[n + 1]), 2.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	puzzle.start(n + 1)
	Audio.at("mirror_slide", $Mirrors.get_child(0).global_position, -4.0)
	_lay_out(true)
	await get_tree().create_timer(1.7, false).timeout
	_redraw(true)
	if n + 1 == 2:      # standing now: he turns his head to the player, slowly, and does not move again
		await get_tree().create_timer(0.8, false).timeout
		await _stare(false)
	busy = false

## The one time he looks straight at the player, and the lamp brightens.
func _stare(at_once: bool) -> void:
	var yaw := _toward(at() if inside() else Vector3(CENTRE, 0, -20))
	if at_once:
		neck.rotation = Vector3(0, yaw, 0)
		lamp.light_energy = 2.6
		return
	Audio.at("long_breath", glow.global_position, -2.0)
	var t := create_tween().set_parallel()
	t.tween_property(neck, "rotation", Vector3(0.15, yaw, 0), 4.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(lamp, "light_energy", 2.6, 4.0)
	await t.finished

## The third stage is solved.
func _finish() -> void:
	pass
