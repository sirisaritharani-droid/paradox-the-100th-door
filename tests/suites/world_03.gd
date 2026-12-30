extends TestBase
## World 3: the prison scene, arriving in it and saving there. As doors are built, each gets a playthrough function here
## and `only=N` runs that door from the flags that lead to it.

func _init() -> void:
	suite_name = "world_03"
	run_limit = 1200.0    # seconds; grows with each door

func run(only: int) -> void:
	begin()
	var doors := {41: _door_041, 42: _door_042, 43: _door_043, 44: _door_044, 45: _door_045, 46: _door_046, 47: _door_047, 48: _door_048, 49: _door_049, 50: _door_050, 51: _door_051, 52: _door_052, 53: _door_053, 54: _door_054, 55: _door_055, 56: _door_056, 57: _door_057, 58: _door_058, 59: _door_059, 60: _door_060}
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
	await _test_arrival()
	for n in doors:
		await doors[n].call()
	finish()

## The real game as it stands on reaching door n of World 3: Worlds 1 and 2 done, gone on, and every World 3 door before n done.
## Door 041 starts at the arrival spot, the others where a replay of them would.
func _progress_w3(n := 41) -> void:
	_progress_after_world2()
	GameState.flags["world3_started"] = true
	if n > 41:
		GameState.flags["world3_arrived"] = true
	for level in LevelManager.levels:
		if level.id < 41 or level.id >= n:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	var arrival: Array = Worlds.info(3).arrival
	GameState.player_transform = arrival.duplicate() if n == 41 else Replay.start_transform(n)

## A point in a cell door's own frame (x along the ring wall, -z outward), as a world position.
func _at(n: int, x: float, z: float, y := 0.0) -> Vector3:
	return game.world.find_child("Cell%03d" % n, true, false).to_global(Vector3(x, y, z))

func _walk_local(n: int, points: Array) -> void:
	await walk(points.map(func(p):
		var w := _at(n, p[0], p[1])
		return [w.x, w.z]))

func _level_checks(n: int) -> void:
	var level: Dictionary = LevelManager.levels[n - 1]
	var steps := 6 if n == 60 else 3     # the last door has a step for each board
	check(int(level.id) == n and level.objectives.size() == steps, "door %d has %d objectives" % [n, steps])
	check(level.objectives.all(func(o): return String(o.get("hint", "")) != ""), "each with a hint")
	check(Replay.info(n).get("world", 1) == 3 and Replay.info(n).has("at"), "door %d has a replay entry with a landing spot" % n)
	check(ResourceLoader.exists("res://assets/audio/voice/eva_%03d.ogg" % n), "door %d has its E.V.A. recording" % n)

## Opens the cell door from the ring, then goes down the passage into the room.
func _go_in(n: int) -> void:
	await _walk_local(n, [[0.0, 1.5]])
	await use(_at(n, 0.0, 0.0, 1.6), "Open Door %03d" % n)
	await _frames(120)
	check(GameState.has_flag("door_%03d_entered" % n), "the cell door slides down")
	await _walk_local(n, [[0.0, -0.6], [0.0, -7.5], [2.5, -7.5], [5.0, -7.5]])

## Back out to the ring, which is what finishes the door.
func _go_out(n: int) -> void:
	await _walk_local(n, [[5.0, -7.5], [0.0, -7.5], [0.0, -0.6], [0.0, 1.6]])
	await _frames(5)
	check(GameState.has_flag("door_%03d_open" % (n + 1)), "back out on the ring, the next door opens")
	var eye: MeshInstance3D = game.world.find_child("Cell%03d" % (n + 1), true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("prison_lamp_on.tres"), "and its lamp lights")

## After door n is done: it was saved, and a replay of it starts fresh and can be left without harm.
func _after_door(n: int, solved_flag: String) -> void:
	var level: Dictionary = LevelManager.levels[n - 1]
	check(GameState.check(level.complete), "door %d is complete" % n)
	Narrative.clear()
	game.free()
	var real := GameState.flags.duplicate()
	SaveManager.new_game()
	check(SaveManager.load_game() and GameState.has_flag(solved_flag) and GameState.check(level.complete), "door %d is saved" % n)
	Replay.start(n, null, false)
	check(Replay.active and not GameState.has_flag(solved_flag) and not GameState.check(level.complete) and Worlds.current() == 3, "a replay of door %d starts fresh in World 3" % n)
	await _start()
	await _frames(10)
	check(game.world.name == "Prison" and LevelManager.current_level().get("id") == n, "and loads the prison at door %d" % n)
	check(LevelManager.current_objective().text == level.objectives[0].text, "with the first objective")
	Narrative.clear()
	game.free()
	Replay.leave(false)
	check(GameState.flags.keys() == real.keys(), "leaving the replay puts everything back")
	Replay.headless = false
	Replay.finish_delay = 6.0

# --- the doors ---------------------------------------------------------------------------------------------------------

func _door_041() -> void:
	_level_checks(41)
	_progress_w3(41)
	GameState.flags["world3_arrived"] = true
	await _start()
	await _frames(5)
	check(LevelManager.current_objective().text == "Walk to the first cell door", "the first thing to do is walk to the cell")
	var room: Node3D = game.world.get_node("Room041_SwitchOn")
	await _walk_local(41, [[0.0, 1.5]])
	check(GameState.has_flag("door_041_near") and not room.visible, "coming up to the door counts, and the room is not shown yet")
	await _go_in(41)
	var computer: SwitchRoom = room.get_node("SwitchRoom")
	var environment: Environment = game.world.environment
	check(room.visible and environment.ambient_light_energy < 0.4, "a dark room")
	check(not computer.get_node("Drawing").visible and computer.lamp.light_energy < 0.2, "with the computer asleep")
	await _walk_local(41, [[9.3, -6.6]])
	await use(_at(41, 10.42, -6.5, 0.98), "Press the big button")
	check(GameState.has_flag("switched_on"), "the button is pressed")
	check(await _until(func(): return computer.lamp.light_energy > 1.3 and computer.get_node("Drawing").visible, 8.0), "the screen wakes, then the lamps")
	check(computer.get_node("Strips").visible and game.world.get_node("Ring1_Saved/Wake").visible, "and the ring outside")
	await _walk_local(41, [[9.3, -7.5]])
	await use(_at(41, 10.83, -7.5, 2.0), "Look at the picture")
	check("evidence_first_file" in Journal.found, "the first saved picture is evidence")
	game.document_view.close()
	await _go_out(41)
	await _after_door(41, "switched_on")

