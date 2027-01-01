class_name KeeperRoom
extends TimeRoom
## Door 080: the Timekeeper. Three stages, each moving the long hand a third of the way round; then the two of her.
## Nothing here can fail. Finished stages are saved.
## Children: CoreL, CoreR, CoreB, CoreC, AgainL, AgainR, Hand, Gate, ExitDoor, Drive, HandWheel, Reveal (Child, Woman),
## Past (Seed1-3, Pot0-2 with Sprout1-3, Again2, Gear0-3, Peg0-3, Again3, Gaps),
## Present (Vine0-2 with V1-3, Key, Copy0-3, Gaps).

const CROSSED := "face_crossed"
const GROWN := "vines_climbed"
const DRIVEN := "gears_driven"
const SEEN := "seen_her"
const DONE := "world4_complete"
const CLUE := "evidence_age"
const NAMES := ["", "one-leaf", "two-leaf", "three-leaf"]
const SIZES := ["small", "middle", "large", "biggest"]
const BOARD := Vector3(0, 1.35, -17.86)
const HER := Vector3(0, 0, -13.5)        ## the middle of the clock face, where the hand turns and they stand

var seed_held := 0
var planted := [0, 0, 0]
var gear_held := -1
var at := [-1, -1, -1, -1]
var signing := false          ## the reveal is playing
var _trays: Array = []
var _cell := Timekeeper.START
var _leaving := false

func _ready() -> void:
	for g in 4:
		_trays.append((get_node("Past/Gear%d" % g) as Node3D).position)
	stranded_z = -999.0 if GameState.has_flag(CROSSED) else -1.3
	if GameState.has_flag(GROWN):
		planted = Timekeeper.SEEDS.duplicate()
		(get_node("Gate") as Node3D).position.y = -1.2
	if GameState.has_flag(DRIVEN):
		at = Timekeeper.ANSWER.duplicate()
	super()
	if GameState.has_flag(CROSSED):
		_mend()
	(get_node("Hand") as Node3D).rotation.y = -TAU / 3.0 * stages_done()
	(get_node("Reveal") as Node3D).visible = GameState.has_flag(SEEN)
	if GameState.has_flag(SEEN):
		_grown_up()
		(get_node("ExitDoor") as Node3D).position.y = -2.4

func stages_done() -> int:
	return [CROSSED, GROWN, DRIVEN].filter(func(f): return GameState.has_flag(f)).size()

func show_time() -> void:
	super()
	_dress()

func _dress() -> void:
	for i in 3:
		for s in range(1, 4):
			(get_node("Past/Pot%d/Sprout%d" % [i, s]) as Node3D).visible = planted[i] == s
			(get_node("Present/Vine%d/V%d" % [i, s]) as Node3D).visible = planted[i] == s
	(get_node("Present/Key") as Node3D).visible = not GameState.has_flag(GROWN)
	for g in 4:
		var gear: Node3D = get_node("Past/Gear%d" % g)
		var copy: Node3D = get_node("Present/Copy%d" % g)
		if at[g] < 0:
			gear.position = _trays[g] + Vector3.UP * (0.12 if gear_held == g else 0.0)
			gear.rotation.x = -PI * 0.5
		else:
			gear.position = on_board(Timekeeper.PEGS[at[g]])
			gear.rotation.x = 0.0
		copy.position = gear.position
		copy.rotation.x = gear.rotation.x

static func on_board(p: Vector2) -> Vector3:
	return BOARD + Vector3(p.x, p.y, 0)

## The tile under a point in the room.
static func cell_at(point: Vector3) -> Vector2i:
	if point.z > -1.5:
		return Timekeeper.START
	if point.z <= -6.5:
		return Timekeeper.GOAL
	return Vector2i(clampi(floori(point.x + 2.0), 0, 3), clampi(floori(-point.z - 1.5), 0, 4))

