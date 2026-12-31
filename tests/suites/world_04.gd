extends TestBase
## World 4: the hallway, arriving in it and saving there. As doors are built, each gets a playthrough function here
## and `only=N` runs that door from the flags that lead to it.

func _init() -> void:
	suite_name = "world_04"
	run_limit = 1800.0   # seconds; grows with each door

func run(only: int) -> void:
	begin()
	var doors := {61: _door_061, 62: _door_062, 63: _door_063, 64: _door_064, 65: _door_065, 66: _door_066, 67: _door_067, 68: _door_068, 69: _door_069, 70: _door_070, 71: _door_071, 72: _door_072, 73: _door_073, 74: _door_074, 75: _door_075, 76: _door_076, 77: _door_077, 78: _door_078, 79: _door_079, 80: _door_080}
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

## The real game as it stands on reaching door n of World 4: Worlds 1 to 3 done, gone on, and every World 4 door before n done.
## Door 061 starts at the arrival spot, the others where a replay of them would.
func _progress_w4(n := 61) -> void:
	_progress_after_world3()
	GameState.flags["world4_started"] = true
	if n > 61:
		GameState.flags["world4_arrived"] = true
	for level in LevelManager.levels:
		if level.id < 61 or level.id >= n:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	var arrival: Array = Worlds.info(4).arrival
	GameState.player_transform = arrival.duplicate() if n == 61 else Replay.start_transform(n)

## A point in the room behind door n (x along the hall, -z into the room), as a world position.
func _at(n: int, x: float, z: float, y := 0.0) -> Vector3:
	return _room(n).to_global(Vector3(x, y, z))

func _room(n: int) -> Node3D:
	return game.world.get_node("Room%03d" % n)

func _walk_local(n: int, points: Array) -> void:
	await walk(points.map(func(p):
		var w := _at(n, p[0], p[1])
		return [w.x, w.z]))

## Looks at something in the room, checks what it says, and uses it.
func _tap(n: int, node: String, prompt: String, lift := 0.0) -> void:
	await use((_room(n).find_child(node, true, false) as Node3D).global_position + Vector3.UP * lift, prompt)
	await _frames(3)

func _level_checks(n: int) -> void:
	var level: Dictionary = LevelManager.levels[n - 1]
	check(int(level.id) == n and level.objectives.size() == (6 if n == 80 else 3), "door %d has its objectives" % n)
	check(level.objectives.all(func(o): return String(o.get("hint", "")) != ""), "each with a hint")
	check(Replay.info(n).get("world", 1) == 4 and Replay.info(n).has("at"), "door %d has a replay entry with a landing spot" % n)
	check(ResourceLoader.exists("res://assets/audio/voice/eva_%03d.ogg" % n), "door %d has its E.V.A. recording" % n)

## Starts at door n, opens it and steps in.
func _go_in(n: int) -> void:
	_level_checks(n)
	_progress_w4(n)
	await _start()
	await _frames(5)
	check(LevelManager.current_level().get("id") == n, "the current door is %d" % n)
	await _walk_local(n, [[0.0, 1.5]])
	await use(_at(n, 0.0, 0.2, 1.5), "Open Door %03d" % n)
	await _frames(110)
	check(GameState.has_flag("door_%03d_entered" % n), "the door slides down")
	await _walk_local(n, [[0.0, 0.6], [0.0, -1.2]])
	await _frames(5)
	check(_room(n).visible, "and the room is there")

## Back out to the hall, which is what finishes the door.
func _go_out(n: int) -> void:
	await _walk_local(n, [[0.0, -1.2], [0.0, 1.4]])
	await _frames(5)
	check(GameState.has_flag("door_%03d_open" % (n + 1)), "back in the hall, the next door opens")
	var lamp: MeshInstance3D = game.world.find_child("Door%03d" % (n + 1), true, false).get_node("DoorLamp")
	check(lamp.material_override.resource_path.ends_with("time_lamp_on.tres"), "and its lamp lights")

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
	check(Replay.active and not GameState.has_flag(solved_flag) and not GameState.check(level.complete) and Worlds.current() == 4, "a replay of door %d starts fresh in World 4" % n)
	await _start()
	await _frames(10)
	check(game.world.name == "Timeline" and LevelManager.current_level().get("id") == n, "and loads the hall at door %d" % n)
	check(LevelManager.current_objective().text == level.objectives[0].text, "with the first objective")
	Narrative.clear()
	game.free()
	Replay.leave(false)
	check(GameState.flags.keys() == real.keys(), "leaving the replay puts everything back")
	Replay.headless = false
	Replay.finish_delay = 6.0

