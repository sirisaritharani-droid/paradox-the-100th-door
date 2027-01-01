class_name GuardianRoom
extends Node3D
## Door 040: the Guardian's hall. He sits with his lamp dark until the player crosses to him, and only ever turns and looks:
## he never comes toward anyone. Children: Guardian (Skirt, Torso/Head/Glow, LampLight under the head), Mirrors (MirrorStone
## 0 to 3), Stops (MirrorStop 0 to 4), Rails, Crystals (0 to 2), Pillar, Beam (thin white strips), Counter (a label),
## RoundDoor, Archive (see _turn_to_paper), GreatSheet and FarCover.
## After the third stage he kneels and the round door rolls open. Inside, the camera is held while the Archive turns out to
## be drawn; the great sheet opens by itself when the player comes near, and only then does the far door clear.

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
const SEEN := "archive_seen"
const READ := "archive_read"
const OVER := "world2_complete"
const ARCHIVE_Z := -37.2              ## crossing this line inside the Archive starts the reveal
const SHEET_AT := Vector3(10.25, -3.0, -43.5)
const FAR_Z := -47.7                  ## the far door
const BANDS := 6                      ## the symbols turn to crayon a band at a time
const KNEEL_HIP := 0.4

@onready var skirt: Node3D = $Guardian/Skirt
@onready var torso: Node3D = $Guardian/Torso
@onready var neck: Node3D = $Guardian/Torso/Head
@onready var glow: MeshInstance3D = $Guardian/Torso/Head/Glow
@onready var lamp: OmniLight3D = $Guardian/Torso/Head/LampLight

var player: Player
var puzzle := MirrorHall.new()
var chosen := -1
var busy := false                     ## something is sliding, or he is rising: nothing can be tapped
var revealing := false
var reading := false                  ## the great sheet is open
var ending := false
var _paper: StandardMaterial3D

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
	if done == 2:
		_stare(true)
	if done == 3:
		_hip(KNEEL_HIP)
		neck.rotation = Vector3(0.7, 0, 0)
		lamp.light_energy = 0.9
		_open_round_door(true)
	_lay_out()
	_redraw()
	_paper = $Archive/Paper.get_child(0).material_override.duplicate()
	for sheet in $Archive/Paper.get_children():
		sheet.material_override = _paper
	$GreatSheet/Sheet.visible = GameState.has_flag(SEEN)
	if GameState.has_flag(SEEN):
		_turned()
	else:
		_paper.albedo_color.a = 0.0
		$Archive/Paper.visible = false
	$FarCover.visible = not GameState.has_flag(READ)
	$FarCover/Body/Shape.set_deferred("disabled", GameState.has_flag(READ))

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
	if not inside():
		return
	if GameState.has_flag(SOLVED[2]):
		_in_the_archive()
		return
	if GameState.has_flag(WOKEN):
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

