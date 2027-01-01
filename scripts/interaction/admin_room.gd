class_name AdminRoom
extends Node3D
## Door 060: the Administrator, on a board of big tiles over the dark. Walk round it and tap tiles to delete them until
## he has no way out. Three boards. Then the box that asks for his password.
## Children: Tile0..48 (RoomTaps, each with a Slab), Admin, Arrow, Out0..3, Undo, Again, UndoFar, AgainFar, UseMine (RoomTaps), Login,
## Lens, ExitPanel, Count, Which (Label3Ds) and Done0..2.

const STAGE_FLAGS := ["trap_stage_1", "trap_stage_2", "trap_stage_3"]
const SIGNED := "admin_signed"
const DONE := "world3_complete"
const CLUE := "evidence_administrator"
const CENTRE := Vector3(8.75, 0.6, -7.5)
const CELL := 0.44
const BOARD_REACH := 3.6       ## the far side of the board can be tapped from the near side
const WORD := "MARA7"

var puzzle := TileTrap.new()
var busy := false
var signing := false           ## the reveal is playing
var _reaching := false
var _blink := 0.0
var _leaving := false

func _ready() -> void:
	var done := 0
	while done < STAGE_FLAGS.size() and GameState.has_flag(STAGE_FLAGS[done]):
		done += 1
	puzzle.load_stage(mini(done, STAGE_FLAGS.size() - 1))
	if done == STAGE_FLAGS.size():
		_play_answer()
	if GameState.has_flag(SIGNED):
		(get_node("ExitPanel") as Node3D).position.y = 3.6
		(get_node("Lens") as Node3D).rotation.y = PI * 0.85
	(get_node("Login") as Node3D).visible = false
	(get_node("UseMine") as Node3D).visible = false
	_lay()

## The board as it was left, trapped.
func _play_answer() -> void:
	puzzle.reset()
	for spot in puzzle.stages[puzzle.stage].answer:
		puzzle.delete(int(spot[1]) * puzzle.size + int(spot[0]))

func all_stages_done() -> bool:
	return GameState.has_flag(STAGE_FLAGS[-1])

## The middle of a tile's top.
func square(cell: int) -> Vector3:
	var n := puzzle.size
	return CENTRE + Vector3(((n - 1) * 0.5 - cell / n) * CELL, 0, (cell % n - (n - 1) * 0.5) * CELL)

## Which way off the board a way out leads.
func _outward(cell: int) -> Vector3:
	var n := puzzle.size
	if cell / n == 0:
		return Vector3(1, 0, 0)
	if cell / n == n - 1:
		return Vector3(-1, 0, 0)
	return Vector3(0, 0, -1) if cell % n == 0 else Vector3(0, 0, 1)

func _tile(i: int) -> Node3D:
	return get_node("Tile%d" % i)

func _lay() -> void:
	var n := puzzle.size
	var out := 0
	for i in 49:
		var tile := _tile(i)
		var here := i < n * n and puzzle.there(i)
		tile.visible = here
		(tile.get_child(tile.get_child_count() - 1).get_child(0) as CollisionShape3D).disabled = not here
		if i >= n * n:
			continue
		tile.position = square(i)
		var slab: MeshInstance3D = tile.get_node("Slab")
		slab.position.y = -0.025
		slab.material_override = load("res://assets/materials/%s.tres" % ("prison_teal" if puzzle.is_exit(i) else "prison_tile"))
		if puzzle.is_exit(i):
			var door: Node3D = get_node("Out%d" % out)
			var way := _outward(i)
			door.position = square(i) + way * CELL * 0.52
			door.rotation.y = atan2(way.x, way.z)
			door.visible = true
			out += 1
	for k in range(out, 4):
		(get_node("Out%d" % k) as Node3D).visible = false
	(get_node("Admin") as Node3D).position = square(puzzle.at)
	_point()
	(get_node("Count") as Label3D).text = "Deleted %d    Fewest %d" % [puzzle.history.size(), puzzle.stages[puzzle.stage].answer.size()]
	(get_node("Which") as Label3D).text = "Stop him:  %d of 3" % (puzzle.stage + 1)
	for i in 3:
		get_node("Done%d" % i).material_override = load("res://assets/materials/prison_lamp_%s.tres" % ("on" if GameState.has_flag(STAGE_FLAGS[i]) else "off"))