func _test_scene() -> void:
	_progress_w4()
	GameState.flags["world4_arrived"] = true
	await _start()
	var world: Node3D = game.world
	var arrival: Array = Worlds.info(4).arrival
	check(Worlds.current() == 4 and world.name == "Timeline", "World 4 loads from its flags")
	check(player.global_position.distance_to(Vector3(arrival[0], arrival[1], arrival[2])) < 0.3, "the player is at the arrival spot")
	for n in range(61, 81):
		var door: Node = world.find_child("Door%03d" % n, true, false)
		check(door != null and door.has_node("DoorLamp") and int(door.get_node("DoorLamp").get_meta("number")) == n, "door %d has its lamp" % n)
	var lamp := func(n: int) -> String: return world.find_child("Door%03d" % n, true, false).get_node("DoorLamp").material_override.resource_path
	check(lamp.call(61).ends_with("time_lamp_on.tres") and lamp.call(62).ends_with("time_lamp_off.tres"), "only the first door's lamp is lit")
	# light and size
	var hall: Node = world.get_node("Hall")
	check(hall.find_children("*", "OmniLight3D", true, false).size() <= 4, "the hall has at most four real lights")
	check(hall.find_children("*", "", true, false).size() < 1500, "the hall stays under the node budget")
	check(world.find_children("*", "DirectionalLight3D", true, false).is_empty(), "no sun or moon in here")
	check(world.find_children("*", "", true, false).size() < 12000, "the world stays under the node budget")
	# Yellow is Mara's. Nothing may be yellow unless it is in the group mara_yellow.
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
	check(yellow == 0, "nothing in the hall is yellow")
	check(world.find_children("*", "Label3D", true, false).all(func(l): return not _is_yellow(l.modulate)), "no label is yellow")
	# walking: along the hall, and not through its walls
	await walk([[0.0, -10.0]])
	check(absf(player.global_position.y) < 0.15, "on the floor of the hall")
	for point in [Vector3(-9, 0, -10), Vector3(9, 0, -10), Vector3(0, 0, 40)]:
		player.rotation.y = atan2(-(point.x - player.global_position.x), -(point.z - player.global_position.z))
		Input.action_press("move_forward")
		await _frames(200)
		Input.action_release("move_forward")
		check(absf(player.global_position.x) < 2.0 and player.global_position.z < 7.0 and absf(player.global_position.y) < 0.15, "the walls stop the player (%v)" % player.global_position)
	Narrative.clear()
	game.free()

func _test_arrival() -> void:
	_progress_w4()
	var said := []
	var hear := func(speaker: String, text: String, _seconds: float): said.append([speaker, text])
	EventBus.subtitle.connect(hear)
	await _start()
	check(GameState.has_flag("world4_arrived"), "arriving is noted")
	check(await _until(func(): return said.any(func(s): return s[1] == Narrative.lines.eva_arrival4.text), 8.0), "E.V.A. speaks on arrival")
	EventBus.subtitle.disconnect(hear)
	var spot := Vector3(0.5, 0.02, -7.0)
	player.global_position = spot
	await _frames(5)
	check(SaveManager.save_game(player), "saved in World 4")
	Narrative.clear()
	game.free()
	SaveManager.new_game()
	check(SaveManager.load_game() and Worlds.current() == 4 and Worlds.card_pending() == 0, "loading is in World 4, with no card due")
	await _start()
	check(game.world.name == "Timeline" and player.global_position.distance_to(spot) < 0.3, "back where the player stood")
	Narrative.clear()
	game.free()

func _door_061() -> void:
	await _go_in(61)
	var room: StudyRoom = _room(61)
	check(room.prompt_for("core") == "" and not room.past, "an empty stand, and it is now")
	await _walk_local(61, [[1.6, -1.2]])
	await _tap(61, "Shelf", "Take the core", 0.1)
	await _walk_local(61, [[-0.4, -1.9]])
	await _tap(61, "Core", "Set the core in the stand", 0.9)
	await _tap(61, "Core", "Go back", 0.9)
	check(room.past and room.get_node("Past").visible and not room.get_node("Present").visible, "it is then")
	await _walk_local(61, [[0.3, -3.0], [0.3, -5.6]])
	await _tap(61, "Drawing", "Take her drawing")
	check(GameState.has_flag("drawing_taken") and "evidence_two_of_us" in Journal.found, "her drawing, kept")
	game.document_view.close()
	await _walk_local(61, [[0.3, -3.0]])
	await _go_out(61)
	await _after_door(61, "drawing_taken")

func _door_062() -> void:
	await _go_in(62)
	var room: FloorRoom = _room(62)
	check(not TwoFloors.solve().is_empty(), "there is a way across")
	for i in TwoFloors.STANDS.size():
		var fewer: Array = TwoFloors.STANDS.duplicate()
		fewer.remove_at(i)
		check(TwoFloors.solve(fewer).is_empty(), "stand %d is needed" % i)
	check(room.prompt_for("core0") == "Step onto its tile", "a stand cannot be used from another tile")
	# the unseen edge: walk at a gap and be stopped
	player.global_position = _at(62, -2.0, -0.6, 0.02)
	await _frames(3)
	var ahead := _at(62, -2.0, -6.0)
	player.rotation.y = atan2(-(ahead.x - player.global_position.x), -(ahead.z - player.global_position.z))
	Input.action_press("move_forward")
	await _frames(240)
	Input.action_release("move_forward")
	check(room.to_local(player.global_position).z > -3.0, "a gap stops the player (%v)" % room.to_local(player.global_position))
	player.global_position = _at(62, 0.0, -0.6, 0.02)
	await _frames(3)
	var swaps := 0
	var on := TwoFloors.START
	for step in TwoFloors.solve():
		if step is int:
			swaps += 1
			await _tap(62, "Core%d" % step, "Come back to now" if room.past else "Go back", 0.9)
		else:
			var w := FloorRoom.cell_centre(step)
			if on == TwoFloors.START:
				await _walk_local(62, [[w.x, -0.6]])
			await _walk_local(62, [[w.x, w.z]])
			on = step
	await _frames(5)
	check(swaps == 3, "three swaps")
	check(GameState.has_flag("floor_crossed"), "across")
	check(not room.has_node("Past/Gaps") and not room.has_node("Present/Gaps"), "and the floor is whole")
	await _walk_local(62, [[0.0, -10.5]])
	await _go_out(62)
	await _after_door(62, "floor_crossed")

