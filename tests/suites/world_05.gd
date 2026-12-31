extends TestBase
## World 5: the last corridor, arriving in it and saving there. As doors are built, each gets a playthrough function here
## and `only=N` runs that door from the flags that lead to it.

func _init() -> void:
	suite_name = "world_05"
	run_limit = 1500.0   # seconds; grows with each door

func run(only: int) -> void:
	begin()
	var doors := {81: _door_081, 82: _door_082, 83: _door_083, 84: _door_084, 85: _door_085, 86: _door_086, 87: _door_087, 88: _door_088, 89: _door_089, 90: _door_090, 91: _door_091, 92: _door_092, 93: _door_093, 94: _door_094, 95: _door_095, 96: _door_096, 97: _door_097, 98: _door_098, 99: _door_099, 100: _door_100}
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

## The real game as it stands on reaching door n of World 5: Worlds 1 to 4 done, gone on, and every World 5 door before n done.
## Door 081 starts at the arrival spot, the others where a replay of them would.
func _progress_w5(n := 81) -> void:
	_progress_after_world4()
	GameState.flags["world5_started"] = true
	if n > 81:
		GameState.flags["world5_arrived"] = true
	for level in LevelManager.levels:
		if level.id < 81 or level.id >= n:
			continue
		for o in level.objectives:
			for part in o.done.split(","):
				if part.begins_with("flag:"):
					GameState.flags[part.trim_prefix("flag:")] = true
		GameState.flags[level.complete.trim_prefix("flag:")] = true
	var arrival: Array = Worlds.info(5).arrival
	GameState.player_transform = arrival.duplicate() if n == 81 else Replay.start_transform(n)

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
	check(int(level.id) == n and level.objectives.size() >= 3, "door %d has its objectives" % n)
	check(level.objectives.all(func(o): return String(o.get("hint", "")) != ""), "each with a hint")
	check(Replay.info(n).get("world", 1) == 5 and Replay.info(n).has("at"), "door %d has a replay entry with a landing spot" % n)
	check(ResourceLoader.exists("res://assets/audio/voice/eva_%03d.ogg" % n), "door %d has its E.V.A. recording" % n)

## Starts at door n, opens it and steps in.
func _go_in(n: int) -> void:
	_level_checks(n)
	_progress_w5(n)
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
	if n < 99:      # Door 100 has no lamp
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
	check(Replay.active and not GameState.has_flag(solved_flag) and not GameState.check(level.complete) and Worlds.current() == 5, "a replay of door %d starts fresh in World 5" % n)
	await _start()
	await _frames(10)
	check(game.world.name == "Final" and LevelManager.current_level().get("id") == n, "and loads the corridor at door %d" % n)
	check(LevelManager.current_objective().text == level.objectives[0].text, "with the first objective")
	Narrative.clear()
	game.free()
	Replay.leave(false)
	check(GameState.flags.keys() == real.keys(), "leaving the replay puts everything back")
	Replay.headless = false
	Replay.finish_delay = 6.0

func _test_scene() -> void:
	_progress_w5()
	GameState.flags["world5_arrived"] = true
	await _start()
	var world: Node3D = game.world
	var arrival: Array = Worlds.info(5).arrival
	check(Worlds.current() == 5 and world.name == "Final", "World 5 loads from its flags")
	check(player.global_position.distance_to(Vector3(arrival[0], arrival[1], arrival[2])) < 0.3, "the player is at the arrival spot")
	for n in range(81, 100):
		var door: Node = world.find_child("Door%03d" % n, true, false)
		check(door != null and door.has_node("DoorLamp") and int(door.get_node("DoorLamp").get_meta("number")) == n, "door %d has its lamp" % n)
	check(world.find_child("Door100", true, false) != null, "Door 100 stands at the far end")
	var lamp := func(n: int) -> String: return world.find_child("Door%03d" % n, true, false).get_node("DoorLamp").material_override.resource_path
	check(lamp.call(81).ends_with("time_lamp_on.tres") and lamp.call(82).ends_with("time_lamp_off.tres"), "only the first door's lamp is lit")
	var hall: Node = world.get_node("Hall")
	check(hall.find_children("*", "OmniLight3D", true, false).size() <= 4, "the corridor has at most four real lights")
	check(hall.find_children("*", "", true, false).size() < 1500, "the corridor stays under the node budget")
	check(world.find_children("*", "DirectionalLight3D", true, false).is_empty(), "no sun or moon in here")
	check(world.find_children("*", "", true, false).size() < 12000, "the world stays under the node budget")
	_check_yellow(world)
	await walk([[0.0, -10.0]])
	check(absf(player.global_position.y) < 0.15, "on the floor of the corridor")
	for point in [Vector3(-9, 0, -10), Vector3(9, 0, -10), Vector3(0, 0, 40)]:
		player.rotation.y = atan2(-(point.x - player.global_position.x), -(point.z - player.global_position.z))
		Input.action_press("move_forward")
		await _frames(200)
		Input.action_release("move_forward")
		check(absf(player.global_position.x) < 2.0 and player.global_position.z < 7.0 and absf(player.global_position.y) < 0.15, "the walls stop the player (%v)" % player.global_position)
	Narrative.clear()
	game.free()

