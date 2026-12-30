extends TestBase
## Where the worlds meet: replaying a finished door without touching real progress.

func _init() -> void:
	suite_name = "bridge"
	run_limit = 400.0    # seconds; measured at about 1 min

func run(only: int) -> void:
	begin()
	await _test_worlds()
	await _test_replay()
	await _test_third_world()
	await _test_fourth_world()
	await _test_fifth_world()
	finish()

func _test_replay() -> void:
	# the doors screen
	_progress_at(10)
	var picked := []
	var panel := DoorsPanel.make(func(n): picked.append(n), func(): picked.append(0), 5)
	add_child(panel)
	await _frames(2)
	var tiles := panel.find_children("Door0*", "Button", true, false)
	check(tiles.size() == 20, "one tile for each door of World 1")
	var finished := tiles.filter(func(b): return b.get_meta("state") == "done")
	check(finished.size() == 9 and tiles[9].get_meta("state") == "current" and tiles[10].get_meta("state") == "locked", "nine finished doors, Door 010 current, the rest locked")
	check(tiles.all(func(b): return b.custom_minimum_size.x >= 96 and b.custom_minimum_size.y >= 96), "the tiles are big enough for a finger")
	check(tiles[10].disabled and not tiles[8].disabled, "locked tiles cannot be pressed")
	check(tiles[10].text.contains("Locked") and not tiles[10].text.contains(LevelManager.levels[10].title), "a locked door does not give its name away")
	tiles[8].pressed.emit()
	tiles[9].pressed.emit()
	check(picked == [9, 0], "a finished door replays; the current door just returns to the game")
	panel.free()
	SaveManager.player = 1      # the menu proper is shown once someone is playing; before that it asks who
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(2)
	check(menu.find_children("*", "Button", true, false).any(func(b): return b.text == "Doors"), "the main menu has a Doors button")
	menu.free()
	SaveManager.player = 0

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

