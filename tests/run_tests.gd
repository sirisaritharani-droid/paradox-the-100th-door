extends Node
## Rule tests and a complete playthrough. Run:  godot --headless res://tests/run_tests.tscn
## The playthrough walks with the real movement keys and only uses what is under the crosshair,
## so it fails if a wall, a prop or a missing condition would stop a real player.

const RUN_LIMIT := 1800.0   # seconds for the whole run (the full playthrough takes about 215 s with ten doors)
const WAIT_LIMIT := 20.0   # seconds for any single wait
var _step := "starting"    # the last thing the test said it was doing
var _started := 0
var _done := false
var _dog := Thread.new()
var _failed := 0
var _passed := 0
var game: Node
var player: Player

func _timeout(what: String) -> void:
	printerr("TIMEOUT  stuck at: ", _step, "  (", what, ")")
	get_tree().quit(1)
	OS.kill(OS.get_process_id())

func _watchdog() -> void:
	# Backstop on its own thread, in case the main loop itself is stuck.
	var waited := 0
	while waited < int(RUN_LIMIT * 1000.0):
		if _done:
			return
		OS.delay_msec(100)
		waited += 100
	printerr("TIMEOUT  whole run passed %d s, stuck at: %s" % [int(RUN_LIMIT), _step])
	OS.kill(OS.get_process_id())

func _tick(what: String, since: int) -> bool:
	## true if this wait has run out of time (and quits with an error)
	if Time.get_ticks_msec() - since > WAIT_LIMIT * 1000.0 or Time.get_ticks_msec() - _started > RUN_LIMIT * 1000.0:
		_timeout(what)
		return true
	return false

func check(ok: bool, what: String) -> void:
	_step = "after check: " + what
	if ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL  ", what)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.slot = 99      # never touch a real save
	DirAccess.remove_absolute(SaveManager.path())   # a killed run can leave slot 99 behind
	_started = Time.get_ticks_msec()
	_dog.start(_watchdog)
	if _only() == 99:
		await _test_replay()
		DirAccess.remove_absolute(SaveManager.path())
		_done = true
		_dog.wait_to_finish()
		print("%d passed, %d failed" % [_passed, _failed])
		get_tree().quit(1 if _failed else 0)
		return
	if _only() > 0:
		await _quick(_only())
		DirAccess.remove_absolute(SaveManager.path())
		_done = true
		_dog.wait_to_finish()
		print("%d passed, %d failed" % [_passed, _failed])
		get_tree().quit(1 if _failed else 0)
		return
	_test_network()
	_test_load()
	_test_jugs()
	_test_shadow()
	_test_rhythm()
	_test_deduction()
	_test_party()
	_test_layout()
	_test_pairs()
	_test_tilt()
	_test_orrery()
	_test_mirror()
	_test_route()
	_test_data()
	_test_save()
	await _test_keys()
	await _playthrough()
	_test_replay_order()
	await _test_replay()
	DirAccess.remove_absolute(SaveManager.path())
	_done = true
	_dog.wait_to_finish()
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed else 0)

# --- rules ---------------------------------------------------------------------
func _test_network() -> void:
	for s in 60:
		var p := NetworkPuzzle.new(6, 5, s)
		check(not p.solved(), "network %d starts unsolved" % s)
		p.tiles = p.answer.duplicate()
		check(p.solved(), "network %d has a solution" % s)
	var q := NetworkPuzzle.new()
	var before := q.tiles.duplicate()
	for i in 4:
		q.turn(Vector2i(2, 2))
	check(q.tiles == before, "four turns bring a tile back")

## The shortest list of moves, found by a search of its own, so the test does not trust par().
func _jugs_path() -> Array:
	var frontier: Array = [[[0, 0], []]]
	var seen := {[0, 0]: true}
	while not frontier.is_empty():
		var item: Array = frontier.pop_front()
		if JugsPuzzle.TARGET in item[0]:
			return item[1]
		for m in JugsPuzzle.MOVES:
			var n := JugsPuzzle.step(item[0], m)
			if not seen.has(n):
				seen[n] = true
				frontier.append([n, item[1] + [m]])
	return []

func _test_jugs() -> void:
	var p := JugsPuzzle.new()
	check(not p.solved() and p.level == [0, 0], "buckets start empty")
	check(JugsPuzzle.par() == 8, "the fewest moves to the exact amount is eight")
	check(not p.apply("empty_0") and p.moves == 0, "emptying an empty bucket is not a move")
	p.apply("fill_1")
	p.apply("pour_1")
	check(p.level == [4, 0], "pouring moves everything that fits")
	p.apply("fill_1")
	p.apply("pour_1")
	check(p.level == [7, 1], "pouring stops when the other bucket is full")
	check(not p.apply("pour_1") or p.level != [7, 1], "pouring into a full bucket changes nothing")
	var q := JugsPuzzle.new()
	for m in _jugs_path():
		q.apply(m)
	check(q.solved() and q.moves == JugsPuzzle.par(), "playing the shortest path solves it in par moves")
	check(not q.apply("fill_0"), "no moves once solved")
	check(Journal.catalog.has("label_bucket_7") and Journal.catalog.has("label_bucket_4") and Journal.catalog.has("tide_marker"), "bucket and marker clues exist")

func _test_shadow() -> void:
	var p := ShadowPuzzle.new()
	var n := ShadowPuzzle.lamp_spots()
	check(not p.solved() and p.match_percent() < 100, "the shadow rabbit starts unsolved")
	check(p.rolls.all(func(r): return r != 0), "every cut-out starts turned the wrong way")
	# every lamp spot with every combination of turns: exactly one is the rabbit
	var winners := []
	for ui in n.x:
		for di in n.y:
			for a in ShadowPuzzle.steps():
				for b in ShadowPuzzle.steps():
					for c in ShadowPuzzle.steps():
						var q := ShadowPuzzle.new()
						q.lamp = Vector2i(ui, di)
						q.rolls = [a, b, c]
						if q.solved():
							winners.append([ui, di, a, b, c])
	check(winners == [[3, 1, 0, 0, 0]], "only one lamp spot and one set of turns makes the rabbit, found %s" % [winners])
	p.set_solution()
	check(p.solved() and p.match_percent() == 100, "the right pose is solved and reads 100")
	for i in ShadowPuzzle.piece_count():
		check(p.shadow_center(i).distance_to(ShadowPuzzle.target_center(i)) < 0.001, "at the right spot each shadow lands on its place")
		var box := Rect2(p.shadow_polygon(i)[0], Vector2.ZERO)
		for pt in p.shadow_polygon(i):
			box = box.expand(pt)
		check(absf(box.get_center().x - ShadowPuzzle.target_center(i).x) < 0.2, "the shadow of piece %d is around its place" % i)
		check(Geometry2D.triangulate_polygon(ShadowPuzzle.piece_outline(i)).size() > 0, "cut-out %d has a clean outline" % i)
	var near := ShadowPuzzle.new()
	near.set_solution()
	near.turn(1)
	check(not near.solved() and near.match_percent() < 100, "one cut-out turned a step wrong is not solved")
	near.turn(1, -1)
	check(near.solved(), "turning back puts it right again")
	near.lamp = Vector2i(2, 1)
	check(not near.solved() and near.match_percent() > 50, "a lamp one mark away is near, but not solved")
	var moved := ShadowPuzzle.new()
	var moves_before := moved.moves
	check(not moved.move_lamp(moved.lamp) and not moved.move_lamp(Vector2i(-1, 0)) and not moved.move_lamp(Vector2i(0, n.y)), "the lamp cannot go off the marks or stay put")
	check(moved.moves == moves_before and moved.move_lamp(Vector2i(1, 2)), "a real lamp move counts")
	check(Journal.catalog.has("evidence_rabbit"), "the rabbit drawing exists")

func _test_rhythm() -> void:
	check(RhythmPuzzle.rounds() == 4, "the study door has four rounds")
	for r in RhythmPuzzle.rounds():
		check(RhythmPuzzle.knock_count(r) == r + 2, "round %d has one more knock than the last" % (r + 1))
	var p := RhythmPuzzle.new()
	check(not p.done() and p.round == 0, "the rhythm starts at round one")
	check(p.submit(RhythmPuzzle.times(0).map(func(t): return t + 50.0)) and p.round == 1, "the exact pattern is accepted, whatever the clock says")
	var near := RhythmPuzzle.times(1)
	near[1] += 0.05
	near[2] -= 0.12
	check(RhythmPuzzle.matches(1, near), "a small slip in the timing is forgiven")
	check(not RhythmPuzzle.matches(1, [0.0, 0.3, 0.6]), "all quick knocks are not 'two quick, one slow'")
	check(not RhythmPuzzle.matches(1, [0.0, 0.9, 1.8]), "all slow knocks are not 'two quick, one slow'")
	check(not RhythmPuzzle.matches(1, [0.0, 0.3]), "too few knocks fail")
	check(not RhythmPuzzle.matches(1, [0.0, 0.3, 1.2, 1.5]), "too many knocks fail")
	check(not p.submit([0.0, 5.0, 6.0]) and p.round == 1 and p.misses == 1, "a wrong pattern counts a miss and stays on the round")
	for r in range(1, 4):
		p.submit(RhythmPuzzle.times(r))
	check(p.done() and not p.submit([0.0, 0.3]), "four right rounds finish it")
	check(RhythmPuzzle.gaps(0) != [0.9] and RhythmPuzzle.times(1).size() != 4, "the pattern is not three even knocks")

func _test_deduction() -> void:
	check(DeductionPuzzle.places().size() == 6 and DeductionPuzzle.statements().size() == 5, "six places and five notes")
	check(DeductionPuzzle.candidates() == ["piano"], "all five notes leave exactly one place, found %s" % [DeductionPuzzle.candidates()])
	check(DeductionPuzzle.answer() == "piano", "the answer is worked out from the notes")
	var without := DeductionPuzzle.statements().map(func(s): return s.id).filter(func(id): return id != DeductionPuzzle.data().hidden)
	check(DeductionPuzzle.candidates(without).size() == 2, "without the shut-away note two places are left")
	for s in DeductionPuzzle.statements():
		var others := DeductionPuzzle.statements().map(func(t): return t.id).filter(func(id): return id != s.id)
		check(DeductionPuzzle.candidates(others).size() >= 1 and DeductionPuzzle.candidates(others).has("piano"), "the answer survives without " + s.id)
	var d := DeductionPuzzle.new()
	check(not d.guess("cupboard") and d.guess("piano") and d.guesses == 2, "only the worked-out place is accepted")
	d.toggle("bath")
	check(d.crossed["bath"], "a place can be crossed off")
	d.toggle("bath")
	check(not d.crossed["bath"], "and crossed back in")

func _test_party() -> void:
	var seen := {}
	for ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
		seen[str(MaraScript.path(ch)) + str(MaraScript.dot(ch))] = true
	check(seen.size() == 26, "every letter of Mara's alphabet has its own shape")
	check(MaraScript.mesh("HAPPY BIRTHDAY", 0.3, 0.04).get_surface_count() == 1, "a sign of her letters makes one mesh")
	var ids := PresentHunt.ids()
	for id in ids:
		GameState.flags.erase(PresentHunt.flag_for(id))
	check(ids.size() == 3 and PresentHunt.left() == 3 and not PresentHunt.solved(), "three presents are hidden and none is found at the start")
	check(PresentHunt.message() == "FOR THE PERSON WHO ALWAYS COMES BACK", "the three slips read as the card's message")
	GameState.set_flag(PresentHunt.flag_for(ids[0]))
	check(PresentHunt.is_found(ids[0]) and PresentHunt.left() == 2 and not PresentHunt.solved(), "one found leaves two")
	for id in ids:
		GameState.set_flag(PresentHunt.flag_for(id))
	check(PresentHunt.solved() and PresentHunt.found_count() == 3, "all three found solves it")
	for id in ids:
		GameState.flags.erase(PresentHunt.flag_for(id))

func _test_layout() -> void:
	check(LayoutPuzzle.pieces().size() == 6 and LayoutPuzzle.columns() * LayoutPuzzle.rows() == 12, "six pieces in a house of twelve cells")
	check(LayoutPuzzle.twin(LayoutPuzzle.twin(Vector2i(1, 2))) == Vector2i(1, 2), "turning the house round twice puts everything back")
	check(Journal.catalog["floor_plan"].text.contains(LayoutPuzzle.plan_text()), "the plan on the wall shows the target layout")
	var p := LayoutPuzzle.new()
	check(not p.solved() and p.standing() == 2, "at the start only the two glued pieces stand where the plan says")
	check(not p.place("wardrobe", Vector2i(2, 0)) and p.cells["wardrobe"] == Vector2i(0, 2), "a glued piece cannot move")
	check(not p.place("lamp", Vector2i(0, 2)), "a cell that is taken is refused")
	check(not p.place("lamp", Vector2i(4, 0)), "a cell outside the house is refused")
	check(p.place("lamp", Vector2i(0, 0)) and p.moves == 1, "a free cell takes the piece")
	for step in [["bed", Vector2i(3, 2)], ["table", Vector2i(2, 1)], ["chair", Vector2i(1, 1)]]:
		check(not p.solved(), "not solved before the last piece")
		p.place(step[0], step[1])
	check(p.solved() and p.standing() == 6, "four moves round the glued pieces solve it")
	var tries := 0
	for id in LayoutPuzzle.pieces():
		var q := LayoutPuzzle.new()
		q.cells[id] = LayoutPuzzle.twin(LayoutPuzzle.target(id))
		tries += 1 if q.real_cell(id) == LayoutPuzzle.target(id) else 0
	check(tries == 6, "each piece's twin stands on its plan cell when the piece is turned round")