## Yellow is Mara's. Nothing may be yellow unless it is in the group mara_yellow.
func _check_yellow(world: Node3D) -> void:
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
	check(yellow == 0, "nothing in World 5 is yellow")
	check(world.find_children("*", "Label3D", true, false).all(func(l): return not _is_yellow(l.modulate)), "no label is yellow")

func _test_arrival() -> void:
	_progress_w5()
	var said := []
	var hear := func(speaker: String, text: String, _seconds: float): said.append([speaker, text])
	EventBus.subtitle.connect(hear)
	await _start()
	check(GameState.has_flag("world5_arrived"), "arriving is noted")
	check(await _until(func(): return said.any(func(s): return s[1] == Narrative.lines.eva_arrival5.text), 8.0), "E.V.A. speaks on arrival")
	EventBus.subtitle.disconnect(hear)
	var spot := Vector3(0.5, 0.02, -7.0)
	player.global_position = spot
	await _frames(5)
	check(SaveManager.save_game(player), "saved in World 5")
	Narrative.clear()
	game.free()
	SaveManager.new_game()
	check(SaveManager.load_game() and Worlds.current() == 5 and Worlds.card_pending() == 0, "loading is in World 5, with no card due")
	await _start()
	check(game.world.name == "Final" and player.global_position.distance_to(spot) < 0.3, "back where the player stood")
	Narrative.clear()
	game.free()

func _door_081() -> void:
	await _go_in(81)
	var room: GoodnightRoom = _room(81)
	await _walk_local(81, [[2.6, -2.0]])
	await _tap(81, "Little7", "Say goodnight to the others first", 0.7)
	var spots := [[-2.6, -2.0], [-2.6, -4.2], [-2.4, -4.6], [-0.8, -4.6], [0.8, -4.6], [2.4, -4.6], [2.6, -4.2]]
	for i in 7:
		await _walk_local(81, [spots[i]])
		await _tap(81, "Little%d" % i, "Say goodnight", 0.7)
		check(not room.get_node("Little%d/Glow" % i).visible, "its light goes out")
	check(GameState.has_flag("doors_asleep") and room.get_node("Little7/Glow").visible, "the last one stays lit")
	await _walk_local(81, [[2.6, -2.2]])
	await _tap(81, "Little7", "Read the chalk", 0.7)
	check("evidence_goodnight" in Journal.found, "the chalk is noted")
	game.document_view.close()
	await _walk_local(81, [[0.0, -2.2]])
	await _go_out(81)
	await _after_door(81, "doors_asleep")

## Where the player stands to work a puzzle wall, then each board's moves as the data gives them, with Undo and Again tried first.
func _solve_wall(n: int, taps: Callable) -> void:
	var room: PuzzleRoom = _room(n)
	await _walk_local(n, [[0.0, -3.9]])
	var start: Variant = room.puzzle.now.duplicate(true)
	var wrong: Variant = room.puzzle.board()["try"]
	await taps.call(wrong)
	check(room.puzzle.stage == 0 and room.puzzle.now != start, "a move changes the board")
	await _post(n, "Undo")
	check(room.puzzle.now == start, "Undo takes it back")
	await taps.call(wrong)
	await _post(n, "Again")
	check(room.puzzle.now == start and not room.puzzle.can_undo(), "Again starts the board over")
	for stage in room.puzzle.boards.size():
		check(room.puzzle.stage == stage and not room.puzzle.is_solved(), "board %d is not solved yet" % (stage + 1))
		for move in room.puzzle.board().solution:
			await taps.call(move)
	check(room.done(), "solved")