func _door_063() -> void:
	await _go_in(63)
	var room: PotRoom = _room(63)
	var count := 0
	for a in 4:
		for b in 4:
			for c in 4:
				for d in 4:
					count += 1 if BeanPots.solved([a, b, c, d]) else 0
	check(count == 1, "one planting makes the stairs")
	check(room.prompt_for("peg") == "Too high to reach", "the peg is out of reach")
	await _walk_local(63, [[-1.8, -1.3]])
	await _tap(63, "Core", "Go back", 0.9)
	await _walk_local(63, [[0.0, -1.9]])
	await _walk_local(63, [[-1.9, -1.9], [-1.9, -4.0]])
	await _tap(63, "Pot0", "Pick a seed first", 0.2)
	# a wrong planting, then Start again
	await _walk_local(63, [[-1.9, -4.0], [-1.9, -1.9], [0.8, -1.9]])
	await _tap(63, "Seed3", "Take the three-leaf seed", 0.7)
	await _walk_local(63, [[-1.9, -1.9], [-1.9, -4.0]])
	await _tap(63, "Pot0", "Plant the three-leaf seed here", 0.2)
	check(room.planted == [3, 0, 0, 0] and room.get_node("Past/Pot0/Sprout3").visible, "it is planted")
	await _walk_local(63, [[-1.9, -4.0], [-1.9, -1.9], [2.0, -1.9], [2.0, -2.8]])
	await _tap(63, "Again", "Start again", 0.5)
	check(room.planted == [0, 0, 0, 0], "dug up")
	await _walk_local(63, [[2.0, -1.9]])
	for i in 4:
		var seed_kind: int = BeanPots.ANSWER[i]
		await _walk_local(63, [[-2.0 + seed_kind, -1.9]])
		await _tap(63, "Seed%d" % seed_kind, "seed", 0.7)
		var x := -1.8 + 1.2 * i
		var aisle := -1.9 if x < 0 else 2.0
		await _walk_local(63, [[aisle, -1.9], [aisle, -4.0], [x, -4.0]])
		await _tap(63, "Pot%d" % i, "Plant the", 0.2)
		await _walk_local(63, [[aisle, -4.0], [aisle, -1.9]])
	check(BeanPots.solved(room.planted), "the stairs are planted")
	await _walk_local(63, [[-1.8, -1.3]])
	await _tap(63, "Core", "Come back to now", 0.9)
	check(not room.past and room.get_node("Present/Vine3/V2").visible, "and they have grown")
	await _walk_local(63, [[2.0, -1.9], [2.0, -3.6], [2.6, -3.9]])
	await _tap(63, "Peg", "Take the peg", 0.08)
	check(GameState.has_flag("peg_taken") and not room.get_node("Present/Peg").visible, "the peg is down")
	await _walk_local(63, [[2.0, -1.9], [0.0, -1.9]])
	await _go_out(63)
	await _after_door(63, "peg_taken")

func _door_064() -> void:
	await _go_in(64)
	var room: StillRoom = _room(64)
	var figure: Node3D = room.get_node("Present/Figure")
	var near := [[-1.8, -1.6]]
	var far := [[1.8, -8.6]]
	check(not room.past and not figure.visible, "nobody there")
	for round in 3:
		await _walk_local(64, near)
		await _tap(64, "Core0", "Go back", 0.9)
		check(room.past and not figure.is_visible_in_tree(), "nobody then")
		check(room.prompt_for("core0") == "It is quiet. Try the other one.", "that stand is used up")
		await _walk_local(64, far)
		await _tap(64, "Core1", "Come back to now", 0.9)
		if round < 2:
			check(figure.visible and is_equal_approx(figure.position.z, StillRoom.SPOTS[round]), "somebody, time %d" % (round + 1))
	check(GameState.has_flag("figure_gone") and not figure.visible and not room.get_node("FarDoor").visible, "gone, and the far door is open")
	await _walk_local(64, [[0.0, -6.0]])
	await _tap(64, "Rabbit", "Look at the rabbit", 0.25)
	check("evidence_rabbit_ear" in Journal.found, "the rabbit is remembered")
	game.document_view.close()
	await _walk_local(64, [[0.0, -13.0], [0.0, -6.0]])
	await _go_out(64)
	await _after_door(64, "figure_gone")

func _door_065() -> void:
	await _go_in(65)
	var room: HideRoom = _room(65)
	var count := 0
	for a in 6:
		for b in 6:
			for c in 6:
				count += 1 if SafePlaces.safe([a, b, c]) else 0
	check(count == 1, "one way of hiding them is safe")
	await _walk_local(65, [[-1.7, -1.3]])
	await _tap(65, "Core", "Go back", 0.9)
	await _walk_local(65, [[-0.6, -1.3]])
	await _tap(65, "Treasure2", "Pick up the bear", 0.3)
	await _walk_local(65, [[2.0, -1.3], [2.2, -2.2]])
	await _tap(65, "Place2", "Too small for the bear")
	check(room.at[2] == -1, "the bear does not go in the drawer")
	# hide the bear where it will not last, look, and start again
	await _walk_local(65, [[1.4, -3.4], [1.2, -5.4]])
	await _tap(65, "Place3", "Hide the bear here")
	await _walk_local(65, [[0.72, -3.4], [0.72, -1.3], [-2.0, -1.3]])
	await _tap(65, "Core", "Come back to now", 0.9)
	check(not GameState.has_flag("treasures_safe") and not room.get_node("Present/Kept2").visible, "the shelf fell")
	await _tap(65, "Core", "Go back", 0.9)
	await _walk_local(65, [[1.4, -1.6]])
	await _tap(65, "Again", "Start again", 0.3)
	check(room.at == [-1, -1, -1], "all three back on the table")
	# the marble in the drawer
	await _walk_local(65, [[-1.5, -1.6]])
	await _tap(65, "Treasure0", "Pick up the marble", 0.07)
	await _walk_local(65, [[2.0, -1.3], [2.2, -2.2]])
	await _tap(65, "Place2", "Hide the marble here")
	# the book in the nook
	await _walk_local(65, [[2.0, -1.3], [-0.75, -1.4]])
	await _tap(65, "Treasure1", "Pick up the book", 0.05)
	await _walk_local(65, [[-2.4, -1.4], [-2.4, -3.6], [-2.3, -3.6]])
	await _tap(65, "Place1", "Hide the book here")
	# the bear on the window seat
	await _walk_local(65, [[-2.4, -3.6], [-2.4, -1.4], [0.0, -1.4]])
	await _tap(65, "Treasure2", "Pick up the bear", 0.3)
	await _walk_local(65, [[-2.4, -1.4], [-2.4, -5.2], [-1.6, -5.4]])
	await _tap(65, "Place0", "Hide the bear here")
	await _walk_local(65, [[-2.4, -5.2], [-2.4, -1.8], [-2.0, -1.3]])
	await _tap(65, "Core", "Come back to now", 0.9)
	check(GameState.has_flag("treasures_safe"), "all three are still here")
	check(range(3).all(func(t): return room.get_node("Present/Kept%d" % t).visible), "and can be seen")
	await _walk_local(65, [[-1.0, -1.3]])
	await _go_out(65)
	await _after_door(65, "treasures_safe")