# --- the worlds meet --------------------------------------------------------------------------------------------------
func _test_worlds() -> void:
	SaveManager.new_game()
	check(Worlds.ids() == [1, 2, 3, 4, 5] and Worlds.ids().all(func(w): return Worlds.exists(w)), "five worlds are listed and built")
	check(Worlds.of_door(20) == 1 and Worlds.of_door(21) == 2 and Worlds.of_door(40) == 2 and Worlds.of_door(41) == 3 and Worlds.of_door(60) == 3 and Worlds.of_door(61) == 4 and Worlds.of_door(80) == 4 and Worlds.of_door(81) == 5 and Worlds.of_door(100) == 5, "doors belong to their world")
	check(Worlds.current() == 1 and Worlds.card_pending() == 0, "a new game is in World 1 with no card due")
	GameState.flags["world1_complete"] = true
	check(Worlds.current() == 1 and Worlds.card_pending() == 1, "World 1 finished, not gone on: the end card is due (a save made on the card comes back to it)")
	# going on
	Worlds.begin(2, false)
	check(Worlds.current() == 2 and Worlds.card_pending() == 0, "going on puts the player in World 2 and clears the card")
	var arrival: Array = Worlds.info(2).arrival
	check(GameState.player_transform == arrival, "the player stands at the arrival spot")
	check(SaveManager.exists(), "going on writes the first save of World 2")
	SaveManager.new_game()
	check(SaveManager.load_game() and Worlds.current() == 2 and GameState.player_transform == arrival, "loading that save is in World 2, at the arrival spot")
	check(Worlds.scene(2).ends_with("ruins.tscn") and Worlds.scene(1).ends_with("laboratory.tscn"), "each world has its own scene")
	# the end card
	GameState.flags.erase("world2_started")
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	check(card.find_child("GoOn", true, false) is Button, "the end card of World 1 has a Go on button")
	check(card.find_child("BackToMenu", true, false) is Button, "and a way back to the menu")
	card.free()
	GameState.flags["world2_started"] = true
	# the evidence is counted by world
	var one := Journal.evidence_total(1)
	var two := Journal.evidence_total(2)
	var all := Journal.evidence_total()
	Journal.catalog["test_w2"] = {"evidence": true, "world": 2}
	check(Journal.evidence_total(1) == one and Journal.evidence_total(2) == two + 1 and Journal.evidence_total() == all + 1, "evidence totals are per world")
	Journal.found.append("test_w2")
	check(Journal.evidence_count(2) == 1 and Journal.evidence_count(1) == Journal.evidence_count() - 1, "and so is evidence found")
	Journal.found.erase("test_w2")
	Journal.catalog.erase("test_w2")
	# World 2 loads and is light
	await _start()
	check(game.world.name == "Ruins" and game.world.has_node("Spawn"), "the game loads the ruins when the flags say World 2")
	check(player.global_position.distance_to(Vector3(arrival[0], arrival[1], arrival[2])) < 0.3, "and the player is at the arrival spot")
	for area in ["Landing", "Terrace1_OuterCourt"]:
		check(game.world.get_node(area).find_children("*", "OmniLight3D", true, false).size() <= 2, "%s has at most two real lights" % area)
	check(game.world.find_children("*", "", true, false).size() < 12000, "the ruins stay under the node budget")
	Narrative.clear()
	game.free()
	# the Doors screen
	GameState.flags.erase("world2_started")
	var panel: Control = DoorsPanel.make(func(_n): pass, func(): pass, 5)
	var locked_tab: Button = panel.find_child("TabWorld2", true, false)
	check(locked_tab != null and panel.find_child("Door001", true, false) != null, "before World 2 its tab already shows, and World 1 opens first")
	locked_tab.pressed.emit()
	await _frames(2)
	var later := panel.find_children("Door0*", "Button", true, false)
	check(later.size() > 0 and later.all(func(b): return b.get_meta("state") == "locked" and b.disabled and b.text.contains("Locked")), "with every World 2 door locked and unnamed")
	panel.free()
	GameState.flags["world2_started"] = true
	panel = DoorsPanel.make(func(_n): pass, func(): pass, 5)
	var tab1: Button = panel.find_child("TabWorld1", true, false)
	var tab2: Button = panel.find_child("TabWorld2", true, false)
	check(tab1 != null and tab2 != null and tab1.custom_minimum_size.y >= 44, "World 1 and World 2 tabs, big enough for a finger")
	check(panel.find_child("Door020", true, false) != null and tab1.disabled and not tab2.disabled, "World 1 shows its doors first")
	tab2.pressed.emit()
	await _frames(2)
	check(panel.find_child("Door020", true, false) == null, "the World 2 tab does not show World 1's doors")
	tab1.pressed.emit()
	await _frames(2)
	check(panel.find_child("Door020", true, false) != null, "and back")
	panel.free()
	# a replay of a World 1 door from a World 2 game: World 1 for the replay, World 2 again afterwards
	_progress_at(21)
	GameState.flags["world1_complete"] = true
	GameState.flags["world2_started"] = true
	check(SaveManager.save_game() and Worlds.current() == 2, "a World 2 save to replay from")
	Replay.start(9, null, false)
	check(Replay.active and Worlds.current() == 1, "replaying a World 1 door from World 2 loads World 1")
	Replay.leave(false)
	check(not Replay.active and Worlds.current() == 2 and GameState.has_flag("world1_complete"), "leaving the replay puts World 2 back")
	Replay._data["99"] = {"at": [1.0, 2.0, 3.0], "yaw": 90.0}
	var t: Array = Replay.start_transform(99)
	check(t.size() == 4 and is_equal_approx(t[2], 3.0) and is_equal_approx(t[3], PI / 2.0), "a World 2 door can start a replay at its arch")
	Replay._data.erase("99")
	DirAccess.remove_absolute(SaveManager.path())
	SaveManager.new_game()