func _post(n: int, which: String) -> void:
	await _walk_local(n, [[-1.0 if which == "Undo" else 1.0, -3.9]])
	await _tap(n, which, which, 0.8)
	await _walk_local(n, [[0.0, -3.9]])

func _door_082() -> void:
	await _go_in(82)
	await _solve_wall(82, func(move: Array):
		await _tap(82, "Pin%d" % int(move[0]), "Pick up this pin")
		await _tap(82, "Pin%d" % int(move[1]), "Swap with this pin"))
	await _go_out(82)
	await _after_door(82, "threads_free")

func _door_083() -> void:
	await _go_in(83)
	var room: LosingRoom = _room(83)
	await _walk_local(83, [[0.0, -2.0]])
	# looked at, a thing stays
	player.look_toward(_at(83, 1.8, -3.0, 0.3))
	await _frames(200)
	check(room.gone == 0 and room.get_node("Rabbit").visible, "what is looked at stays")
	for i in 4:
		var thing: Node3D = room.get_node(LosingRoom.THINGS[room.gone])
		# face the other way from it
		var here := room.player_at()
		var away := here * 2.0 - thing.position
		player.look_toward(_at(83, away.x, away.z, 1.6))
		var before := room.gone
		check(await _until(func(): return room.gone > before, 5.0), "%s goes when it is not watched" % LosingRoom.THINGS[before])
	check(GameState.has_flag("room_emptied") and not room.get_node("Window").visible, "the room is empty")
	await _walk_local(83, [[1.0, -2.6]])
	await _tap(83, "Mark", "Read the label")
	check("evidence_less" in Journal.found, "the label is noted")
	game.document_view.close()
	await _walk_local(83, [[0.0, -2.0]])
	await _go_out(83)
	await _after_door(83, "room_emptied")

func _door_084() -> void:
	await _go_in(84)
	await _solve_wall(84, func(move):
		await _tap(84, "Square%d" % int(move), "Jump here"))
	await _go_out(84)
	await _after_door(84, "court_crossed")

func _door_085() -> void:
	await _go_in(85)
	await _solve_wall(85, func(move):
		await _tap(85, "Jar%d" % int(move[0]), "Take the top marble", 0.45)
		await _tap(85, "Jar%d" % int(move[1]), "Drop it in", 0.45))
	await _go_out(85)
	await _after_door(85, "marbles_sorted")

func _door_086() -> void:
	await _go_in(86)
	var room: TinRoom = _room(86)
	await _walk_local(86, [[0.0, -1.9]])
	await _tap(86, "Inside", "Read inside the lid")
	check("evidence_tin" in Journal.found, "the lid is noted")
	game.document_view.close()
	await _tap(86, "Tin", "Something is still out")
	var spots := [[-1.0, -1.7], [-0.75, -4.4], [0.75, -4.4], [1.0, -1.7]]
	for i in 4:
		await _walk_local(86, [spots[i]])
		await _tap(86, "Thing%d" % i, "Put %s in" % TinRoom.THINGS[i], 0.05)
		check(room.get_node("Thing%d" % i).position.distance_to(TinRoom.slot(i)) < 0.01, "it is in the tin")
	await _walk_local(86, [[0.0, -1.9]])
	await _tap(86, "Tin", "Close the lid")
	check(GameState.has_flag("tin_closed") and not room.get_node("Thing0").visible, "shut, with everything in it")
	await _go_out(86)
	await _after_door(86, "tin_closed")

func _door_087() -> void:
	await _go_in(87)
	await _solve_wall(87, func(move):
		await _tap(87, "Notch%d" % int(move), "here" if not int(move) in _room(87).puzzle.now else "Mend it"))
	await _go_out(87)
	await _after_door(87, "snow_matched")

func _door_088() -> void:
	await _go_in(88)
	var room: PhotoHall = _room(88)
	check(room.passed == 0 and room.get_node("Photo0/Man").visible and room.prompt_for("back") == "", "he is still in the pictures")
	await _walk_local(88, [[0.0, -3.4]])
	check(room.passed == 1, "one is passed")
	check(await _until(func(): return not room.get_node("Photo0/Man").visible, 4.0), "and he is gone from it")
	check(room.get_node("Photo1/Man").visible, "not yet from the next")
	await _walk_local(88, [[0.0, -10.6]])
	check(room.passed == 4 and not GameState.has_flag("mirror_reached") and not room.get_node("Mirror/Self").visible, "the mirror is empty")
	await _walk_local(88, [[0.6, -10.2]])
	await _tap(88, "Back", "Look behind the frame")
	check("evidence_who" in Journal.found, "the back is noted")
	game.document_view.close()
	await _walk_local(88, [[0.0, -11.8]])
	check(await _until(func(): return GameState.has_flag("mirror_reached"), 4.0), "the reflection arrives")
	check(room.get_node("Mirror/Self").visible, "late")
	await _walk_local(88, [[0.0, -1.5]])
	await _go_out(88)
	await _after_door(88, "mirror_reached")