func _door_066() -> void:
	await _go_in(66)
	var room: HeightRoom = _room(66)
	await _walk_local(66, [[0.6, -2.8]])
	await _tap(66, "MarksNow", "Look at the marks", 1.2)
	check(not GameState.has_flag("marks_seen"), "one time is not enough")
	check(room.prompt_for("marks") == "Now look in the other time", "and it says so")
	await _walk_local(66, [[-1.0, -1.5]])
	await _tap(66, "Core", "Go back", 0.9)
	await _walk_local(66, [[0.6, -2.8]])
	await _tap(66, "MarksThen", "Look at the marks", 1.2)
	check(GameState.has_flag("marks_seen") and "evidence_marks" in Journal.found, "both seen, and noted")
	game.document_view.close()
	await _walk_local(66, [[0.0, -2.8]])
	await _go_out(66)
	await _after_door(66, "marks_seen")

func _door_067() -> void:
	await _go_in(67)
	var room: EngineRoom = _room(67)
	await _walk_local(67, [[-1.7, -1.3]])
	await _tap(67, "Core", "Go back", 0.9)
	var press := func(node: String, x: float, prompt: String):
		await _walk_local(67, [[x, -1.4]])
		await _tap(67, node, prompt, 0.83)
	check(room.prompt_for("push") == "" and room.prompt_for("undo") == "", "nothing to push or undo yet")
	for i in 3:
		await press.call("Pull", -1.05, "Pull in the front car")
	check(room.prompt_for("pull") == "The siding is full", "the siding holds three")
	await press.call("Undo", 0.35, "Undo")
	check(room.train.siding == [4, 2], "undo takes one back")
	await press.call("Again", 1.05, "Start again")
	check(room.train.line == Shunting.START and room.train.siding.is_empty(), "and again starts over")
	var moves := "PPPOOPOOPPOO"
	for move in moves:
		if move == "P":
			await press.call("Pull", -1.05, "Pull in")
		else:
			await press.call("Push", -0.35, "Push out")
	check(GameState.has_flag("train_ordered"), "the train is in order")
	check(room.get_node("Past/Car6").position.is_equal_approx(EngineRoom.spot(0, 5)), "the bell goes last")
	await _walk_local(67, [[1.9, -1.4], [-1.7, -1.3]])
	await _tap(67, "Core", "Come back to now", 0.9)
	await _walk_local(67, [[0.0, -1.3]])
	await _go_out(67)
	await _after_door(67, "train_ordered")

func _door_068() -> void:
	await _go_in(68)
	var room: WaitingRoom = _room(68)
	check(await _until(func(): return room.knocks >= 2, 6.0), "two knocks")
	await _walk_local(68, [[-1.7, -1.3]])
	await _tap(68, "Core", "Go back", 0.9)
	await _walk_local(68, [[1.6, -5.8]])
	check(room.prompt_for("inside") == "" and room.get_node("Past/Shut").visible, "the wardrobe is shut")
	await _walk_local(68, [[-1.7, -1.3]])
	await _tap(68, "Core", "Come back to now", 0.9)
	await _walk_local(68, [[1.6, -5.8]])
	await _tap(68, "Knock", "Knock once", 1.2)
	var heard := room.knocks
	await _frames(400)
	check(GameState.has_flag("knocked_back") and room.knocks == heard, "answered, and it stops")
	await _walk_local(68, [[-1.7, -1.3]])
	await _tap(68, "Core", "Go back", 0.9)
	await _walk_local(68, [[1.6, -5.8]])
	check(room.get_node("Past/Open").visible, "it is open then")
	await _tap(68, "Inside", "Look inside", 1.3)
	check(GameState.has_flag("wardrobe_seen") and "evidence_one_more" in Journal.found, "the scratches are noted")
	game.document_view.close()
	await _walk_local(68, [[0.0, -4.0]])
	await _go_out(68)
	await _after_door(68, "wardrobe_seen")

