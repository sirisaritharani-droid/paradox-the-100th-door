extends TestBase
## World 3: the prison scene, arriving in it and saving there. As doors are built, each gets a playthrough function here
## and `only=N` runs that door from the flags that lead to it.

func _init() -> void:
	suite_name = "world_03"
	run_limit = 300.0

func run(only: int) -> void:
	begin()
	if only > 0:
		printerr("Door %d is not built yet" % only)
		_failed += 1
		finish()
		return
	await _test_scene()
	await _test_arrival()
	finish()

## The real game as it stands on arriving in World 3: every door of Worlds 1 and 2 done, and gone on.
func _progress_w3() -> void:
	_progress_after_world2()
	GameState.flags["world3_started"] = true
	var arrival: Array = Worlds.info(3).arrival
	GameState.player_transform = arrival.duplicate()

func _test_scene() -> void:
	_progress_w3()
	GameState.flags["world3_arrived"] = true
	await _start()
	var world: Node3D = game.world
	var arrival: Array = Worlds.info(3).arrival
	check(Worlds.current() == 3 and world.name == "Prison", "World 3 loads from its flags")
	check(player.global_position.distance_to(Vector3(arrival[0], arrival[1], arrival[2])) < 0.3, "the player is at the arrival spot")
	check(LevelManager.current_level().is_empty(), "no door of World 3 is built yet, so there is no objective")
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