static func cell_centre(cell: Vector2i) -> Vector3:
	if cell == Timekeeper.START:
		return Vector3(-0.5, 0, -0.9)
	if cell == Timekeeper.GOAL:
		return Vector3(-0.5, 0, -7.1)
	return Vector3(cell.x - 1.5, 0, -2.0 - cell.y)

func prompt_for(what: String) -> String:
	if signing:
		return ""
	if what == "core0" or what == "core1":
		if not GameState.has_flag(CROSSED) and cell_at(player_at()) != Timekeeper.STANDS[int(what.right(1))]:
			return "Step onto its tile"
		return super("core")
	if what == "again1":
		return "" if GameState.has_flag(CROSSED) else "Start again"
	var grown := GameState.has_flag(GROWN)
	if what.begins_with("seed"):
		var s := int(what.right(1))
		return "" if grown or seed_held == s else "Take the %s seed" % NAMES[s]
	if what.begins_with("pot"):
		if grown:
			return ""
		return "Pick a seed first" if seed_held == 0 else "Plant the %s seed here" % NAMES[seed_held]
	if what == "again2":
		return "" if grown or planted == [0, 0, 0] else "Start again"
	if what == "key":
		if grown:
			return ""
		return "Take the winding key" if Timekeeper.vines_stand(planted) else "Too high to reach"
	var driven := GameState.has_flag(DRIVEN)
	if what.begins_with("gear"):
		var g := int(what.right(1))
		if driven or gear_held == g:
			return ""
		return "Take it off" if at[g] >= 0 else "Pick up the %s gear" % SIZES[g]
	if what.begins_with("peg"):
		if driven:
			return ""
		if gear_held < 0:
			return "Pick up a gear first"
		return "Fit the gear here" if Timekeeper.fits(at, gear_held, int(what.right(1))) else "No room for it there"
	if what == "again3":
		return "" if driven or (at == [-1, -1, -1, -1] and gear_held < 0) else "Start again"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said in ["", "Step onto its tile", "Pick a seed first", "Too high to reach", "Pick up a gear first", "No room for it there"]:
		return
	if what.begins_with("core"):
		swap()
		if not past and stages_done() == 2 and Timekeeper.joined(at):
			gear_held = -1
			GameState.set_flag(DRIVEN)
			_advance()
	elif what == "again1":
		_back_to_the_door()
	elif what.begins_with("seed"):
		seed_held = int(what.right(1))
		Audio.sfx("seed_pat", -12.0)
	elif what.begins_with("pot"):
		planted[int(what.right(1))] = seed_held
		seed_held = 0
		Audio.sfx("seed_pat", -4.0)
		_dress()
	elif what == "again2" or what == "again3":
		if what == "again2":
			planted = [0, 0, 0]
			seed_held = 0
		else:
			at = [-1, -1, -1, -1]
			gear_held = -1
		Audio.sfx("keeper_back", -8.0)
		_turn_back()
		_dress()
	elif what == "key":
		GameState.set_flag(GROWN)
		Audio.sfx("peg_lift", -4.0)
		Audio.at("gate_grind", (get_node("Gate") as Node3D).global_position, -8.0)
		create_tween().tween_property(get_node("Gate"), "position:y", -1.2, 1.6).set_trans(Tween.TRANS_SINE)
		_dress()
		_advance()
	elif what.begins_with("gear"):
		var g := int(what.right(1))
		if at[g] >= 0:
			at[g] = -1
			gear_held = -1
		else:
			gear_held = g
		Audio.sfx("gear_click", -10.0)
		_dress()
	elif what.begins_with("peg"):
		at[gear_held] = int(what.right(1))
		gear_held = -1
		Audio.sfx("gear_click", -4.0)
		_dress()

## The hand moves on a third.
func _advance() -> void:
	Audio.sfx("keeper_step", -4.0)
	create_tween().tween_property(get_node("Hand"), "rotation:y", -TAU / 3.0 * stages_done(), 1.8).set_trans(Tween.TRANS_SINE)

