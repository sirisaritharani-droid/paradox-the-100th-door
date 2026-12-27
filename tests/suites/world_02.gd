extends TestBase
## World 2: the ruins scene, and (as doors are built) one playthrough function per door. `only=N` runs one door from the flags that lead to it.

const ARRIVAL_FLAGS := "world1_complete,door_021_open,world2_started,world2_arrived"

func _init() -> void:
	suite_name = "world_02"
	run_limit = 1300.0

func run(only: int) -> void:
	begin()
	var doors := {21: _door_021, 22: _door_022, 23: _door_023, 24: _door_024, 25: _door_025, 26: _door_026, 27: _door_027, 28: _door_028, 29: _door_029, 30: _door_030, 31: _door_031, 32: _door_032, 33: _door_033, 34: _door_034, 35: _door_035, 36: _door_036, 37: _door_037, 38: _door_038, 39: _door_039, 40: _door_040}
	if only > 0:
		if not doors.has(only):
			printerr("Door %d is not built yet" % only)
			_failed += 1
			finish()
			return
		await doors[only].call()
		finish()
		return
	await _test_scene()
	for n in doors:
		await doors[n].call()
	finish()

# --- helpers -----------------------------------------------------------------------------------------------------------

## The real game as it stands on reaching door n of World 2: World 1 finished, gone on, and every World 2 door before n done.
func _progress_w2(n: int, at := []) -> void:
	_progress_at(21)
	for f in ["world1_complete", "world2_started", "world2_arrived"]:
		GameState.flags[f] = true
	for level in LevelManager.levels:
		if level.id < 21 or level.id >= n:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	if n > 36:
		Inventory.add("crayon_stub")     # carried from Door 036 on
	GameState.player_transform = at if not at.is_empty() else Replay.start_transform(n)

## A point given in an arch's own frame (x along the wall, -z outward), as a world position.
func _at(area: String, x: float, z: float, y := 0.0) -> Vector3:
	var node: Node3D = game.world.get_node(area) if "/" in area else game.world.find_child(area, true, false)
	return node.to_global(Vector3(x, y, z))

func _walk_local(area: String, points: Array) -> void:
	var out := []
	for p in points:
		var w := _at(area, p[0], p[1])
		out.append([w.x, w.z])
	await walk(out)

func _level_checks(n: int) -> void:
	var level: Dictionary = LevelManager.levels[n - 1]
	check(int(level.id) == n and level.objectives.size() >= 3, "door %d has its objectives" % n)
	check(level.objectives.all(func(o): return String(o.get("hint", "")) != ""), "each with a hint")
	check(Replay.info(n).get("world", 1) == 2 and Replay.info(n).has("at"), "door %d has a replay entry with a landing spot" % n)

func _open_door(n: int) -> void:
	_progress_w2(n)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == n, "the current door is %d" % n)

## After door n is done: it was saved, and a replay of it starts fresh and can be left without harm.
func _after_door(n: int, solved_flag: String) -> void:
	var level: Dictionary = LevelManager.levels[n - 1]
	check(GameState.check(level.complete), "door %d is complete" % n)
	Narrative.clear()
	game.free()
	var real := GameState.flags.duplicate()
	var items := Inventory.items.duplicate()
	SaveManager.new_game()
	check(SaveManager.load_game() and GameState.has_flag(solved_flag) and GameState.check(level.complete), "door %d is saved" % n)
	Replay.start(n, null, false)
	check(Replay.active and not GameState.has_flag(solved_flag) and not GameState.check(level.complete) and Worlds.current() == 2, "a replay of door %d starts fresh in World 2" % n)
	await _start()
	await _frames(10)
	check(game.world.name == "Ruins" and LevelManager.current_level().get("id") == n, "and loads the ruins at door %d" % n)
	check(LevelManager.current_objective().text == level.objectives[0].text, "with the first objective")
	Narrative.clear()
	game.free()
	Replay.leave(false)
	check(GameState.flags.keys() == real.keys() and Inventory.items == items, "leaving the replay puts everything back")
	Replay.headless = false
	Replay.finish_delay = 6.0

# --- the doors ---------------------------------------------------------------------------------------------------------