func _test_scene() -> void:
	_progress_w3()
	GameState.flags["world3_arrived"] = true
	await _start()
	var world: Node3D = game.world
	var arrival: Array = Worlds.info(3).arrival
	check(Worlds.current() == 3 and world.name == "Prison", "World 3 loads from its flags")
	check(player.global_position.distance_to(Vector3(arrival[0], arrival[1], arrival[2])) < 0.3, "the player is at the arrival spot")
	check(LevelManager.current_level().get("id") == 41, "the current door is 41")
	for n in range(41, 61):
		var cell: Node = world.find_child("Cell%03d" % n, true, false)
		check(cell != null and cell.has_node("Eye") and int(cell.get_node("Eye").get_meta("number")) == n, "cell %d has its door and lamp" % n)
	var lamp := func(n: int) -> String: return world.find_child("Cell%03d" % n, true, false).get_node("Eye").material_override.resource_path
	check(lamp.call(41).ends_with("prison_lamp_on.tres") and lamp.call(42).ends_with("prison_lamp_off.tres"), "only the first cell's lamp is lit")
	# light and size
	for area in ["Ring1_Saved", "Ring2_Deleted", "Ring3_Copies", "Ring4_Locked", "Tower"]:
		var node: Node = world.get_node(area)
		check(node.find_children("*", "OmniLight3D", true, false).size() <= 2, "%s has at most two real lights" % area)
		check(node.find_children("*", "", true, false).size() < 1500, "%s stays under the node budget" % area)
	check(world.find_children("*", "DirectionalLight3D", true, false).is_empty(), "no sun or moon in here")
	check(world.find_children("*", "", true, false).size() < 12000, "the prison stays under the node budget")
	# Yellow is Mara's. Nothing in the prison may be yellow unless it is in the group mara_yellow.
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
	check(yellow == 0, "nothing in the prison is yellow")
	check(world.find_children("*", "Label3D", true, false).all(func(l): return not _is_yellow(l.modulate)), "no label is yellow")
	# the lens looks for the player
	var lens: Node3D = world.get_node("Tower/Lens")
	check(await _until(func(): return lens.basis.z.angle_to(player.global_position - lens.global_position) < 0.2, 8.0), "the lens turns to the player")
	# walking: up to the first cell, and nowhere outside the block
	var first: Node3D = world.find_child("Cell041", true, false)
	var front := first.to_global(Vector3(0, 0, 1.4))
	await walk([[front.x, front.z]])
	check(absf(player.global_position.y) < 0.15, "on the floor at the first cell")
	for point in [first.global_position * 1.3, first.to_global(Vector3(3.0, 0, -3.0)), Vector3.ZERO]:
		player.rotation.y = atan2(-(point.x - player.global_position.x), -(point.z - player.global_position.z))
		Input.action_press("move_forward")
		await _frames(150)
		Input.action_release("move_forward")
		var from_middle := Vector2(player.global_position.x, player.global_position.z).length()
		check(from_middle < 16.0 and from_middle > 2.4 and absf(player.global_position.y) < 0.15, "the wall, the door and the tower stop the player (%.1f m out)" % from_middle)
	Narrative.clear()
	game.free()

func _test_arrival() -> void:
	_progress_w3()
	var said := []
	var hear := func(speaker: String, text: String, _seconds: float): said.append([speaker, text])
	EventBus.subtitle.connect(hear)
	await _start()
	check(GameState.has_flag("world3_arrived"), "arriving is noted")
	check(await _until(func(): return said.any(func(s): return s[1] == Narrative.lines.eva_arrival3.text), 8.0), "E.V.A. speaks on arrival")
	EventBus.subtitle.disconnect(hear)
	var spot := Vector3(-3.0, 0.02, 11.0)
	player.global_position = spot
	await _frames(5)
	check(SaveManager.save_game(player), "saved in World 3")
	Narrative.clear()
	game.free()
	SaveManager.new_game()
	check(SaveManager.load_game() and Worlds.current() == 3 and Worlds.card_pending() == 0, "loading is in World 3, with no card due")
	await _start()
	check(game.world.name == "Prison" and player.global_position.distance_to(spot) < 0.3, "back where the player stood")
	Narrative.clear()
	game.free()

func _door_042() -> void:
	# the rules
	var p := TwinWalk.new()
	check(p.size == 5 and not p.solved() and p.par() == 10, "ten presses at best")
	check(p.press("left") == [false, false] or p.at[0] == p.start[0], "the edge holds a walker still")
	p.reset()
	p.at = [Vector2i(2, 2), Vector2i(2, 1)]
	check(p.press("left") == [true, true] and p.at == [Vector2i(1, 2), Vector2i(3, 1)], "left and right are swapped for the copy")
	check(p.press("up") == [true, true] and p.at == [Vector2i(1, 1), Vector2i(3, 0)], "up is up for both")
	p.reset()
	var seen := {str(p.at): p.at}
	var queue := [p.at]
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		for dir in TwinWalk.DIRS:
			p.at = s.duplicate()
			p.press(dir)
			if not seen.has(str(p.at)):
				seen[str(p.at)] = p.at
				queue.append(p.at)
	var stuck := 0
	for state in seen.values():
		p.at = state.duplicate()
		if not p.solved() and p.solution().is_empty():
			stuck += 1
	check(stuck == 0, "nowhere is a dead end")
	p.reset()
	p.blocks = [[], []]
	check(p.solution().is_empty(), "the blocks are what make it possible")

	_level_checks(42)
	_progress_w3(42)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 42, "the current door is 42")
	await _go_in(42)
	var room: TwinRoom = game.world.find_child("TwinRoom", true, false)
	await _frames(20)
	check(GameState.has_flag("eva_042_said"), "E.V.A. speaks in the room")
	await _walk_local(42, [[5.2, -7.5]])
	var press := func(dir: String):
		var button: Node3D = room.get_node("Press_%s" % dir)
		await use(button.global_position + Vector3.UP * 0.05, "Start again" if dir == "again" else "Step %s" % dir)
		await _frames(20)
	await press.call("up")
	check(room.puzzle.at != room.puzzle.start, "an arrow moves them")
	await press.call("again")
	check(room.puzzle.at == room.puzzle.start, "Again puts them back")
	for dir in room.puzzle.solution():
		await press.call(dir)
	await _frames(30)
	check(GameState.has_flag("walkers_home"), "both walkers are on their lights")
	for i in 2:
		check(room.get_node("Walker%d" % i).position.distance_to(TwinRoom.spot(i, room.puzzle.goal[i])) < 0.05, "walker %d stands on its light" % i)
	check(room.get_node("Press_up").prompt_text() == "", "and the arrows rest")
	await _go_out(42)
	await _after_door(42, "walkers_home")