## While building a door: godot --headless res://tests/run_tests.tscn -- only=14 runs only that door, from the flags that lead to it.
func _only() -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			return int(a.get_slice("=", 1))
	return 0

func _quick(n: int) -> void:
	var shots = load("res://tests/shots.gd")
	var base: String = {14: shots.DOOR_14, 15: shots.DOOR_15, 16: shots.DOOR_16, 17: shots.DOOR_17, 18: shots.DOOR_18, 19: shots.DOOR_19, 20: shots.DOOR_20}[n]
	match n:
		14:
			_test_tilt()
		15:
			_test_orrery()
		17:
			_test_mirror()
		18:
			_test_tuning()
		20:
			_test_route()
	_test_data()
	for f in base.split(",", false):
		GameState.flags[f] = true
	for level in LevelManager.levels:      # every door before this one is done
		if level.id >= n:
			break
		for part in level.complete.split(","):
			if part.begins_with("flag:"):
				GameState.flags[part.trim_prefix("flag:")] = true
			elif part.begins_with("item:"):
				Inventory.items.append(part.trim_prefix("item:"))
		for o in level.objectives:      # what each door asked the player to pick up (the visitor badge is needed again in Door 020)
			for part in o.done.split(","):
				if part.begins_with("item:") and not Inventory.items.has(part.trim_prefix("item:")):
					Inventory.items.append(part.trim_prefix("item:"))
	await _start()
	var ended := [false]
	game.world.finished.disconnect(game._ending)
	game.world.finished.connect(func(): ended[0] = true)
	player.global_position = Vector3(0.0, 0.02, {14: -51.2, 15: -57.4, 16: -57.4, 17: -63.6, 18: -63.6, 19: -69.8, 20: -69.8}[n])
	await _frames(5)
	match n:
		14:
			await _door_014(ended)
		15:
			await _door_015(ended)
		16:
			await _door_016(ended)
		17:
			await _door_017(ended)
		18:
			await _door_018(ended)
		19:
			await _door_019(ended)
		20:
			await _door_020(ended)
	Narrative.clear()
	game.free()

func _test_tilt() -> void:
	check(TiltPuzzle.size() == 6, "the marble board is six by six")
	check(TiltPuzzle.par() == 5, "the shortest way home takes five tips")
	check(TiltPuzzle.shortest_answers() == 1, "and there is only one way to do it in five")
	check(not TiltPuzzle.has_peg(TiltPuzzle.start()) and not TiltPuzzle.has_peg(TiltPuzzle.hole()), "the marble does not start on a peg or in the hole")
	var p := TiltPuzzle.new()
	check(not p.solved() and p.marble == TiltPuzzle.start(), "the marble starts at the start")
	check(TiltPuzzle.roll(TiltPuzzle.start(), "left").path.back() == Vector2i(5, 1), "a peg stops the marble in the square before it")
	check(TiltPuzzle.roll(TiltPuzzle.start(), "sideways").path.is_empty(), "an unknown way does nothing")
	check(p.tip("down").path.is_empty() and p.tips == 0, "tipping towards the edge it is against changes nothing")
	check(p.tip("right").path.size() == 1 and p.tips == 1, "the marble rolls to the edge")
	p.reset()
	check(p.marble == TiltPuzzle.start() and p.tips == 0, "reset puts it back")
	for d in TiltPuzzle.data().answer:
		check(not p.solved(), "not home before the last tip")
		p.tip(d)
	check(p.solved() and p.tips == 5, "the known five tips take it home")
	check(p.tip("up").path.is_empty(), "once it is home, tipping does nothing")

func _door_014(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -51.2]])
	check(LevelManager.current_objective().text == "Open Door 014", "the objective moves on to Door 014")
	await use(Vector3(1.7, 1.0, -51.2), "door 014")
	await _frames(130)
	check(flag.call("door_014_entered"), "Door 014 opens")
	await walk([[2.6, -51.2], [3.6, -51.2]])
	check(LevelManager.current_objective().text == "Get the marble home", "the objective is to get the marble home")
	var room: TiltRoom = game.world.find_child("TiltRoom", true, false)
	var pad := func(k: String) -> Vector3: return game.world.find_child("Pad_" + k, true, false).global_position + Vector3(0, 0.03, 0)
	var press := func(k: String) -> void:
		await use(pad.call(k), "Tip the board" if k != "reset" else "Put the marble back")
		await _until(func(): return not room.busy, 4.0)
	await press.call("down")
	check(room.puzzle.marble == TiltPuzzle.start() and room.puzzle.tips == 0, "tipping against the edge changes nothing")
	await press.call("left")
	await press.call("up")
	check(room.puzzle.tips == 2 and room.puzzle.marble != TiltPuzzle.start(), "the marble rolls where the board tips")
	var marble_at: Vector3 = room.marble.position
	await press.call("reset")
	check(room.puzzle.marble == TiltPuzzle.start() and room.puzzle.tips == 0, "the reset pad puts the marble back")
	await _frames(30)
	check(room.marble.position.distance_to(TiltRoom.cell_pos(TiltPuzzle.start()) + Vector3(0, TiltRoom.R, 0)) < 0.01 and room.marble.position != marble_at, "and it rolls back on the real board")
	player.look_toward(room.global_position + Vector3(-0.753, -0.24, 0.85))
	await _frames(3)
	check(player.focus is TiltCarving and player.focus.prompt_text() == "", "the carving cannot be read until the marble is home")
	var evidence_before := Journal.evidence_count()
	for d in TiltPuzzle.data().answer:
		await press.call(d)
	check(await _until(func(): return flag.call("marble_home"), 4.0), "five tips and the marble is home")
	check(room.puzzle.tips == 5 and not room.marble.visible, "it dropped into the hole")
	await use(room.global_position + Vector3(-0.753, -0.24, 0.85), "Read the carving underneath")
	check("evidence_marble" in Journal.found and Journal.evidence_count() == evidence_before + 1, "the carving is evidence")
	game.document_view.close()
	check(await _until(func(): return flag.call("door_015_open"), 8.0), "the drawer slides out and Door 015 opens")
	check(room.drawer.position.x < -1.0, "the drawer is open")
	var gift: Node3D = room.drawer.get_node("Marble")
	await use(gift.global_position + Vector3(0, 0.02, 0), "Take the marble")
	check(Inventory.has("yellow_marble"), "the yellow marble is taken")
	var wall_panel: Node3D = game.world.find_child("WorkshopPanel", true, false)
	check(await _until(func(): return flag.call("door_015_open") and wall_panel.position.y < -2.0, 8.0), "the pale wall at the end of the workshop gives way")
	await walk([[4.2, -53.0], [6.8, -53.0], [6.8, -51.2], [8.4, -51.2]])
	check(not ended[0], "the light past the workshop is no longer the way out")
	await walk([[6.8, -51.2], [6.8, -53.0], [4.2, -53.0], [2.6, -51.2], [0.0, -51.2]])

func _test_orrery() -> void:
	check(OrreryPuzzle.positions() == 6 and OrreryPuzzle.crank_count() == 3, "three cranks, six positions on each ring")
	check(OrreryPuzzle.rings_of(0) == [0, 1] and OrreryPuzzle.rings_of(1) == [1, 2] and OrreryPuzzle.rings_of(2) == [2, 0], "each crank turns the two rings on its plate")
	var p := OrreryPuzzle.new()
	check(not p.solved() and p.pos == OrreryPuzzle.start(), "the planets start out of line")
	var from: Array = p.pos.duplicate()
	check(p.turn(0) and p.pos == [from[0] + 1, from[1] + 1, from[2]], "crank 0 moves the inner and middle rings one step and leaves the outer")
	p.reset()
	p.turn(1)
	check(p.pos == [from[0], from[1] + 1, from[2] + 1], "crank 1 moves the middle and outer rings")
	p.reset()
	p.turn(2)
	check(p.pos == [from[0] + 1, from[1], from[2] + 1], "crank 2 moves the outer and inner rings")
	p.reset()
	for i in OrreryPuzzle.positions():
		p.turn(0)
	check(p.pos == OrreryPuzzle.start() or p.solved(), "turning on and on carries round to where it began")
	check(not p.turn(3) and not p.turn(-1), "there are only three cranks")
	var par := OrreryPuzzle.par()
	check(par >= 4 and par <= 6, "the shortest answer takes four to six turns (it takes %d)" % par)
	var shorter := false          # a search of its own, to check par(): every row of turns shorter than par
	var rows: Array = [[]]
	for length in par - 1:
		var next: Array = []
		for row in rows:
			for c in 3:
				var q := OrreryPuzzle.new()
				for turn_ in row:
					q.turn(turn_)
				q.turn(c)
				if q.solved():
					shorter = true
				next.append(row + [c])
		rows = next
	check(not shorter or par == 0, "no shorter row of turns lines them up")
	p.reset()
	for c in OrreryPuzzle.data().answer:
		check(not p.solved(), "not in a row before the last turn")
		p.turn(c)
	check(p.solved() and p.turns == par, "the known row of turns puts all three on the star")
	check(not p.turn(0), "once they are in a row, turning does nothing")

func _door_015(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -57.4]])
	check(LevelManager.current_objective().text == "Open Door 015", "the objective moves on to Door 015")
	await use(Vector3(-1.7, 1.0, -57.4), "door 015")
	await _frames(130)
	check(flag.call("door_015_entered"), "Door 015 opens")
	await walk([[-2.6, -57.4], [-2.9, -57.4]])
	check(LevelManager.current_objective().text == "Put the planets in a row", "the objective is to put the planets in a row")
	var room: OrreryRoom = game.world.find_child("OrreryRoom", true, false)
	var turn := func(c: int) -> void:
		await use(room.crank(c).global_position + Vector3(0, 0.08, 0), "Turn the crank")
		await _until(func(): return not room.busy, 3.0)
	check(room.puzzle.pos == OrreryPuzzle.start(), "the planets start out of line")
	player.look_toward(room.global_position + room.drawer.position)
	await _frames(3)
	await turn.call(0)
	check(room.puzzle.pos == OrreryPuzzle.step(OrreryPuzzle.start(), 0), "turning a crank moves two rings")
	check(is_equal_approx(room.ring(0).rotation.y, room.puzzle.pos[0] * TAU / 6.0) and is_equal_approx(room.ring(2).rotation.y, room.puzzle.pos[2] * TAU / 6.0), "and the rings on the desk have turned the same way")
	var evidence_before := Journal.evidence_count()
	for c in [0, 1, 2, 2]:
		await turn.call(c)
	check(await _until(func(): return flag.call("orrery_aligned"), 3.0), "all three on the star")
	check(room.puzzle.turns == OrreryPuzzle.par(), "in the fewest turns there are")
	for i in 3:
		check(absf(fposmod(room.ring(i).rotation.y + 0.01, TAU) - 0.01) < 0.02, "ring %d stands at the star" % i)
	check(await _until(func(): return flag.call("door_016_open"), 8.0), "the drawer clicks open and Door 016 opens")
	check(room.drawer.position.x > 0.9, "the drawer is open")
	await use(room.drawer.get_node("Card").global_position, "Look at the director's card")
	check("evidence_id_card" in Journal.found and Journal.evidence_count() == evidence_before + 1, "the director's card is evidence")
	game.document_view.close()
	var wall_panel: Node3D = game.world.find_child("OrreryPanel", true, false)
	check(await _until(func(): return wall_panel.position.y < -2.0, 8.0), "the pale wall beside the drawing gives way")
	await walk([[-3.0, -55.8], [-6.6, -55.8], [-6.6, -57.4], [-8.4, -57.4]])
	check(not ended[0], "the light past the drawing is no longer the way out")
	await walk([[-6.6, -57.4], [-6.6, -58.9], [-3.0, -58.9], [-3.0, -57.4], [0.0, -57.4]])      # round the north side of the desk, clear of the open door