func _door_089() -> void:
	await _go_in(89)
	await _solve_wall(89, func(move):
		await _tap(89, "Isle%d" % int(move[0]), "Start a bridge here")
		await _tap(89, "Isle%d" % int(move[1]), "Bridge to here"))
	await _go_out(89)
	await _after_door(89, "duck_walked")

func _door_090() -> void:
	await _go_in(90)
	var room: TeaRoom = _room(90)
	await _walk_local(90, [[-2.3, -0.8]])
	for i in 3:
		await _tap(90, "Cup%d" % i, "Put out %s" % TeaRoom.CUPS[i], 0.05)
	check(GameState.has_flag("tea_laid"), "the table is laid")
	var cup: Node3D = room.get_node("Cup0")
	check(await _until(func(): return cup.position.distance_to(TeaRoom.HERS) < 0.01, 5.0), "and the big cup slides to her chair")
	await _walk_local(90, [[-1.2, -0.9], [-0.55, -1.7]])
	await _tap(90, "Saucer", "Look under the saucer")
	check("evidence_tea" in Journal.found, "the saucer is noted")
	game.document_view.close()
	await _walk_local(90, [[0.0, -1.4]])
	await _go_out(90)
	await _after_door(90, "tea_laid")

func _door_091() -> void:
	await _go_in(91)
	await _solve_wall(91, func(move):
		await _tap(91, "Arrow%d" % int(move), "Move"))
	await _go_out(91)
	await _after_door(91, "kite_home")

func _door_092() -> void:
	await _go_in(92)
	var room: ChairRow = _room(92)
	await _walk_local(92, [[0.3, -5.0]])
	await _frames(100)
	check(room.passed > 0 and room.passed < 11, "some chairs are passed")
	check(absf((room.get_node("Seat0/Coat") as Node3D).rotation.y) > 0.3, "a coat behind has turned to follow")
	check(not GameState.has_flag("chairs_passed"), "not at the end yet")
	await _walk_local(92, [[0.2, -11.8]])
	await _tap(92, "Card", "Read the card")
	check("evidence_chairs" in Journal.found, "the card is noted")
	game.document_view.close()
	await _walk_local(92, [[0.4, -12.8], [0.4, -15.0]])
	await _frames(5)
	check(room.passed == 11 and GameState.has_flag("chairs_passed"), "walking past the empty chair is enough")
	await _walk_local(92, [[0.4, -12.8], [0.3, -1.5], [0.0, -1.2]])
	await _go_out(92)
	await _after_door(92, "chairs_passed")

func _door_093() -> void:
	await _go_in(93)
	var room: DominoRoom = _room(93)
	await _solve_wall(93, func(move):
		var p := int(move[1])
		if int(move[0]) >= 0:
			await _tap(93, "Domino%d" % int(move[0]), "Pick it up")
			await _tap(93, "Slot%d" % p, "Lay it here")
		else:
			await _tap(93, "Domino%d" % int(room.puzzle.now[p][0]), "Turn it"))
	await _go_out(93)
	await _after_door(93, "ring_closed")

func _door_094() -> void:
	await _go_in(94)
	var room: RubRoom = _room(94)
	check(room.prompt_for("corner") == "", "the corner says nothing yet")
	await _walk_local(94, [[0.0, -3.9]])
	for who in [["His", "Put him in the door", "rubbed_his", "Hers"], ["Hers", "Put her in the door", "rubbed_hers", "His"]]:
		await _tap(94, who[0], who[1], 0.45)
		check(room.busy and room.prompt_for("his") == "", "nothing can be touched while it happens")
		check(await _until(func(): return GameState.has_flag(who[2]), 12.0), "%s is put in the door" % who[0])
		check(not (room.get_node(who[0] + "/Paper") as Node3D).visible, "and rubbed out")
		check((room.get_node(who[3] + "/Paper") as Node3D).visible and room.get_node(who[3]).position.x > 1.0, "the other is out in the day")
		check(GameState.has_flag("rubbed_both") == (who[0] == "Hers"), "both must be tried")
		await _tap(94, who[3], "Move them back", 0.45)
		check(await _until(func(): return not room.busy, 4.0), "they go back")
		check((room.get_node(who[0] + "/Paper") as Node3D).visible and room.get_node(who[0]).position.distance_to(RubRoom.HOME[who[0]]) < 0.01, "whole again")
	await _walk_local(94, [[1.4, -3.9]])
	await _tap(94, "Corner", "Read the corner")
	check("evidence_rubbed" in Journal.found, "the corner is noted")
	game.document_view.close()
	await _walk_local(94, [[0.0, -3.9]])
	await _go_out(94)
	await _after_door(94, "rubbed_both")