func _door_069() -> void:
	await _go_in(69)
	var room: ClockRoom = _room(69)
	var ways := []
	for a in range(-1, 4):
		for b in range(-1, 4):
			for c in range(-1, 4):
				for d in range(-1, 4):
					var at := [a, b, c, d]
					var fitted := range(4).all(func(g): return at[g] < 0 or GearTrain.fits(at, g, at[g]))
					if fitted and GearTrain.joined(at):
						ways.append(at)
	check(ways.has(GearTrain.ANSWER), "the answer joins the wheels")
	check(ways.all(func(w): return w[1] == 1 and w[2] == 0), "and every way uses the middle and large gears there (%s)" % str(ways))
	await _walk_local(69, [[1.6, -1.4]])
	await _tap(69, "Core", "Go back", 0.9)
	var gear := func(g: int, prompt: String):
		await _walk_local(69, [[-1.3, [-2.9, -3.45, -4.1, -4.95][g]]])
		await _tap(69, "Gear%d" % g, prompt)
	var peg := func(p: int, prompt: String):
		var x: float = GearTrain.PEGS[p].x
		await _walk_local(69, [[x, -4.7]])
		await _tap(69, "Peg%d" % p, prompt)
	await peg.call(0, "Pick up a gear first")
	await gear.call(3, "Pick up the biggest gear")
	await peg.call(0, "No room for it there")
	await gear.call(0, "Pick up the small gear")
	await peg.call(0, "Fit the gear here")
	check(room.at == [0, -1, -1, -1], "fitted")
	await _walk_local(69, [[-0.57, -4.7]])
	await _tap(69, "Gear0", "Take it off")
	check(room.at == [-1, -1, -1, -1], "and off again")
	await gear.call(2, "Pick up the large gear")
	await peg.call(0, "Fit the gear here")
	await gear.call(1, "Pick up the middle gear")
	await peg.call(1, "Fit the gear here")
	await _walk_local(69, [[1.6, -1.4]])
	check(not GameState.has_flag("clock_running"), "nothing until it is now")
	await _tap(69, "Core", "Come back to now", 0.9)
	check(GameState.has_flag("clock_running"), "the clock goes")
	var hand: Node3D = room.get_node("Hands/Minute")
	var before := hand.rotation.z
	await _frames(30)
	check(not is_equal_approx(hand.rotation.z, before), "its hands move")
	await _walk_local(69, [[0.0, -1.4]])
	await _go_out(69)
	await _after_door(69, "clock_running")

func _door_070() -> void:
	await _go_in(70)
	var room: PorchRoom = _room(70)
	check(room.prompt_for("photo") == "", "no photograph yet")
	await _walk_local(70, [[-1.7, -1.3]])
	await _tap(70, "Core", "Go back", 0.9)
	await _walk_local(70, [[-0.3, -2.8]])
	await _tap(70, "Camera", "Take a photograph", 0.09)
	check(GameState.has_flag("photo_taken") and room.prompt_for("camera") == "", "one photograph")
	await _walk_local(70, [[-1.7, -1.3]])
	await _tap(70, "Core", "Come back to now", 0.9)
	await _walk_local(70, [[-0.3, -2.8]])
	check(room.get_node("Present/Photo").visible, "it is on the stool")
	await _tap(70, "Photo", "Look at the photograph")
	check(GameState.has_flag("photo_found") and "evidence_one_coat" in Journal.found, "and noted")
	game.document_view.close()
	await _walk_local(70, [[0.0, -1.3]])
	await _go_out(70)
	await _after_door(70, "photo_found")

func _door_071() -> void:
	await _go_in(71)
	var room: PlateRoom = _room(71)
	check(FlipStack.new().shortest().size() == 5, "five flips at the fewest")
	await _walk_local(71, [[-1.6, -1.2]])
	await _tap(71, "Core", "Go back", 0.9)
	var plate := func(size: int, prompt: String):
		await _walk_local(71, [[0.0, -1.7]])
		var node: Node3D = room.get_node("Past/Plate%d" % size)
		await use(node.global_position + room.global_basis * Vector3(0, 0.1, 0.46), prompt)
		await _frames(3)
	check(room.prompt_for("plate5") == "", "the top plate alone does not move")
	await plate.call(FlipStack.START[0], "Flip from here up")
	check(room.plates.stack == [5, 2, 4, 1, 3], "the whole stack turns over")
	await _walk_local(71, [[-1.35, -1.4]])
	await _tap(71, "Undo", "Undo", 0.83)
	check(room.plates.stack == FlipStack.START, "and back")
	await plate.call(FlipStack.START[1], "Flip from here up")
	await _walk_local(71, [[1.35, -1.4]])
	await _tap(71, "Again", "Start again", 0.83)
	check(room.plates.stack == FlipStack.START, "start again")
	for i in room.plates.shortest():
		await plate.call(room.plates.stack[i], "Flip from here up")
	check(GameState.has_flag("plates_stacked"), "stacked")
	await _walk_local(71, [[-1.6, -1.2]])
	await _tap(71, "Core", "Come back to now", 0.9)
	check(is_equal_approx(room.get_node("Present/Old5").position.y, PlateRoom.spot(0).y), "still stacked now")
	await _walk_local(71, [[0.0, -1.2]])
	await _go_out(71)
	await _after_door(71, "plates_stacked")

func _door_072() -> void:
	await _go_in(72)
	var room: SkyRoom = _room(72)
	var ways := 0
	for b in 9:
		for w in 9 - b:
			for g in 9 - b - w:
				var m := SkyMix.new()
				m.scoops = [b, w, g]
				if m.matches():
					ways += 1
					check(m.colour().is_equal_approx(SkyMix.sky()), "a match looks the same")
	check(ways == 2, "three and one, or six and two")
	await _walk_local(72, [[-1.6, -1.2]])
	await _tap(72, "Core", "Go back", 0.9)
	var jar := func(i: int, prompt: String):
		await _walk_local(72, [[-1.15 + 0.62 * i, -2.5]])
		await _tap(72, "Jar%d" % i, prompt, 0.2)
	await jar.call(2, "Pour a scoop of green")
	await jar.call(0, "Pour a scoop of blue")
	check(room.mix.scoops == [1, 0, 1] and room.get_node("Past/Liquid").visible, "it is in the jar")
	await _walk_local(72, [[1.75, -2.2]])
	await _tap(72, "Empty", "Empty the jar", 0.83)
	check(room.mix.total() == 0, "emptied")
	for i in [0, 0, 0]:
		await jar.call(i, "Pour a scoop of blue")
	check(not GameState.has_flag("sky_mixed"), "blue alone is not it")
	await jar.call(1, "Pour a scoop of white")
	check(GameState.has_flag("sky_mixed"), "the sky")
	await _walk_local(72, [[-1.6, -1.2], [0.0, -1.2]])
	await _go_out(72)
	await _after_door(72, "sky_mixed")