## Starting again, the Timekeeper turns the hand back a little, and it settles.
func _turn_back() -> void:
	var here := -TAU / 3.0 * stages_done()
	var t := create_tween()
	t.tween_property(get_node("Hand"), "rotation:y", here + 0.25, 0.3)
	t.tween_property(get_node("Hand"), "rotation:y", here, 0.6)

func _back_to_the_door() -> void:
	past = false
	show_time()
	_cell = Timekeeper.START
	Audio.sfx("keeper_back", -6.0)
	_turn_back()
	var player: Player = get_tree().get_first_node_in_group("player")
	player.global_position = to_global(Vector3(-0.5, 0.02, -0.9))
	player.velocity = Vector3.ZERO

## The floor is whole again, so nobody can be caught on the far side.
func _mend() -> void:
	for half in ["Past", "Present"]:
		var gaps := get_node_or_null(half + "/Gaps")
		if gaps:
			gaps.free()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var here := player_at()
	if not GameState.has_flag(CROSSED) and absf(here.x) < 2.0 and here.z < 0.0:
		var cell := cell_at(here)
		if cell != _cell:
			_cell = cell
			if cell == Timekeeper.GOAL:
				GameState.set_flag(CROSSED)
				_mend()
				_advance()
			elif cell != Timekeeper.START:
				Audio.sfx("plank_creak", -14.0)
	if not past and GameState.has_flag(DRIVEN):
		var turn := delta * 0.8
		(get_node("Drive") as Node3D).rotate_z(turn)
		(get_node("HandWheel") as Node3D).rotate_z(-turn * Timekeeper.DRIVE_R / Timekeeper.HANDS_R)
	if GameState.has_flag(DRIVEN) and not GameState.has_flag(SEEN) and not signing and not past and here.z < -8.0 and not GameState.ui_open:
		_reveal()
	if GameState.has_flag(SEEN) and not _leaving and here.x > 3.85 and absf(here.z + 15.5) < 0.8:
		_finish()

## The stand lights by itself; there are two of her; the grown one speaks; the page; and only then the door.
func _reveal() -> void:
	signing = true
	GameState.cutscene = true
	Narrative.clear()
	var player: Player = get_tree().get_first_node_in_group("player")
	player.velocity = Vector3.ZERO
	var from := player_at() - HER
	if Vector2(from.x, from.z).length() < 2.2:
		player.global_position = to_global(Vector3(2.2, 0.02, -11.2))
	var reveal: Node3D = get_node("Reveal")
	var glow: OmniLight3D = get_node("Reveal/Glow")
	glow.light_energy = 0.0
	reveal.visible = true
	Audio.sfx("keeper_hour", -2.0)
	create_tween().tween_property(glow, "light_energy", 2.2, 2.0)
	await _wait(1.4)
	await _look(player, to_global(HER + Vector3(0, 1.25, 0)), 1.6)
	GameState.cutscene = true
	await _wait(1.6)
	for i in 2:
		Audio.at("knock", to_global(HER + Vector3(0, 1.0, 0)), 4.0)
		for who in ["Child", "Woman"]:
			var arm: Node3D = get_node("Reveal/%s/Knock" % who)
			var t := create_tween()
			t.tween_property(arm, "rotation:x", -0.7, 0.15)
			t.tween_property(arm, "rotation:x", 0.0, 0.25)
		await _wait(0.7)
	await _wait(2.2)          # and wait
	var hood: Node3D = get_node("Reveal/Woman/Hood")
	var down := create_tween().set_parallel()
	down.tween_property(hood, "position", Vector3(0, 1.36, -0.16), 1.4).set_trans(Tween.TRANS_SINE)
	down.tween_property(hood, "rotation:x", -0.5, 1.4)
	await down.finished
	await _wait(0.5)
	create_tween().tween_property(get_node("Reveal/Child"), "scale", Vector3(0.01, 0.01, 0.01), 1.2).set_trans(Tween.TRANS_SINE)
	await _wait(1.6)
	_grown_up()
	await _say("grown_seven")
	await _wait(0.8)
	GameState.cutscene = false
	EventBus.open_document.emit(CLUE)
	Journal.add(CLUE)
	while GameState.ui_open:        # it has to be read and closed
		await get_tree().process_frame
	await _wait(0.6)
	await _say("eva_080_after")
	Audio.at("gate_grind", (get_node("ExitDoor") as Node3D).global_position, 0.0)
	create_tween().tween_property(get_node("ExitDoor"), "position:y", -2.4, 1.6).set_trans(Tween.TRANS_SINE)
	GameState.set_flag(SEEN)
	signing = false