func _door_095() -> void:
	var said := []
	var hear := func(speaker: String, text: String, _seconds: float): said.append([speaker, text])
	EventBus.subtitle.connect(hear)
	await _go_in(95)
	var room: LastTime = _room(95)
	await _walk_local(95, [[0.0, -3.0]])
	check(room.passed == 1, "the first speaker starts")
	check(await _until(func(): return said.any(func(s): return s[1] == "No."), 6.0), "in the player's own voice")
	await _walk_local(95, [[0.0, -11.0]])
	check(room.passed == 4 and not GameState.has_flag("last_passed"), "four have spoken")
	check(await _until(func(): return said.any(func(s): return s[1] == "Let me forget."), 20.0), "to the last of the four")
	await _walk_local(95, [[-0.8, -12.6]])
	await _tap(95, "Label", "Read the tape label")
	check("evidence_runs" in Journal.found, "the label is noted")
	game.document_view.close()
	await _walk_local(95, [[0.0, -14.4]])
	await _frames(5)
	check(room.passed == 5 and GameState.has_flag("last_passed"), "walking past the silent one is enough")
	EventBus.subtitle.disconnect(hear)
	await _walk_local(95, [[0.0, -1.5]])
	await _go_out(95)
	await _after_door(95, "last_passed")

func _door_096() -> void:
	await _go_in(96)
	var room: BasketRoom = _room(96)
	await _walk_local(96, [[0.0, -3.9]])
	await _tap(96, "Lever", "Pull the lever")
	check(room.puzzle.now.pulls == 0, "the lever does not budge with nothing in")
	await _solve_wall(96, func(move):
		if int(move) == TwoBaskets.PULL:
			var before: int = room.puzzle.now.pulls
			await _tap(96, "Lever", "Pull the lever")
			check(room.puzzle.now.pulls == before + 1, "pull %d goes" % (before + 1))
		else:
			await _tap(96, BasketRoom.THINGS[int(move)], "the %s" % BasketRoom.NAMES[int(move)], 0.08))
	check(room.puzzle.now.pulls == 7, "in seven pulls, as the journal says")
	check(GameState.has_flag("duck_down") and GameState.has_flag("block_down"), "the steps on the way are noted")
	await _go_out(96)
	await _after_door(96, "rabbit_down")

func _door_097() -> void:
	await _go_in(97)
	var room: WindowRoom = _room(97)
	await _solve_wall(97, func(move):
		await _tap(97, "Arrow%d" % int(move), "Slide"))
	check(GameState.has_flag("home_first"), "the first picture is noted")
	await _walk_local(97, [[0.0, -3.9]])
	await _tap(97, "Last", "Look in the window")
	check("evidence_window" in Journal.found, "the last window is noted")
	game.document_view.close()
	await _go_out(97)
	await _after_door(97, "home_lit")

func _door_098() -> void:
	await _go_in(98)
	var room: PedalRoom = _room(98)
	await _solve_wall(98, func(move):
		await _tap(98, "Arrow%d" % int(move), "Hop"))
	check(GameState.has_flag("pedal_one") and GameState.has_flag("pedal_two"), "the steps on the way are noted")
	check(room.puzzle.now.changes == 3, "three changes of shape on the way")
	await _go_out(98)
	await _after_door(98, "basket_reached")

func _door_099() -> void:
	await _go_in(99)
	var room: EchoRoom = _room(99)
	# rooms already finished are not asked for again after a quit
	GameState.flags["echo_one"] = true
	room.puzzle.stage = 0
	room.puzzle.load_board()
	room._ready()
	check(room.puzzle.stage == 1, "a finished room stays finished")
	GameState.flags.erase("echo_one")
	room.puzzle.stage = 0
	room.puzzle.load_board()
	room.dress()
	await _solve_wall(99, func(move):
		if int(move) == EchoGrid.REMEMBER:
			await _tap(99, "Remember", "Remember")
		else:
			await _tap(99, "Arrow%d" % int(move), "Step"))
	check(GameState.has_flag("echo_one") and GameState.has_flag("echo_two"), "the rooms on the way are noted")
	check(room.puzzle.boards.size() == 3, "there are three rooms")
	await _go_out(99)
	await _after_door(99, "waited_for")