func _door_016(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -57.4]])
	check(LevelManager.current_objective().text == "Open Door 016", "the objective moves on to Door 016")
	await use(Vector3(1.7, 1.0, -57.4), "door 016")
	await _frames(130)
	check(flag.call("door_016_entered"), "Door 016 opens")
	await walk([[2.6, -57.4], [3.9, -57.4]])
	check(LevelManager.current_objective().text == "Kneel at the handprints", "the objective is to kneel at the handprints")
	var room: ConcreteRoom = game.world.find_child("ConcreteRoom", true, false)
	check(room.draught == 1.0 and not GameState.has_flag("hand_matched"), "the sheets move in the draught")
	await use(room.get_node("SmallPrint").global_position + Vector3(0, 0.02, 0), "Look at the small print")
	await use(room.get_node("Patch").global_position + Vector3(0, 0.02, 0), "Look at the square of newer concrete")
	await walk([[6.0, -58.4]])
	await use(Vector3(7.25, 1.3, -59.25), "Look at the shape under the sheet")
	await walk([[3.9, -57.4]])
	var evidence_before := Journal.evidence_count()
	await use(room.large.global_position + Vector3(0, 0.02, 0), "Kneel and lay your hand in the large print")
	check(GameState.cutscene and player.eye_override >= 0.0, "kneeling at the print")
	check(await _until(func(): return flag.call("hand_matched"), 8.0), "the hand fits")
	check(await _until(func(): return room.draught < 0.05, 5.0), "the draught stops and the sheets fall still")
	check(await _until(func(): return not GameState.cutscene and player.eye_override < 0.0, 6.0), "the player stands up again")
	check(await _until(func(): return game.document_view.visible, 3.0), "the handprints are written up")
	check("evidence_handprints" in Journal.found and Journal.evidence_count() == evidence_before + 1, "the handprints are evidence")
	game.document_view.close()
	check(await _until(func(): return flag.call("door_017_open"), 8.0), "the way on opens")
	var wall_panel: Node3D = game.world.find_child("WingPanel", true, false)
	check(await _until(func(): return wall_panel.position.y < -2.0, 8.0), "the pale wall at the end of the wing gives way")
	await walk([[4.6, -55.9], [6.6, -55.9], [6.8, -57.4], [8.4, -57.4]])
	check(not ended[0], "the light past the wing is no longer the way out")
	await walk([[6.8, -57.4], [6.6, -55.9], [4.6, -55.9], [3.6, -57.4], [0.0, -57.4]])

func _test_mirror() -> void:
	var w := MirrorWatch.new()
	for i in 120:
		check(not w.update(false, 0.05), "it does not move if the player never looked")
	check(w.step == 0, "so it stays where it was")
	for round in MirrorWatch.MAX:
		for i in 20:
			check(not w.update(true, 0.05), "it never moves while it is looked at")
		check(w.step == round, "it has not moved in view")
		var stepped := false
		for i in 20:
			stepped = w.update(false, 0.05) or stepped
		check(stepped and w.step == round + 1, "it steps once the player has looked away (step %d)" % (round + 1))
	for i in 20:
		w.update(true, 0.05)
	for i in 40:
		check(not w.update(false, 0.05), "it takes no fourth step")
	check(w.step == MirrorWatch.MAX, "three steps and no more")
	var quick := MirrorWatch.new()
	quick.update(true, 0.1)
	for i in 20:
		quick.update(false, 0.05)
	check(quick.step == 0, "a glance that is too short does not count")

func _door_017(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -63.6]])
	check(LevelManager.current_objective().text == "Open Door 017", "the objective moves on to Door 017")
	await use(Vector3(-1.7, 1.0, -63.6), "door 017")
	await _frames(130)
	check(flag.call("door_017_entered"), "Door 017 opens")
	await walk([[-2.6, -63.6], [-3.4, -63.6]])
	check(LevelManager.current_objective().text == "Cover the mirror", "the objective is to cover the mirror")
	var room: WardRoom = game.world.find_child("WardRoom", true, false)
	var mirror_at: Vector3 = room.mirror.global_position
	check(game.world.environment.ambient_light_energy < 0.4, "the ward is dark")
	for k in WardRoom.THOUGHTS.size() - 1:
		player.look_toward(mirror_at)
		check(await _until(func(): return room.looking_at_mirror(), 1.0), "the mirror is in view")
		await _frames(60)
		check(room.watch.step == k, "while it is looked at, the reflection stays where it is (step %d)" % k)
		player.look_toward(Vector3(-1.7, 1.3, -63.6))
		check(await _until(func(): return room.watch.step == k + 1, 3.0), "looking away, it comes a step nearer")
		check(is_equal_approx(room.figure.scale.x, WardRoom.SCALES[k + 1]) or await _until(func(): return is_equal_approx(room.figure.scale.x, WardRoom.SCALES[k + 1]), 1.0), "and it looks bigger in the glass")
	player.look_toward(mirror_at)
	await _frames(60)
	player.look_toward(Vector3(-1.7, 1.3, -63.6))
	await _frames(60)
	check(room.watch.step == WardRoom.THOUGHTS.size() - 1, "it comes no nearer than the glass")
	check(not flag.call("mirror_covered"), "nothing has been covered yet")
	await walk([[-5.6, -63.6]])
	player.look_toward(mirror_at)
	await _frames(3)
	check(player.focus is WardMirror and player.focus.prompt_text() == "Look in the mirror", "without the coat the mirror can only be looked at")
	await walk([[-4.0, -63.9]])
	var coat_at: Vector3 = game.world.find_child("WardChair", true, false).get_node("Coat").global_position + Vector3(0, 0.4, 0)
	await use(coat_at, "Take the white coat")
	check(Inventory.has("lab_coat"), "the white coat is taken")
	await walk([[-5.8, -63.6]])
	await use(mirror_at, "Hang the coat over the mirror")
	check(flag.call("mirror_covered") and not Inventory.has("lab_coat"), "the coat hangs over the glass, and is used up")
	check(room.cover_coat.visible and not room.figure.visible, "the reflection is gone")
	check(await _until(func(): return room.night_light.light_energy > 0.5, 4.0), "the night light comes on")
	check(await _until(func(): return flag.call("door_018_open"), 8.0), "the quiet comes and Door 018 opens")
	var evidence_before := Journal.evidence_count()
	await walk([[-4.4, -64.0]])
	await use(room.band.global_position, "Look at the hospital band")
	check("evidence_band_mara" in Journal.found and Journal.evidence_count() == evidence_before + 1, "her band is evidence")
	game.document_view.close()
	var wall_panel: Node3D = game.world.find_child("WardPanel", true, false)
	check(await _until(func(): return wall_panel.position.y < -2.0, 8.0), "the pale wall beside the mirror gives way")
	await walk([[-4.4, -62.7], [-7.0, -62.6]])
	player.look_toward(Vector3(-9.5, 1.2, -62.6))
	Input.action_press("move_forward")
	await _frames(150)
	Input.action_release("move_forward")
	check(not ended[0], "the light behind the ward is no longer the way out")
	await walk([[-4.4, -62.6], [-3.0, -63.6], [-1.0, -63.6], [0.0, -63.6]])

func _test_tuning() -> void:
	var p := TuningPuzzle.new()
	check(p.stations.size() == 3 and p.max_pos == 40, "three stations on a dial of forty places")
	for s in p.stations:
		check(is_equal_approx(p.strength(s), 1.0), "the signal is full on station %d" % s)
		check(p.strength(s + 3) < p.strength(s + 1) and p.strength(s - 3) < p.strength(s - 1), "it fades with distance from station %d" % s)
	check(p.strength(0) == 0.0 or p.strength(0) < 0.3, "the start of the dial is faint")
	check(not p.solved() and p.found_count() == 0, "nothing is found at first")
	check(p.move(1) == -1 and p.pos == 1, "a small step far from a station finds nothing")
	var first: int = p.stations[0]
	check(p.move(first - 1 - p.pos) == 0 and p.pos == first, "coming within one place finds a station, and the dial snaps to it")
	check(p.move(1) == -1 and p.move(-1) == -1 and p.found_count() == 1, "a found station is not found twice, and stays found")
	check(p.move(-100) == -1 and p.pos == 0 and p.move(100) == 1 and p.pos == p.stations[1] or p.pos == p.max_pos, "the dial stops at its ends")
	p = TuningPuzzle.new()
	for i in p.stations.size():
		check(p.move(p.stations[i] - p.pos) == i, "station %d is found" % i)
	check(p.solved(), "three stations solve it")

func _door_018(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -63.6]])
	check(LevelManager.current_objective().text == "Open Door 018", "the objective moves on to Door 018")
	await use(Vector3(1.7, 1.0, -63.6), "door 018")
	await _frames(130)
	check(flag.call("door_018_entered"), "Door 018 opens")
	await walk([[2.6, -63.6], [5.4, -63.6]])
	check(LevelManager.current_objective().text == "Find the three stations", "the objective is to find the stations")
	var room: ListeningRoom = game.world.find_child("ListeningRoom", true, false)
	var names := ["Turn the dial down a lot", "Turn the dial down a little", "Turn the dial up a little", "Turn the dial up a lot"]
	var press := func(i: int, times: int) -> void:
		for k in times:
			await use(Vector3(6.885, 0.9, -63.2 + i * 0.2), names[i])
			await _frames(4)
	await press.call(0, 1)
	check(room.puzzle.pos == 0, "the dial stops at the bottom")
	var weak: float = room.puzzle.current_strength()
	await press.call(3, 1)
	check(room.puzzle.pos == 5 and room.puzzle.current_strength() > weak, "the signal grows as the dial nears a station")
	await _frames(40)
	check(room.needle.rotation_degrees.x > -ListeningRoom.SWING + 1.0, "and the needle climbs")
	check(room.hiss.loudness < -10.0, "and the hiss thins")
	await press.call(2, 1)
	check(flag.call("station_0_found") and room.puzzle.pos == room.puzzle.stations[0], "the first station is found and the dial snaps to it")
	check(await _until(func(): return room.hiss.loudness < -26.0, 3.0), "the hiss is thin on a station")
	await _frames(20)
	await press.call(3, 2)
	await press.call(2, 1)
	check(flag.call("station_1_found") and not flag.call("stations_found"), "the second station is found")
	await press.call(3, 3)
	check(flag.call("station_2_found"), "the third station is found")
	check("tape_voss_09" in Journal.found, "Tape 09 is evidence")
	check(await _until(func(): return flag.call("stations_found"), 12.0), "the tape ends")
	await press.call(3, 1)
	check(room.puzzle.pos == room.puzzle.stations[2], "the buttons do nothing now")
	check(await _until(func(): return flag.call("door_019_open"), 25.0), "after the knocking, the way on opens")
	var panel: Node3D = game.world.find_child("ListenPanel", true, false)
	check(await _until(func(): return panel.position.y < -2.0, 8.0), "the pale wall gives way")
	check(LevelManager.current_objective().is_empty() or LevelManager.current_level().get("id", 0) != 18, "Door 018 is done")
	await walk([[6.6, -65.0], [7.0, -65.2]])
	player.look_toward(Vector3(9.5, 1.2, -65.2))
	Input.action_press("move_forward")
	await _frames(150)
	Input.action_release("move_forward")
	check(not ended[0], "the light behind the radio room is no longer the way out")
	await walk([[6.0, -64.6], [4.0, -63.6], [1.0, -63.6], [0.0, -63.6]])

func _door_019(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -69.8]])
	check(LevelManager.current_objective().text == "Open Door 019", "the objective moves on to Door 019")
	await use(Vector3(-1.7, 1.0, -69.8), "door 019")
	await _frames(130)
	check(flag.call("door_019_entered"), "Door 019 opens")
	await walk([[-2.6, -69.8], [-3.6, -69.0]])
	check(LevelManager.current_objective().text == "Sit down", "the objective is to sit down")
	var room: EveningRoom = game.world.find_child("EveningRoom", true, false)
	var drawing_before := Journal.evidence_count()
	await use(Vector3(-4.6, 0.7, -68.6), "Sit down")
	check(flag.call("evening_sat") and GameState.cutscene and player.eye_override > 0.0, "sitting holds the view in the chair")
	check(room.rain.loudness < -20.0, "the rain is quiet at first")
	check(await _until(func(): return room.rain.loudness > -16.0, 6.0), "the rain gets louder")
	check(await _until(func(): return room.radio.loudness < -50.0, 9.0), "the radio fades out")
	var first: Node3D = room.prints.get_child(0)
	var last: Node3D = room.prints.get_child(room.prints.get_child_count() - 1)
	check(not first.visible and not last.visible, "there are no footprints yet")
	check(await _until(func(): return first.visible, 14.0), "the first footprint appears")
	check(not last.visible, "and the last has not appeared yet")
	check(await _until(func(): return last.visible, 10.0), "one by one, the prints reach the back door")
	check(await _until(func(): return flag.call("evening_seen"), 6.0), "the evening is seen")
	check(await _until(func(): return not GameState.cutscene, 5.0) and player.eye_override < 0.0, "the player can stand again")
	check(not flag.call("door_020_open"), "the back door waits for the drawing")
	await walk([[-3.4, -69.4]])
	var paper: Vector3 = room.get_node("Drawing").global_position
	await use(paper, "Look at the drawing")
	check("evidence_big_door" in Journal.found and Journal.evidence_count() == drawing_before + 1, "her drawing is evidence")
	game.document_view.close()
	check(await _until(func(): return flag.call("door_020_open"), 6.0), "the back door opens")
	var panel: Node3D = game.world.find_child("BackDoorPanel", true, false)
	check(await _until(func(): return panel.position.y < -2.0, 8.0), "the back door gives way")
	await walk([[-4.4, -70.6], [-7.0, -71.3]])
	player.look_toward(Vector3(-9.5, 1.2, -71.3))
	Input.action_press("move_forward")
	await _frames(150)
	Input.action_release("move_forward")
	check(not ended[0], "the light behind the canteen is no longer the way out")
	await walk([[-4.4, -70.6], [-3.0, -69.8], [-1.0, -69.8], [0.0, -69.8]])


# --- Play a door again ---------------------------------------------------------------------------------------------