func _door_073() -> void:
	await _go_in(73)
	var room: NightRoom = _room(73)
	var hand: Node3D = room.get_node("Present/Clock0/Minute")
	var before := hand.rotation.z
	await _frames(20)
	check(hand.rotation.z > before, "the hands run backwards")
	await _walk_local(73, [[0.0, -4.5]])
	check(room.passed == 1 and not room.past, "a chime, and not yet")
	check(await _until(func(): return room.past, 4.0), "then it is then")
	await _walk_local(73, [[0.0, -8.5]])
	check(await _until(func(): return not room.past, 4.0), "and now again")
	await _walk_local(73, [[0.0, -12.5]])
	check(await _until(func(): return room.past, 4.0), "and then")
	await _walk_local(73, [[0.0, -14.4]])
	await _tap(73, "LastClock", "Look at the clock")
	check(GameState.has_flag("clocks_stopped") and "evidence_backwards" in Journal.found, "all the clocks stop, and it is noted")
	var minutes := [room.get_node("Past/Clock3/Minute").rotation.z, room.get_node("Present/Clock8/Minute").rotation.z, room.get_node("LastClock/Minute").rotation.z]
	check(is_equal_approx(minutes[0], minutes[1]) and is_equal_approx(minutes[1], minutes[2]), "at the same minute")
	game.document_view.close()
	await _walk_local(73, [[0.0, -8.0], [0.0, -2.0]])
	await _go_out(73)
	await _after_door(73, "clocks_stopped")

func _door_074() -> void:
	var found := 0
	for a in 4:
		for b in 4:
			for c in 4:
				for d in 4:
					var o := [a, b, c, d]
					if a != b and a != c and a != d and b != c and b != d and c != d and PotatoPrints.paint(o) == PotatoPrints.paint(PotatoPrints.ANSWER):
						found += 1
	check(found == 1, "only one order of the stamps makes her picture")
	await _go_in(74)
	var room: PotatoRoom = _room(74)
	await _walk_local(74, [[-1.6, -1.2]])
	await _tap(74, "Core", "Go back")
	await _walk_local(74, [[-1.2, -2.2], [0.0, -2.3]])
	for s in [0, 1]:
		await _tap(74, "Stamp%d" % s, "Print", 0.25)
	check(room.prints.order == [0, 1], "two prints")
	await _walk_local(74, [[-1.4, -2.2]])
	await _tap(74, "Undo", "Undo", 0.83)
	check(room.prints.order == [0] and room.get_node("Past/Stamp1").visible, "undo gives a stamp back")
	await _walk_local(74, [[0.0, -2.2], [1.4, -2.2]])
	await _tap(74, "Again", "Start again", 0.83)
	check(room.prints.order.is_empty() and not room.get_node("Cell0").visible, "start again cleans the paper")
	await _walk_local(74, [[0.0, -2.3]])
	for s in PotatoPrints.ANSWER:
		await _tap(74, "Stamp%d" % s, "Print", 0.25)
	check(GameState.has_flag("potatoes_printed"), "her picture is made")
	await _walk_local(74, [[-1.6, -1.2]])
	await _go_out(74)
	await _after_door(74, "potatoes_printed")

func _door_075() -> void:
	await _go_in(75)
	var room: DrawingRoom = _room(75)
	await _walk_local(75, [[-1.6, -4.0], [-1.6, -10.2]])
	await _tap(75, "EndNow", "Look at the last picture")
	check(room.get_node("Present/SaidNow").visible and not GameState.has_flag("long_drawing_seen"), "it goes on; only half seen")
	await _walk_local(75, [[0.0, -8.0], [1.6, -1.2]])
	await _tap(75, "Core", "Go back", 0.9)
	await _walk_local(75, [[-1.6, -4.0], [-1.6, -7.0]])
	await _tap(75, "EndThen", "Look at the last picture")
	check(GameState.has_flag("long_drawing_seen") and "evidence_long_drawing" in Journal.found, "both ends seen, and it is noted")
	game.document_view.close()
	await _walk_local(75, [[-1.0, -2.0], [0.0, -1.0]])
	await _go_out(75)
	await _after_door(75, "long_drawing_seen")

func _door_076() -> void:
	var rules := LastButton.new()
	rules.game = 1
	for n in [3, 3]:
		rules.take(n)
		rules.reply()
	check(rules.left < 3 and not rules.won(), "she does not slip in later games")
	await _go_in(76)
	var room: ButtonRoom = _room(76)
	await _walk_local(76, [[-1.6, -1.2]])
	await _tap(76, "Core", "Go back", 0.9)
	await _walk_local(76, [[-0.6, -1.5], [0.0, -1.5]])
	var turn := func(): return await _until(func(): return room.buttons.your_turn, 4.0)
	await _tap(76, "Take2", "Take 2", 0.83)
	await turn.call()
	check(room.buttons.left == 7, "she slips once in the first game")
	await _walk_local(76, [[0.9, -1.6]])
	await _tap(76, "Again", "Start again", 0.83)
	check(room.buttons.left == 10 and room.buttons.game == 1, "start again")
	await _walk_local(76, [[0.0, -1.5]])
	for n in [1, 3, 3]:
		await _tap(76, "Take%d" % n, "Take %d" % n, 0.83)
		await turn.call()
	check(GameState.has_flag("button_won") and room.buttons.left == 0, "she takes the last one")
	await _walk_local(76, [[-1.6, -1.2]])
	await _go_out(76)
	await _after_door(76, "button_won")

