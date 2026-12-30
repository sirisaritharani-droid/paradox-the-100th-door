extends TestBase
## World 4: the hallway, arriving in it and saving there. As doors are built, each gets a playthrough function here
## and `only=N` runs that door from the flags that lead to it.

func _init() -> void:
	suite_name = "world_04"
	run_limit = 900.0    # seconds; grows with each door

func run(only: int) -> void:
	begin()
	var doors := {}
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