## The real game, as it stands on reaching door n (every earlier door done, door n not opened yet).
func _progress_at(n: int, pos := Vector3(0.0, 0.02, -37.0)) -> void:
	SaveManager.new_game()
	Replay.headless = true
	Replay.finish_delay = 14.0
	GameState.flags["intro"] = true
	for level in LevelManager.levels:      # the flags in the order the doors are played: each door's objectives, then what it finishes with
		if level.id >= n:
			break
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	Inventory.items = ["flashlight", "power_cell", "archive_card", "fuse_card", "tide_key"]
	Journal.found = ["note_password", "evidence_coat"]
	GameState.play_time = 4321.0
	GameState.player_transform = [pos.x, pos.y, pos.z, 1.57]

## With the whole game played: every door can be replayed from its own entry flag, and each replay starts with its door undone.
func _test_replay_order() -> void:
	var all := GameState.flags.duplicate()
	for level in LevelManager.levels:
		var n := int(level.id)
		check(not Replay.info(n).is_empty(), "replay data for door %d" % n)
		var flags: Dictionary = Replay.start_flags(n, all)
		check(not Replay.level_done(level, flags, []), "a replay of door %d starts with that door not done" % n)
		if n > 1 and LevelManager.levels[n - 2].complete != "flag:" + Replay.info(n).entry:     # (door 3 to 6 are opened by finishing the door before)
			check(Replay.level_done(LevelManager.levels[n - 2], flags, Inventory.items + ["archive_card", "tide_key"]), "and with the door before it done (door %d)" % n)
		check(not flags.has(Replay.info(n).entry) or n == 1, "and with its own door still shut (door %d)" % n)
	for id in Replay.start_items(1, ["flashlight", "lab_coat"]):
		check(false, "replaying door 1 starts with nothing from door 1 on, got " + id)
	check(Replay.start_items(17, ["flashlight", "tide_key", "lab_coat"]) == ["flashlight", "tide_key"], "replaying door 17 hands the coat back to the room")
	check(Replay.start_items(6, ["flashlight", "tide_key"]) == ["flashlight", "tide_key"], "but door 6 keeps the key from door 5")

func _test_replay() -> void:
	# the doors screen
	_progress_at(10)
	var picked := []
	var panel := DoorsPanel.make(func(n): picked.append(n), func(): picked.append(0), 5)
	add_child(panel)
	await _frames(2)
	var tiles := panel.find_children("Door0*", "Button", true, false)
	check(tiles.size() == LevelManager.levels.size(), "one tile for each built door")
	var finished := tiles.filter(func(b): return b.get_meta("state") == "done")
	check(finished.size() == 9 and tiles[9].get_meta("state") == "current" and tiles[10].get_meta("state") == "locked", "nine finished doors, Door 010 current, the rest locked")
	check(tiles.all(func(b): return b.custom_minimum_size.x >= 96 and b.custom_minimum_size.y >= 96), "the tiles are big enough for a finger")
	check(tiles[10].disabled and not tiles[8].disabled, "locked tiles cannot be pressed")
	check(tiles[10].text.contains("Locked") and not tiles[10].text.contains(LevelManager.levels[10].title), "a locked door does not give its name away")
	tiles[8].pressed.emit()
	tiles[9].pressed.emit()
	check(picked == [9, 0], "a finished door replays; the current door just returns to the game")
	panel.free()
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(2)
	check(menu.find_children("*", "Button", true, false).any(func(b): return b.text == "Doors"), "the main menu has a Doors button")
	menu.free()

	# the pause menu, then a replay of Door 009 begun from it
	await _start()
	var real_flags := GameState.flags.duplicate()
	var spot := Vector3(-0.4, 0.02, -38.1)
	player.global_position = spot
	player.rotation.y = 0.7
	await _frames(3)
	var evidence_before := Journal.evidence_count()
	game.pause_view.show_page("journal")
	var names: Array = game.pause_view.find_children("*", "Button", true, false).map(func(b): return b.text)
	check("Doors" in names, "the pause menu has a Doors button")
	game.pause_view.close()
	var time_before := GameState.play_time
	var at_before := player.global_position
	var yaw_before := player.rotation.y
	Replay.start(9, player, false)
	var order_kept: Array = Replay.real_flags().keys()
	check(Replay.active and order_kept == real_flags.keys(), "a replay keeps the real progress to one side")
	check(not GameState.has_flag("door_009_entered") and not GameState.has_flag("card_decoded") and not GameState.has_flag("door_010_open") and GameState.has_flag("door_009_open") and GameState.has_flag("door_008_entered"), "Door 009 starts as if new, with the doors before it done")
	check(Replay.tile_state(10) == "current" and Replay.tile_state(9) == "done", "the doors screen still shows the real progress")
	check(not SaveManager.save_game(), "nothing is saved during a replay")
	game.free()
	await _start()
	check(player.global_position.distance_to(Vector3(0, 0.02, -37.0)) < 0.2, "the replay starts at the door's entrance")
	await _frames(20)
	check(game.hud.get("_replay").text == "Replaying Door 009", "the top of the screen says Replaying Door 009")
	check(LevelManager.current_objective().text == "Open Door 009", "the objective is the first one of the door again")
	game.pause_view.show_page("doors")
	check(game.pause_view.find_child("BackToMyGame", true, false).visible and not game.pause_view.find_child("Savegame", true, false).visible, "the pause menu offers Back to my game, and no saving")
	check(game.pause_view.find_child("Door009", true, false).get_meta("state") == "done" and game.pause_view.find_child("Door010", true, false).get_meta("state") == "current", "the pause menu's doors screen still shows the real progress")
	game.pause_view.close()
	# play the door through, as the first time
	var flag := GameState.has_flag
	await walk([[0.0, -37.0]])
	await use(Vector3(-1.7, 1.0, -37.0), "door 009")
	await _frames(130)
	check(flag.call("door_009_entered"), "Door 009 opens again")
	await walk([[-2.6, -37.0], [-3.0, -37.0], [-2.9, -38.6]])
	await use(Vector3(-2.3, 0.1, -39.2), "present")
	await walk([[-3.0, -38.8], [-6.2, -39.1]])
	await use(Vector3(-7.0, 0.1, -39.05), "present")
	await walk([[-6.5, -38.3]])
	await use(Vector3(-6.9, 0.1, -37.3), "present")
	check(await _until(func(): return flag.call("door_010_open"), 12.0), "the puzzle works again and opens the way on")
	await walk([[-6.2, -39.1], [-3.0, -39.1], [-3.0, -37.0], [-3.4, -36.2]])
	await use(Vector3(-4.72, 0.91, -36.38), "the card")
	game.document_view.close()
	check("evidence_card" in Journal.found, "the evidence is found again during the replay")
	check(await _until(func(): return not Replay.active, 20.0), "when the door is finished the replay ends by itself")
	game.free()
	check(GameState.flags.keys() == real_flags.keys(), "the flags are exactly as before")
	check(Inventory.items == ["flashlight", "power_cell", "archive_card", "fuse_card", "tide_key"], "the items are exactly as before")
	check(absf(GameState.play_time - time_before) < 0.5 and absf(GameState.player_transform[0] - at_before.x) < 0.001 and absf(GameState.player_transform[2] - at_before.z) < 0.001 and absf(GameState.player_transform[3] - yaw_before) < 0.001, "the time and the place are exactly as before")
	check(Journal.found == ["note_password", "evidence_coat", "evidence_card"] and Journal.evidence_count() == evidence_before + 1, "nothing is lost, and the evidence from the replay is kept")
	check(Replay.tile_state(10) == "current", "Door 010 is still the current door")
	check(SaveManager.load_game() and GameState.flags.keys() == real_flags.keys() and "evidence_card" in Journal.found, "the saved game has the same progress, plus the evidence")

	# Back to my game, from the middle of a replay
	_progress_at(10)
	await _start()
	var before := GameState.flags.duplicate()
	player.global_position = spot
	player.rotation.y = 0.7
	await _frames(3)
	Replay.start(5, player, false)
	check(GameState.flags.size() < before.size() and not GameState.has_flag("door_005_open") and GameState.has_flag("breakers_solved"), "Door 005 starts with Door 004 done and its own door shut")
	check(not Inventory.has("tide_key") and Inventory.has("fuse_card"), "and without what is found inside it")
	game.free()
	await _start()
	await _frames(10)
	game.pause_view.show_page("journal")
	game.pause_view.find_child("BackToMyGame", true, false).pressed.emit()
	check(await _until(func(): return not Replay.active, 2.0), "Back to my game ends the replay")
	game.free()
	check(GameState.flags.keys() == before.keys() and Inventory.items.size() == 5 and Inventory.has("tide_key"), "and everything is as before")
	check(absf(GameState.player_transform[0] - spot.x) < 0.01 and absf(GameState.player_transform[2] - spot.z) < 0.01, "at the place the player left")
	check(Journal.found == ["note_password", "evidence_coat"], "no evidence was lost or made up")

	# a story room: Door 019, with the real game finished
	_progress_at(20, Vector3(-3.4, 0.02, -69.8))
	Replay.finish_delay = 3.0
	GameState.flags["prototype_complete"] = true
	Inventory.items = ["flashlight", "power_cell", "archive_card", "fuse_card", "tide_key", "visitor_badge", "yellow_marble"]
	Journal.found = ["note_password", "evidence_big_door"]
	SaveManager.save_game()
	var story_real := GameState.flags.duplicate()
	Replay.start(19, null, false)       # from the main menu: the saved game is the real one
	check(Replay.active and not GameState.has_flag("evening_sat") and GameState.has_flag("door_019_open") and not GameState.has_flag("prototype_complete"), "a story room starts fresh")
	await _start()
	await _frames(10)
	await walk([[0.0, -69.8]])
	await use(Vector3(-1.7, 1.0, -69.8), "door 019")
	await _frames(130)
	await walk([[-2.6, -69.8], [-3.6, -69.0]])
	await use(Vector3(-4.6, 0.7, -68.6), "Sit down")
	check(await _until(func(): return GameState.has_flag("evening_seen"), 40.0), "the evening plays out again")
	check(await _until(func(): return not GameState.cutscene, 6.0), "and the player can stand again")
	await walk([[-3.4, -69.4]])
	var room: EveningRoom = game.world.find_child("EveningRoom", true, false)
	await use(room.get_node("Drawing").global_position, "Look at the drawing")
	game.document_view.close()
	check(await _until(func(): return GameState.has_flag("door_020_open"), 8.0), "the back door opens again")
	check(await _until(func(): return not Replay.active, 12.0), "the replay ends by itself when the door is done")
	game.free()
	check(GameState.flags.keys() == story_real.keys() and GameState.has_flag("prototype_complete"), "the real progress is back, with the ending flag it had")
	check(absf(GameState.player_transform[2] + 69.8) < 0.01 and Inventory.items.size() == 7, "and the place and the items")
	Replay.headless = false
	Replay.finish_delay = 6.0

func _test_route() -> void:
	var r := CameraRoute.new()
	check(r.columns == 7 and r.rows == 5 and r.cameras.size() == 3, "a hall of 5 by 7 plates with three cameras")
	var data := LevelManager.read_json("res://data/security_hall.json")
	check(r.par() == int(data.par) and r.par() >= 12 and r.par() <= 14, "the shortest way is 12 to 14 clicks (%d)" % r.par())
	check(r.par(false, false) == -1, "and it cannot be done without waiting")
	check(r.par(true) < r.par() - 2, "her way, through the low desk, is shorter")
	check(r.footprints.has(r.desk), "her footprints go under the low desk")
	var way := r.solution()
	var waits := 0
	for i in range(1, way.size()):
		waits += 1 if way[i] == way[i - 1] else 0
	check(waits >= 2, "the way round includes waiting behind a console (%d waits)" % waits)
	# her footprints are safe for the player up to the desk, and then not walkable
	var q := CameraRoute.new()
	var ok := true
	for i in range(1, q.footprints.find(q.desk)):
		var to: Vector2i = q.footprints[i]
		var res := q.wait() if to == q.pos else q.step(to)
		ok = ok and res in ["ok"]
	check(ok and q.pos == Vector2i(3, 2), "following her footprints is safe as far as the desk")
	check(q.step(q.desk) == "" and not q.can_step(q.desk), "and the player cannot step onto the desk")
	# a step into a cone is seen, and sends the player back
	var w := CameraRoute.new()
	check(w.step(Vector2i(0, 1)) == "seen" and w.pos == w.start and w.clicks == 0, "a step into a cone is seen, back to the start with the cameras reset")
	check(w.step(Vector2i(5, 5)) == "" and w.step(Vector2i(2, 2)) == "" and w.clicks == 0, "a plate that is not next to the player cannot be stepped on")
	check(w.step(Vector2i(1, 2)) == "" and w.clicks == 0, "and neither can a console")
	# waiting turns the cameras
	var before := w.notch(0, w.clicks)
	w.wait()
	check(w.clicks == 1 and w.notch(0, w.clicks) == (before + 1) % 4, "waiting is one click, and the cameras turn")
	# consoles block cones
	var open_hall := CameraRoute.new()
	var covered := 0
	for k in 4:
		covered += open_hall.watched(k).size()
	open_hall.consoles.clear()
	open_hall.desk = Vector2i(-9, -9)
	var bare := 0
	for k in 4:
		bare += open_hall.watched(k).size()
	check(bare > covered, "consoles hide plates from the cameras")
	# the solution really works
	var s := CameraRoute.new()
	var res := ""
	for i in range(1, way.size()):
		res = s.wait() if way[i] == way[i - 1] else s.step(way[i])
		if res not in ["ok", "goal"]:
			break
	check(res == "goal" and s.solved() and s.clicks == way.size() - 1, "the shortest way gets across")