# --- Door 100. Everything here is done with real key events: W, Shift and E, and the arrows and Enter on the question. SPOILERS.

var _first_time := 0

func _hold(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)

## Runs to a place with the W and Shift keys held.
func _run_keys(x: float, z: float) -> void:
	_step = "running to (%.1f, %.1f)" % [x, z]
	var goal := Vector3(x, 0, z)
	var arrived := false
	_hold(KEY_SHIFT, true)
	_hold(KEY_W, true)
	for i in 700:
		var flat := Vector3(player.global_position.x, 0, player.global_position.z)
		if flat.distance_to(goal) < 0.25:
			arrived = true
			break
		player.rotation.y = atan2(-(goal.x - flat.x), -(goal.z - flat.z))
		await get_tree().physics_frame
	_hold(KEY_W, false)
	_hold(KEY_SHIFT, false)
	await _frames(12)
	check(arrived, "the keys walk to (%.1f, %.1f), stopped at %v" % [x, z, player.global_position])

## Looks at a thing in Door 100's room, checks what it says, and presses E.
func _e_on(node: String, expected: String, lift := Vector3.ZERO) -> void:
	player.look_toward((_room(100).get_node(node) as Node3D).to_global(lift))
	await _frames(3)
	var seen: String = player.focus.prompt_text() if player.focus else "(nothing)"
	check(seen == expected, "%s says '%s' (got '%s')" % [node, expected, seen])
	await _key(KEY_E)
	await _frames(2)

func _answer(question: String, yes: bool) -> void:
	check(game.choice_view.visible and game.choice_view._question.text == question, "it asks '%s'" % question)
	if yes:
		await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	await _frames(3)
	check(not game.choice_view.visible and _room(100).playing == "" != yes, "answered %s" % ("Yes" if yes else "Not yet"))

func _start_100() -> ThresholdRoom:
	await _start()
	game.world.finished.disconnect(game._ending)      # the real one would leave the test for the card
	await _frames(5)
	check(LevelManager.current_level().get("id") == 100, "the current door is 100")
	return _room(100)

## Opens the door a little, from where a replay starts.
func _open_100() -> void:
	await _run_keys(0.4, -128.2)
	await _e_on("Pivot/Handle", "Open Door 100")
	check(GameState.has_flag("door_100_entered"), "the door opens a little")
	await _until(func(): return absf(_room(100).get_node("Pivot").rotation_degrees.y - ThresholdRoom.AJAR) < 0.1, 6.0)

func _until_over(room: ThresholdRoom) -> void:
	for i in 6:
		if await _until(func(): return room.card_due, 15.0):
			break
	check(room.card_due, "the ending plays to its end")

## What the player's save says after an ending, then the card made from it. Leaves the game closed.
func _check_ending(ending: String, seen: Array, time: float) -> void:
	Narrative.clear()
	Audio.stop_all()
	game.free()
	SceneManager._rect.modulate.a = 0.0
	check(not Replay.active, "no replay is left running")
	SaveManager.new_game()
	check(SaveManager.load_game() and GameState.last_ending == ending and Endings.seen() == seen, "%s is in the player's save (%s)" % [ending, GameState.endings])
	check(GameState.has_flag("world5_complete") and Worlds.card_pending() == 5, "the game is marked as finished")
	if seen.size() == 1:
		check(absf(GameState.play_time - time) < 150.0, "and the time is the real game's (%d)" % GameState.play_time)
		_first_time = int(GameState.play_time)
	check(int(GameState.play_time) == _first_time, "a replay adds no time (%d, %d)" % [GameState.play_time, _first_time])
	var saved := int(GameState.play_time)
	Endings.fresh = true
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var text := func(n: String) -> String: return (card.find_child(n, true, false) as Label).text
	check(text.call("Ending") == ending, "the card names the ending")
	check(text.call("Time") == "Time played  " + FinalCard.clock(saved), "and the time played")
	check(text.call("Evidence") == "Evidence  %d of %d" % [Journal.evidence_count(), Journal.evidence_total()], "and the evidence")
	check(text.call("Endings") == "Endings seen  %d of 4" % seen.size() and text.call("Names") == ",  ".join(seen), "and the endings seen, and no others")
	check(card.find_child("Another", true, false) == null, "first there is only the way on")
	await _key(KEY_ENTER)
	await _frames(3)
	var roll: Control = card.find_child("Roll", true, false)
	check(roll != null, "Enter goes on to the credits")
	await _key(KEY_ENTER)
	await _frames(3)
	for n in ["Another", "Credits", "BackToMenu"]:
		var b: Button = card.find_child(n, true, false)
		check(b != null and b.size.y >= 72.0 and b.get_global_rect().end.y <= 900.0 and b.get_global_rect().end.x <= 1600.0, "%s is on the card, on screen and big enough for a finger" % n)
	card.free()
	Audio.stop_all()