func _door_021() -> void:
	_level_checks(21)
	_progress_w2(21, Worlds.info(2).arrival)
	await _start()
	await _frames(5)
	check(LevelManager.current_objective().text == "Walk to the first arch", "the first thing to do is walk to the arch")
	await walk([[0.0, 17.0], [0.0, 12.0], [-8.66, 5.0], [-12.3, 7.1]])
	check(GameState.has_flag("door_021_entered"), "coming up to the arch counts")
	await use(_at("Arch021", 0.0, 0.2, 1.3), "gate")
	check(not GameState.has_flag("door_022_open"), "the gate stays shut without the sun")
	# the evidence, low on the post
	await _walk_local("Arch021", [[-1.3, 1.5]])
	await use(_at("Arch021", -1.3, 0.5, 0.35), "scratch")
	check("evidence_first_sun" in Journal.found, "the first sun is evidence")
	game.document_view.close()
	await _walk_local("Arch021", [[0.0, 2.2], [2.3, 2.2]])
	await use(_at("Arch021", 2.3, 1.2, 1.0), "clay sun")
	check(Inventory.has("clay_sun") and GameState.has_flag("sun_taken"), "the sun is taken")
	await _walk_local("Arch021", [[0.0, 1.6]])
	await use(_at("Arch021", 0.0, 0.2, 1.3), "Set the sun")
	check(not Inventory.has("clay_sun") and GameState.has_flag("door_022_open"), "the sun goes into the gate")
	await _frames(200)
	var eye: MeshInstance3D = game.world.find_child("Arch022", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the next arch's eye lights")
	await _walk_local("Arch021", [[0.0, 0.0]])
	await _after_door(21, "sun_taken")

func _test_scene() -> void:
	SaveManager.new_game()
	for f in ARRIVAL_FLAGS.split(","):
		GameState.flags[f] = true
	await _start()
	var world: Node = game.world
	check(world.name == "Ruins", "World 2 loads from its flags")
	for n in [21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40]:
		check(world.find_child("Arch%03d" % n, true, false) != null, "arch %d is in its court" % n)
	check(world.find_child("Eye", true, false) != null, "the arches have their eyes")
	var stars: Scatter = world.get_node("Sky/Stars")
	check(stars.places.size() == 320 and stars.places.all(func(t): return t.origin.length() > 100.0), "the stars are up in the sky")
	check(world.find_children("*", "MultiMeshInstance3D", true, false).all(func(m): return m is Scatter and not m.places.is_empty()), "every batched mesh keeps its places")
	# Yellow is Mara's. Nothing in the ruins may be yellow unless it is in the group mara_yellow.
	var yellow := 0
	for m in world.find_children("*", "MeshInstance3D", true, false):
		if m.is_in_group("mara_yellow"):
			continue
		var mats: Array = [m.material_override]
		for i in m.get_surface_override_material_count():
			mats.append(m.get_surface_override_material(i))
		for mat in mats:
			if mat is BaseMaterial3D and (_is_yellow(mat.albedo_color) or (mat.emission_enabled and _is_yellow(mat.emission))):
				yellow += 1
				printerr("  yellow: ", m.get_path())
	check(yellow == 0, "nothing in the ruins is yellow")
	for lamp in world.find_children("*", "Label3D", true, false):
		check(lamp.is_in_group("mara_yellow") or not _is_yellow(lamp.modulate), "labels are not yellow, unless they are hers")
	Narrative.clear()
	game.free()

func _is_yellow(c: Color) -> bool:
	return c.s > 0.35 and c.v > 0.25 and c.h > 0.09 and c.h < 0.21

func _court_height(n: int) -> float:
	return 12.0 if n >= 36 else (8.0 if n >= 31 else (4.0 if n >= 26 else 0.0))

## Down the stair behind an arch, from the replay spot to just inside the room.
func _go_down(n: int, area: String) -> void:
	var gate := "%s/Gate%03d" % ["Terrace4_Archive" if n >= 36 else ("Terrace3_MovingHalls" if n >= 31 else ("Terrace2_RiverTerrace" if n >= 26 else "Terrace1_OuterCourt")), n]
	await _walk_local(gate, [[0.0, 1.4]])
	await use(_at(gate, 0.0, 0.15, 1.4), "Open Door %03d" % n)
	await _frames(120)
	check(GameState.has_flag("door_%03d_entered" % n), "the stone in the arch goes down")
	await _walk_local(area, [[0.0, -0.6], [0.0, -7.5], [2.5, -7.5], [5.0, -7.5]])
	check(game.world.get_node(area).visible and absf(player.global_position.y - _court_height(n) + 3.0) < 0.15, "down in the room of Door %03d" % n)

## Back up the stair to the court, which is what finishes the door.
func _go_up(n: int, area: String) -> void:
	await _walk_local(area, [[5.0, -7.5], [0.0, -7.5], [0.0, -0.6], [0.0, 1.6]])
	await _frames(5)
	check(GameState.has_flag("door_%03d_open" % (n + 1)), "back up in the court, the next door opens")
	check(absf(player.global_position.y - _court_height(n)) < 0.15, "on the court floor again")

func _door_022() -> void:
	# the rules
	var p := LampGrid.new()
	check(p.lit.size() == 9 and not p.solved(), "nine lamps, not all lit")
	check(p.par() == 5 and p.solution().size() == 5, "five taps is the shortest answer")
	var before := p.lit.duplicate()
	check(p.press(4).size() == 5 and p.press(0).size() == 3 and p.press(1).size() == 4, "a lamp flips itself and the ones beside it")
	for i in [1, 0, 4]:
		p.press(i)
	check(p.lit == before and p.press(9).is_empty(), "twice is the same as never, and there is no tenth lamp")
	for i in p.solution():
		p.press(i)
	check(p.solved(), "the solution lights all nine")
	_level_checks(22)
	await _open_door(22)
	await _go_down(22, "Room022_Lamps")
	var room: LampRoom = game.world.find_child("LampRoom", true, false)
	check(room != null and room.puzzle.lit == LampGrid.new().lit, "the lamps start as laid out")
	check(GameState.has_flag("eva_022_said"), "E.V.A. speaks in the room")
	var aisle := 6.15
	for i in LampGrid.new().solution():
		var at := LampRoom.lamp_pos(i)
		await _walk_local("Room022_Lamps", [[aisle, -8.7], [at.x - 1.2, -8.7], [at.x - 1.2, at.z]])
		aisle = at.x - 1.2
		await use(room.get_node("Lamp%d" % i).global_position + Vector3(0, 0.8, 0), "lamp")
	check(room.puzzle.solved() and GameState.has_flag("lamps_lit"), "all nine are lit")
	check(range(9).all(func(i): return room.get_node("Lamp%d/Fire" % i).visible), "and all nine burn")
	await _walk_local("Room022_Lamps", [[aisle, -8.7], [5.5, -8.7]])
	await _go_up(22, "Room022_Lamps")
	await _after_door(22, "lamps_lit")

func _door_023() -> void:
	# the rules
	var p := StoneSlide.new()
	check(p.blocks.size() == 6 and p.width == 4 and p.height == 5 and not p.solved(), "six stones in a tray of four by five")
	check(p.blocks[0].w == 2 and p.blocks[0].h == 2, "the sun-stone is the big one")
	var par := p.par()
	check(par >= 14 and par <= 18 and p.solution().size() == par, "the shortest way out is 14 to 18 moves, found %d" % par)
	check(not p.can_move(0, Vector2i(-1, 0)) and not p.can_move(0, Vector2i(0, -1)), "no stone leaves the tray")
	check(not p.can_move(0, Vector2i(1, 0)) and not p.move(0, Vector2i(1, 0)) and p.moves == 0, "or moves into another")
	for m in p.solution():
		check(p.move(m[0], m[1]), "each move of the solution is allowed")
	check(p.solved() and p.moves == par and p.block_at(Vector2i(1, 4)) == 0, "the sun-stone ends over the gap")
	_level_checks(23)
	await _open_door(23)
	GameState.flags.erase("eva_022_said")
	await _go_down(23, "Room023_Gate")
	check(not GameState.has_flag("eva_022_said"), "the room next door stays quiet")
	check(not game.world.get_node("Room022_Lamps").visible, "and is not drawn")
	var room: SlideRoom = game.world.find_child("SlideRoom", true, false)
	check(room.counter.text == "Moves 0   Fewest %d" % par, "the frame counts the moves and shows the fewest")
	check(GameState.has_flag("eva_023_said"), "E.V.A. speaks in the room")
	await _walk_local("Room023_Gate", [[10.3, -7.5]])
	var cell := func(c: Vector2i) -> Vector3: return room.get_node("Cell%d_%d" % [c.x, c.y]).global_position
	var first := true
	for m in StoneSlide.new().solution():
		var b: Dictionary = room.puzzle.blocks[m[0]]
		var dir: Vector2i = m[1]
		await use(cell.call(Vector2i(b.x, b.y)), "Choose the stone")
		if first:
			await use(cell.call(Vector2i(b.x, b.y)), "Let go")
			await use(cell.call(Vector2i(b.x, b.y)), "Choose the stone")
			first = false
		var into := Vector2i(b.x + (b.w if dir.x > 0 else (-1 if dir.x < 0 else 0)), b.y + (b.h if dir.y > 0 else (-1 if dir.y < 0 else 0)))
		await use(cell.call(into), "Slide it here")
		await _frames(20)
	check(room.puzzle.solved() and room.puzzle.moves == par and GameState.has_flag("stone_free"), "the sun-stone is free in %d moves" % par)
	await _frames(100)
	await _walk_local("Room023_Gate", [[5.0, -7.5]])
	await _go_up(23, "Room023_Gate")
	var eye: MeshInstance3D = game.world.find_child("Arch024", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the fourth arch's eye lights")
	await _after_door(23, "stone_free")
	# loaded again with the door done: the sun-stone is still out
	_progress_w2(24, Replay.start_transform(23))
	await _start()
	await _frames(5)
	check(game.world.find_child("SlideRoom", true, false).puzzle.solved(), "a loaded game finds the sun-stone already out")
	Narrative.clear()
	game.free()

func _door_024() -> void:
	# the rules: a head in view never moves, one out of view turns, and when all have turned they go back
	var r := WatcherRules.new(8)
	var seen := [true, true, true, true, false, false, false, false]
	check(not r.step(1.0, seen) and r.turned[0] == 0.0 and r.turned[4] > 0.0 and r.turned[4] < 1.0, "only the heads out of view turn")
	check(not r.step(60.0, seen) and r.turned[4] == 1.0 and r.turned[0] == 0.0, "they stop when they face you")
	check(r.step(60.0, [false, false, false, false, true, true, true, true]) and r.turned.max() == 0.0 and r.caught == 1, "all turned: they all go back")
	var cam := Transform3D(Basis.IDENTITY, Vector3(0, 1.6, 0))
	check(WatcherRules.in_view(cam, Vector3(0, 2, -5), 1.3, 0.75) and not WatcherRules.in_view(cam, Vector3(0, 2, 5), 1.3, 0.75) and not WatcherRules.in_view(cam, Vector3(9, 2, -2), 1.3, 0.75), "in front is in view; behind or past the edge is not")
	_level_checks(24)
	var calm: bool = Settings.values.calm_scares
	Settings.values.calm_scares = false
	await _open_door(24)
	await _go_down(24, "Room024_Watchers")
	var hall: WatcherHall = game.world.find_child("WatcherHall", true, false)
	check(hall.heads.size() == 8, "eight watchers")
	check(GameState.has_flag("eva_024_said"), "E.V.A. speaks in the hall")
	await _walk_local("Room024_Watchers", [[12.0, -7.5]])
	await _frames(60)
	check(hall.rules.turned[7] == 0.0 and hall.rules.turned[6] == 0.0, "the ones ahead, in view, have not moved")
	check(hall.rules.turned[0] > 0.0 and hall.rules.turned[1] > 0.0, "the ones behind have begun to turn")
	var ahead: float = hall.heads[7].rotation.y
	await _frames(30)
	check(hall.heads[7].rotation.y == ahead, "a head in view holds still")
	var before := player.global_position
	player.look_toward(_at("Room024_Watchers", 4.0, -7.5, -1.4))
	check(await _until(func(): return hall.rules.caught == 1, 8.0), "keep looking back and every head turns: the lights flicker")
	check(hall.dimmed and player.global_position.distance_to(before) < 0.1, "the player is not moved")
	check(await _until(func(): return not hall.dimmed, 4.0), "and the light comes back")
	Settings.values.calm_scares = true
	hall.rules.turned.fill(1.0)
	check(await _until(func(): return hall.rules.caught == 2, 3.0) and not hall.dimmed, "with Calm scares the lights stay on")
	Settings.values.calm_scares = calm
	await _walk_local("Room024_Watchers", [[20.0, -7.5]])
	await _frames(10)
	check(GameState.has_flag("watchers_passed"), "the far arch is reached: the hall can always be walked through")
	await _walk_local("Room024_Watchers", [[12.0, -7.5]])
	await _go_up(24, "Room024_Watchers")
	await _after_door(24, "watchers_passed")

func _door_025() -> void:
	_level_checks(25)
	await _open_door(25)
	var gate := "Terrace1_OuterCourt/Gate025"
	var area := "Room025_Boats"
	await _walk_local(gate, [[0.0, 1.4]])
	await use(_at(gate, 0.0, 0.15, 1.4), "Open Door 025")
	await _frames(120)
	await _walk_local(area, [[0.0, -0.6], [-0.7, -2.2]])
	var run: BoatRun = game.world.find_child("BoatRun", true, false)
	check(game.world.get_node(area).visible and run.rain.emitting, "rain falls in the arcade")
	check(not game.world.get_node("Terrace2_RiverTerrace").find_children("*", "OmniLight3D", true, false).size() > 2, "the river terrace has at most two real lights")
	await use(_at(area, 0.35, -2.2, 0.52), "Take the paper boat")
	check(Inventory.has("paper_boat") and GameState.has_flag("boat_taken"), "the boat is taken")
	await _walk_local(area, [[0.2, -3.5]])
	await use(_at(area, 1.2, -3.5, 0.4), "Put the boat in the water")
	check(not Inventory.has("paper_boat") and GameState.has_flag("boat_floating"), "the boat is in the water")
	var z0 := run.boat.position.z
	await _frames(60)
	check(run.boat.position.z < z0 - 0.3, "it floats on by itself")
	check(await _until(func(): return GameState.has_flag("boat_arrived"), 20.0), "it goes over the lip at the end")
	await _frames(20)
	check(not GameState.has_flag("door_026_open"), "the way up waits for the player")
	await _walk_local(area, [[0.2, -15.1]])
	check(await _until(func(): return GameState.has_flag("door_026_open"), 3.0), "having followed it, the slab at the head of the stair opens")
	await use(_at(area, 1.2, -15.1, 0.22), "boat's side")
	check("evidence_boat" in Journal.found, "her name on the boat is evidence")
	game.document_view.close()
	await _frames(180)
	await _walk_local(area, [[-0.6, -16.0], [-0.6, -23.4], [0.0, -26.5]])
	check(absf(player.global_position.y - 4.0) < 0.15 and game.world.get_node("Terrace2_RiverTerrace").visible, "up the stair and onto the river terrace")
	var eye: MeshInstance3D = game.world.find_child("Arch026", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the sixth arch's eye is lit")
	await _after_door(25, "boat_floating")

func _door_026() -> void:
	# the rules: a piece stays only in its own place
	var r := MuralPieces.new()
	check(r.cols == 3 and r.rows == 2 and r.placed.size() == 6 and not r.solved(), "six pieces, none placed")
	var homes := range(6).map(func(i): return r.slot_of(i))
	homes.sort()
	check(homes == range(6), "every place on the wall has its own piece")
	check(not r.place(0, (r.slot_of(0) + 1) % 6) and not r.placed[0], "a wrong place is refused")
	check(r.place(0, r.slot_of(0)) and not r.place(0, r.slot_of(0)), "a right piece stays, once")
	for i in range(1, 6):
		r.place(i, r.slot_of(i))
	check(r.solved(), "all six make the picture")
	_level_checks(26)
	await _open_door(26)
	await _go_down(26, "Room026_Mural")
	var room: MuralRoom = game.world.find_child("MuralRoom", true, false)
	check(GameState.has_flag("eva_026_said"), "E.V.A. speaks in the hall")
	await _walk_local("Room026_Mural", [[10.3, -7.5]])
	var piece := func(i: int) -> Node3D: return room.get_node("Piece%d" % i)
	var slot := func(i: int) -> Vector3: return room.get_node("Slot%d" % i).global_position
	var tape: Node3D = room.get_node("Tape")
	check(not tape.visible, "there is no tape yet")
	var home: Vector3 = piece.call(0).position
	await use(piece.call(0).global_position, "Pick up the piece")
	await use(piece.call(0).global_position, "Put it back")
	await use(piece.call(0).global_position, "Pick up the piece")
	await use(slot.call((room.puzzle.slot_of(0) + 1) % 6), "Set it here")
	await _frames(40)
	check(not room.puzzle.placed[0] and piece.call(0).position.distance_to(home) < 0.02 and room.held < 0, "a wrong piece drops back into the tray")
	for i in 6:
		await use(piece.call(i).global_position, "Pick up the piece")
		await use(slot.call(room.puzzle.slot_of(i)), "Set it here")
		await _frames(30)
		check(room.puzzle.placed[i] and GameState.has_flag("mural_piece_%d" % i), "piece %d clicks in and stays" % i)
	check(GameState.has_flag("mural_done"), "the mural is whole")
	check(range(6).all(func(i): return piece.call(i).global_position.distance_to(slot.call(room.puzzle.slot_of(i))) < 0.05), "each piece in its place")
	await _frames(60)
	await use(tape.global_position, "tape")
	check("evidence_tape" in Journal.found, "the tape is evidence")
	game.document_view.close()
	await _walk_local("Room026_Mural", [[5.0, -7.5]])
	await _go_up(26, "Room026_Mural")
	var eye: MeshInstance3D = game.world.find_child("Arch027", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the seventh arch's eye lights")
	await _after_door(26, "mural_done")
	# loaded again with the door done: the mural is still whole
	_progress_w2(27, Replay.start_transform(26))
	await _start()
	await _frames(5)
	room = game.world.find_child("MuralRoom", true, false)
	check(room.puzzle.solved() and room.get_node("Tape").visible, "a loaded game finds the mural whole")
	Narrative.clear()
	game.free()

func _door_027() -> void:
	# the rules: how far off the line a point is
	var line := ChalkLine.new()
	check(line.points.size() >= 5 and line.length() > 55.0, "a long line with three turns")
	check(line.distance(line.points[0]) < 0.001 and line.distance((line.points[1] + line.points[2]) * 0.5) < 0.001, "on the line is no distance")
	check(absf(line.distance(Vector2(10.0, -4.5)) - 3.0) < 0.001, "three metres beside it is three metres")
	check(line.brightness(0.3) < line.brightness(2.0) and line.brightness(2.0) < line.brightness(4.0), "it glows brighter the further you stray")
	_level_checks(27)
	await _open_door(27)
	Inventory.add("flashlight")
	player.light.visible = true
	var world: Node = game.world
	var usual: float = world.environment.ambient_light_energy
	await _go_down(27, "Room027_Gallery")
	var hall: GalleryHall = world.find_child("GalleryHall", true, false)
	await _frames(90)
	check(GameState.has_flag("eva_027_said"), "E.V.A. speaks in the gallery")
	check(not player.light.visible and player.light_out, "the torch goes out")
	check(world.environment.ambient_light_energy < 0.05, "and the gallery is black")
	await _walk_local("Room027_Gallery", [[12.0, -7.5]])
	await _frames(20)
	var on_line := hall.glow()
	await _walk_local("Room027_Gallery", [[12.0, -4.0]])
	await _frames(20)
	check(hall.glow() > on_line + 1.0, "off the line it brightens")
	var points := []
	for i in range(1, line.points.size()):
		points.append([line.points[i].x, line.points[i].y])
	await _walk_local("Room027_Gallery", [[13.0, -7.5]] + points)
	check(hall.passes == 2, "something tall passed twice")
	await use(_at("Room027_Gallery", GalleryHall.DOOR_X, -7.5, -1.6), "pale door")
	check(await _until(func(): return GameState.has_flag("door_028_open"), 6.0), "the pale door leads back up to the court")
	await _frames(90)
	check(absf(player.global_position.y - 4.0) < 0.15 and not GameState.cutscene, "standing in the court")
	check(player.light.visible and not player.light_out and absf(world.environment.ambient_light_energy - usual) < 0.01, "with the torch and the moonlight back")
	var eye: MeshInstance3D = world.find_child("Arch028", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the eighth arch's eye lights")
	await _after_door(27, "gallery_crossed")

func _door_028() -> void:
	# the rules
	var p := FerryPuzzle.new()
	check(p.names == ["rabbit", "fox", "lettuce"] and p.par() == 7 and not p.solved(), "three to take across, seven crossings at best")
	check(not p.cross() and p.boat == 0 and p.crossings == 0 and p.meal == [1, 0], "leaving the fox with the rabbit is refused")
	check(p.board(1) and not p.board(2), "the boat holds one")
	check(not p.cross() and p.meal == [0, 2], "and so is the rabbit with the lettuce")
	check(p.land() and p.board(0) and p.cross() and p.boat == 1 and p.aboard == 0, "the rabbit can go first")
	check(p.land() and not p.board(1) and p.cross() and not p.solved(), "he can row back alone")
	_level_checks(28)
	await _open_door(28)
	await _go_down(28, "Room028_Ferry")
	var room: FerryRoom = game.world.find_child("FerryRoom", true, false)
	check(GameState.has_flag("eva_028_said"), "E.V.A. speaks in the hall")
	await _walk_local("Room028_Ferry", [[FerryRoom.TABLE_X - 1.15, -7.5]])
	var figure := func(i: int): await use(room.get_node("Figure%d" % i).global_position + Vector3(0, 0.14, 0), p.names[i])
	var row := func():
		var side := 1 - room.puzzle.boat
		await use(room.to_global(Vector3(-0.42, FerryRoom.TOP, (1.0 if side == 1 else -1.0))), "Row across")
		await _frames(90)
	await row.call()
	await _frames(90)
	check(room.puzzle.boat == 0 and room.puzzle.crossings == 0 and not room.busy, "a bad crossing snaps back")
	check(room.get_node("Boat").position.distance_to(room.boat_spot(0)) < 0.01, "boat and all")
	# rabbit over, back; fox over, rabbit back; lettuce over, back; rabbit over
	for trip in [[0, -1], [-1, -1], [1, -1], [-1, 0], [2, -1], [-1, -1], [0, -1]]:
		var load: int = trip[0] if trip[0] >= 0 else trip[1]
		if load >= 0:
			await figure.call(load)
			await _frames(30)
			check(room.puzzle.aboard == load, "the %s is aboard" % p.names[load])
		await row.call()
		if load >= 0:
			await figure.call(load)
			await _frames(30)
	check(room.puzzle.solved() and room.puzzle.crossings == 7 and GameState.has_flag("ferry_done"), "all three are across in seven")
	check(range(3).all(func(i): return room.get_node("Figure%d" % i).position.z > 0.5), "standing on the other bank")
	await _walk_local("Room028_Ferry", [[5.0, -7.5]])
	await _go_up(28, "Room028_Ferry")
	var eye: MeshInstance3D = game.world.find_child("Arch029", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the ninth arch's eye lights")
	await _after_door(28, "ferry_done")
	_progress_w2(29, Replay.start_transform(28))
	await _start()
	await _frames(5)
	check(game.world.find_child("FerryRoom", true, false).puzzle.solved(), "a loaded game finds them across")
	Narrative.clear()
	game.free()

func _door_029() -> void:
	_level_checks(29)
	await _open_door(29)
	await _go_down(29, "Room029_Square")
	var square: FairSquare = game.world.find_child("FairSquare", true, false)
	var crowd: Scatter = square.get_node("Crowd/Bodies")
	check(crowd.places.size() >= 200 and crowd.multimesh.instance_count == crowd.places.size(), "hundreds of stone people, found %d" % crowd.places.size())
	check(crowd.places.all(func(t): return t.origin.y < -2.9 and t.origin.x > 3.75), "each standing on the square's floor")
	check(not GameState.has_flag("eva_029_said") and not square.get_node("StairLamps").visible, "E.V.A. waits, and the way up is unlit")
	var eye := func() -> float: return player.camera.global_position.y - player.global_position.y
	check(absf(eye.call() - Player.EYE) < 0.05, "eyes at their usual height")
	await _walk_local("Room029_Square", [[FairSquare.CHILD.x, -7.5], [FairSquare.CHILD.x, FairSquare.CHILD.y + 1.2]])
	check(GameState.has_flag("figure_found"), "the small figure is found")
	check(await _until(func(): return absf(eye.call() - FairSquare.HIGH) < 0.05, 6.0), "and the player is lifted to see over the crowd")
	check(GameState.has_flag("eva_029_said") and square.get_node("StairLamps").visible, "E.V.A. speaks and the way up is lit")
	await use(square.get_node("Child").global_position + Vector3(0, 0.75, 0), "mitten")
	check("evidence_mitten" in Journal.found, "the mitten is evidence")
	game.document_view.close()
	await _walk_local("Room029_Square", [[FairSquare.CHILD.x, -7.5], [5.0, -7.5]])
	await _go_up(29, "Room029_Square")
	check(await _until(func(): return absf(eye.call() - Player.EYE) < 0.05 and player.eye_override < 0.0, 5.0), "set down again on the way out")
	var eye_mesh: MeshInstance3D = game.world.find_child("Arch030", true, false).get_node("Eye")
	check(eye_mesh.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the tenth arch's eye lights")
	await _after_door(29, "figure_found")

## Every way of laying the tray's pieces that gets the stone home, as sets of the pieces it actually touches.
func _roll_answers(p: RollingStone, left: Array, found: Dictionary) -> void:
	var r := p.run()
	if r.home:
		var used: Array = r.used.filter(func(c): return not p.fixed.has(c)).map(func(c): return "%s%s" % [c, p.grid[c]])
		used.sort()
		found[",".join(used)] = used.size()
	for i in left.size():
		if left.find(left[i]) != i:
			continue
		for cell in r.path:      # a piece the stone never reaches changes nothing
			if p.place(cell, left[i]):
				var rest := left.duplicate()
				rest.remove_at(i)
				_roll_answers(p, rest, found)
				p.take(cell)

func _door_030() -> void:
	# the rules
	var p := RollingStone.new()
	check(p.width == 6 and p.height == 5 and p.tray.size() == 4 and p.fixed.size() == 3, "a board of six by five, three carved wedges, four loose pieces")
	check(not p.run().home, "the empty board does not reach the bowl")
	var found := {}
	_roll_answers(p, p.tray.duplicate(), found)
	check(found.size() == 1 and found.values()[0] == 4, "exactly one layout works, and it uses all four: %s" % [found.keys()])
	check(p.grid.size() == 3 and not p.place(p.fixed.keys()[0], "R") and not p.take(p.fixed.keys()[0]), "the carved wedges cannot be moved or covered")
	_level_checks(30)
	await _open_door(30)
	await _go_down(30, "Room030_Rolling")
	var room: RollingBoard = game.world.find_child("RollingBoard", true, false)
	check(GameState.has_flag("eva_030_said"), "E.V.A. speaks in the room")
	await _walk_local("Room030_Rolling", [[RollingBoard.WALL - 1.4, -7.5]])
	var piece := func(i: int) -> Node3D: return room.get_node("Piece%d" % i)
	var slot := func(c: Vector2i) -> Vector3: return room.get_node("Slot%d_%d" % [c.x, c.y]).global_position
	var knob: Vector3 = room.get_node("Knob").global_position
	await use(knob, "Roll")
	check(await _until(func(): return not room.rolling, 10.0) and not GameState.has_flag("stone_in_bowl"), "a bare board drops the stone, and it goes back to the top")
	check(room.ball.position.distance_to(room.start_spot()) < 0.01, "back at the start")
	await use(piece.call(0).global_position, "Pick up")
	await use(slot.call(Vector2i(2, 0)), "Place it here")
	await _frames(20)
	await use(piece.call(0).global_position, "Take it back")
	await _frames(20)
	check(room.puzzle.grid.size() == 3, "a placed piece can be taken back")
	# the answer: ramps at the start and near the bowl, the bridge in the middle, the other ramp at the right
	for step in [[0, Vector2i(0, 0)], [3, Vector2i(3, 3)], [2, Vector2i(5, 3)], [1, Vector2i(4, 4)]]:
		await use(piece.call(step[0]).global_position, "Pick up")
		await use(slot.call(step[1]), "Place it here")
		await _frames(20)
	await use(knob, "Roll")
	check(await _until(func(): return GameState.has_flag("stone_in_bowl"), 12.0), "the stone reaches the bowl")
	await _walk_local("Room030_Rolling", [[5.0, -7.5]])
	await _go_up(30, "Room030_Rolling")
	var eye: MeshInstance3D = game.world.find_child("Arch031", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("ruin_eye_on.tres"), "the eleventh arch's eye lights")
	# the way up to the third terrace is open now
	var slab: Node3D = game.world.find_child("Slab031", true, false)
	check(await _until(func(): return not slab.visible, 6.0), "the slab across the stair goes down")
	var mid := Vector2(48.76, 28.15)
	await walk([[mid.x, mid.y - 7.0], [mid.x + 8.0, mid.y - 3.0], [mid.x + 14.0, mid.y], [mid.x + 30.0, mid.y], [mid.x + 40.0, mid.y]])
	check(absf(player.global_position.y - 8.0) < 0.15 and game.world.get_node("Terrace3_MovingHalls").visible, "up the stair and onto the third terrace")
	await _after_door(30, "stone_in_bowl")

func _door_031() -> void:
	# the rules: closing by how far, never nearer than a hand's width outside the shoulders
	check(NarrowingHall.half_for(0.0, 0.0) == NarrowingHall.OPEN and is_equal_approx(NarrowingHall.half_for(1.0, 0.0), NarrowingHall.TIGHT), "open at the start, narrow at the end")
	check(NarrowingHall.TIGHT > 0.27 and NarrowingHall.half_for(1.0, 1.5) > 1.77, "the walls stop short of the player, wherever they stand")
	_level_checks(31)
	await _open_door(31)
	await _go_down(31, "Room031_Narrowing")
	var hall: NarrowingHall = game.world.find_child("NarrowingHall", true, false)
	check(GameState.has_flag("eva_031_said"), "E.V.A. speaks in the hall")
	await _walk_local("Room031_Narrowing", [[5.0, -7.5], [16.0, -7.5]])
	await _frames(150)
	var half := hall.half
	check(half < 3.0 and half > 1.0, "half way, the walls have come in: %.2f" % half)
	await _frames(120)
	check(is_equal_approx(hall.half, half), "standing still, nothing closes further")
	await _walk_local("Room031_Narrowing", [[8.0, -7.5]])
	await _frames(60)
	check(is_equal_approx(hall.half, half), "nor walking back")
	await _walk_local("Room031_Narrowing", [[27.5, -7.5]])
	check(await _until(func(): return hall.half < 0.4, 5.0) and hall.height < 2.2, "at the end it is just wider than the player, ceiling at head height")
	var at := hall.to_local(player.global_position)
	check(absf(at.z + 7.5) + 0.27 < hall.half and not GameState.has_flag("narrow_crossed"), "and the player is not touched")
	await _walk_local("Room031_Narrowing", [[30.0, -7.5]])
	check(GameState.has_flag("narrow_crossed"), "reaching the lit door ends it")
	check(await _until(func(): return is_equal_approx(hall.half, NarrowingHall.OPEN), 8.0), "everything slides back out")
	await _walk_local("Room031_Narrowing", [[5.0, -7.5]])
	await _go_up(31, "Room031_Narrowing")
	await _after_door(31, "narrow_crossed")

func _door_032() -> void:
	# the rules: three against three, then one against one, finds any of the nine
	for heavy in SeesawPuzzle.COUNT:
		var p := SeesawPuzzle.new(heavy)
		var first := p.weigh([0, 1, 2], [3, 4, 5])
		var group: Array = [0, 1, 2] if first < 0 else ([3, 4, 5] if first > 0 else [6, 7, 8])
		var second := p.weigh([group[0]], [group[1]])
		var found: int = group[0] if second < 0 else (group[1] if second > 0 else group[2])
		check(p.used == 2 and found == heavy and p.guess(found), "two weighings find pebble %d" % heavy)
	var q := SeesawPuzzle.new(4)
	for i in 3:
		q.weigh([0], [1])
	check(not q.can_weigh() and q.weigh([4], [0]) == 0 and q.used == 3, "no fourth weighing")
	check(not q.guess(2) and q.heavy != 2 and q.used == 0, "a wrong name starts again with another heavy one")
	_level_checks(32)
	await _open_door(32)
	await _go_down(32, "Room032_Seesaw")
	var room: SeesawRoom = game.world.find_child("SeesawRoom", true, false)
	check(GameState.has_flag("eva_032_said"), "E.V.A. speaks in the hall")
	await _walk_local("Room032_Seesaw", [[6.9, -7.5]])
	var pan := [null, room.get_node("PanL"), room.get_node("PanR")]
	var put := func(i: int, side: int):
		await use(room.pebble(i).global_position, "Pick up the pebble")
		await _frames(20)
		await use(room.to_global(pan[side].position + Vector3(-0.2, 0.02, 0)), "Put it in the pan")
		await _frames(25)
	var weigh := func() -> int:
		await use(room.get_node("Knob").global_position, "Weigh")
		check(await _until(func(): return not room.weighing, 8.0), "the seesaw comes back level")
		await _frames(25)
		return room.last
	for i in [0, 1, 2]:
		await put.call(i, SeesawRoom.LEFT)
	for i in [3, 4, 5]:
		await put.call(i, SeesawRoom.RIGHT)
	var first: int = await weigh.call()
	for i in [0, 1, 2, 3, 4, 5]:
		await use(room.pebble(i).global_position, "Back to the shelf")
		await _frames(25)
	var group: Array = [0, 1, 2] if first < 0 else ([3, 4, 5] if first > 0 else [6, 7, 8])
	await put.call(group[0], SeesawRoom.LEFT)
	await put.call(group[1], SeesawRoom.RIGHT)
	var second: int = await weigh.call()
	var found: int = group[0] if second < 0 else (group[1] if second > 0 else group[2])
	await weigh.call()
	check(room.on(SeesawRoom.SHELF).size() == 9 and not room.puzzle.can_weigh(), "after the third weighing the pebbles go back on the shelf")
	var wrong := (found + 1) % 9
	await use(room.pebble(wrong).global_position, "Pick up")
	await _frames(20)
	await use(room.get_node("Bell").global_position, "Name it")
	check(not GameState.has_flag("heavy_found") and room.puzzle.used == 0, "a wrong name is not accepted, and the weighings come back")
	found = room.puzzle.heavy
	await _frames(25)
	await use(room.pebble(found).global_position, "Pick up")
	await _frames(20)
	await use(room.get_node("Bell").global_position, "Name it")
	check(GameState.has_flag("heavy_found"), "naming the heavy one ends it")
	await _walk_local("Room032_Seesaw", [[5.0, -7.5]])
	await _go_up(32, "Room032_Seesaw")
	await _after_door(32, "heavy_found")

func _door_033() -> void:
	_level_checks(33)
	await _open_door(33)
	await _go_down(33, "Room033_Garden")
	var garden: GardenRoom = game.world.find_child("GardenRoom", true, false)
	check(GameState.has_flag("eva_033_said"), "E.V.A. speaks in the garden")
	var vase: Vector3 = garden.get_node("Vase").global_position
	await _walk_local("Room033_Garden", [[8.1, -7.5]])
	await use(vase + Vector3(0, 0.3, 0), "Look at the vase")
	check(not GameState.has_flag("flower_placed") and not garden.get_node("Vase/Set").visible, "the vase waits for its flower")
	await use(garden.get_node("PressedFlower").global_position, "pressed flower")
	check("evidence_flower" in Journal.found, "the pressed flower is evidence")
	game.document_view.close()
	await _walk_local("Room033_Garden", [[8.1, -9.6], [10.3, -10.0]])
	await use(garden.get_node("Loose").global_position, "Pick up the flower")
	check(Inventory.has("stone_flower") and GameState.has_flag("flower_taken") and not garden.get_node("Loose").visible, "the loose flower is picked up")
	await _walk_local("Room033_Garden", [[8.1, -9.6], [8.1, -7.5]])
	await use(vase + Vector3(0, 0.3, 0), "Put the flower in the vase")
	check(not Inventory.has("stone_flower") and GameState.has_flag("flower_placed") and garden.get_node("Vase/Set").visible, "it goes back in the vase")
	await _frames(300)
	check(garden.lamps().all(func(l): return absf(wrapf(l.rotation.y - garden.toward_vase(l), -PI, PI)) < 0.05), "every lamp turns toward the vase")
	await _walk_local("Room033_Garden", [[5.0, -7.5]])
	await _go_up(33, "Room033_Garden")
	await _after_door(33, "flower_placed")

## Every way of finishing the drawing from where it stands, by trying them all.
func _stroke_answer(p: OneStroke) -> Array:
	if p.solved():
		return p.path.duplicate()
	for to in p.points.size():
		if p.can_go(to):
			p.path.append(to)
			var found := _stroke_answer(p)
			p.path.pop_back()
			if not found.is_empty():
				return found
	return []

func _door_034() -> void:
	# the rules
	var p := OneStroke.new()
	check(p.points.size() == 5 and p.lines.size() == 9, "nine lines joining five points")
	var odd := range(5).filter(func(i): return p.lines.filter(func(l): return i in l).size() % 2 == 1)
	check(odd.size() == 2 and p.here() in odd, "two points are odd, and the lit start is one")
	var answer := _stroke_answer(p)
	check(answer.size() == 10 and answer[-1] in odd and answer[-1] != answer[0], "there is a way from the lit start, ending at the other: %s" % [answer])
	check(p.go(answer[1]) and not p.go(p.here()) and p.go(answer[0]) and p.path.size() == 1, "a line cannot be drawn twice, and going back takes it away")
	_level_checks(34)
	await _open_door(34)
	await _go_down(34, "Room034_OneLine")
	var drawing: StrokeFloor = game.world.find_child("StrokeFloor", true, false)
	check(GameState.has_flag("eva_034_said"), "E.V.A. speaks in the hall")
	var tap := func(i: int, expected: String):
		var at := StrokeFloor.spot(drawing.puzzle.points[i])
		await _walk_local("Room034_OneLine", [[at.x - 0.9, at.z]])
		await use(drawing.get_node("Point%d" % i).global_position + Vector3(0, 0.02, 0), expected)
	await tap.call(answer[1], "Draw a line to here")
	await tap.call(answer[0], "Take the last line back")
	check(drawing.puzzle.path.size() == 1, "one line taken back")
	for i in range(1, answer.size()):
		await tap.call(answer[i], "Draw a line to here")
	check(GameState.has_flag("house_drawn"), "the house is drawn")
	check(range(9).all(func(i): return drawing.get_node("Line%d" % i).visible), "every line is lit")
	await _walk_local("Room034_OneLine", [[5.0, -7.5]])
	await _go_up(34, "Room034_OneLine")
	await _after_door(34, "house_drawn")

func _hanoi(count: int, from: int, to: int, spare: int, out: Array) -> void:
	if count == 0:
		return
	_hanoi(count - 1, from, spare, to, out)
	out.append([from, to])
	_hanoi(count - 1, spare, to, from, out)

func _door_035() -> void:
	# the rules
	var p := RingTower.new()
	check(p.par() == 15, "the fewest moves, found by search, is fifteen")
	check(p.lift(0) and p.drop(1) and p.moves == 1 and p.lift(0) and not p.drop(1) and p.poles[0] == [4, 3, 2] and p.moves == 1, "a bigger ring will not sit on a smaller one")
	check(p.lift(0) and p.drop(0) and p.moves == 1 and not p.lift(2), "putting one back is not a move, and an empty pole gives nothing")
	var answer := []
	_hanoi(4, 0, 2, 1, answer)
	var q := RingTower.new()
	for m in answer:
		q.lift(m[0])
		q.drop(m[1])
	check(q.solved() and q.moves == 15, "fifteen moves finish it")
	_level_checks(35)
	await _open_door(35)
	await _go_down(35, "Room035_Rings")
	var room: RingRoom = game.world.find_child("RingRoom", true, false)
	check(GameState.has_flag("eva_035_said"), "E.V.A. speaks in the room")
	await _walk_local("Room035_Rings", [[RingRoom.TABLE_X - 1.1, -7.5]])
	var tap := func(pole: int, expected: String):
		await use(room.get_node("Pole%d" % pole).global_position + Vector3(0, 0.25, 0), expected)
		await _until(func(): return not room.moving, 3.0)
		await _frames(2)
	await tap.call(0, "Lift the top ring")
	await tap.call(1, "Set the ring here")
	await tap.call(0, "Lift the top ring")
	await tap.call(1, "Set the ring here")
	check(room.puzzle.poles == [[4, 3, 2], [1], []] and room.ring(2).position.distance_to(room.rest(2)) < 0.01, "the bigger ring comes back")
	await tap.call(1, "Lift the top ring")
	await tap.call(0, "Set the ring here")
	check(room.puzzle.poles[0] == [4, 3, 2, 1] and room.get_node("Count").text.contains("Moves: 2") and room.get_node("Count").text.contains("15"), "the counter counts, and shows the fewest")
	for m in answer:
		await tap.call(m[0], "Lift the top ring")
		await tap.call(m[1], "Set the ring here")
	check(GameState.has_flag("rings_moved") and room.puzzle.poles[2] == [4, 3, 2, 1], "all four rings are on the right pole")
	var slab: Node3D = game.world.find_child("Slab036", true, false)
	check(slab.visible, "the stair to the fourth terrace is still shut")
	await _walk_local("Room035_Rings", [[5.0, -7.5]])
	await _go_up(35, "Room035_Rings")
	check(await _until(func(): return not slab.visible, 6.0), "its slab goes down")
	await walk([[96.0, 41.0], [100.0, 43.0], [100.0, 52.0], [100.0, 64.0], [100.0, 80.0]])
	check(absf(player.global_position.y - 12.0) < 0.2 and game.world.get_node("Terrace4_Archive").visible, "up the long stair and onto the fourth terrace")
	await _after_door(35, "rings_moved")

func _door_036() -> void:
	_level_checks(36)
	await _open_door(36)
	await _go_down(36, "Room036_Crayons")
	var room: CrayonRoom = game.world.find_child("CrayonRoom", true, false)
	check(GameState.has_flag("eva_036_said"), "E.V.A. speaks in the room")
	var strokes: Array = room.get_node("Drawings").get_children()
	check(strokes.size() > 30 and strokes.all(func(s): return not s.visible), "the walls are bare")
	await _walk_local("Room036_Crayons", [[7.5, -6.9]])
	await use(room.get_node("Stub").global_position, "Take the yellow stub")
	check(Inventory.has("crayon_stub") and "evidence_crayon_stub" in Journal.found and not room.get_node("Stub").visible, "the stub is taken, and is evidence")
	await _frames(100)
	check(room.drawing and strokes[0].visible and not strokes[-1].visible, "the drawing starts slowly")
	check(await _until(func(): return not room.drawing, 20.0) and strokes.all(func(s): return s.visible), "and finishes, and stops")
	await _walk_local("Room036_Crayons", [[5.0, -7.5]])
	await _go_up(36, "Room036_Crayons")
	await _after_door(36, "stub_taken")

func _door_037() -> void:
	_level_checks(37)
	check(Narrative.lines.child_daddy.voice != Narrative.lines.eva_037.voice, "the child is not E.V.A.'s voice")
	await _open_door(37)
	await _go_down(37, "Room037_Calling")
	var hall: CallingHall = game.world.find_child("CallingHall", true, false)
	check(GameState.has_flag("eva_037_said"), "E.V.A. speaks in the hall")
	await _frames(200)
	check(hall.calls >= 1 and hall.get_node("Call").position.distance_to(hall.calling_from()) < 0.01, "a voice calls from the next arch")
	check(hall.gate(0, 0).position.y < -2.0 and hall.gate(0, 1).position.y == 0.0 and hall.gate(0, 2).position.y == 0.0, "only the arch it calls from opens")
	await _walk_local("Room037_Calling", [[11.5, -10.8], [14.2, -10.8]])
	check(hall.reached == 1 and hall.calling_from().z > -5.0, "the voice moves on")
	await _frames(170)
	check(hall.gate(1, 2).position.y < -2.0 and hall.gate(1, 0).position.y == 0.0, "the second way opens")
	await _walk_local("Room037_Calling", [[20.5, -4.2], [23.0, -4.2], [24.0, -7.5]])
	check(not hall.get_node("Figure").visible, "no one yet")
	await _walk_local("Room037_Calling", [[30.0, -7.5]])
	check(hall.get_node("Figure").visible, "someone small stands across the bridge")
	check(await _until(func(): return not hall.get_node("Figure").visible, 8.0), "and steps out of view")
	await _walk_local("Room037_Calling", [[44.6, -7.5]])
	check(GameState.has_flag("voice_followed") and absf(player.global_position.y - 9.0) < 0.15, "the bridge ends at the lit door")
	await _walk_local("Room037_Calling", [[24.0, -7.5], [23.0, -4.2], [20.5, -4.2], [14.0, -10.8], [11.5, -10.8], [5.0, -7.5]])
	await _go_up(37, "Room037_Calling")
	await _after_door(37, "voice_followed")

func _door_038() -> void:
	# the rules
	var p := TwoWalls.new()
	check(p.differences.size() == 4, "four differences")
	check(p.tap(Vector2(0.0, 1.3)) == -1 and p.tap(Vector2(-1.6, 1.35)) == -1 and p.found.is_empty(), "the same things do nothing")
	for i in 4:
		check(p.tap(p.at(i)) == i and p.tap(p.at(i)) == -1, "difference %d is found once" % i)
	check(p.solved(), "and then it is done")
	_level_checks(38)
	await _open_door(38)
	await _go_down(38, "Room038_TwoWalls")
	var room: WallsRoom = game.world.find_child("WallsRoom", true, false)
	check(GameState.has_flag("eva_038_said"), "E.V.A. speaks in the hall")
	var point := func(copy: bool, uv: Vector2, expected: String):
		var at := WallsRoom.spot(copy, uv)
		await _walk_local("Room038_TwoWalls", [[at.x, at.z + (-1.3 if copy else 1.3)]])
		await use(room.to_global(at), expected)
	await _walk_local("Room038_TwoWalls", [[6.0, -7.5]])
	await point.call(false, Vector2(-2.05, -0.08), "Read the corner")
	check("evidence_two_walls" in Journal.found, "her words are evidence")
	game.document_view.close()
	await point.call(false, Vector2(0.0, 1.3), "Point at this")
	await point.call(true, Vector2(-1.6, 1.35), "Point at this")
	check(room.puzzle.found.is_empty() and not room.get_node("Drawing/Ring0").visible, "pointing at what is the same does nothing")
	await _walk_local("Room038_TwoWalls", [[8.5, -7.5]])
	await point.call(false, room.puzzle.at(0), "Point at this")
	check(room.puzzle.found == [0] and room.get_node("Drawing/Ring0").visible and room.get_node("Copy/Ring0").visible, "a ring marks it on both walls")
	for i in [1, 2, 3]:
		await _walk_local("Room038_TwoWalls", [[8.5, -7.5]])
		await point.call(i % 2 == 1, room.puzzle.at(i), "Point at this")
		check(room.puzzle.found.size() == i + 1, "difference %d found" % i)
	check(GameState.has_flag("differences_found"), "all four are found")
	check(await _until(func(): return room.get_node("Copy").position.y < -3.3, 8.0), "the stone wall opens")
	await _walk_local("Room038_TwoWalls", [[8.0, -7.5], [5.0, -7.5]])
	await _go_up(38, "Room038_TwoWalls")
	await _after_door(38, "differences_found")

func _door_039() -> void:
	_level_checks(39)
	await _open_door(39)
	await _go_down(39, "Room039_Pinned")
	var room: PinnedRoom = game.world.find_child("PinnedRoom", true, false)
	check(GameState.has_flag("eva_039_said"), "E.V.A. speaks in the hall")
	check(Inventory.has("crayon_stub"), "the stub is still carried")
	check(game.world.find_child("Sheets", true, false).places.size() > 300, "hundreds of sheets")
	var ledge: Vector3 = room.get_node("Ledge").get_child(0).global_position
	var pin: Vector3 = room.get_node("Pin").get_child(0).global_position
	await _walk_local("Room039_Pinned", [[8.0, -7.5], [15.2, -7.5]])
	check(room.get_node("Pin").prompt_text() == "" and not room.get_node("Sheet/Drawing").visible, "nothing to pin yet")
	await use(ledge, "Take the blank sheet")
	check(Inventory.has("blank_sheet") and not room.get_node("Sheet").visible, "the sheet is taken")
	await use(ledge, "Use the stub")
	check(GameState.has_flag("line_drawn") and room.get_node("Sheet/Drawing").visible, "one press draws on it")
	await use(pin, "Pin it up")
	check(GameState.has_flag("sheet_pinned") and not Inventory.has("blank_sheet") and Inventory.has("crayon_stub"), "it is pinned, and the stub is kept")
	check("evidence_pinned" in Journal.found, "the drawing is evidence")
	check(await _until(func(): return room.get_node("Sheet").transform.is_equal_approx(room.on_wall), 4.0), "the sheet hangs on the pin")
	await _walk_local("Room039_Pinned", [[8.0, -7.5], [5.0, -7.5]])
	await _go_up(39, "Room039_Pinned")
	await _after_door(39, "sheet_pinned")

## Stands the player 1.1 m on one side of a floor spot, whichever side is clear, and uses it.
func _use_on_floor(room: GuardianRoom, node: Node3D, height: float, expected: String) -> void:
	var there := node.position
	var taken: Array = room.puzzle.pillars() + room.puzzle.crystals()
	for i in room.puzzle.at.size():
		taken.append(room.puzzle.mirror_cell(i))
	for side in [Vector3(0, 0, 1.15), Vector3(0, 0, -1.15), Vector3(1.15, 0, 0), Vector3(-1.15, 0, 0)]:
		var stand: Vector3 = there + side
		if taken.any(func(c): return GuardianRoom.spot(c).distance_to(stand) < 0.75):
			continue
		game.player.global_position = room.to_global(Vector3(stand.x, GuardianRoom.FLOOR + 0.05, stand.z))
		game.player.velocity = Vector3.ZERO
		await _frames(6)
		game.player.look_toward(room.to_global(there + Vector3(0, height, 0)))
		await _frames(3)
		if game.player.focus and game.player.focus.prompt_text().contains(expected):
			break
	await use(room.to_global(there + Vector3(0, height, 0)), expected)

func _solve_stage(room: GuardianRoom, stage: int) -> void:
	check(await _until(func(): return room.puzzle.stage == stage and room.playing(), 20.0), "stage %d is set out" % (stage + 1))
	var goal: Array = room.puzzle.stages[stage].solution
	var fewest := room.puzzle.par()
	check(fewest == [2, 3, 4][stage], "stage %d takes %d moves at the fewest" % [stage + 1, fewest])
	for i in goal.size():
		var target := int(goal[i])
		if room.puzzle.at[i] == target:
			continue
		var number: int = room.puzzle.mirrors()[i].stops.map(func(s): return int(s)).find(target)
		await _use_on_floor(room, room.get_node("Mirrors/Mirror%d" % i), 0.7, "Choose this mirror")
		check(room.chosen == i and room.get_node("Stops/Stop0").visible, "mirror %d is chosen and its stops show" % i)
		await _use_on_floor(room, room.get_node("Stops/Stop%d" % number), 0.02, "Slide the mirror here")
		await _until(func(): return room.puzzle.at[i] == target, 3.0)
		await _frames(70)
	check(room.puzzle.moves == fewest or GameState.has_flag("guardian_lit"), "solved in the fewest moves")
	check(await _until(func(): return GameState.has_flag(GuardianRoom.SOLVED[stage]), 5.0), "stage %d is solved" % (stage + 1))

func _mirror_rules() -> void:
	var p := MirrorHall.new()
	for stage in 3:
		p.start(stage)
		check(not p.solved() and p.par() == [2, 3, 4][stage], "stage %d starts unsolved, with par %d" % [stage + 1, [2, 3, 4][stage]])
		var routes := {}
		var list := p.mirrors()
		for n in int(pow(5, list.size())):
			var k := n
			var cells := {}
			for i in list.size():
				p.at[i] = int(list[i].stops[k % 5])
				k /= 5
				cells[p.mirror_cell(i)] = true
			if cells.size() == list.size() and p.solved():
				routes[str(p.trace().points)] = true
		check(routes.size() == 1, "stage %d has one path of light that solves it" % (stage + 1))

func _door_040() -> void:
	_mirror_rules()
	_level_checks(40)
	await _open_door(40)
	await _go_down(40, "Room040_Guardian")
	var room: GuardianRoom = game.world.find_child("GuardianRoom", true, false)
	check(GameState.has_flag("eva_040_said"), "E.V.A. speaks in the hall")
	check(not GameState.has_flag("guardian_woken") and room.lamp.light_energy == 0.0, "his lamp is dark")
	await _walk_local("Room040_Guardian", [[7.0, -7.5], [7.0, -11.0]])
	await _frames(90)
	check(absf(room.neck.rotation.y) > 0.05, "his head turns to follow")
	await _walk_local("Room040_Guardian", [[9.0, -17.0]])
	await _frames(200)
	check(GameState.has_flag("guardian_woken") and room.lamp.light_energy > 1.0, "crossing to him wakes the lamp")
	check(room.puzzle.stage == 0 and not room.puzzle.solved() and room.get_node("Beam/Strip0").visible, "a beam crosses the floor")
	check(room.get_node("Stops/Stop0").prompt_text() == "", "no stops until a mirror is chosen")
	var last: Vector3 = room.beam_points()[-1]
	check(absf(last.z - (GuardianRoom.FIRST_ROW_Z + 0.7)) < 0.01, "the beam runs right to the edge of the floor")
	for stage in 3:
		await _solve_stage(room, stage)
	check(GameState.has_flag("guardian_lit"), "all three stages are done")
	await _the_archive(room)

func _the_archive(room: GuardianRoom) -> void:
	var ended := [false]
	game.world.finished.disconnect(game._ending)
	game.world.finished.connect(func(): ended[0] = true)
	var door: Node3D = room.get_node("RoundDoor")
	var shut := door.position.x
	check(await _until(func(): return door.position.x > shut + 3.8, 15.0), "he kneels and the round door rolls open")
	check(room.torso.position.y < 0.5, "he has knelt")
	game.player.global_position = room.to_global(Vector3(7.0, -2.95, -31.5))
	await _walk_local("Room040_Guardian", [[7.0, -34.4], [10.25, -34.4], [10.25, -36.4]])
	check(not GameState.cutscene and not GameState.has_flag("archive_seen"), "through the round door, not yet in")
	game.player.global_position = room.to_global(Vector3(10.25, -2.95, -37.6))
	check(await _until(func(): return GameState.cutscene, 2.0), "coming in, the camera is held")
	check(not room.get_node("Archive/Signature").visible, "nothing is given away before it turns")
	check(await _until(func(): return GameState.has_flag("archive_seen"), 14.0) and not GameState.cutscene, "and let go again")
	var archive: Node3D = room.get_node("Archive")
	check(room.get_node("GreatSheet/Sheet").visible and archive.get_node("Signature").visible and archive.get_node("Drawn0").visible and not archive.get_node("Carved0").visible, "the walls are drawn, and signed")
	check(absf(angle_difference(game.player.rotation.y, room.global_rotation.y)) < 0.1, "the player was turned to face it")
	check(room.get_node("FarCover").visible and not GameState.has_flag("archive_read"), "the far door is covered")
	# walking on toward the far door, the sheet cannot be passed by: it opens by itself
	await _walk_local("Room040_Guardian", [[10.25, -40.5]])
	check(not game.document_view.visible, "not opened from across the room")
	game.player.global_position = room.to_global(Vector3(10.25, -2.95, -41.5))
	check(await _until(func(): return game.document_view.visible, 3.0), "coming near opens the great sheet")
	check("evidence_archive" in Journal.found and not GameState.has_flag("archive_read"), "it is evidence, and not read until it is closed")
	game.document_view.close()
	check(await _until(func(): return GameState.has_flag("archive_read"), 3.0), "closing it counts")
	check(await _until(func(): return GameState.has_flag("eva_040_after_said") or not room.get_node("FarCover").visible, 6.0), "the far door clears")
	await _walk_local("Room040_Guardian", [[12.6, -41.6], [12.6, -46.6], [10.25, -46.9]])
	check(not GameState.has_flag("world2_complete"), "not over yet")
	await _walk_local("Room040_Guardian", [[10.25, -48.2]])
	check(await _until(func(): return ended[0], 20.0), "the end moment, and then the card")
	check(GameState.has_flag("world2_complete") and GameState.has_flag("door_041_open"), "World 2 is complete")
	check(SaveManager.load_game() and Worlds.card_pending() == 2, "saved: loading comes back to the card")
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var words := " | ".join(card.find_children("*", "Label", true, false).map(func(l): return l.text))
	check(words.contains("World 2 is complete.") and words.contains("World 3 is coming") and words.contains("60 doors left") and words.contains("Evidence  "), "the card: %s" % words)
	check(card.find_child("Cursor", true, false) != null and card.find_child("GoOn", true, false) == null, "a cursor at its edge, and no way on yet")
	card.free()
	await _after_door(40, "world2_complete")