func _door_043() -> void:
	_level_checks(43)
	_progress_w3(43)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 43, "the current door is 43")
	await _go_in(43)
	var room: FeedHall = game.world.find_child("FeedHall", true, false)
	var shows := func(n: String) -> bool: return room.is_on(room.get_node(n))
	await _frames(20)
	check(GameState.has_flag("eva_043_said"), "E.V.A. speaks in the passage")
	check(shows.call("Screen0_0") and not shows.call("Screen4_0"), "the near screens are on, the far ones not yet")
	check(not room.get_node("Screen0_0/Picture").has_node("Shape") and room.get_node("Screen2_0/Picture").has_node("Shape"), "the shape is only on the later screens")
	check(not room.following, "no steps behind while the player stands")
	await _walk_local(43, [[11.0, -7.5]])
	Input.action_press("move_forward")
	await _frames(20)
	check(shows.call("Screen2_0") and room.following, "walking on, the shape appears and steps follow")
	Input.action_release("move_forward")
	await _frames(20)
	check(not room.following, "they stop when the player stops")
	await _walk_local(43, [[21.0, -7.5]])
	check(shows.call("LastScreen") and not room.raising, "the last screen is on ahead")
	await _walk_local(43, [[25.0, -7.5]])
	check(room.raising, "near it, the shape lifts its hand")
	check(await _until(func(): return room.ended, 6.0), "and the screen goes dark")
	check(not shows.call("LastScreen") and not shows.call("Screen0_0"), "with all the others")
	await _walk_local(43, [[28.2, -6.45]])
	await use(_at(43, 29.55, -6.45, 1.3), "Go through the far door")
	check(await _until(func(): return GameState.has_flag("feed_passed") and not GameState.cutscene, 8.0), "the far door opens")
	check(player.global_position.distance_to(_at(43, 0.0, -2.0)) < 0.4, "and comes out where the passage began")
	await _walk_local(43, [[0.0, -0.6], [0.0, 1.6]])
	await _frames(5)
	check(GameState.has_flag("door_044_open"), "back out on the ring, the next door opens")
	var eye: MeshInstance3D = game.world.find_child("Cell044", true, false).get_node("Eye")
	check(eye.material_override.resource_path.ends_with("prison_lamp_on.tres"), "and its lamp lights")
	await _after_door(43, "feed_passed")

func _door_044() -> void:
	# the rules
	var p := JumpBoard.new()
	check(p.left() == 4 and not p.solved() and p.par() == 3 and p.solution().size() == 3, "four toys, three jumps")
	check(p.jump(0, p.at[0]) == -1 and not p.undo(), "a toy cannot jump where it stands, and there is nothing to undo")
	var orders := []
	_jump_orders(p, [], orders)
	check(orders.size() >= 2, "at least two different orders win (%d)" % orders.size())
	var step: Array = p.solution()[0]
	p.jump(step[0], step[1])
	check(p.left() == 3 and p.undo() and p.at == p.start, "Undo takes back one jump")

	_level_checks(44)
	_progress_w3(44)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 44, "the current door is 44")
	await _go_in(44)
	var room: JumpRoom = game.world.find_child("JumpRoom", true, false)
	await _frames(20)
	check(GameState.has_flag("eva_044_said"), "E.V.A. speaks in the room")
	await _walk_local(44, [[6.85, -7.5]])
	var tap := func(cell: Vector2i, expected: String):
		await use(room.square(cell).global_position + Vector3.UP * 0.01, expected)
		await _frames(45)
	var button := func(n: String, expected: String):
		await use(room.get_node(n).global_position + Vector3.UP * 0.05, expected)
		await _frames(45)
	var jump := func(move: Array):
		await tap.call(room.puzzle.at[move[0]], "Pick up the %s" % JumpRoom.NAMES[move[0]])
		check(room.square(move[1]).get_node("Glow").visible, "the square it can reach lights up")
		await tap.call(move[1], "Jump here")
	await jump.call(room.puzzle.solution()[0])
	check(room.puzzle.left() == 3, "one toy is in the bin")
	await button.call("Press_undo", "Undo")
	check(room.puzzle.left() == 4, "Undo brings it back")
	await jump.call(room.puzzle.solution()[0])
	await button.call("Press_again", "Start again")
	check(room.puzzle.at == room.puzzle.start, "Start again puts all four back")
	# every square can be tapped from where the player stands
	for i in 4:
		var cell: Vector2i = room.puzzle.at[i]
		await tap.call(cell, "Pick up the")
		await tap.call(cell, "Put it down")
	while not room.puzzle.solved():
		await jump.call(room.puzzle.solution()[0])
	check(GameState.has_flag("toys_tidied"), "one toy is left")
	check(room.get_node("Press_undo").prompt_text() == "", "and the buttons rest")
	await _go_out(44)
	await _after_door(44, "toys_tidied")

## Every different run of jumps that wins.
func _jump_orders(p: JumpBoard, so_far: Array, out: Array) -> void:
	if p.solved():
		out.append(so_far)
		return
	for toy in p.at.size():
		for to in p.targets(toy):
			p.jump(toy, to)
			_jump_orders(p, so_far + [[toy, to]], out)
			p.undo()

func _door_045() -> void:
	_level_checks(45)
	_progress_w3(45)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 45, "the current door is 45")
	var lift: Lift = game.world.get_node("Lift")
	check(lift.get_node("Button").prompt_text() == "The lift is still" and lift.position.y < 0.1, "the lift is still")
	await _go_in(45)
	var room: RecorderRoom = game.world.find_child("RecorderRoom", true, false)
	await _walk_local(45, [[6.2, -7.5]])
	check(not room.get_node("Recorder").visible and not room.get_node("Card").visible, "only a grey block where something was")
	await use(_at(45, 7.4, -7.5, 1.02), "Press the grey block")
	await _frames(70)
	check(GameState.has_flag("recorder_back") and room.get_node("Recorder").visible, "the recorder comes back")
	await use(room.get_node("Press_play").global_position + Vector3.UP * 0.02, "Press play")
	check(GameState.has_flag("recording_played"), "it plays")
	check(await _until(func(): return room.get_node("Card").visible, 14.0), "after the humming, its file comes up")
	await _frames(5)
	await use(_at(45, 7.54, -6.75, 1.3), "Look at the file")
	check("evidence_recording" in Journal.found, "the file is evidence")
	game.document_view.close()
	await _go_out(45)
	await _ride_up()
	await _after_door(45, "recording_played")