func _door_100() -> void:
	_level_checks(100)
	# every piece of evidence is placed somewhere in its own world, so none can be out of reach of a replay
	for id in Journal.catalog:
		var c: Dictionary = Journal.catalog[id]
		if c.get("evidence", false):
			check(_placed(id, int(c.get("world", 1))), "%s can be found in World %d" % [id, int(c.get("world", 1))])
	await _ending_truth()
	await _ending_freedom()
	await _ending_repetition()
	await _ending_unknown()
	# all four seen: the players' screen says the game is finished
	SaveManager.new_game()
	SaveManager.load_game()
	check(Replay.tile_state(100) == "done", "Door 100 can be replayed from the Doors screen")

func _placed(id: String, world: int) -> bool:
	var scene := FileAccess.get_file_as_string(Worlds.info(world).scene)
	if scene.contains("\"%s\"" % id):
		return true
	for file in DirAccess.get_files_at("res://scripts/interaction"):      # opened by a script that is used in that world's scene
		if file.ends_with(".gd") and scene.contains("scripts/interaction/" + file) and FileAccess.get_file_as_string("res://scripts/interaction/" + file).contains("\"%s\"" % id):
			return true
	for folder in ["res://scripts/ui/", "res://scripts/puzzles/", "res://scripts/worlds/", "res://scripts/inventory/"]:
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd") and FileAccess.get_file_as_string(folder + file).contains("\"%s\"" % id):
				return true
	return false

## The main ending, on the first way through, with hardly any evidence.
func _ending_truth() -> void:
	_progress_w5(100)
	var said := []
	var hear := func(speaker: String, text: String, _seconds: float): said.append(text)
	EventBus.subtitle.connect(hear)
	var room := await _start_100()
	check(room.prompt_for("face") == "" and room.prompt_for("exit") == "Locked", "nothing to choose before the door is opened")
	await _open_100()
	check(await _until(func(): return said.has(Narrative.lines.mara_stop.text), 8.0), "she speaks")
	check(await _until(func(): return said.any(func(t): return Narrative.lines.eva_100.text.contains(t)), 12.0), "and E.V.A.")
	check(LevelManager.current_objective().text == "Decide what to do", "the journal says to choose")
	check(not room.get_node("Second").visible and room.prompt_for("second") == "", "without all the evidence there is no second handle")
	# nothing happens on Not yet
	await _run_keys(0.4, -128.2)
	await _e_on("Pivot/Handle", "Open it all the way")
	await _answer("Open it, and stay?", false)
	await _e_on("Pivot/Face", "Push it shut", Vector3(-0.2, 0.2, 0))
	await _answer("Close it?", false)
	await _e_on("Lamp1/Lens", "Look at the dark lamp")
	check(said.back() == Worlds.info(1).missing_hint, "a dark lamp says where to look")
	await _run_keys(1.2, -127.2)
	await _e_on("Drawing", "Look at the drawing")
	check(game.document_view.visible, "her drawing opens")
	await _key(KEY_E)
	# saved, and left half way: it comes back to the choice, never to a place with no way out
	EventBus.subtitle.disconnect(hear)
	Narrative.clear()
	game.free()
	SaveManager.new_game()
	check(SaveManager.load_game() and GameState.has_flag("door_100_entered"), "the open door is saved")
	GameState.flags["door_100_chosen"] = true
	GameState.player_transform = [0.0, 0.02, -136.6, 0.0]
	room = await _start_100()
	check(player.global_position.z > -124.0 and LevelManager.current_objective().text == "Decide what to do", "a game left behind the door starts in front of it")
	await _run_keys(0.4, -128.2)
	await _e_on("Pivot/Handle", "Open it all the way")
	await _answer("Open it, and stay?", true)
	check(GameState.cutscene and room.get_node("Mara").visible and room.get_node("Door001").visible, "the door opens on her, and on Door 001")
	for i in 4:
		if await _until(func(): return room.knocks == 0, 15.0):
			break
	check(room.knocks == 0 and not GameState.cutscene and not room.get_node("Mara").visible, "she has gone, and he is asked to knock")
	check(not GameState.has_flag("world5_complete"), "it is not over until he does")
	for i in 3:
		check(room.knocks == i, "knock %d" % (i + 1))
		await _e_on("Knock", "Knock")
	check(room.knocks == 3, "three knocks and no more")
	await _until_over(room)
	check(GameState.has_flag("world5_complete"), "World 5 is finished")
	await _check_ending("Truth", ["Truth"], 4321.0)