## The arrow over his head: where he means to step. It floats, so it is never behind him.
func _point() -> void:
	var arrow: Node3D = get_node("Arrow")
	var next := puzzle.next_step()
	arrow.visible = next >= 0 and next != puzzle.at
	if arrow.visible:
		var way := (square(next) - square(puzzle.at)).normalized()
		arrow.position = square(puzzle.at) + Vector3.UP * 0.5 + way * 0.1
		arrow.rotation.y = atan2(-way.x, -way.z)

func prompt_for(what: String) -> String:
	if busy or signing:
		return ""
	if what == "sign":
		return "Use my password" if all_stages_done() and not GameState.has_flag(SIGNED) else ""
	if all_stages_done():
		return ""
	if what == "undo":
		return "Undo" if not puzzle.history.is_empty() else ""
	if what == "again":
		return "Start again" if not puzzle.history.is_empty() else ""
	return "Delete this tile" if puzzle.can_delete(int(what)) else ""

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "sign":
		_sign()
	elif what == "undo" or what == "again":
		if what == "undo":
			puzzle.undo()
		else:
			EventBus.puzzle_failed.emit()
			puzzle.reset()
		Audio.sfx("lock_release", -12.0)
		_lay()
	else:
		_delete(int(what))

func _delete(cell: int) -> void:
	busy = true
	var admin: Node3D = get_node("Admin")
	var from := puzzle.at
	var result := puzzle.delete(cell)
	var tile := _tile(cell)
	Audio.at("tile_drop", to_global(square(cell)), 0.0)
	(get_node("Arrow") as Node3D).visible = false
	var fall := create_tween()
	fall.tween_property(tile.get_node("Slab"), "position:y", -0.57, 0.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await fall.finished
	tile.visible = false
	if puzzle.at != from:
		Audio.at("soft_step", to_global(square(puzzle.at)), 0.0)
		var walk := create_tween()
		walk.tween_property(admin, "position", square(puzzle.at), 0.35).set_trans(Tween.TRANS_SINE)
		await walk.finished
	if result == "escaped":
		await _wait(0.7)
		Audio.at("soft_wrong", admin.global_position, -4.0)
		EventBus.puzzle_failed.emit()
		puzzle.reset()
		_lay()
	elif result == "trapped":
		_lay()
		Audio.at("lock_release", admin.global_position, 0.0)
		await _wait(1.6)
		var stage := puzzle.stage
		GameState.set_flag(STAGE_FLAGS[stage])
		if stage < STAGE_FLAGS.size() - 1:
			puzzle.load_stage(stage + 1)
		_lay()
	else:
		_lay()
	busy = false

func _physics_process(delta: float) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	var at := to_local(player.global_position)
	var inside := is_visible_in_tree() and at.x > 3.8 and at.x < 14.0 and absf(at.z + 7.5) < 4.5
	if inside != _reaching:
		_reaching = inside
		player.reach = BOARD_REACH if inside else Player.REACH
	if not inside:
		return
	# the cursor blinks until there is nowhere left for him to go
	_blink += delta
	(get_node("Admin/Cursor") as Node3D).visible = all_stages_done() or fmod(_blink, 1.1) < 0.7
	if all_stages_done() and not GameState.has_flag(SIGNED) and not signing and not (get_node("Login") as Node3D).visible:
		_ask(player)
	if GameState.has_flag(SIGNED) and not _leaving and at.x > 12.55 and absf(at.z + 10.3) < 0.9:
		_finish(player)

## The box stands up over the board on the player's side of it, and the player is turned to read it.
func _ask(player: Player) -> void:
	var flat := to_local(player.global_position) - CENTRE
	flat.y = 0
	var way := flat.normalized() if flat.length() > 0.3 else Vector3(-1, 0, 0)
	var box_at := Vector3(CENTRE.x, 1.55, CENTRE.z) + way * 0.9
	var login: Node3D = get_node("Login")
	var button: Node3D = get_node("UseMine")
	login.position = box_at
	login.rotation.y = atan2(way.x, way.z)
	button.position = box_at + way * 0.05 + Vector3(0, -0.24, 0)
	button.rotation.y = login.rotation.y
	login.visible = true
	button.visible = true
	Audio.at("power_down", login.global_position, -6.0)
	signing = true
	await _look(player, login.global_position, 1.1)
	signing = false

func _look(player: Player, point: Vector3, seconds: float) -> void:
	GameState.cutscene = true
	player.velocity = Vector3.ZERO
	var d := point - player.camera.global_position
	var turn := create_tween().set_parallel()
	turn.tween_property(player, "rotation:y", player.rotation.y + angle_difference(player.rotation.y, atan2(-d.x, -d.z)), seconds).set_trans(Tween.TRANS_SINE)
	turn.tween_property(player, "pitch", atan2(d.y, Vector2(d.x, d.z).length()), seconds).set_trans(Tween.TRANS_SINE)
	await turn.finished
	GameState.cutscene = false

func _sign() -> void:
	signing = true
	GameState.cutscene = true
	var player: Player = get_tree().get_first_node_in_group("player")
	var button: Node3D = get_node("UseMine")
	button.visible = false
	var typed: Label3D = get_node("Login/Typed")
	for letter in WORD:
		typed.text += letter
		Audio.at("key_type", typed.global_position, 0.0)
		await _wait(0.45)
	await _wait(0.7)
	(get_node("Login/Ask") as Label3D).text = "Welcome back,\nAdministrator."
	typed.visible = false
	Audio.at("lock_release", typed.global_position, 0.0)
	await _wait(2.2)
	# outside the window, the lens turns away
	var lens: Node3D = get_node("Lens")
	await _look(player, lens.global_position, 1.4)
	GameState.cutscene = true
	Audio.at("power_down", lens.global_position, 0.0)
	var away := create_tween()
	away.tween_property(lens, "rotation:y", PI * 0.85, 2.6).set_trans(Tween.TRANS_SINE)
	await away.finished
	await _wait(1.0)
	GameState.cutscene = false
	EventBus.open_document.emit(CLUE)
	Journal.add(CLUE)
	while GameState.ui_open:        # it has to be read and closed
		await get_tree().process_frame
	(get_node("Login") as Node3D).visible = false
	await _wait(0.6)
	# both are heard out before the door opens, so neither can be walked away from
	for line in ["admin_stop", "eva_060_after"]:
		Narrative.say(line)
	var long: float = 0.0
	for line in ["admin_stop", "eva_060_after"]:
		long += (load("res://assets/audio/voice/%s.ogg" % line) as AudioStream).get_length() + 0.3
	await _wait(long)
	Audio.at("lock_release", (get_node("ExitPanel") as Node3D).global_position, 4.0)
	create_tween().tween_property(get_node("ExitPanel"), "position:y", 3.6, 1.4).set_trans(Tween.TRANS_SINE)
	GameState.set_flag(SIGNED)
	signing = false

func _finish(player: Player) -> void:
	_leaving = true
	GameState.set_flag(DONE)
	GameState.set_flag("door_061_open")
	if not Replay.active:      # a replay goes back by itself, with no card
		GameState.cutscene = true
		player.velocity = Vector3.ZERO
		SaveManager.save_game(player)
		owner.finished.emit()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if not goal.trim_prefix("flag:") in STAGE_FLAGS + [SIGNED, DONE, "door_061_open"]:
		return {}
	if goal == "flag:" + DONE or goal == "flag:door_061_open":
		if not GameState.has_flag(SIGNED):
			return {}
		return {"say": "Walk out through the open door.", "at": to_global(Vector3(12.8, 0.05, -10.3)), "frames": 60}
	if busy or signing:
		return {"say": "Wait a moment.", "frames": 40}
	if goal == "flag:" + SIGNED:
		if (get_node("UseMine") as Node3D).visible:
			return {"say": "Press Use my password.", "at": get_node("UseMine")}
		return {"say": "Walk up to the board.", "at": to_global(Vector3(CENTRE.x - 2.0, 0.05, CENTRE.z)), "frames": 40}
	var answer: Array = puzzle.stages[puzzle.stage].answer.map(func(c): return int(c[1]) * puzzle.size + int(c[0]))
	var key := "admin%d%d%d" % [puzzle.stage, puzzle.present, puzzle.at]
	for i in puzzle.history.size():
		var after: int = puzzle.history[i + 1][0] if i + 1 < puzzle.history.size() else puzzle.present
		if i >= answer.size() or puzzle.history[i][0] & ~after != 1 << answer[i]:
			return {"say": "Undo.", "at": StepHelp.tap_of(self, "undo"), "key": key}
	if puzzle.history.size() >= answer.size():
		return {"say": "Undo.", "at": StepHelp.tap_of(self, "undo"), "key": key}
	return {"say": "Delete this tile.", "at": StepHelp.tap_of(self, str(answer[puzzle.history.size()])), "key": key}