## From cell 045 to the lift, up, and along ring 2 to cell 046.
func _ride_up() -> void:
	var lift: Lift = game.world.get_node("Lift")
	var round := func(points: Array): await walk(points.map(func(p):
		var w := PrisonKit.around(p[0], p[1])
		return [w.x, w.z]))
	await round.call([[232.0, 14.0], [252.0, 13.4], [252.0, 11.2]])
	await use(lift.get_node("Button").global_position, "Go up")
	check(await _until(func(): return not lift.riding and player.global_position.y > 7.9, 10.0), "the lift goes up to ring 2")
	await _frames(30)
	check(absf(player.global_position.y - 8.0) < 0.15 and lift.get_node("ButtonDown").prompt_text() == "Go down", "and stays there")
	# the edge holds: beside the lift, and where the floor is gone
	var push := func(at_deg: float, what: String):
		var to := PrisonKit.around(at_deg, 9.0)
		player.rotation.y = atan2(-(to.x - player.global_position.x), -(to.z - player.global_position.z))
		Input.action_press("move_forward")
		await _frames(150)
		Input.action_release("move_forward")
		var out := Vector2(player.global_position.x, player.global_position.z).length()
		check(absf(player.global_position.y - 8.0) < 0.15 and out > 12.4, "no falling %s (%.1f m out)" % [what, out])
	await round.call([[252.0, 14.0], [266.0, 14.6]])
	await push.call(266.0, "over the inner edge")
	await round.call([[266.0, 14.8], [285.0, 15.0], [300.0, 15.0], [319.5, 15.1]])
	await push.call(319.5, "where the floor is gone")
	await round.call([[319.5, 15.1], [300.0, 15.0], [288.0, 14.6]])

func _door_046() -> void:
	# the rules
	var p := ColourFlood.new()
	check(p.par() == 3 and not p.solved(), "three pours at best")
	check(not p.pour(p.at[p.start]) and not p.undo(), "the spill's own colour does nothing, and there is nothing to undo")
	var before := p.spill().size()
	p.pour(p.solution()[0])
	check(p.spill().size() > before and p.pours() == 1, "a pour makes the spill bigger")
	check(p.undo() and p.at == p.first and p.pours() == 0, "Undo takes it back")
	for i in 20:      # no limit on pours
		p.pour((p.at[p.start] + 1) % 3)
	check(p.solved() or p.pours() == 20, "pours never run out")

	_level_checks(46)
	_progress_w3(46)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 46, "the current door is 46")
	var lift: Lift = game.world.get_node("Lift")
	check(absf(player.global_position.y - 8.0) < 0.2 and lift.position.y > 7.9, "it starts up on ring 2, with the lift there")
	await _go_in(46)
	check(absf(player.global_position.y - 8.0) < 0.2, "the room is up on ring 2 too")
	var room: PaintRoom = game.world.find_child("PaintRoom", true, false)
	await _frames(20)
	check(GameState.has_flag("eva_046_said") and room.is_visible_in_tree(), "E.V.A. speaks in the room")
	check(not game.world.get_node("Room041_SwitchOn").visible, "the room below is not drawn")
	await _walk_local(46, [[5.9, -7.5]])
	var press := func(n: String, expected: String):
		var button: Node3D = room.get_node(n)
		await use(button.global_position + Vector3.UP * (0.3 if n.begins_with("Pot") else 0.05), expected)
		await _frames(20)
	var count := func() -> String: return room.get_node("Count").find_children("*", "Label3D", true, false)[0].text
	var first: int = room.puzzle.solution()[0]
	await press.call("Pot%d" % first, "Pour %s" % PaintRoom.NAMES[first])
	check(room.puzzle.pours() == 1 and count.call() == "Pours: 1", "the counter shows one pour")
	await press.call("Press_undo", "Undo")
	check(room.puzzle.at == room.puzzle.first and count.call() == "Pours: 0", "Undo takes it back")
	await press.call("Pot%d" % first, "Pour")
	await press.call("Press_again", "Start again")
	check(room.puzzle.at == room.puzzle.first, "Start again puts the floor back")
	for colour in room.puzzle.solution():
		await press.call("Pot%d" % colour, "Pour")
	await _frames(90)
	check(GameState.has_flag("floor_one_colour") and count.call() == "Pours: 3", "one colour in three pours")
	var looks := {}
	for i in 25:
		looks[room.get_node("Tile%d" % i).material_override.resource_path] = true
	check(looks.size() == 1, "and the floor shows it")
	check(room.get_node("Press_undo").prompt_text() == "" and room.get_node("Pot0").prompt_text() == "", "the pots rest")
	await _go_out(46)
	await _after_door(46, "floor_one_colour")

func _door_047() -> void:
	_level_checks(47)
	_progress_w3(47)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 47, "the current door is 47")
	await _go_in(47)
	var room: FrameHall = game.world.find_child("FrameHall", true, false)
	await _frames(20)
	check(GameState.has_flag("eva_047_said") and room.filled >= 1 and room.filled < 4, "the first photographs are up, not the far ones")
	check(room.get_node("Eight").prompt_text() == "", "the empty frame waits")
	await _walk_local(47, [[14.0, -7.5]])
	check(room.filled == 7 and room.get_node("Frame7/Photo").visible and not room.get_node("Frame8").has_node("Photo"), "seven photographs, and an empty frame")
	await use(_at(47, 14.35, -6.02, 1.55), "Press the empty frame")
	check("evidence_frame_eight" in Journal.found and GameState.has_flag("frame_pressed"), "its label is evidence")
	game.document_view.close()
	await _frames(3)
	check(room.get_node("Eight").prompt_text() == "Look at the empty frame", "and can be read again")
	await _walk_local(47, [[6.0, -7.5]])
	await _go_out(47)
	await _after_door(47, "frame_pressed")

func _door_048() -> void:
	# the rules: every placing tried
	var p := WatchLines.new()
	var ways := p.solutions()
	check(ways.size() == 1, "one way to watch the whole floor (%d)" % ways.size())
	check(not p.solved() and not p.place(0, p.blocks[0]), "a doll cannot stand on a block")
	p.place(0, ways[0][0])
	check(p.lit().size() > 1 and not p.solved() and not p.place(1, ways[0][0]), "one doll lights lines, and two cannot share a square")

	_level_checks(48)
	_progress_w3(48)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 48, "the current door is 48")
	await _go_in(48)
	var room: WatchRoom = game.world.find_child("WatchRoom", true, false)
	await _walk_local(48, [[7.8, -7.5]])
	var tap := func(n: String, expected: String):
		await use(room.get_node(n).global_position, expected)
		await _frames(6)
	var tile := func(c: Vector2i) -> String: return "Tile_%d_%d" % [c.x, c.y]
	await tap.call("Doll0", "Take this doll")
	await tap.call(tile.call(ways[0][1]), "Set the doll here")
	check(room.puzzle.at[0] == ways[0][1], "the doll is set down")
	await tap.call("Doll0", "Pick up the doll")
	check(room.puzzle.at[0] == WatchLines.AWAY and room.picked == 0, "and picked up again")
	await tap.call(tile.call(ways[0][1]), "Set the doll here")
	await tap.call("Again", "Start again")
	check(room.puzzle.at.count(WatchLines.AWAY) == 3, "Start again takes them all off")
	# every open square can be tapped from where the player stands
	await tap.call("Doll0", "Take")
	for cell in room.puzzle.open_squares():
		await tap.call(tile.call(cell), "Set the doll here")
		await tap.call(tile.call(cell), "Pick up the doll")
	await tap.call("Doll0", "Put it back")
	for i in 3:
		await tap.call("Doll%d" % i, "Take this doll")
		await tap.call(tile.call(ways[0][i]), "Set the doll here")
	check(GameState.has_flag("all_watched"), "nowhere is dark")
	check(room.get_node("Again").prompt_text() == "", "and the dolls stay")
	await _walk_local(48, [[5.0, -7.5]])
	await _go_out(48)
	await _after_door(48, "all_watched")