## The third stage is solved: he kneels, lowers his lamp, and the round door rolls open.
func _finish() -> void:
	await get_tree().create_timer(1.6, false).timeout
	Audio.at("guardian_move", glow.global_position, -1.0)
	var t := create_tween().set_parallel()
	t.tween_property(torso, "position:y", KNEEL_HIP, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(skirt, "scale:y", KNEEL_HIP + 0.15, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(neck, "rotation", Vector3(0.7, 0, 0), 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(lamp, "light_energy", 0.9, 3.0)
	await t.finished
	_open_round_door(false)

func _open_round_door(at_once: bool) -> void:
	$RoundDoor/Body/Shape.set_deferred("disabled", true)
	var to := Vector3($RoundDoor.position.x + 3.9, $RoundDoor.position.y, $RoundDoor.position.z)
	if at_once:
		$RoundDoor.position = to
		return
	Audio.at("gate_grind", $RoundDoor.global_position, 0.0)
	var t := create_tween().set_parallel()
	t.tween_property($RoundDoor, "position", to, 2.6).set_trans(Tween.TRANS_SINE)
	t.tween_property($RoundDoor/Wheel, "rotation:z", -3.9 / 2.25, 2.6).set_trans(Tween.TRANS_SINE)

# --- the Archive -------------------------------------------------------------------------------------------------------

func _in_the_archive() -> void:
	var p := at()
	if not GameState.has_flag(SEEN):
		if p.z < ARCHIVE_Z and not revealing:
			_turn_to_paper()
		return
	if reading:
		if not GameState.ui_open:
			_put_down()
	elif not GameState.has_flag(READ):
		# it cannot be missed: coming near opens it
		if not GameState.ui_open and Vector2(p.x - SHEET_AT.x, p.z - SHEET_AT.z).length() < 2.2:
			read_sheet()
	elif not ending and not GameState.has_flag(OVER) and p.z < FAR_Z and absf(p.x - CENTRE) < 1.4:
		_end()

## The camera is held for about eight seconds while every wall turns out to be paper.
func _turn_to_paper() -> void:
	revealing = true
	GameState.cutscene = true
	player.velocity = Vector3.ZERO
	_light_the_archive()
	var turn := create_tween().set_parallel()
	turn.tween_property(player, "rotation:y", player.rotation.y + angle_difference(player.rotation.y, global_rotation.y), 1.4).set_trans(Tween.TRANS_SINE)
	turn.tween_property(player, "pitch", -0.04, 1.4).set_trans(Tween.TRANS_SINE)
	$Archive/Paper.visible = true
	create_tween().tween_property(_paper, "albedo_color:a", 1.0, 5.0).set_delay(1.2)
	var t := create_tween()
	t.tween_interval(1.6)
	t.tween_callback($GreatSheet/Sheet.show)      # blank stone until now: the sheet is there when the walls turn
	for k in BANDS:
		t.tween_callback(_turn_band.bind(k))
		t.tween_interval(0.75)
	for pillar in $Archive/Pillars.get_children():
		t.tween_callback(_roll.bind(pillar))
		t.tween_interval(0.25)
	t.tween_callback(func(): $Archive/Curls.visible = true)
	t.tween_interval(0.5)
	t.tween_callback(func():
		$Archive/Signature.visible = true
		Audio.at("paper_turn", $Archive/Signature.get_child(0).global_position, -2.0))
	t.tween_interval(1.4)
	await t.finished
	GameState.cutscene = false
	revealing = false
	GameState.set_flag(SEEN)

func _turn_band(k: int) -> void:
	$Archive.get_node("Carved%d" % k).visible = false
	$Archive.get_node("Drawn%d" % k).visible = true
	if k % 2 == 0:
		Audio.at("paper_turn", to_global(Vector3(CENTRE, FLOOR + 2.0, -37.0 - 2.0 * k)), -6.0, randf_range(0.9, 1.1))

func _roll(pillar: Node3D) -> void:
	pillar.get_node("Stone").visible = false
	pillar.get_node("Roll").visible = true

## The Archive as it is after the reveal.
func _turned() -> void:
	_paper.albedo_color.a = 1.0
	$Archive/Paper.visible = true
	for k in BANDS:
		$Archive.get_node("Carved%d" % k).visible = false
		$Archive.get_node("Drawn%d" % k).visible = true
	for pillar in $Archive/Pillars.get_children():
		_roll(pillar)
	$Archive/Curls.visible = true
	$Archive/Signature.visible = true
	_light_the_archive()

func _light_the_archive() -> void:
	var light: OmniLight3D = get_parent().get_node("RoomLight")
	light.position = Vector3(CENTRE, FLOOR + 4.6, -42.0)

func read_sheet() -> void:
	reading = true
	Audio.sfx("paper_turn")
	EventBus.open_document.emit("evidence_archive")
	Journal.add("evidence_archive")

## Closing it: E.V.A. speaks, and the far door clears.
func _put_down() -> void:
	reading = false
	if GameState.has_flag(READ):
		return
	GameState.set_flag(READ)
	Narrative.say("eva_040_after")
	Audio.at("paper_flutter", $FarCover.global_position, -2.0)
	$FarCover/Body/Shape.set_deferred("disabled", true)
	var t := create_tween()
	t.tween_property($FarCover, "position:y", $FarCover.position.y + 3.4, 1.8).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): $FarCover.visible = false)

## The end of World 2: three knocks at the far door, a long breath out, and the lights go down.
func _end() -> void:
	ending = true
	GameState.cutscene = true
	player.velocity = Vector3.ZERO
	var turn := create_tween().set_parallel()
	turn.tween_property(player, "rotation:y", player.rotation.y + angle_difference(player.rotation.y, global_rotation.y), 1.0).set_trans(Tween.TRANS_SINE)
	turn.tween_property(player, "pitch", 0.0, 1.0)
	await get_tree().create_timer(1.6, false).timeout
	Audio.at("knock", to_global(Vector3(CENTRE, FLOOR + 1.4, -49.4)), 0.0)
	await get_tree().create_timer(3.0, false).timeout
	Audio.sfx("long_exhale", -4.0)
	var dim := create_tween().set_parallel()
	dim.tween_property(get_parent().get_node("RoomLight"), "light_energy", 0.0, 2.6)
	dim.tween_property(lamp, "light_energy", 0.0, 2.6)
	await dim.finished
	GameState.cutscene = false
	GameState.set_flag(OVER)
	GameState.set_flag("door_041_open")
	if not Replay.active:      # a replay goes back by itself, with no card
		owner.finished.emit()

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	var spot_at := func(z: float): return to_global(Vector3(CENTRE, FLOOR + 0.05, z))
	if goal == "flag:" + WOKEN:
		return {"say": "Walk in toward the Guardian.", "at": spot_at.call(WAKE_Z - 1.0)}
	if goal in SOLVED.map(func(f): return "flag:" + f):
		if busy:
			return {"say": "Wait a moment.", "frames": 40}
		var want: Array = puzzle.stages[puzzle.stage].solution
		for i in puzzle.at.size():
			var stop := int(want[i])
			var cell := puzzle.cell(i, stop)
			if puzzle.at[i] == stop or range(puzzle.at.size()).any(func(j): return j != i and puzzle.mirror_cell(j) == cell):
				continue
			var key := "mirrors%d%s%d" % [puzzle.stage, puzzle.at, chosen]
			if chosen != i:
				return {"say": "Choose this mirror.", "at": StepHelp.usable($Mirrors.get_child(i)), "key": key}
			var number: int = puzzle.mirrors()[i].stops.map(func(s): return int(s)).find(stop)
			return {"say": "Slide the mirror here.", "at": StepHelp.usable($Stops.get_child(number)), "key": key}
		return {}
	if goal == "flag:" + SEEN:
		return {"say": "Walk on into the Archive.", "at": spot_at.call(ARCHIVE_Z - 1.0), "frames": 90}
	if goal == "flag:" + READ:
		return {"say": "Look at the great sheet.", "at": $GreatSheet}
	if goal == "flag:" + OVER:
		return {"say": "Walk to the far door.", "at": spot_at.call(FAR_Z - 0.6), "frames": 90}
	return {}