## What is left after: the grown woman, with her hood down.
func _grown_up() -> void:
	(get_node("Reveal/Child") as Node3D).visible = false
	var hood: Node3D = get_node("Reveal/Woman/Hood")
	hood.position = Vector3(0, 1.36, -0.16)
	hood.rotation.x = -0.5

## A recording, heard out to the end.
func _say(line: String) -> void:
	Narrative.say(line)
	await _wait((load("res://assets/audio/voice/%s.ogg" % line) as AudioStream).get_length() + 0.3)

func _look(player: Player, point: Vector3, seconds: float) -> void:
	GameState.cutscene = true
	var d := point - player.camera.global_position
	var turn := create_tween().set_parallel()
	turn.tween_property(player, "rotation:y", player.rotation.y + angle_difference(player.rotation.y, atan2(-d.x, -d.z)), seconds).set_trans(Tween.TRANS_SINE)
	turn.tween_property(player, "pitch", atan2(d.y, Vector2(d.x, d.z).length()), seconds).set_trans(Tween.TRANS_SINE)
	await turn.finished
	GameState.cutscene = false

func _finish() -> void:
	_leaving = true
	GameState.set_flag(DONE)
	GameState.set_flag("door_081_open")
	if not Replay.active:      # a replay goes back by itself, with no card
		GameState.cutscene = true
		var player: Player = get_tree().get_first_node_in_group("player")
		player.velocity = Vector3.ZERO
		SaveManager.save_game(player)
		owner.finished.emit()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + CROSSED:
		return _floor_step(Timekeeper, cell_at(player_at()), cell_centre)
	if goal == "flag:" + GROWN:
		if Timekeeper.vines_stand(planted):
			return _tap("key", "Take the winding key.")
		var key := "vines%s%d" % [planted, seed_held]
		for i in 3:
			var want: int = Timekeeper.SEEDS[i]
			if planted[i] == want:
				continue
			if seed_held != want:
				return _tap("seed%d" % want, "Take the %s seed." % NAMES[want], key)
			return _tap("pot%d" % i, "Plant it in this pot.", key)
		return {}
	if goal == "flag:" + DRIVEN:
		var key := "gears%s%d" % [at, gear_held]
		for g in 4:
			var want: int = Timekeeper.ANSWER[g]
			if at[g] == want:
				continue
			if at[g] >= 0:
				return _tap("gear%d" % g, "Take this gear off.", key)
			var there := at.find(want)
			if there >= 0:
				return _tap("gear%d" % there, "Take this gear off.", key)
			if gear_held != g:
				return _tap("gear%d" % g, "Pick up the %s gear." % SIZES[g], key)
			return _tap("peg%d" % want, "Fit the gear here.", key)
		return _cross("core0")
	if goal == "flag:" + SEEN:
		if signing:
			return {"say": "Wait and watch.", "frames": 60}
		if past:
			return _cross("core0")
		return {"say": "Walk up to the clock face.", "at": to_global(Vector3(0.0, 0.05, -10.0)), "frames": 40}
	if goal == "flag:" + DONE or goal == "flag:door_081_open":
		return {"say": "Walk out through the open door.", "at": to_global(Vector3(4.1, 0.05, -15.5)), "frames": 60}
	return {}