func _door_049() -> void:
	_level_checks(49)
	_progress_w3(49)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 49, "the current door is 49")
	await _go_in(49)
	var room: DeleteWalk = game.world.find_child("DeleteWalk", true, false)
	await _frames(20)
	check(GameState.has_flag("eva_049_said") and room.gone == 0, "nothing is gone at first")
	await _walk_local(49, [[12.0, -7.5]])
	var gone := room.gone
	check(gone >= 3 and not room.get_node("Piece0").visible, "walking on, the floor behind goes (%d)" % gone)
	check(DeleteWalk.FIRST_X + gone < 12.0 - DeleteWalk.SHORT + 0.2, "but never nearer than three steps")
	await _frames(90)
	check(room.gone == gone, "it stops when the player stops")
	player.look_toward(_at(49, 0.0, -7.5, 9.6))
	Input.action_press("move_forward")
	await _frames(240)
	Input.action_release("move_forward")
	var back := room.to_local(player.global_position)
	check(back.x > DeleteWalk.FIRST_X + room.gone - 0.2 and absf(player.global_position.y - 8.0) < 0.15, "no walking back into the gap, and no falling")
	Settings.values.calm_scares = true
	await _walk_local(49, [[22.6, -7.5]])
	check(room.gone == DeleteWalk.PIECES or room.gone >= 14, "most of the walkway is gone at the door")
	await use(_at(49, 23.55, -7.5, 1.3), "Go through the far door")
	check(await _until(func(): return GameState.has_flag("walk_crossed") and not GameState.cutscene, 8.0), "the far door opens, with Calm scares on")
	Settings.values.calm_scares = false
	check(player.global_position.distance_to(_at(49, 0.0, -2.0)) < 0.4, "and comes out where the passage began")
	await _walk_local(49, [[0.0, -0.6], [0.0, 1.6]])
	await _frames(5)
	check(GameState.has_flag("door_050_open"), "back out on the ring, the next door opens")
	await _after_door(49, "walk_crossed")

func _door_050() -> void:
	# the rules
	var p := FakeScene.new()
	check(p.rounds.size() == 3 and p.rounds.all(func(r): return r.scenes.size() == 4 and r.fake in r.scenes), "three rounds of four, one false in each")
	var was := p.order.duplicate()
	check(not p.tap((p.fake_screen() + 1) % 4) and p.turn == 0 and p.order != was, "a wrong tap moves the screens and the round starts again")
	for i in 3:
		check(p.tap(p.fake_screen()), "the false one goes on")
	check(p.solved(), "three finds it done")

	_level_checks(50)
	_progress_w3(50)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 50, "the current door is 50")
	await _go_in(50)
	var room: FakeRoom = game.world.find_child("FakeRoom", true, false)
	var tap := func(i: int):
		await _walk_local(50, [[10.2, -10.2 + 1.8 * i]])      # in front of it
		await use(room.get_node("Tap%d" % i).global_position, "This one did not happen")
		await _frames(10)
	for i in 4:
		check(room.get_node("Screen%d" % i).scene == room.puzzle.scene_on(i), "screen %d plays its scene" % i)
	await tap.call((room.puzzle.fake_screen() + 1) % 4)
	check(room.puzzle.turn == 0, "a wrong screen starts the round again")
	await tap.call(room.puzzle.fake_screen())
	check(room.puzzle.turn == 1 and room.get_node("Done0").material_override.resource_path.ends_with("prison_lamp_on.tres"), "the right one lights a lamp")
	await _walk_local(50, [[10.2, -6.6]])
	await use(room.get_node("Press_again").global_position + Vector3.UP * 0.05, "Start this round again")
	check(room.puzzle.turn == 1, "Start again keeps the rounds done")
	for i in 2:
		await tap.call(room.puzzle.fake_screen())
	check(GameState.has_flag("fake_found"), "all three found")
	check(room.get_node("Tap0").prompt_text() == "" and room.get_node("Screen0").scene == "", "and the screens rest")
	await _walk_local(50, [[5.0, -7.5]])
	await _go_out(50)
	await _ride_up_from(16.0)
	await _after_door(50, "fake_found")

## From the last cell of a ring to the lift, up to the ring above (at `height`), and along to its first cell.
func _ride_up_from(height: float) -> void:
	var lift: Lift = game.world.get_node("Lift")
	var round := func(points: Array): await walk(points.map(func(p):
		var w := PrisonKit.around(p[0], p[1])
		return [w.x, w.z]))
	await round.call([[232.0, 14.0], [252.0, 13.4], [252.0, 11.2]])
	check(lift.get_node("ButtonDown").prompt_text() == "Go down", "the lift can go down from here")
	await use(lift.get_node("Button").global_position, "Go up")
	check(await _until(func(): return not lift.riding and player.global_position.y > height - 0.1, 10.0), "the lift goes up a ring")
	await _frames(30)
	check(absf(player.global_position.y - height) < 0.15 and lift.get_node("Button").prompt_text() == "", "and stops there, the highest built")
	await round.call([[252.0, 14.0], [266.0, 14.0]])
	var middle := PrisonKit.around(266.0, 9.0)
	player.rotation.y = atan2(-(middle.x - player.global_position.x), -(middle.z - player.global_position.z))
	Input.action_press("move_forward")
	await _frames(120)
	Input.action_release("move_forward")
	check(absf(player.global_position.y - height) < 0.15, "no falling off up there")
	await round.call([[270.0, 14.0], [288.0, 14.4]])

func _door_051() -> void:
	_level_checks(51)
	_progress_w3(51)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 51, "the current door is 51")
	check(absf(player.global_position.y - 16.0) < 0.15, "starting on ring 3")
	await _go_in(51)
	var room: PrintRoom = game.world.find_child("PrintRoom", true, false)
	check(room.count > 200 and room.copies.all(func(m): return m.visible), "walls of copies")
	var sheet: Node3D = room.get_node("Sheet")
	await _walk_local(51, [[9.1, -10.0]])
	await use(sheet.global_position, "Press the one with yellow")
	check(GameState.has_flag("original_found") and not GameState.has_flag("original_taken"), "the real one is found")
	await _frames(130)
	check(not room.copies.any(func(m): return m.visible) and sheet.visible, "the copies go and one sheet is left")
	await use(sheet.global_position, "Take it")
	check("evidence_original" in Journal.found and GameState.has_flag("original_taken") and not sheet.visible, "taken, and it is evidence")
	game.document_view.close()
	await _frames(3)
	await _walk_local(51, [[5.0, -7.5]])
	await _go_out(51)
	await _after_door(51, "original_taken")