func _door_020(ended: Array) -> void:
	var flag := GameState.has_flag
	await walk([[0.0, -69.8]])
	check(LevelManager.current_objective().text == "Open Door 020", "the objective moves on to Door 020")
	await use(Vector3(1.7, 1.0, -69.8), "door 020")
	await _frames(130)
	check(flag.call("door_020_entered"), "Door 020 opens")
	await walk([[2.7, -69.8], [2.7, -68.7]])
	check(LevelManager.current_objective().text == "Cross the security hall", "the objective is to cross the hall")
	check(LevelManager.current_objective().hint.contains("wait") and LevelManager.current_objective().hint.contains("monitor"), "the hint explains the plates, waiting and the booth monitor")
	var hall: SecurityHall = game.world.find_child("SecurityHall", true, false)
	await use(Vector3(2.3, 1.04, -67.8), "next click")
	check(hall.preview_label.text == "1 CLICK AHEAD", "the monitor can look a click ahead")
	await use(Vector3(2.8, 1.04, -67.8), "as it is now")
	check(hall.preview_label.text == "NOW", "and back to now")
	await use(Vector3(3.1, 1.5, -67.32), "Read the card")
	# into the hall: the player is put on the start plate and held there
	await walk([[3.0, -69.8], [3.3, -69.8]])
	player.look_toward(Vector3(9.0, 1.3, -69.8))
	Input.action_press("move_forward")
	check(await _until(func(): return hall.in_grid, 3.0), "walking into the hall puts the player on the first plate")
	Input.action_release("move_forward")
	check(player.move_locked and player.global_position.distance_to(hall.plate_pos(Vector2i(0, 2))) < 0.05, "and holds the feet still")
	# a wrong step: the first plate to the north is watched, so the player is sent back
	var step_to := func(c: Vector2i, expected: String) -> void:
		var p := hall.plate_pos(c)
		await use(p + Vector3(0, 0.0, 0), expected)
		await _until(func(): return not hall.busy, 8.0)
	await step_to.call(Vector2i(0, 1), "Step here")
	check(hall.route.pos == Vector2i(0, 2) and hall.route.clicks == 0 and not flag.call("hall_crossed"), "being seen sends the player back to the start plate")
	check(player.global_position.distance_to(hall.plate_pos(Vector2i(0, 2))) < 0.1, "and the player stands on it")
	# the right way across
	var way: Array[Vector2i] = hall.route.solution()
	for i in range(1, way.size()):
		var same: bool = way[i] == way[i - 1]
		await step_to.call(way[i], "Wait one click" if same else "Step here")
	check(flag.call("hall_crossed"), "the far plate is reached and the hall is crossed")
	check(not player.move_locked, "and the player can walk again")
	var door: Node3D = game.world.find_child("CoreDoor", true, false)
	check(await _until(func(): return door.position.y < -2.0, 8.0), "the heavy door slides away")
	# the round room
	await walk([[10.2, -69.8], [11.6, -69.8]])
	check(LevelManager.current_objective().text == "Try the badge reader", "the objective is the badge reader")
	var core: SecurityCore = game.world.find_child("SecurityCore", true, false)
	await use(core.get_node("Scanner").global_position + Vector3(0, 0.05, 0), "Put your hand")
	check(not flag.call("hand_scanned"), "the scanner will not work before the reader is tried")
	await use(core.get_node("Printer").global_position + Vector3(0, 0.1, 0), "Take what it prints")
	check(not flag.call("record_read"), "and neither will the printer")
	await use(core.get_node("Reader").global_position + Vector3(0, 0.15, 0), "Try the badge")
	check(flag.call("badge_refused") and core.screen.text.contains("NO ACCESS BEYOND RECEPTION"), "the visitor badge is refused")
	check(LevelManager.current_objective().text == "Put your hand on the scanner", "the objective is the hand scanner")
	await use(core.get_node("Scanner").global_position + Vector3(0, 0.05, 0), "Put your hand")
	check(await _until(func(): return flag.call("hand_scanned"), 6.0) and core.screen.text.contains("IDENTITY CONFIRMED") and not core.screen.text.contains("VOSS"), "the scanner says yes, and shows no name")
	check(LevelManager.current_objective().text == "Read the record", "the objective is the record")
	# the record opens by itself and has to be read; with enough evidence a second sheet prints
	var evidence_before := Journal.evidence_count()
	await use(core.get_node("Printer").global_position + Vector3(0, 0.1, 0), "Take what it prints")
	check(await _until(func(): return game.document_view.visible, 8.0), "the record opens by itself")
	check("evidence_record" in Journal.found and Journal.evidence_count() == evidence_before + 1, "the record is evidence")
	var shown: String = Journal.catalog["evidence_record"].text
	check(shown.contains("SUBJECT 001    VOSS, ELIAS") and shown.contains("SUBJECT 000    [SEALED]") and shown.contains("SESSION        12"), "it carries the player's own name, and the sealed line")
	check(not flag.call("record_read"), "it is not counted as read until it is closed")
	game.document_view.close()
	var many := Journal.evidence_count() >= SecurityCore.SHEET_FROM
	if many:
		check(await _until(func(): return game.document_view.visible, 4.0), "with six pieces of evidence a second sheet prints")
		check(Journal.catalog["evidence_sheet"].text.contains("matches"), "listing the evidence beside the lines it matches")
		game.document_view.close()
	check(await _until(func(): return flag.call("record_read"), 4.0), "closing it counts as reading it")
	check(await _until(func(): return flag.call("world1_complete") and flag.call("door_021_open"), 30.0), "the monitors come on and World 1 is complete")
	check(core.feeds.get_node("Feed001").material_override == core._on and core.feeds.get_node("Feed100").material_override == core._off, "every feed is lit but the one for door 100")
	check(await _until(func(): return ended[0], 5.0), "and the end card follows")
	check(LevelManager.current_level().is_empty(), "all objectives are done (door %s left)" % LevelManager.current_level().get("id", 0))
	check(SaveManager.load_game() and GameState.has_flag("world1_complete"), "the end of World 1 is saved")

func _test_pairs() -> void:
	check(PairsPuzzle.count() == 12 and PairsPuzzle.columns() * PairsPuzzle.rows() == 12, "twelve cards in a grid of twelve")
	var seen := {}
	for i in PairsPuzzle.count():
		seen[PairsPuzzle.picture(i)] = seen.get(PairsPuzzle.picture(i), 0) + 1
		check(ResourceLoader.exists("res://assets/textures/card_%s.png" % PairsPuzzle.picture(i)), "a picture for card %d" % i)
	check(seen.size() == 6 and seen.values().all(func(n): return n == 2), "six pictures, each on two cards")
	check(seen.has("faceless"), "the man with no face is one of the pairs")
	var p := PairsPuzzle.new()
	check(not p.solved() and p.pairs_found() == 0, "nothing is up at the start")
	var a := 0
	var b := 1 if PairsPuzzle.picture(1) != PairsPuzzle.picture(0) else 2
	check(p.flip(a) == "first" and p.is_face_up(a), "the first card turns up")
	check(p.flip(a) == "", "a card that is up cannot be turned again")
	check(p.flip(b) == "miss" and p.miss_showing(), "two different pictures are a miss, and both stay showing")
	check(p.flip(PairsPuzzle.partner(a)) == "first" and not p.is_face_up(b) and not p.is_face_up(a), "the next card turns the miss back first")
	check(p.flip(a) == "pair" and p.pairs_found() == 1, "two cards with the same picture are a pair")
	check(p.flip(a) == "" and p.flip(99) == "", "a matched card and a card off the table are refused")
	for i in PairsPuzzle.count():
		if not p.is_face_up(i):
			p.flip(i)
			p.flip(PairsPuzzle.partner(i))
	check(p.solved() and p.pairs_found() == 6, "turning each card with its partner finds all six")

func _test_load() -> void:
	var p := LoadPuzzle.new()
	check(not p.solved(), "breakers start unsolved")
	check(p.placed.get("night_light", -1) == 2, "the night light starts on circuit C")
	check(not p.place("night_light", 0) and p.placed["night_light"] == 2, "the night light cannot be moved")
	check(not p.place("toaster", 0) and not p.place("heater", 3), "unknown appliances and circuits are refused")
	var answers := p.solutions()
	check(answers.size() >= 1 and answers.size() <= 3, "the panel has a small number of answers, found %d" % answers.size())
	for a in answers:
		check(p.is_valid(a), "every listed answer is valid")
	p.place("heater", 0)
	p.place("kettle", 0)
	check(p.overloaded(0) and not p.is_valid(), "heater and kettle together overload circuit A")
	p.reset()
	p.place("heater", 1)
	p.place("radio", 1)
	check(p.clashes().size() == 1, "radio beside a heater is a clash")
	p.reset()
	for a in answers[0]:
		p.place(a, answers[0][a]) if not LoadPuzzle.FIXED.has(a) else null
	check(p.solved(), "placing an answer one by one solves it")
	p.remove("radio")
	check(not p.solved(), "unplugging one appliance unsolves it")
	for a in LoadPuzzle.APPLIANCES:
		check(Journal.catalog.has("label_" + a), "a readable label exists for " + a)

func _test_data() -> void:
	var flags := {}
	for level in LevelManager.levels:
		for o in level.objectives:
			check(o.has("hint") and o.hint != "", "hint for: " + o.text)
			for part in o.done.split(","):
				check(part.begins_with("flag:") or Inventory.catalog.has(part.trim_prefix("item:")), "known condition " + part)
		flags[level.id] = true
	check(flags.size() == 20, "twenty doors are defined")
	check(load("res://scripts/ui/ending.gd").doors_left() == 100 - LevelManager.levels.size(), "ending card counts doors left from built doors")
	for id in Narrative.lines:
		check(ResourceLoader.exists("res://assets/audio/voice/%s.ogg" % id), "voice file " + id)
	for id in Journal.catalog:
		var c: Dictionary = Journal.catalog[id]
		check(c.kind != "picture" or ResourceLoader.exists("res://assets/textures/%s.png" % c.image), "picture for " + id)

func _test_save() -> void:
	SaveManager.new_game()
	check(not SaveManager.exists(), "no save at first")
	GameState.set_flag("power_on")
	Inventory.add("flashlight")
	Journal.add("note_password")
	GameState.play_time = 321.0
	GameState.player_transform = [1.0, 0.0, 2.0, 0.5]
	check(SaveManager.save_game(), "save is written")
	SaveManager.new_game()
	check(GameState.flags.is_empty() and Inventory.items.is_empty(), "new game is empty")
	check(SaveManager.load_game(), "save is read")
	check(GameState.has_flag("power_on") and Inventory.has("flashlight") and "note_password" in Journal.found, "progress comes back")
	check(GameState.play_time >= 321.0 and GameState.player_transform.size() == 4, "time and place come back")
	var f := FileAccess.open(SaveManager.path(), FileAccess.WRITE)
	f.store_string("{ broken")
	f.close()
	check(not SaveManager.load_game(), "a damaged save is refused, not a crash")
	DirAccess.remove_absolute(SaveManager.path())
	SaveManager.new_game()

# --- real key presses and clicks ---------------------------------------------------
func _key(code: Key) -> void:
	_step = "key %s" % OS.get_keycode_string(code)
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame

func _click(c: Control) -> void:
	_step = "click %s" % c.name
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = get_viewport().get_screen_transform() * c.get_global_rect().get_center()
		e.global_position = e.position
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
		await get_tree().process_frame

func _test_keys() -> void:
	await _start()
	player.global_position = Vector3(1.9, 0, 2.4)
	player.look_toward(Vector3(3.3, 1.2, 2.45))
	await _frames(4)
	await _key(KEY_E)
	check(game.document_view.visible, "E opens the note")
	await _key(KEY_E)
	check(not game.document_view.visible and not GameState.ui_open, "E closes it again")
	await _key(KEY_J)
	check(game.pause_view.visible and get_tree().paused, "J opens the journal and pauses")
	await _click(game.pause_view._tabs.get_node("Settings"))
	check(game.pause_view._page.find_children("*", "HSlider", true, false).size() == 3, "clicking Settings shows the sliders")
	await _click(game.pause_view._tabs.get_node("Resume"))
	check(not game.pause_view.visible and not get_tree().paused, "clicking Resume goes back to the game")
	await _key(KEY_ESCAPE)
	check(game.pause_view.visible, "Esc pauses")
	await _key(KEY_ESCAPE)
	check(not game.pause_view.visible, "Esc resumes")
	GameState.set_flag("power_on")
	player.look_toward(Vector3(3.5, 1.02, 2.2))
	await _frames(4)
	await _key(KEY_E)
	check(game.terminal_view.visible, "E opens the terminal")
	game.terminal_view._line.text = "MARA7"
	game.terminal_view._line.grab_focus()
	await _key(KEY_ENTER)
	check(GameState.has_flag("lab_login"), "Enter sends the password")
	await _key(KEY_ESCAPE)
	check(not game.terminal_view.visible and not game.pause_view.visible, "Esc leaves the terminal without pausing")
	Narrative.clear()
	game.free()
	SaveManager.new_game()