## A replay of Door 100, from the finished game in the save.
func _replay_100() -> ThresholdRoom:
	SaveManager.new_game()
	Replay.start(100, null, false)
	check(Replay.active and not GameState.has_flag("door_100_entered") and not GameState.has_flag("world5_complete") and GameState.has_flag("door_100_open"), "a replay of Door 100 starts with nothing chosen")
	return await _start_100()

func _ending_freedom() -> void:
	var room := await _replay_100()
	await _open_100()
	var lamp: Node3D = game.world.find_child("Door099", true, false).get_node("DoorLamp")
	check(lamp.visible, "the corridor's lamps are lit")
	for z in [-120.0, -95.0, -70.0, -45.0, -20.0, 5.2]:
		await _run_keys(0.0, z)
	check(not lamp.visible, "and go out as he walks away")
	await _e_on("FrontDoor/Exit", "Leave by the front door")
	await _answer("Leave?", true)
	check(room.get_node("Outside").visible, "it is morning outside")
	await _until_over(room)
	await _check_ending("Freedom", ["Freedom", "Truth"], 4321.0)

func _ending_repetition() -> void:
	var said := []
	var hear := func(speaker: String, _text: String, _seconds: float): said.append(speaker)
	EventBus.subtitle.connect(hear)
	var room := await _replay_100()
	await _open_100()
	await _e_on("Pivot/Face", "Push it shut", Vector3(-0.2, 0.2, 0))
	await _answer("Close it?", true)
	for i in 3:
		if await _until(func(): return room.get_node("Tape12").visible, 15.0):
			break
	check(game.world.has_node("Room001_WakeLab") and player.global_position.distance_to(ThresholdRoom.FIRST_ROOM_AT) < 8.0, "it is the first room again")
	await _until_over(room)
	EventBus.subtitle.disconnect(hear)
	check("DR. ELIAS VOSS, TAPE 12" in said, "and the tape is Tape 12")
	check(GameState.has_flag("world5_complete") and Inventory.items.has("flashlight"), "nothing real was undone")
	await _check_ending("Repetition", ["Freedom", "Repetition", "Truth"], 4321.0)

func _ending_unknown() -> void:
	# one piece short: not offered
	SaveManager.new_game()
	SaveManager.load_game()
	for id in Journal.catalog:
		if Journal.catalog[id].get("evidence", false) and not id in Journal.found and id != "evidence_window":
			Journal.found.append(id)
	SaveManager.save_game()
	var room := await _replay_100()
	await _open_100()
	await _frames(30)
	check(Journal.evidence_count() == Journal.evidence_total() - 1 and not room.get_node("Second").visible, "one piece short, there is no second handle")
	Narrative.clear()
	game.free()
	Replay.leave(false)
	Journal.found.append("evidence_window")
	SaveManager.save_game()
	room = await _replay_100()
	check(range(1, 6).all(func(w): return room.prompt_for("lamp%d" % w) == ""), "all five lamps are lit")
	await _open_100()
	check(await _until(func(): return room.get_node("Ring13").visible, 8.0) and room.get_node("Second").visible, "with everything found, the light runs round the frame and there is a second handle")
	check(room.prompt_for("handle") != "" and room.prompt_for("face") != "" and room.prompt_for("exit") != "", "and the other choices are still there")
	await _run_keys(0.9, -128.2)
	await _e_on("Second", "Take the second handle")
	await _answer("Close it together?", true)
	await _until_over(room)
	await _check_ending("Unknown", ["Freedom", "Repetition", "Truth", "Unknown"], 4321.0)