func _door_077() -> void:
	await _go_in(77)
	var room: CallingDoorRoom = _room(77)
	await _walk_local(77, [[0.0, -4.0]])
	check(await _until(func(): return room.calls > 0, 4.0), "a voice calls from behind the door")
	await _walk_local(77, [[0.0, -8.6]])
	await _tap(77, "DoorNow", "Open the door")
	check(GameState.has_flag("called_now") and not GameState.has_flag("voices_heard"), "open now, and only one heard")
	await _walk_local(77, [[-1.6, -1.2]])
	await _tap(77, "Core", "Go back", 0.9)
	var before := room.calls
	await _walk_local(77, [[0.0, -4.0]])
	check(await _until(func(): return room.calls > before, 4.0), "then the other voice")
	await _walk_local(77, [[0.0, -8.6]])
	await _tap(77, "DoorThen", "Open the door")
	check(GameState.has_flag("voices_heard") and "evidence_same_call" in Journal.found, "both heard, and it is noted")
	game.document_view.close()
	await _walk_local(77, [[0.0, -2.0]])
	await _go_out(77)
	await _after_door(77, "voices_heard")

const SHED_PUSHES := [[Vector2i(4, 1), "near"], [Vector2i(3, 1), "left"], [Vector2i(2, 1), "left"], [Vector2i(1, 1), "left"], [Vector2i(0, 1), "near"], [Vector2i(0, 2), "near"], [Vector2i(0, 3), "near"], [Vector2i(4, 2), "near"], [Vector2i(4, 3), "near"], [Vector2i(2, 2), "left"], [Vector2i(1, 2), "left"]]

func _door_078() -> void:
	var rules := CratePush.new()
	for step in SHED_PUSHES:
		rules.push(rules.crates.find(step[0]), step[1])
	check(rules.solved(), "eleven pushes tidy the shed")
	await _go_in(78)
	var room: ShedRoom = _room(78)
	await _walk_local(78, [[-1.6, -1.0]])
	await _tap(78, "Core", "Go back", 0.9)
	await _walk_local(78, [[0.0, -1.0]])
	await _tap(78, "Crate2", "Choose this crate", 0.4)
	await _tap(78, "Near", "Push near", 0.83)
	check(room.shed.crates[2] == Vector2i(4, 2), "a push")
	await _walk_local(78, [[-1.6, -1.6]])
	await _tap(78, "Undo", "Undo", 0.83)
	check(room.shed.crates == CratePush.START, "undo")
	await _walk_local(78, [[0.0, -1.0]])
	for step in SHED_PUSHES:
		var i := room.shed.crates.find(step[0])
		if room.chosen != i:
			await _tap(78, "Crate%d" % i, "Choose this crate", 0.4)
		await _tap(78, String(step[1]).capitalize(), "Push " + step[1], 0.83)
		await _frames(20)
	check(GameState.has_flag("shed_tidied"), "every mark has its crate")
	await _walk_local(78, [[0.0, -0.3], [0.0, 0.0]])
	await _frames(5)
	await _go_out(78)
	check(is_equal_approx(player.reach, Player.REACH), "reach is normal again outside")
	await _after_door(78, "shed_tidied")

func _door_079() -> void:
	await _go_in(79)
	var room: HookRoom = _room(79)
	check(room.prompt_for("wet") == "", "the coat is not to be touched yet")
	await _walk_local(79, [[-1.6, -1.2]])
	await _tap(79, "Core", "Go back", 0.9)
	await _walk_local(79, [[-1.6, -3.1]])
	await _tap(79, "Coat", "Take the coat", 0.05)
	check(room.carrying and not room.get_node("Past/Coat").visible, "the coat is in your arms")
	await _walk_local(79, [[-0.3, -4.4]])
	await _tap(79, "Hook", "Hang it up")
	check(GameState.has_flag("little_coat_hung") and room.get_node("Past/HungCoat").visible, "it hangs on the low hook")
	await _walk_local(79, [[-0.3, -3.0], [-1.6, -1.2]])
	await _tap(79, "Core", "Come back to now", 0.9)
	await _walk_local(79, [[0.6, -4.4]])
	await _tap(79, "WetCoat", "Touch the coat", -0.4)
	check(GameState.has_flag("wet_coat_touched") and "evidence_wet_coat" in Journal.found, "it is wet, and it is noted")
	game.document_view.close()
	await _walk_local(79, [[0.0, -1.5]])
	await _go_out(79)
	await _after_door(79, "wet_coat_touched")