# --- playthrough -----------------------------------------------------------------
func _start() -> void:
	game = load("res://scenes/main/game_root.tscn").instantiate()
	add_child(game)
	player = game.player
	await _frames(10)

func _frames(n: int) -> void:
	var since := Time.get_ticks_msec()
	for i in n:
		if _tick("waiting %d frames" % n, since):
			return
		await get_tree().physics_frame

func _until(condition: Callable, seconds: float) -> bool:
	var since := Time.get_ticks_msec()
	var end := since + seconds * 1000.0
	while Time.get_ticks_msec() < end:
		if _tick("waiting for a condition", since):
			return false
		if condition.call():
			return true
		await get_tree().physics_frame
	return false

func reals_settled(lr: LayoutRoom) -> bool:
	for id in lr.reals:
		if lr.reals[id].position.distance_to(LayoutRoom.real_pos(lr.puzzle.real_cell(id))) > 0.01:
			return false
	return true

func walk(points: Array) -> void:
	for p in points:
		_step = "walking to %s" % [p]
		var goal := Vector3(p[0], 0, p[1])
		var arrived := false
		for i in 900:
			var flat := Vector3(player.global_position.x, 0, player.global_position.z)
			if flat.distance_to(goal) < 0.14:
				arrived = true
				break
			player.rotation.y = atan2(-(goal.x - flat.x), -(goal.z - flat.z))
			Input.action_press("move_forward")
			await get_tree().physics_frame
		Input.action_release("move_forward")
		var hit := ""
		for k in player.get_slide_collision_count():
			hit += " " + str(player.get_slide_collision(k).get_collider().get_path())
		check(arrived, "walk to (%.1f, %.1f), stopped at %v, touching%s" % [p[0], p[1], player.global_position, hit])
	await _frames(12)

func use(point: Vector3, expected: String) -> void:
	_step = "using '%s'" % expected
	player.look_toward(point)
	await _frames(3)
	var seen: String = player.focus.prompt_text() if player.focus else "(nothing)"
	check(seen.contains(expected), "crosshair finds '%s', got '%s'" % [expected, seen])
	player.interact()
	await _frames(3)