func _door_052() -> void:
	# the rules
	var p := PasteFill.new()
	check(p.width == 6 and p.height == 4 and p.each == 4 and p.shapes.size() == 2, "a gap six by four, and two pieces, four of each")
	check(not p.paste(Vector2i(0, 0)) and p.paste(Vector2i(1, 0)), "a piece must fit inside the gap")
	check(not p.paste(Vector2i(2, 0)), "and not on another")
	check(p.left("straight") == 3 and p.delete(Vector2i(0, 0)) and p.left("straight") == 4, "a pasted piece can be deleted")
	for y in 4:
		p.paste(Vector2i(1, y))
	check(p.left("straight") == 0 and not p.paste(Vector2i(4, 0)), "only four copies of each")
	var taps := p.solution()
	check(taps.size() == 8, "a search finds a way to fill it")

	_level_checks(52)
	_progress_w3(52)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 52, "the current door is 52")
	await _go_in(52)
	var room: PasteRoom = game.world.find_child("PasteRoom", true, false)
	var board: Node3D = room.get_node("Board")
	check(not room.get_node("Span").visible, "the bridge is broken")
	await _walk_local(52, [[8.1, -7.5]])
	var tap := func(node: String, prompt: String):
		var at: Node3D = board.get_node(node)
		await use(at.global_position + at.global_basis.y.normalized() * 0.03, prompt)
		await _frames(4)
	await tap.call("Tile_1_0", "Paste here")
	check(room.puzzle.pasted.size() == 1 and room.puzzle.left("straight") == 3, "a copy is pasted")
	await tap.call("Tile_2_0", "Delete this piece")
	check(room.puzzle.pasted.is_empty(), "and deleted again")
	await tap.call("Sample_corner", "Copy this piece")
	await tap.call("Turn", "Turn it")
	check(room.puzzle.picked == "corner" and room.puzzle.turns.corner == 1, "the other piece, turned")
	await tap.call("Tile_2_1", "Paste here")
	await tap.call("Again", "Start again")
	check(room.puzzle.pasted.is_empty() and room.puzzle.turns.corner == 0, "Start again empties the gap")
	for move in taps:
		if room.puzzle.picked != move[0]:
			await tap.call("Sample_" + move[0], "Copy this piece")
		while room.puzzle.turns[move[0]] != move[1]:
			await tap.call("Turn", "Turn it")
		await tap.call("Tile_%d_%d" % [move[2].x, move[2].y], "Paste here")
	check(room.puzzle.solved() and GameState.has_flag("bridge_mended"), "the gap is filled")
	await _frames(300)
	check(room.get_node("Span").visible and room.get_node("Train").position.z > -5.0, "the bridge settles and the train crosses")
	check(board.get_node("Tile_0_0").prompt_text() == "", "and the board rests")
	await _walk_local(52, [[5.0, -7.5]])
	await _go_out(52)
	await _after_door(52, "bridge_mended")

func _door_053() -> void:
	_level_checks(53)
	_progress_w3(53)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 53, "the current door is 53")
	await _go_in(53)
	var room: WrongRoom = game.world.find_child("WrongRoom", true, false)
	await _frames(10)
	check(GameState.has_flag("wrong_goodnight_1_said") or GameState.has_flag("eva_053_said") or room._inside, "he says goodnight")
	check(room.changes == 0 and not room.get_node("Change1").visible, "nothing has changed while standing still")
	var hand: Node3D = room.find_children("HandLong*", "Node3D", true, false)[0]
	var was := hand.rotation.x
	await _frames(10)
	check(hand.rotation.x > was, "the clock runs backwards")
	for spot in [[7.0, -7.5], [8.0, -9.0], [6.0, -8.0], [8.0, -8.5]]:
		await _frames(170)
		await _walk_local(53, [spot])
	check(room.changes == 3 and room.get_node("Change3").visible, "it changes three times, then stays")
	await _walk_local(53, [[7.1, -9.3]])
	await use(room.get_node("Note").global_position, "Read the note")
	check("evidence_wrong_room" in Journal.found, "the note on the bed is evidence")
	game.document_view.close()
	await _frames(3)
	await _walk_local(53, [[5.0, -7.5]])
	await _go_out(53)
	check(GameState.has_flag("wrong_room_left"), "he was walked out on")
	await _after_door(53, "wrong_room_left")

func _door_054() -> void:
	# the rules
	var p := BeadTurns.new()
	check(p.beads.size() == 16 and p.back.size() == 5 and not p.solved(), "sixteen beads, five turns from done")
	var start := p.beads.duplicate()
	p.turn(Vector2i(0, 0))
	check(p.at(Vector2i(1, 0)) == start[0] and p.at(Vector2i(1, 1)) == start[1] and p.at(Vector2i(0, 0)) == start[4], "a knob moves four beads a quarter turn")
	check(p.undo() and p.beads == start and not p.undo(), "Undo takes it back")
	p.turn(Vector2i(2, 2))
	p.reset()
	check(p.beads == start and p.taken.is_empty(), "Start again goes to the start")
	for i in range(p.back.size() - 1, -1, -1):
		p.turn(p.back[i])
	check(p.solved(), "the five turns undone solve it")

	_level_checks(54)
	_progress_w3(54)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 54, "the current door is 54")
	await _go_in(54)
	var room: BeadRoom = game.world.find_child("BeadRoom", true, false)
	var board: Node3D = room.get_node("Board")
	await _walk_local(54, [[8.1, -7.5]])
	var tap := func(node: String, prompt: String):
		var at: Node3D = board.get_node(node)
		await use(at.global_position + at.global_basis.y.normalized() * 0.04, prompt)
		await _frames(20)
	await tap.call("Knob_0_0", "Turn these four")
	check(room.puzzle.taken.size() == 1 and room.get_node("Board/Bead_0_0").material_override.resource_path.ends_with(room.puzzle.rows[room.puzzle.at(Vector2i.ZERO)] + ".tres"), "the beads move")
	await tap.call("Undo", "Take it back")
	check(room.puzzle.beads == start, "and Undo")
	await tap.call("Knob_1_1", "Turn these four")
	await tap.call("Again", "Start again")
	check(room.puzzle.beads == start, "and Start again")
	for i in range(room.puzzle.back.size() - 1, -1, -1):
		var knob: Vector2i = room.puzzle.back[i]
		await tap.call("Knob_%d_%d" % [knob.x, knob.y], "Turn these four")
	check(room.puzzle.solved() and GameState.has_flag("beads_sorted"), "each colour in its own row")
	check(board.get_node("Knob_0_0").prompt_text() == "", "and the knobs rest")
	await _walk_local(54, [[5.0, -7.5]])
	await _go_out(54)
	await _after_door(54, "beads_sorted")