# --- on to World 3 ----------------------------------------------------------------------------------------------------
func _test_third_world() -> void:
	# one player, carried through all three worlds
	var usual := SaveManager.root
	SaveManager.root = usual + "three/"
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	var ann := Profiles.add("Ann")
	var ben := Profiles.add("Ben")
	check(Profiles.choose(ann), "Ann plays")
	_progress_after_world2()
	check(Worlds.current() == 2 and Worlds.card_pending() == 2, "World 2 finished, not gone on: its end card is due")
	SaveManager.save_game()
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var go: Button = card.find_child("GoOn", true, false)
	check(go != null and go.get_global_rect().end.y < 1080.0 and card.find_child("BackToMenu", true, false).get_global_rect().end.y < 1080.0, "the World 2 card has a Go on button, all on screen")
	card.free()
	Worlds.begin(3, false)
	var arrival: Array = Worlds.info(3).arrival
	check(Worlds.current() == 3 and Worlds.card_pending() == 0 and GameState.player_transform == arrival, "going on puts the player at the arrival spot of World 3")
	check(GameState.world_starts.has("3"), "and notes when it was begun")
	check(Profiles.choose(ben) and Worlds.current() == 1, "Ben is still in World 1")
	check(Profiles.choose(ann) and Worlds.current() == 3 and GameState.player_transform == arrival, "and Ann loads in World 3")
	check(absf(Profiles.summary(ann).time - 4321.0) < 10.0, "Ann's card shows the time")
	# replaying the two worlds behind, from World 3
	var real := GameState.flags.keys()
	var items := Inventory.items.duplicate()
	for pick in [[9, 1], [27, 2], [40, 2]]:
		Replay.start(pick[0], null, false)
		check(Replay.active and Worlds.current() == pick[1], "replaying Door %03d from World 3 loads World %d" % [pick[0], pick[1]])
		await _start()
		await _frames(10)
		check(game.world.name == ["Laboratory", "Ruins"][pick[1] - 1] and LevelManager.current_level().get("id") == pick[0], "at that door")
		Narrative.clear()
		game.free()
		Replay.leave(false)
		check(Worlds.current() == 3 and GameState.flags.keys() == real and Inventory.items == items, "and World 3 comes back unchanged")
	# the Doors screen
	var panel: Control = DoorsPanel.make(func(_n): pass, func(): pass, 5)
	add_child(panel)
	await _frames(3)
	var tabs := [1, 2, 3].map(func(w): return panel.find_child("TabWorld%d" % w, true, false))
	check(tabs.all(func(t): return t is Button and t.size.y >= 44), "three tabs, big enough for a finger")
	check(tabs[2].get_global_rect().end.x - tabs[0].get_global_rect().position.x <= 1400.0, "and they fit across")
	check(tabs[2].disabled, "it opens on World 3, where the player is")
	var third := panel.find_children("Door0*", "Button", true, false)
	check(third.size() == LevelManager.levels.filter(func(l): return Worlds.of_door(int(l.id)) == 3).size() and third[0].get_meta("state") == "current" and third.slice(1).all(func(b): return b.get_meta("state") == "locked"), "Door 041 is the current one, the rest locked")
	tabs[1].pressed.emit()
	await _frames(2)
	var doors := panel.find_children("Door0*", "Button", true, false)
	check(doors.size() == 20 and doors.all(func(b): return b.get_meta("state") == "done"), "every door of World 2 can be replayed")
	panel.free()
	Replay.headless = false
	Replay.finish_delay = 6.0
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	SaveManager.root = usual
	SaveManager.new_game()

# --- on to World 4 ----------------------------------------------------------------------------------------------------
func _test_fourth_world() -> void:
	var usual := SaveManager.root
	SaveManager.root = usual + "four/"
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	var cal := Profiles.add("Cal")
	check(Profiles.choose(cal), "Cal plays")
	_progress_after_world3()
	check(Worlds.current() == 3 and Worlds.card_pending() == 3, "World 3 finished, not gone on: its end card is due")
	SaveManager.save_game()
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var go: Button = card.find_child("GoOn", true, false)
	check(go != null and go.get_global_rect().end.y < 1080.0 and card.find_child("BackToMenu", true, false).get_global_rect().end.y < 1080.0, "the World 3 card has a Go on button, all on screen")
	card.free()
	Worlds.begin(4, false)
	var arrival: Array = Worlds.info(4).arrival
	check(Worlds.current() == 4 and Worlds.card_pending() == 0 and GameState.player_transform == arrival, "going on puts the player at the arrival spot of World 4")
	check(GameState.world_starts.has("4"), "and notes when it was begun")
	check(Profiles.choose(cal) and Worlds.current() == 4, "and Cal loads in World 4")
	var real := GameState.flags.keys()
	var items := Inventory.items.duplicate()
	for pick in [[9, 1], [27, 2], [56, 3]]:
		Replay.start(pick[0], null, false)
		check(Replay.active and Worlds.current() == pick[1], "replaying Door %03d from World 4 loads World %d" % [pick[0], pick[1]])
		await _start()
		await _frames(10)
		check(game.world.name == ["Laboratory", "Ruins", "Prison"][pick[1] - 1] and LevelManager.current_level().get("id") == pick[0], "at that door")
		Narrative.clear()
		game.free()
		Replay.leave(false)
		check(Worlds.current() == 4 and GameState.flags.keys() == real and Inventory.items == items, "and World 4 comes back unchanged")
	var panel: Control = DoorsPanel.make(func(_n): pass, func(): pass, 5)
	add_child(panel)
	await _frames(3)
	var tabs := [1, 2, 3, 4].map(func(w): return panel.find_child("TabWorld%d" % w, true, false))
	check(tabs.all(func(t): return t is Button and t.size.y >= 44), "four tabs, big enough for a finger")
	check(tabs[3].get_global_rect().end.x - tabs[0].get_global_rect().position.x <= 1400.0, "and they fit across")
	tabs[2].pressed.emit()
	await _frames(2)
	var doors := panel.find_children("Door0*", "Button", true, false)
	check(doors.size() == 20 and doors.all(func(b): return b.get_meta("state") == "done"), "every door of World 3 can be replayed")
	panel.free()
	Replay.headless = false
	Replay.finish_delay = 6.0
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	SaveManager.root = usual
	SaveManager.new_game()

