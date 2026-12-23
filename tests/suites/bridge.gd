extends TestBase
## Where the worlds meet: replaying a finished door without touching real progress.

func _init() -> void:
	suite_name = "bridge"
	run_limit = 400.0    # seconds; measured at about 1 min

func run(only: int) -> void:
	begin()
	await _test_replay()
	finish()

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