func _door_055() -> void:
	_level_checks(55)
	_progress_w3(55)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 55, "the current door is 55")
	await _go_in(55)
	var room: BossRoom = game.world.find_child("BossRoom", true, false)
	check(not room.get_node("Please").visible and not room.get_node("Badge").visible and not room.get_node("Picture").visible, "a dark screen and an empty desk")
	await _walk_local(55, [[7.0, -6.0]])
	await use(_at(55, 7.5, -7.5, 1.0), "Sit in the big chair")
	await _frames(40)
	check(room.sitting and player.move_locked and absf(player.head.position.y - BossRoom.EYE) < 0.05, "sitting, low in the big chair")
	check(player.global_position.distance_to(room.to_global(BossRoom.SEAT)) < 0.2, "in its seat")
	check(room.get_node("Picture").visible and room.get_node("Please").visible, "the screen asks to be asked")
	await use(room.get_node("Please").global_position + Vector3.UP * 0.03, "Please")
	await _frames(10)
	check(GameState.has_flag("asked_nicely") and room.get_node("Badge").visible, "asked nicely, the lock opens")
	await use(room.get_node("Badge").global_position + Vector3.UP * 0.02, "Take the badge")
	check("evidence_boss_badge" in Journal.found and GameState.has_flag("badge_taken"), "the badge is evidence")
	game.document_view.close()
	await _frames(20)
	check(not room.sitting and not player.move_locked and player.eye_override < 0.0, "and up again")
	await _walk_local(55, [[6.6, -9.3], [5.0, -7.5]])
	await _go_out(55)
	await _ride_up_from(24.0)
	await _after_door(55, "badge_taken")

func _door_056() -> void:
	# the rules
	var p := BoxSwap.new()
	check(p.rounds.size() == 3 and p.boxes() == 3 and p.swaps.size() == 3 and p.swaps[0].x <= p.first and p.first <= p.swaps[0].y, "three rounds, and the first swap moves the rabbit")
	check(not p.tap((p.where() + 1) % p.boxes()) and p.turn == 0, "a wrong box starts the round again")
	for n in [3, 4, 5]:
		check(p.boxes() == n and p.tap(p.where()), "%d boxes followed" % n)
	check(p.solved(), "three rounds does it")

	_level_checks(56)
	_progress_w3(56)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 56, "the current door is 56")
	check(absf(player.global_position.y - 24.0) < 0.15, "starting on ring 4")
	await _go_in(56)
	var room: BoxRoom = game.world.find_child("BoxRoom", true, false)
	await _walk_local(56, [[8.2, -7.5]])
	var tap := func(node: String, prompt: String):
		await use(room.get_node(node).global_position + Vector3.UP * (0.02 if node == "Show" else 0.2), prompt)
		await _frames(3)
	check(room.get_node("Box0").prompt_text() == "", "no guessing before it is shown")
	await tap.call("Show", "Show me")
	check(room.busy and await _until(func(): return not room.busy, 15.0), "the rabbit goes in and the boxes move")
	await tap.call("Box%d" % ((room.puzzle.where() + 1) % 3), "This one")
	check(await _until(func(): return room.watched and not room.busy, 15.0) and room.puzzle.turn == 0, "wrong: the round plays again")
	await tap.call("Show", "Show me again")
	check(await _until(func(): return not room.busy, 15.0), "and can be watched again")
	for i in 3:
		check(await _until(func(): return room.watched and not room.busy, 15.0), "round %d shown" % (i + 1))
		await tap.call("Box%d" % room.puzzle.where(), "This one")
		check(await _until(func(): return room.puzzle.turn == i + 1, 6.0), "found her rabbit (%d)" % (i + 1))
	check(GameState.has_flag("rabbit_followed") and room.get_node("Rabbit").visible, "three times")
	await _walk_local(56, [[5.0, -7.5]])
	await _go_out(56)
	await _after_door(56, "rabbit_followed")

func _door_057() -> void:
	_level_checks(57)
	_progress_w3(57)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 57, "the current door is 57")
	await _go_in(57)
	var room: Lockdown = game.world.find_child("Lockdown", true, false)
	await _frames(100)
	check(room.shut >= 1 and room.shut < 5 and not room.lens_done, "the first shutters come down")
	check(room.get_node("Look").prompt_text() == "" and not room.get_node("Figure").visible, "the screen is dark of anyone")
	await _walk_local(57, [[14.0, -7.5]])
	await _frames(100)
	check(room.lens_done and room.get_node("Lens").visible, "the lens comes down to look")
	await _walk_local(57, [[21.0, -7.5]])
	await _frames(20)
	check(GameState.has_flag("lockdown_walked") and room.get_node("Figure").visible, "at the lit door someone walks away on the screen")
	await _walk_local(57, [[24.2, -6.8]])
	await _frames(400)
	check(room.shut == 10 and not room.get_node("Lens").visible, "all shut, and the lens has gone; the way stayed open")
	await use(room.get_node("Look").global_position, "Look at the picture")
	check("evidence_still" in Journal.found, "the picture is evidence")
	game.document_view.close()
	await _frames(3)
	await _walk_local(57, [[5.0, -7.5]])
	await _go_out(57)
	await _after_door(57, "lockdown_walked")

func _door_058() -> void:
	# the rules
	var p := RollingBlock.new()
	var way := p.solution()
	check(way.size() == 10, "ten tips at the least (%d)" % way.size())
	check(not p.tip("up") and p.state == p.start, "off the edge goes back to the start")
	check(p.tip("down") and p.state.z == RollingBlock.ALONG and not p.solved(), "it tips over to lie down")
	p.reset()
	for dir in way:
		p.tip(dir)
	check(p.solved(), "the fewest tips stand it in the hole")

	_level_checks(58)
	_progress_w3(58)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 58, "the current door is 58")
	await _go_in(58)
	var room: BlockRoom = game.world.find_child("BlockRoom", true, false)
	await _walk_local(58, [[8.15, -7.2]])
	var tap := func(what: String):
		var key: Node3D = room.get_node(what.capitalize())
		await use(key.global_position + Vector3.UP * 0.02, BlockRoom.PROMPTS[what])
		check(await _until(func(): return not room.busy, 8.0), "the block comes to rest")
	await tap.call("up")
	check(room.puzzle.state == room.puzzle.start and room.get_node("Block").visible, "tipped off, and put back")
	await tap.call("down")
	check(room.puzzle.state != room.puzzle.start, "one tip")
	await tap.call("again")
	check(room.puzzle.state == room.puzzle.start, "start again")
	for dir in way:
		await tap.call(dir)
	check(GameState.has_flag("block_in_hole") and room.get_node("Up").prompt_text() == "", "it is in the hole")
	await _walk_local(58, [[5.0, -7.2]])
	await _go_out(58)
	await _after_door(58, "block_in_hole")