# --- on to World 5 ----------------------------------------------------------------------------------------------------
func _test_fifth_world() -> void:
	var usual := SaveManager.root
	SaveManager.root = usual + "five/"
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	var dee := Profiles.add("Dee")
	check(Profiles.choose(dee), "Dee plays")
	_progress_after_world3()
	for f in ["world4_started", "world4_arrived"]:
		GameState.flags[f] = true
	for level in LevelManager.levels:
		if Worlds.of_door(int(level.id)) == 4:
			for o in level.objectives:
				for part in o.done.split(","):
					if part.begins_with("flag:"):
						GameState.flags[part.trim_prefix("flag:")] = true
			GameState.flags[level.complete.trim_prefix("flag:")] = true
	GameState.flags["world4_complete"] = true
	check(Worlds.current() == 4 and Worlds.card_pending() == 4, "World 4 finished, not gone on: its end card is due")
	SaveManager.save_game()
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	await _frames(3)
	var go: Button = card.find_child("GoOn", true, false)
	check(go != null and go.get_global_rect().end.y < 1080.0 and card.find_child("BackToMenu", true, false).get_global_rect().end.y < 1080.0, "the World 4 card has a Go on button, all on screen")
	card.free()
	Worlds.begin(5, false)
	var arrival: Array = Worlds.info(5).arrival
	check(Worlds.current() == 5 and Worlds.card_pending() == 0 and GameState.player_transform == arrival, "going on puts the player at the arrival spot of World 5")
	check(GameState.world_starts.has("5"), "and notes when it was begun")
	check(Profiles.choose(dee) and Worlds.current() == 5, "and Dee loads in World 5")
	var real := GameState.flags.keys()
	var items := Inventory.items.duplicate()
	for pick in [[9, 1], [27, 2], [56, 3], [62, 4]]:
		Replay.start(pick[0], null, false)
		check(Replay.active and Worlds.current() == pick[1], "replaying Door %03d from World 5 loads World %d" % [pick[0], pick[1]])
		await _start()
		await _frames(10)
		check(game.world.name == ["Laboratory", "Ruins", "Prison", "Timeline"][pick[1] - 1] and LevelManager.current_level().get("id") == pick[0], "at that door")
		Narrative.clear()
		game.free()
		Replay.leave(false)
		check(Worlds.current() == 5 and GameState.flags.keys() == real and Inventory.items == items, "and World 5 comes back unchanged")
	var panel: Control = DoorsPanel.make(func(_n): pass, func(): pass, 5)
	add_child(panel)
	await _frames(3)
	var tabs := [1, 2, 3, 4, 5].map(func(w): return panel.find_child("TabWorld%d" % w, true, false))
	check(tabs.all(func(t): return t is Button and t.size.y >= 44), "five tabs, big enough for a finger")
	check(tabs[4].get_global_rect().end.x - tabs[0].get_global_rect().position.x <= 1400.0, "and they fit across")
	tabs[3].pressed.emit()
	await _frames(2)
	var doors := panel.find_children("Door0*", "Button", true, false)
	check(doors.size() == 20 and doors.all(func(b): return b.get_meta("state") == "done"), "every door of World 4 can be replayed")
	panel.free()
	Replay.headless = false
	Replay.finish_delay = 6.0
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	SaveManager.root = usual
	SaveManager.new_game()