func _door_080() -> void:
	# one way for each board
	check(not Timekeeper.way_across().is_empty(), "there is a way across")
	for i in 2:
		var fewer: Array = Timekeeper.STANDS.duplicate()
		fewer.remove_at(i)
		check(Timekeeper.way_across(fewer).is_empty(), "stand %d is needed" % i)
	var plantings := 0
	for a in 4:
		for b in 4:
			for c in 4:
				plantings += 1 if Timekeeper.vines_stand([a, b, c]) else 0
	check(plantings == 1 and Timekeeper.vines_stand(Timekeeper.SEEDS), "one planting makes the stairs")
	var trains := []
	for code in 625:
		var at := [code % 5 - 1, code / 5 % 5 - 1, code / 25 % 5 - 1, code / 125 % 5 - 1]
		var legal := range(4).all(func(g): return at[g] < 0 or Timekeeper.fits(at, g, at[g]))
		if legal and Timekeeper.joined(at):
			trains.append(at)
	check(trains == [Timekeeper.ANSWER], "one train of gears drives the hand (%s)" % str(trains))
	await _go_in(80)
	var room: KeeperRoom = _room(80)
	var ended := [false]
	game.world.finished.disconnect(game._ending)
	game.world.finished.connect(func(): ended[0] = true)
	var hand: Node3D = room.get_node("Hand")
	# stage one
	check(room.prompt_for("core0") == "Step onto its tile", "a stand cannot be used from another tile")
	await _walk_local(80, [[-0.5, -0.9], [-1.5, -0.9], [-1.5, -1.2]])
	await _walk_local(80, [[1.5, -0.9], [1.5, -2.0]])
	await _walk_local(80, [[1.5, -3.0]])
	await _tap(80, "AgainR", "Start again", 0.83)
	check(room.to_local(player.global_position).z > -1.3 and not room.past, "start again returns to the door")
	var on := Timekeeper.START
	var swaps := 0
	for step in Timekeeper.way_across():
		if step is int:
			swaps += 1
			await _tap(80, "CoreL" if step == 0 else "CoreR", "Come back to now" if room.past else "Go back", 0.9)
		else:
			var w := KeeperRoom.cell_centre(step)
			if on == Timekeeper.START:
				await _walk_local(80, [[w.x, -0.9]])
			await _walk_local(80, [[w.x, w.z]])
			on = step
	await _frames(5)
	check(swaps == 2 and GameState.has_flag("face_crossed"), "across the face, with two swaps")
	check(not room.has_node("Past/Gaps") and not room.has_node("Present/Gaps"), "and the floor is whole")
	await _frames(130)
	check(is_equal_approx(hand.rotation.y, -TAU / 3.0), "the hand has moved a third")
	# stage two
	await _walk_local(80, [[on.x - 1.5, -7.9], [2.8, -7.9]])
	if not room.past:
		await _tap(80, "CoreB", "Go back", 0.9)
	await _walk_local(80, [[-1.2, -8.0]])
	await _tap(80, "Pot0", "Pick a seed first", 0.2)
	await _walk_local(80, [[-3.4, -8.1]])
	await _tap(80, "Seed1", "Take the one-leaf seed", 0.7)
	await _walk_local(80, [[0.0, -7.9]])
	await _tap(80, "Pot1", "Plant the one-leaf seed here", 0.2)
	await _walk_local(80, [[-1.0, -7.9]])
	await _tap(80, "Again2", "Start again", 0.83)
	check(room.planted == [0, 0, 0], "dug up")
	for i in 3:
		var kind: int = Timekeeper.SEEDS[i]
		await _walk_local(80, [[-4.0 + 0.6 * kind, -8.1]])
		await _tap(80, "Seed%d" % kind, "seed", 0.7)
		await _walk_local(80, [[-1.2 + 1.2 * i, -7.9]])
		await _tap(80, "Pot%d" % i, "Plant the", 0.2)
	await _walk_local(80, [[2.8, -7.9]])
	await _tap(80, "CoreB", "Come back to now", 0.9)
	await _walk_local(80, [[2.2, -8.0]])
	await _tap(80, "Key", "Take the winding key", 0.25)
	check(GameState.has_flag("vines_climbed"), "the key is taken")
	await _frames(130)
	check(is_equal_approx(hand.rotation.y, -TAU / 3.0 * 2.0), "the hand has moved two thirds")
	# stage three
	await _walk_local(80, [[0.0, -8.0], [0.0, -10.8], [2.2, -11.2]])
	await _tap(80, "CoreC", "Go back", 0.9)
	for g in 4:
		var peg: int = Timekeeper.ANSWER[g]
		if peg < 0:
			continue
		await _walk_local(80, [[-2.4, -13.0], [-2.8, [-11.9, -12.55, -13.4, -14.45][g]]])
		await _tap(80, "Gear%d" % g, "Pick up", 0.0)
		var x: float = Timekeeper.PEGS[peg].x
		await _walk_local(80, [[-2.4, -13.0], [x, -16.3]])
		await _tap(80, "Peg%d" % peg, "Fit the gear here", 0.0)
	check(room.at == Timekeeper.ANSWER and not GameState.has_flag("gears_driven"), "fitted, then")
	await _walk_local(80, [[0.0, -13.0], [2.2, -11.2]])
	await _tap(80, "CoreC", "Come back to now", 0.9)
	check(GameState.has_flag("gears_driven"), "and now it drives the hand")
	# the reveal
	check(room.signing and room.get_node("Reveal").visible, "two of her stand on the face")
	check(room.prompt_for("core") == "", "nothing else can be touched")
	check(await _until(func(): return GameState.ui_open, 30.0), "she speaks, and the page opens")
	check("evidence_age" in Journal.found and not room.get_node("Reveal/Child").visible, "only the grown one is left, and the page is kept")
	check(not GameState.has_flag("seen_her"), "the door waits for the page to be closed")
	game.document_view.close()
	check(await _until(func(): return GameState.has_flag("seen_her"), 20.0), "then the door opens")
	await _frames(110)
	check(is_equal_approx(hand.rotation.y, -TAU), "the hand is at the hour")
	await _walk_local(80, [[2.6, -13.0], [2.8, -15.5], [4.0, -15.5]])
	await _frames(10)
	check(GameState.has_flag("world4_complete") and GameState.has_flag("door_081_open") and ended[0], "out through the door: World 4 is finished")
	check(SaveManager.load_game() and Worlds.card_pending() == 4, "saved: loading comes back to the card")
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var said: Array = card.find_children("*", "Label", true, false).map(func(l): return l.text)
	check("World 4 is complete." in said and "World 5   The Final Reality" in said and card.find_child("GoOn", true, false) is Button, "the card names World 5, with a way on to it")
	check(card.find_child("BackToMenu", true, false) is Button, "with a way to the menu")
	card.queue_free()
	await _after_door(80, "seen_her")