func _playthrough() -> void:
	await _start()
	var flag := GameState.has_flag
	# Door 001
	await walk([[-2.4, 4.4]])
	await use(Vector3(-3.52, 0.67, 4.32), "flashlight")
	check(Inventory.has("flashlight"), "flashlight taken")
	await walk([[-1.6, 3.0], [0.0, 1.1]])
	await use(Vector3(0, 1.0, -0.1), "door 001")
	check(not flag.call("door_001_open"), "Door 001 is locked at first")
	await walk([[1.9, 2.4]])
	await use(Vector3(3.5, 1.02, 2.2), "terminal")
	check(not GameState.ui_open, "terminal is dead without power")
	await walk([[1.9, 5.8]])
	await use(Vector3(3.3, 0.9, 5.8), "generator")
	check(not flag.call("power_on"), "generator needs the cell")
	await walk([[-2.5, 1.22]])
	await use(Vector3(-3.5, 1.3, 1.22), "locker")
	await _frames(70)
	await use(Vector3(-3.72, 1.12, 1.22), "power cell")
	check(Inventory.has("power_cell"), "cell taken")
	await walk([[0.0, 4.2], [1.9, 5.8]])
	await use(Vector3(3.3, 0.9, 5.8), "Insert")
	check(await _until(func(): return flag.call("power_on"), 4.0), "power comes on")
	await walk([[1.9, 2.4]])
	await use(Vector3(3.3, 1.20, 2.45), "note")
	check(game.document_view.visible, "note opens")
	game.document_view.close()
	await walk([[0.55, 0.9]])
	await use(Vector3(0.63, 1.10, 0.0), "marks")
	game.document_view.close()
	await walk([[-0.6, 3.2], [-2.4, 4.4]])
	await use(Vector3(-3.98, 1.62, 5.8), "drawing")
	game.document_view.close()
	Input.action_press("crouch")
	await _frames(30)
	await use(Vector3(-2.75, 0.04, 5.2), "wristband")
	game.document_view.close()
	Input.action_release("crouch")
	await walk([[0.0, 4.2], [1.9, 2.4]])
	await use(Vector3(3.5, 1.02, 2.2), "terminal")
	check(game.terminal_view.visible, "terminal opens")
	game.terminal_view.submit("unlock 001")
	check(not flag.call("lab_login"), "wrong password is refused")
	game.terminal_view.submit("mara7")
	check(flag.call("lab_login"), "password from the clues works")
	for file in game.terminal_view.data.files:
		game.terminal_view.submit(file)
	game.terminal_view.submit("unlock 001")
	game.terminal_view.close()
	check(flag.call("door_001_unlocked"), "Door 001 released")
	await walk([[0.0, 1.1]])
	await use(Vector3(0, 1.0, -0.1), "door 001")
	await _frames(130)
	await walk([[0.1, -1.6]])
	# Door 002
	await walk([[0.1, -5.9]])
	await use(Vector3(1.7, 1.0, -6), "door")
	await use(Vector3(-1.7, 1.0, -6), "door 002")
	await _frames(130)
	await walk([[-2.6, -5.9], [-7.6, -6.0]])
	await use(Vector3(-8.9, 1.1, -6.0), "relay console")
	game.terminal_view.submit("recover")
	check(not flag.call("file_recovered"), "recover waits for the relay")
	game.terminal_view.submit("route")
	var net: NetworkView = game.terminal_view.network
	check(net.visible, "network puzzle opens")
	for y in net.puzzle.height:
		for x in net.puzzle.width:
			var c := Vector2i(x, y)
			var guard := 0
			while net.puzzle.tiles[net.puzzle.index(c)] != net.puzzle.answer[net.puzzle.index(c)] and not net.puzzle.solved() and guard < 4:
				net.click(c)
				guard += 1
	check(await _until(func(): return flag.call("relay_solved"), 4.0), "relay solved by clicking tiles")
	game.terminal_view.submit("recover")
	check(flag.call("file_recovered"), "deleted file recovered")
	game.terminal_view.close()
	await walk([[-8.0, -4.2]])
	await use(Vector3(-9.1, 1.25, -4.05), "cabinet")
	await _frames(70)
	await use(Vector3(-9.22, 1.03, -4.05), "archive card")
	check(Inventory.has("archive_card"), "card taken")
	await walk([[-7.6, -6.4], [-7.9, -7.9]])
	await use(Vector3(-8.9, 0.92, -8.6), "tape")
	check("tape_voss" in Journal.found, "tape is in the journal")
	Input.action_press("crouch")
	await _frames(30)
	await use(Vector3(-8.9, 0.42, -8.6), "printout")
	game.document_view.close()
	Input.action_release("crouch")
	await walk([[-7.0, -6.0], [-2.6, -5.95], [0.0, -6.0], [0.0, -11.9]])
	# save in the middle, then carry on from the file
	SaveManager.save_game(player)
	Narrative.clear()
	game.free()
	check(SaveManager.load_game(), "mid-game save loads")
	await _start()
	check(player.global_position.distance_to(Vector3(0, 0, -11.9)) < 0.6, "player is back where they saved")
	check(game.world.find_child("Flashlight", true, false) == null or game.world.find_child("Flashlight", true, false).is_queued_for_deletion(), "taken items stay taken")
	# Door 003
	await use(Vector3(1.7, 1.0, -12), "door 003")
	await _frames(130)
	await walk([[2.6, -11.95], [4.4, -10.2]])
	await use(Vector3(4.50, 0.78, -8.89), "second")
	game.document_view.close()
	check(Journal.evidence_count() == 3, "all three pieces of evidence can be found")
	await walk([[7.6, -9.9], [7.6, -11.3]])
	await use(Vector3(9.39, 1.62, -11.2), "picture")
	await walk([[7.6, -9.9], [5.95, -10.65]])
	var pad: Vector3 = game.world.find_child("Keypad", true, false).global_position
	await use(pad, "code")
	check(game.keypad_view.visible, "keypad opens")
	for k in "1234":
		game.keypad_view.press(k)
	await _frames(80)
	check(not flag.call("clocks_solved"), "wrong code is refused")
	for k in "7943":
		game.keypad_view.press(k)
	check(await _until(func(): return flag.call("clocks_solved"), 3.0), "code from the tape and clocks works")
	await _frames(20)
	check(not GameState.ui_open, "keypad closes")
	await walk([[4.4, -10.2], [2.6, -11.95], [0.1, -12.0]])
	check(game.world.stranger.visible or flag.call("stranger_seen"), "the figure is there")
	player.look_toward(Vector3(0, 1.3, -25))
	check(await _until(func(): return flag.call("stranger_seen"), 12.0), "the figure leaves")
	# Door 004
	await walk([[0.0, -17.9]])
	await use(Vector3(-1.7, 1.0, -18), "door 004")
	await _frames(130)
	await walk([[-2.6, -18.0], [-5.8, -18.0]])
	await use(Vector3(-6.77, 1.0, -18.0), "cupboard")
	check(not flag.call("fuse_cupboard_open"), "the cupboard needs the card")
	await walk([[-6.0, -18.9]])
	await use(Vector3(-6.4, 0.545, -20.0), "card")
	check(Inventory.has("fuse_card"), "fuse card taken from the pillow")
	await walk([[-5.8, -18.0]])
	await use(Vector3(-6.77, 1.0, -18.0), "cupboard")
	check(await _until(func(): return flag.call("fuse_cupboard_open"), 2.0), "the card opens the cupboard")
	await _frames(70)
	# read every label, the note and the drawing
	var reads := [
		[Vector2(-5.8, -18.9), Vector3(-6.3, 0.03, -19.3), "evidence_torch", "drawing"],
		[Vector2(-4.9, -19.0), Vector3(-5.03, 0.62, -20.15), "label_night_light", "label"],
		[Vector2(-4.9, -19.0), Vector3(-4.74, 0.54, -20.04), "note_nightlight", "note"],
		[Vector2(-4.9, -17.2), Vector3(-5.65, 0.9, -15.85), "label_radio", "label"],
		[Vector2(-4.9, -17.2), Vector3(-4.95, 0.9, -15.85), "label_kettle", "label"],
		[Vector2(-5.9, -17.2), Vector3(-6.55, 0.4, -15.86), "label_fridge", "label"],
		[Vector2(-3.1, -17.2), Vector3(-3.1, 0.3, -15.74), "label_heater", "label"],
		[Vector2(-3.4, -19.0), Vector3(-2.4, 0.75, -19.9), "label_hall_lamp", "label"]]
	for r in reads:
		await walk([[r[0].x, r[0].y]])
		await use(r[1], r[3])
		check(r[2] in Journal.found, "read " + r[2])
		game.document_view.close()
	check(Journal.evidence_count() == 4, "the drawing of the man with the torch is evidence")
	# the panel: a wrong answer first, then real clicks for one step, then the rest
	await walk([[-5.8, -18.0]])
	await use(Vector3(-7.10, 1.18, -18.0), "breaker panel")
	check(game.breaker_view.visible, "the breaker panel opens")
	var bv: BreakerView = game.breaker_view
	check(bv.tag_text("heater").contains("8 A"), "a draw is shown once its label is read")
	bv.choose("heater")
	bv.put(0)
	bv.choose("kettle")
	bv.put(0)
	check(not flag.call("breakers_solved") and bv.puzzle.overloaded(0), "an overloaded circuit does not solve it")
	bv.choose("kettle")
	bv.choose("kettle")
	check(not bv.puzzle.placed.has("kettle"), "choosing a placed appliance twice unplugs it")
	var answer: Dictionary = bv.puzzle.solutions()[0]
	await _frames(3)
	var heater_tag: Button
	for b in bv.find_children("*", "Button", true, false):
		if b.text.begins_with("Heater"):
			heater_tag = b
	await _click(heater_tag)
	check(bv.selected == "heater", "clicking a tag picks it up")
	await _frames(3)
	var put_button: Button
	for b in bv.find_children("*", "Button", true, false):
		if b.text == "Put on %s" % LoadPuzzle.CIRCUITS[answer["heater"]]:
			put_button = b
	await _click(put_button)
	check(bv.puzzle.placed["heater"] == answer["heater"], "clicking Put on moves it")
	for a in LoadPuzzle.APPLIANCES:
		if a != "heater" and not LoadPuzzle.FIXED.has(a):
			bv.choose(a)
			bv.put(answer[a])
	check(await _until(func(): return flag.call("breakers_solved"), 3.0), "balancing the breakers sets the flag")
	await _frames(20)
	check(not GameState.ui_open, "the panel closes by itself")
	var night: NightLight = game.world.find_child("NightLight", true, false)
	check(await _until(func(): return night.lamp.light_energy > 0.8, 3.0), "the night light comes on")
	var gate: Node3D = game.world.find_child("Gate", true, false)
	check(await _until(func(): return gate.position.y > 2.0, 6.0), "the gate lifts")
	await walk([[-2.6, -18.0], [0.0, -18.0], [0.0, -23.2]])
	check(LevelManager.current_objective().text == "Open Door 005", "the objective moves on to Door 005")
	await walk([[-0.2, -24.6]])
	await use(Vector3(-1.7, 1.0, -24.6), "door 005")
	await _frames(130)
	check(flag.call("door_005_open"), "Door 005 opens")
	# Door 005
	await walk([[-2.6, -24.6], [-4.2, -24.6]])
	check(await _until(func(): return flag.call("tide_room_seen"), 3.0), "walking into the tunnel is noticed")
	var sea: SeaPipe = game.world.find_child("SeaPipe", true, false)
	check(await _until(func(): return sea._sound.volume_db > -20.0, 4.0), "the sea is heard inside the tunnel")
	check(sea._sound.playing and sea._sound.stream.loop, "the sea loops")
	var key: Node3D = game.world.find_child("TideKey", true, false)
	check(not key.visible, "the key is under the water")
	var reads5 := [
		[[[-4.4, -24.9]], Vector3(-6.25, 0.74, -25.0), "tide_marker", "marker"],
		[[[-4.4, -25.2]], Vector3(-4.6, 0.2, -26.2), "label_bucket_7", "bucket"],
		[[[-4.4, -25.4], [-5.4, -26.0]], Vector3(-6.5, 0.44, -26.4), "tape_voss_10", "tape slip"],
		[[[-4.4, -25.4], [-3.0, -25.2]], Vector3(-2.7, 0.15, -26.25), "label_bucket_4", "bucket"],
		[[[-4.0, -23.6]], Vector3(-4.0, 1.5, -22.18), "tide_table", "tide table"]]
	for r in reads5:
		await walk(r[0])
		await use(r[1], r[3])
		check(r[2] in Journal.found, "read " + r[2])
		game.document_view.close()
	check(Journal.evidence_count() == 5, "the tape fragment is evidence")
	await walk([[-4.2, -24.6]])
	await use(Vector3(-5.2, 0.4, -24.6), "Pour for the crab")
	check(game.jugs_view.visible, "the crab pool opens")
	var jv: JugsView = game.jugs_view
	check(jv.cap_text(0) == "7 cups" and jv.cap_text(1) == "4 cups", "bucket sizes show once the buckets have been read")
	await _frames(3)
	var fill_button: Button
	for b in jv.find_children("*", "Button", true, false):
		if b.text == "Fill from the tap" and fill_button == null:
			fill_button = b
	await _click(fill_button)
	check(jv.puzzle.level == [7, 0], "clicking Fill fills the first bucket")
	jv.move("pour_0")
	jv.move("empty_1")
	check(jv.puzzle.level == [3, 0] and jv.puzzle.moves == 3, "moves are counted")
	jv.puzzle.reset()
	for m in _jugs_path():
		jv.move(m)
	check(await _until(func(): return flag.call("pools_solved"), 3.0), "the right amount empties the pool")
	await _frames(20)
	check(not GameState.ui_open, "the pool view closes by itself")
	var pool: CrabPool = game.world.find_child("CrabPool", true, false)
	check(await _until(func(): return pool.water.position.y < 0.01, 5.0), "the water sinks")
	check(key.visible, "the key shows on the bed of the pool")
	await walk([[-4.7, -24.4]])
	await use(Vector3(-5.9, 0.07, -24.4), "Take key")
	check(Inventory.has("tide_key"), "the tide key is taken")
	check(LevelManager.current_objective().text == "Open Door 006", "the objective moves on to Door 006")
	await walk([[-2.6, -24.6], [0.0, -24.6]])
	await use(Vector3(1.7, 1.0, -24.6), "door 006")
	await _frames(130)
	check(flag.call("door_006_open"), "the tide key opens Door 006")
	check(await _until(func(): return sea._sound.volume_db < -60.0, 4.0), "the sea is silent outside the tunnel")
	# Door 006
	await walk([[1.2, -24.4], [3.0, -23.8]])
	check(LevelManager.current_objective().text == "Make the shadow on the pale wall a rabbit", "the objective moves on to the shadow rabbit")
	var room: ShadowRoom = game.world.find_child("ShadowRoom", true, false)
	check(not room.puzzle.solved() and room.meter_text.text.ends_with("%") and room.meter_text.text != "100%", "the wall meter starts below 100")
	await walk([[3.6, -22.9]])
	await use(Vector3(3.6, 1.6, -21.62), "drawing")
	check("evidence_rabbit" in Journal.found and Journal.evidence_count() == 6, "the child's drawing is evidence")
	game.document_view.close()
	# the lamp, from the assist view: buttons only
	await walk([[3.2, -24.7]])
	await use(room.lamp.global_position + Vector3(0, 0.9, 0), "lamp")
	var sv: ShadowView = game.shadow_view
	check(sv.visible, "the lamp opens the assist view")
	await _frames(3)
	for step in ["Right", "Right", "Right", "Closer"]:
		var button: Button
		for b in sv.find_children("*", "Button", true, false):
			if b.text == step and not b.disabled and button == null:
				button = b
		check(button != null, "an enabled '%s' button" % step)
		await _click(button)
		await _frames(2)
	check(room.puzzle.lamp == Vector2i(3, 1), "the buttons move the lamp to the right spot")
	check(await _until(func(): return room.lamp.position.distance_to(ShadowRoom.spot_position(Vector2i(3, 1))) < 0.01, 3.0), "the real lamp slides to the spot")
	var turns := sv.find_children("*", "Button", true, false).filter(func(b): return b.text == "Turn")
	check(turns.size() == 3, "each cut-out has a Turn button")
	for k in 6:
		turns = sv.find_children("*", "Button", true, false).filter(func(b): return b.text == "Turn")
		await _click(turns[2])
		await _frames(2)
	check(room.puzzle.rolls[2] == 0 and not room.puzzle.solved(), "the buttons turn the body right, and the rest is still wrong")
	await _key(KEY_ESCAPE)
	check(not sv.visible and not GameState.ui_open, "Esc closes the assist view")
	# the cut-outs, in the room: stand by each one and use it
	for i in [0, 1]:
		var piece: Node3D = room.pieces[i]
		var standing := Vector2(piece.global_position.x - 1.2, piece.global_position.z + 0.9)
		await walk([[standing.x, standing.y]])
		var wanted := (ShadowPuzzle.steps() - int(room.puzzle.rolls[i])) % ShadowPuzzle.steps()
		for k in wanted:
			await use(piece.global_position, "Turn the " + ShadowPuzzle.piece_name(i))
		check(room.puzzle.rolls[i] == 0, "using the %s turns it" % ShadowPuzzle.piece_name(i))
	check(room.puzzle.solved(), "lamp and cut-outs together make the rabbit")
	check(await _until(func(): return flag.call("rabbit_solved"), 4.0), "the rabbit solves the puzzle")
	check(room.meter_text.text == "100%", "the meter reads 100%")
	check(await _until(func(): return flag.call("door_007_open"), 9.0), "the pale wall opens")
	check(room.screen.position.y < -2.0, "the wall has sunk into the floor")
	# Door 007
	await walk([[3.0, -24.6], [1.0, -24.6], [0.0, -25.5], [0.0, -30.8]])
	check(LevelManager.current_objective().text == "Open Door 007", "the objective moves on to Door 007")
	await use(Vector3(-1.7, 1.0, -30.8), "door 007")
	await _frames(130)
	check(flag.call("door_007_entered"), "Door 007 opens once the pale wall has sunk")
	await walk([[-2.6, -30.8], [-6.0, -30.8]])
	check(LevelManager.current_objective().text == "Knock back to the study door", "the objective moves on to the knocking")
	await use(Vector3(-7.4, 0.9, -30.57), "note")
	check("evidence_knock" in Journal.found and Journal.evidence_count() == 7, "the knock note is evidence")
	game.document_view.close()
	var kd: KnockRoom = game.world.find_child("KnockDoor", true, false)
	await use(Vector3(-7.43, 1.28, -30.8), "knocker")
	var kv: KnockView = game.knock_view
	check(kv.visible, "the knocker opens the knocking view")
	check(await _until(func(): return kd.playing, 4.0) and await _until(func(): return not kd.playing, 8.0), "the door knocks the first pattern")
	kv.tap(100.0)
	kv.tap(100.9)
	check(kd.puzzle.round == 0 and kd.puzzle.misses == 1, "knocking slow when it was quick is a miss")
	check(await _until(func(): return kd.playing, 4.0) and await _until(func(): return not kd.playing, 8.0), "the door tries the same pattern again")
	for r in RhythmPuzzle.rounds():
		for t in RhythmPuzzle.times(r):
			kv.tap(200.0 + r * 10.0 + t + (0.04 if r % 2 == 1 else -0.03))
		check(await _until(func(): return kd.puzzle.round == r + 1, 3.0), "round %d is accepted" % (r + 1))
		if r < RhythmPuzzle.rounds() - 1:
			check(await _until(func(): return kd.playing, 5.0) and await _until(func(): return not kd.playing, 8.0), "the door knocks round %d" % (r + 2))
	check(await _until(func(): return flag.call("knock_solved"), 3.0), "four rounds solve the knocking")
	await _frames(120)
	check(not GameState.ui_open, "the knocking view closes by itself")
	check(await _until(func(): return flag.call("door_008_open"), 6.0), "the study door opens")
	check(kd.pivot.rotation.y > 1.5, "the study door has swung open")
	# Door 008
	await walk([[-3.0, -30.8], [0.0, -30.8]])
	check(LevelManager.current_objective().text == "Open Door 008", "the objective moves on to Door 008")
	await use(Vector3(1.7, 1.0, -30.8), "door 008")
	await _frames(130)
	check(flag.call("door_008_entered"), "Door 008 opens")
	await walk([[2.6, -30.8], [3.0, -31.2]])
	check(flag.call("house_seen"), "the count is heard on the way in")
	check(LevelManager.current_objective().text == "Work out where she is hiding", "the objective moves on to the hiding")
	await use(Vector3(2.7, 0.02, -31.9), "scrap")
	game.document_view.close()
	await walk([[3.7, -32.0]])
	await use(Vector3(3.7, 1.25, -33.29), "note")
	game.document_view.close()
	await walk([[3.4, -30.2], [5.9, -30.2], [5.9, -29.6]])
	await use(Vector3(5.7, 1.3, -28.5), "note")
	game.document_view.close()
	await walk([[6.3, -31.5]])
	await use(Vector3(6.5, 0.02, -32.25), "note")
	game.document_view.close()
	var hr: HidingRoom = game.world.find_child("HidingRoom", true, false)
	check(hr.notes_read().size() == 4, "four of the five notes are found")
	await walk([[6.3, -30.2], [5.4, -31.6], [4.6, -31.6]])
	await use(Vector3(4.6, 0.45, -32.08), "cupboard")
	check(await _until(func(): return flag.call("cupboard_open"), 2.0), "the stairs cupboard opens")
	await _frames(70)
	await use(Vector3(4.6, 0.3, -32.4), "note")
	game.document_view.close()
	check(hr.notes_read().size() == 5, "all five notes are found")
	await walk([[3.8, -31.6], [3.8, -30.0], [4.6, -30.0]])
	await use(Vector3(4.6, 0.74, -31.0), "notebook")
	var hv: HidingView = game.hiding_view
	check(hv.visible, "the notebook opens")
	await _frames(3)
	var crosses := hv.find_children("*", "Button", true, false).filter(func(b): return b.text == "Cross off")
	check(crosses.size() == 6, "every place can be crossed off")
	await _click(crosses[0])
	check(hr.puzzle.crossed.get("wardrobe", false), "the wardrobe is crossed off")
	await _frames(3)
	var picks := hv.find_children("*", "Button", true, false).filter(func(b): return b.text == "She's here")
	await _click(picks[2])
	check(not hr.found(), "the stairs cupboard is the wrong place")
	await _frames(3)
	picks = hv.find_children("*", "Button", true, false).filter(func(b): return b.text == "She's here")
	await _click(picks[3])
	check(await _until(func(): return flag.call("hiding_found"), 3.0), "the right place finds her")
	check(await _until(func(): return not GameState.ui_open, 4.0), "the notebook closes by itself")
	check(hr.shoe.visible, "a shoe turns up under the piano")
	await walk([[4.6, -30.2]])
	await use(Vector3(4.6, 0.06, -29.4), "shoe")
	check("evidence_shoe" in Journal.found and Journal.evidence_count() == 8, "the shoe is evidence")
	game.document_view.close()
	check(await _until(func(): return flag.call("door_009_open"), 10.0), "the pale wall gives way")
	check(hr.panel.position.y < -2.0, "the wall has sunk into the floor")
	# Door 009
	await walk([[2.6, -30.8], [0.0, -30.8], [0.0, -37.0]])
	check(LevelManager.current_objective().text == "Open Door 009", "the objective moves on to Door 009")
	await use(Vector3(-1.7, 1.0, -37.0), "door 009")
	await _frames(130)
	check(flag.call("door_009_entered"), "Door 009 opens")
	await walk([[-2.6, -37.0], [-3.2, -37.0]])
	check(LevelManager.current_objective().text == "Find the three hidden presents", "the objective moves on to the presents")
	var pr: PartyRoom = game.world.find_child("PartyRoom", true, false)
	await use(Vector3(-4.72, 0.91, -36.38), "the card")
	check(not pr.solved() and not game.document_view.visible, "the card will not open before the presents are found")
	# the three presents, each low on the floor, each reachable from a normal standing spot
	await walk([[-3.0, -37.0], [-2.9, -38.6]])
	await use(Vector3(-2.3, 0.1, -39.2), "present")
	check(PresentHunt.is_found("door") and PresentHunt.left() == 2 and not pr.solved(), "the present by the door is found, two to go")
	await walk([[-3.0, -38.8], [-6.2, -39.1]])
	await use(Vector3(-7.0, 0.1, -39.05), "present")
	check(PresentHunt.is_found("balloons") and PresentHunt.left() == 1, "the present under the balloons is found, one to go")
	await walk([[-6.5, -38.3]])
	check(not flag.call("card_decoded"), "the card is still shut with one present left")
	await use(Vector3(-6.9, 0.1, -37.3), "present")
	check(PresentHunt.solved(), "the present behind the chair is the last one")
	check(await _until(func(): return flag.call("card_decoded"), 3.0), "the third present opens the card")
	check(pr.flames.visible, "the candles are lit")
	check(await _until(func(): return flag.call("door_010_open"), 8.0), "the song carries on, and Door 010 opens")
	await walk([[-6.2, -39.1], [-3.0, -39.1], [-3.0, -37.0], [-3.4, -36.2]])
	await use(Vector3(-4.72, 0.91, -36.38), "the card")
	check("evidence_card" in Journal.found and Journal.evidence_count() == 9, "the card, with its three slips, is evidence")
	game.document_view.close()
	# Door 010
	await walk([[-3.0, -37.0], [0.0, -37.0]])
	check(LevelManager.current_objective().text == "Open Door 010", "the objective moves on to Door 010")
	await use(Vector3(1.7, 1.0, -37.0), "door 010")
	await _frames(130)
	check(flag.call("door_010_entered"), "Door 010 opens")
	await walk([[2.6, -37.0], [2.6, -36.2]])
	check(LevelManager.current_objective().text == "Make the little house match the floor plan", "the objective moves on to the dollhouse")
	await use(Vector3(3.2, 1.45, -34.52), "floor plan")
	check("floor_plan" in Journal.found, "the floor plan is in the journal")
	game.document_view.close()
	await walk([[2.6, -36.9]])
	await use(Vector3(4.0, 0.9, -36.32), "tiny door")
	check("evidence_miniature" in Journal.found and Journal.evidence_count() == 10, "the tiny door with the figure in it is evidence")
	game.document_view.close()
	var lr: LayoutRoom = game.world.find_child("LayoutRoom", true, false)
	var lift := func(id: String) -> Vector3:
		var top: float = {"bed": 0.5, "wardrobe": 1.6, "table": 0.75, "chair": 0.9, "lamp": 1.1, "shelf": 1.3}[id] * 0.17
		return lr.models[id].global_position + Vector3(0, top, 0)
	await walk([[2.6, -37.0]])
	await use(lift.call("wardrobe"), "wardrobe")
	check(lr.held == "" and lr.puzzle.cells["wardrobe"] == Vector2i(0, 2), "the glued wardrobe does not come away")
	await use(lift.call("lamp"), "Pick up the lamp")
	check(lr.held == "lamp", "using the lamp picks it up")
	var refused := not lr.place(Vector2i(0, 2))
	check(refused and lr.held == "lamp" and lr.puzzle.cells["lamp"] == Vector2i(1, 2), "the wardrobe's cell is taken, so the lamp stays in hand")
	lr.release()
	check(lr.held == "", "putting the lamp back leaves nothing in hand")
	for move in [["chair", Vector2i(1, 1)], ["bed", Vector2i(3, 2)], ["lamp", Vector2i(0, 0)], ["table", Vector2i(2, 1)]]:
		var id: String = move[0]
		await walk([[3.2, -37.0], [3.25, -38.1]])      # off to one side, so the glued shelf and the wardrobe do not stand in the way
		if lr.held == "":
			await use(lift.call(id), "Pick up the " + id)
		check(lr.held == id, "the %s is in hand" % id)
		var slot_at := LayoutRoom.model_pos(move[1])
		if id == "table":
			await walk([[3.2, -36.9]])      # straight along its row, past the chair that now stands at the front
		await use(Vector3(slot_at.x, 0.83, slot_at.z + lr.global_position.z), "Set the %s here" % id)
		check(lr.puzzle.cells[id] == move[1], "the %s is set down" % id)
		check(await _until(func(): return reals_settled(lr), 3.0), "its twin moves in the real room")
	check(await _until(func(): return flag.call("dollhouse_solved"), 4.0), "the house matches the plan")
	check(lr.figure.visible, "someone stands behind the glass")
	check(await _until(func(): return flag.call("door_011_open"), 12.0), "the pale wall gives way")
	check(lr.panel.position.y < -2.0, "the wall has sunk into the floor")
	check(LayoutPuzzle.new().standing() == 2, "the rules still start from the scrambled house")
	var ended := [false]
	game.world.finished.disconnect(game._ending)
	game.world.finished.connect(func(): ended[0] = true)
	await walk([[3.2, -37.0], [3.2, -38.6], [3.25, -39.4], [3.25, -40.6]])
	check(not ended[0], "Door 010's white alcove is no longer the way out")
	# Door 011
	await walk([[3.25, -39.4], [3.2, -38.6], [3.2, -37.0], [0.0, -37.0], [0.0, -45.0]])
	check(LevelManager.current_objective().text == "Open Door 011", "the objective moves on to Door 011")
	await use(Vector3(-1.7, 1.0, -45.0), "door 011")
	await _frames(130)
	check(flag.call("door_011_entered"), "Door 011 opens")
	await walk([[-2.6, -45.0], [-3.6, -44.3]])
	check(await _until(func(): return flag.call("reception_seen"), 2.0), "walking in is noticed")
	var ts: Turnstile = game.world.find_child("Turnstile", true, false)
	await walk([[-5.3, -45.0]])
	await use(Vector3(-5.8, 0.6, -45.1), "badge")
	check(not ts.is_open() and not flag.call("turnstile_passed"), "the turnstile wants a badge first")
	await walk([[-3.6, -44.3]])
	await use(Vector3(-3.55, 1.15, -43.16), "visitor badge")
	check(Inventory.has("visitor_badge"), "a visitor badge is taken")
	await walk([[-5.3, -45.0]])
	await use(Vector3(-5.8, 0.6, -45.1), "badge")
	check(not ts.is_open(), "with a badge but no name in the book, the turnstile stays shut")
	await walk([[-4.5, -44.2]])
	await use(Vector3(-4.5, 1.1, -43.1), "Sign the visitor book")
	check(flag.call("visitor_signed"), "the book is signed")
	await use(Vector3(-4.5, 1.1, -43.1), "Read the visitor book")
	check("evidence_visitor" in Journal.found and Journal.evidence_count() == 11, "the visitor book is evidence")
	game.document_view.close()
	await walk([[-5.3, -45.0]])
	await use(Vector3(-5.8, 0.6, -45.1), "badge")
	check(flag.call("turnstile_passed"), "the badge works once the book is signed")
	check(await _until(func(): return ts.blocker.disabled, 3.0), "the turnstile arm swings out of the way")
	check(await _until(func(): return flag.call("door_012_open"), 9.0), "the day ends and Door 012 opens")
	await walk([[-6.6, -45.0], [-8.4, -45.0]])
	check(not ended[0], "the light past the turnstile is no longer the way out")
	# Door 012
	await walk([[-6.6, -45.0], [-5.3, -45.0], [-3.0, -45.0], [0.0, -45.0]])
	check(LevelManager.current_objective().text == "Open Door 012", "the objective moves on to Door 012")
	await use(Vector3(1.7, 1.0, -45.0), "door 012")
	await _frames(130)
	check(flag.call("door_012_entered"), "Door 012 opens")
	await walk([[2.6, -45.0], [3.7, -45.0]])
	check(LevelManager.current_objective().text == "Find all six pairs", "the objective moves on to the pairs")
	var pairs: PairsRoom = game.world.find_child("PairsRoom", true, false)
	var card_at := func(i: int) -> Vector3: return pairs.global_position + PairsRoom.card_pos(i) + Vector3(0, 0.01, 0)
	var other := 1 if PairsPuzzle.picture(1) != PairsPuzzle.picture(0) else 2
	await use(card_at.call(0), "Turn the card over")
	await use(card_at.call(other), "Turn the card over")
	check(pairs.puzzle.miss_showing(), "two different cards stay up for a moment")
	check(await _until(func(): return not pairs.puzzle.is_face_up(0) and not pairs.puzzle.is_face_up(other), 3.0), "then they turn back by themselves")
	await use(card_at.call(0), "Turn the card over")
	player.look_toward(card_at.call(0))
	await _frames(3)
	check(player.focus is PairsCard and player.focus.prompt_text() == "", "a card that is up offers nothing to do")
	player.interact()
	check(pairs.puzzle.up == [0], "a card that is already up does not turn again")
	await use(card_at.call(PairsPuzzle.partner(0)), "Turn the card over")
	check(pairs.puzzle.pairs_found() == 1, "the first pair stays up")
	for i in PairsPuzzle.count():
		if not pairs.puzzle.is_face_up(i):
			await use(card_at.call(i), "Turn the card over")
			await use(card_at.call(PairsPuzzle.partner(i)), "Turn the card over")
	check(await _until(func(): return flag.call("pairs_solved"), 3.0), "all six pairs are found")
	var man := PairsPuzzle.layout().find("faceless")
	await use(card_at.call(man), "Read the back of the card")
	check("evidence_pairs" in Journal.found and Journal.evidence_count() == 12, "the man's card is evidence")
	game.document_view.close()
	check(await _until(func(): return flag.call("door_013_open"), 10.0), "the pale wall gives way and Door 013 opens")
	check(pairs.panel.position.y < -2.0, "the wall has sunk into the floor")
	await walk([[3.6, -43.4], [5.6, -43.4], [5.8, -45.0], [7.2, -45.0], [8.4, -45.0]])      # round the table and the chair with the cushion
	check(not ended[0], "the light past the cards is no longer the way out")
	# Door 013
	await walk([[7.2, -45.0], [5.8, -45.0], [5.6, -43.4], [3.6, -43.4], [2.6, -45.0], [0.0, -45.0], [0.0, -51.2]])
	check(LevelManager.current_objective().text == "Open Door 013", "the objective moves on to Door 013")
	await use(Vector3(-1.7, 1.0, -51.2), "door 013")
	await _frames(130)
	check(flag.call("door_013_entered"), "Door 013 opens")
	await walk([[-2.6, -51.2], [-3.4, -51.0]])
	check(LevelManager.current_objective().text == "Hide", "the objective is to hide")
	var cr: CoatRoom = game.world.find_child("CoatRoom", true, false)
	check(await _until(func(): return cr.state == CoatRoom.THERE, 16.0), "footsteps, the inner door opens, and something stands there")
	check(cr.shape.visible, "the shape is in the doorway")
	check(game.world.environment.ambient_light_energy < 0.3, "the office is dark")
	await walk([[-5.0, -51.2], [-6.1, -51.2]])
	check(await _until(func(): return not cr.shape.visible, 2.0), "walking up to it makes it go")
	check(cr.state != CoatRoom.THERE and not flag.call("coat_seen"), "and the moment starts again, with nothing lost")
	await walk([[-4.2, -50.6]])
	check(await _until(func(): return cr.state == CoatRoom.THERE, 16.0), "it comes back")
	await use(Vector3(-4.2, 0.35, -49.35), "Hide under the blanket")
	check(GameState.cutscene and player.eye_override >= 0.0, "under the blanket, low, and still")
	check(await _until(func(): return flag.call("coat_seen"), 14.0), "keeping still is enough: the lamp comes on")
	await _frames(40)
	check(not GameState.cutscene and player.eye_override < 0.0, "the player can move again")
	check(not cr.shape.visible and cr.lamp.light_energy > 1.0 and cr.coat.visible, "the shape is gone, the lamp is on, and the coat hangs on the door")
	await walk([[-5.8, -51.2]])
	await use(Vector3(-7.3, 1.3, -51.2), "Look at the coat")
	check("evidence_coat" in Journal.found and Journal.evidence_count() == 13, "the coat is evidence")
	game.document_view.close()
	check(flag.call("door_014_open"), "looking at the coat opens the way on")
	check(await _until(func(): return cr.blocker.disabled, 2.0), "the inner door opens onto the light")
	await walk([[-6.6, -51.2], [-8.4, -51.2]])
	check(not ended[0], "the light behind the inner door is no longer the way out")
	await walk([[-6.6, -51.2], [-2.6, -51.2], [0.0, -51.2]])
	await _door_014(ended)
	await _door_015(ended)
	await _door_016(ended)
	await _door_017(ended)
	await _door_018(ended)
	await _door_019(ended)
	await _door_020(ended)
	Narrative.clear()
	game.free()