func _door_059() -> void:
	_level_checks(59)
	check(ResourceLoader.exists("res://assets/audio/voice/child_remember.ogg"), "her question was recorded")
	_progress_w3(59)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == 59, "the current door is 59")
	await _go_in(59)
	var room: LastFile = game.world.find_child("LastFile", true, false)
	var sheet: Node3D = room.get_node("Sheet")
	check(not sheet.visible, "no list before the file is played")
	await _walk_local(59, [[19.6, -7.5]])
	await use(room.get_node("File").global_position + Vector3.UP * 0.17, "Play it")
	check(room.busy and not GameState.has_flag("file_played"), "it asks first")
	check(await _until(func(): return GameState.has_flag("file_played"), 10.0), "then it is played")
	await _frames(3)
	await use(sheet.global_position + Vector3.UP * 0.01, "Read the delete list")
	await _frames(3)
	check("evidence_delete_log" in Journal.found, "the delete list is kept as evidence")
	game.document_view.close()
	await _walk_local(59, [[19.0, -7.5], [5.0, -7.5]])
	await _go_out(59)
	await _after_door(59, "file_played")

func _door_060() -> void:
	# the rules: each board has its answer, and nothing shorter
	var p := TileTrap.new()
	check(p.stages.size() == 3, "three boards")
	for s in 3:
		p.load_stage(s)
		var answer: Array = p.stages[s].answer
		check(answer.size() == 3 + s and p.size == 5 + s, "board %d is %d wide, with %d deletes" % [s + 1, 5 + s, 3 + s])
		check(not p.wins_within(2 + s), "no shorter way to trap him on board %d" % (s + 1))
		var result := ""
		for i in answer.size():
			result = p.delete(int(answer[i][1]) * p.size + int(answer[i][0]))
			check(result == ("trapped" if i == answer.size() - 1 else "moved"), "board %d, delete %d: %s" % [s + 1, i + 1, result])
	p.load_stage(0)
	var start := [p.present, p.at]
	check(p.delete(p.at) == "" and p.delete(2) == "", "not his own tile, and not a way out")
	p.delete(0)
	p.undo()
	check(p.present == start[0] and p.at == start[1], "undo takes back a turn")
	var out := ""
	for cell in [24, 20, 4, 0, 14, 19, 23, 22]:
		if out != "escaped":
			var got := p.delete(cell)
			out = got if got != "" else out
	check(out == "escaped", "left alone, he gets out")

	_level_checks(60)
	for id in ["admin_stop", "eva_060_after"]:
		check(ResourceLoader.exists("res://assets/audio/voice/%s.ogg" % id), "%s was recorded" % id)
	_progress_w3(60)
	await _start()
	await _frames(5)
	var ended := [false]
	game.world.finished.disconnect(game._ending)
	game.world.finished.connect(func(): ended[0] = true)
	check(LevelManager.current_level().get("id") == 60, "the current door is 60")
	await _go_in(60)
	var room: AdminRoom = game.world.find_child("AdminRoom", true, false)
	await _walk_local(60, [[6.5, -7.5]])
	await _frames(5)
	check(player.reach > Player.REACH, "a longer reach by the board")
	# walks round the outside to whichever side is nearest the tile
	var ring := [[6.65, -7.5], [6.65, -9.6], [8.75, -9.6], [10.85, -9.6], [10.85, -7.5], [10.85, -5.4], [8.75, -5.4], [6.65, -5.4]]
	var here := [0]
	var tap_tile := func(cell: int):
		var to := room.square(cell)
		var best := 0
		for i in [0, 2, 4, 6]:
			if Vector2(ring[i][0] - to.x, ring[i][1] - to.z).length() < Vector2(ring[best][0] - to.x, ring[best][1] - to.z).length():
				best = i
		while here[0] != best:
			here[0] = posmod(here[0] + (1 if posmod(best - here[0], 8) <= 4 else -1), 8)
			await _walk_local(60, [ring[here[0]]])
		await use(room.to_global(to + Vector3.DOWN * 0.005), "Delete this tile")
		check(await _until(func(): return not room.busy, 10.0), "he has stepped")
	var first: Array = room.puzzle.stages[0].answer
	await tap_tile.call(int(first[0][1]) * 5 + int(first[0][0]))
	check(room.puzzle.history.size() == 1 and not room.get_node("Tile%d" % (int(first[0][1]) * 5 + int(first[0][0]))).visible, "the tile drops away")
	await use(room.get_node("UndoFar" if here[0] in [2, 3, 4] else "Undo").global_position, "Undo")
	await _frames(3)
	check(room.puzzle.history.is_empty(), "undo")
	for s in 3:
		for spot in room.puzzle.stages[s].answer:
			await tap_tile.call(int(spot[1]) * room.puzzle.size + int(spot[0]))
		check(GameState.has_flag("trap_stage_%d" % (s + 1)), "board %d: he is trapped" % (s + 1))
	var button: Node3D = room.get_node("UseMine")
	check(await _until(func(): return room.get_node("Login").visible and not room.signing, 8.0), "the box asks for his password")
	await _frames(5)
	await use(button.global_position, "Use my password")
	check(await _until(func(): return GameState.ui_open, 20.0), "the password is typed and the file opens")
	check(room.get_node("Login/Typed").text == "MARA7" and "evidence_administrator" in Journal.found, "MARA7, and the file is kept")
	check(not GameState.has_flag("admin_signed"), "the door waits for the file to be closed")
	game.document_view.close()
	check(await _until(func(): return GameState.has_flag("admin_signed"), 25.0), "both speak, then the door opens")
	await _frames(100)
	await _walk_local(60, [[10.85, -10.3], [12.7, -10.3]])
	await _frames(10)
	check(GameState.has_flag("world3_complete") and GameState.has_flag("door_061_open") and ended[0], "out through the door: World 3 is finished")
	check(player.reach > 0.0 and SaveManager.load_game() and Worlds.card_pending() == 3, "saved: loading comes back to the card")
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var said: Array = card.find_children("*", "Label", true, false).map(func(l): return l.text)
	check("World 3 is complete." in said and "World 4 is coming." in said and "40 doors left." in said, "the card says World 4 is coming")
	check(card.find_child("GoOn", true, false) == null and card.find_child("BackToMenu", true, false) is Button, "and the only way is the menu")
	card.queue_free()
	await _after_door(60, "admin_signed")
