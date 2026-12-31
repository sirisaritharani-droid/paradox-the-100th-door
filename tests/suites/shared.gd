extends TestBase
## Checks that do not belong to one world: the data lint, the save format, the menus and the key presses.

func _init() -> void:
	suite_name = "shared"
	run_limit = 180.0    # seconds; measured at about 1 s

func run(only: int) -> void:
	begin()
	_test_data()
	_test_replay_data()
	_test_save()
	_test_calm()
	await _test_profiles()
	await _test_keys()
	await _test_notes()
	await _test_hints()
	finish()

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
	# endings seen are saved, and an older save has none
	GameState.endings = ["a", "b"]
	GameState.last_ending = "b"
	check(SaveManager.save_game(), "a save with endings is written")
	SaveManager.new_game()
	check(GameState.endings.is_empty() and SaveManager.load_game() and GameState.endings == ["a", "b"] and GameState.last_ending == "b", "and they come back")
	var old := FileAccess.open(SaveManager.path(), FileAccess.WRITE)
	old.store_string(JSON.stringify({"version": 2, "flags": ["intro"], "items": [], "clues": [], "play_time": 5.0, "world_starts": {}, "player": []}))
	old.close()
	check(SaveManager.load_game() and GameState.endings.is_empty() and GameState.last_ending == "" and GameState.has_flag("intro"), "a version 2 save still loads")
	DirAccess.remove_absolute(SaveManager.path())
	SaveManager.new_game()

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

## Every note, with its longest text, is all on its paper or on the screen.
func _test_notes() -> void:
	SaveManager.new_game()
	for id in Journal.catalog:
		if Journal.catalog[id].get("evidence", false):
			Journal.found.append(id)
	var printed: String = Journal.catalog["evidence_sheet"].text
	Journal.catalog["evidence_sheet"].text = SecurityCore.sheet_text()      # as long as it can get
	var view := DocumentView.new()
	add_child(view)
	for id in Journal.catalog:
		view.show_clue(id)
		await _frames(3)
		var sheet: Control = view.find_child("Sheet", true, false)
		if sheet:
			var text: Label = sheet.get_node("Text")
			var needed := text.get_line_count() * text.get_line_height()
			check(needed <= text.size.y and sheet.size.y <= DocumentView.SHEET.y, "%s fits its paper (%d of %d)" % [id, needed, text.size.y])
		else:
			var column: Control = view._holder.get_child(0)
			check(column.size.y <= 860.0 and column.size.x <= 900.0, "%s and its caption fit on screen (%s)" % [id, column.size])
		view.close()
	Journal.catalog["evidence_sheet"].text = printed
	view.free()
	SaveManager.new_game()

## Every door's title, objective and hint fit on the journal page without scrolling, at the game's smallest layout
## (1600 by 900, which leaves the page 1050 by 680; a headless window is taller, so the height is given here).
func _test_hints() -> void:
	SaveManager.new_game()
	var view := PauseView.new()
	add_child(view)
	view.show_page("journal")
	view._hint_for = LevelManager.current_objective().text
	view.show_page("journal")
	await _frames(3)
	var scroll: ScrollContainer = view._page.get_parent()
	const HEIGHT := 680.0
	check(is_equal_approx(scroll.size.x, 1050.0), "the journal page is measured at its real width (%s)" % scroll.size)
	var title: Label = view._page.get_child(0)
	var objective: Label = view._page.get_child(1)
	var hint: Label = view._page.get_child(2)
	var tallest := 0.0
	for level in LevelManager.levels:
		for o in level.objectives:
			title.text = "DOOR %03d   %s" % [int(level.id), level.title]
			objective.text = o.text
			hint.text = o.get("hint", "")
			await get_tree().process_frame
			await get_tree().process_frame
			var bottom := hint.position.y + hint.size.y
			tallest = maxf(tallest, bottom)
			check(bottom <= HEIGHT and view._page.size.x <= scroll.size.x, "door %d: \"%s\" and its hint fit the journal (%d of %d high)" % [int(level.id), o.text, bottom, HEIGHT])
	print("tallest journal entry: %d of %d" % [tallest, HEIGHT])
	view.close()
	view.free()
	get_tree().paused = false
	SaveManager.new_game()

## Every built door has a replay entry, in the order the doors are played, across all the worlds.
func _test_replay_data() -> void:
	for level in LevelManager.levels:
		var n := int(level.id)
		var d: Dictionary = Replay.info(n)
		check(not d.is_empty() and int(d.get("world", 1)) == Worlds.of_door(n), "a replay entry for door %d, in its world" % n)
		check(n == 1 or (d.has("z") if Worlds.of_door(n) == 1 else d.has("at") and d.has("yaw")), "with a place to start for door %d" % n)

## Calm scares: off unless chosen, and it swaps a sting for a soft sound.
func _test_calm() -> void:
	var was: bool = Settings.values.calm_scares
	Settings.values.calm_scares = false
	check(Audio.calmed("sting") == "sting" and Audio.calmed("latch") == "latch", "stings play as they are")
	Settings.values.calm_scares = true
	check(Audio.calmed("sting") == "soft_sigh" and Audio.calmed("flicker_thump") == "soft_sigh" and Audio.calmed("latch") == "latch", "with Calm scares a sting is a soft sigh")
	Settings.values.calm_scares = was
	var panel := UiKit.settings_panel()
	check(panel.find_children("*", "Label", true, false).any(func(l): return l.text == "Calm scares"), "Settings has the Calm scares switch")
	panel.free()

## Players: each has a game of their own, and nothing done to one reaches another.
func _test_profiles() -> void:
	var usual := SaveManager.root
	SaveManager.root = usual + "players/"
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	var wipe := func():
		for f in DirAccess.get_files_at(SaveManager.root):
			DirAccess.remove_absolute(SaveManager.root + f)
	wipe.call()
	SaveManager.player = 0
	Profiles.migrate()
	check(Profiles.list().is_empty(), "with no old save there are no players")

	# an old save becomes Player 1
	wipe.call()
	SaveManager.slot = 0
	SaveManager.new_game()
	GameState.flags["intro"] = true
	GameState.flags["power_on"] = true
	GameState.play_time = 777.0
	Inventory.items = ["flashlight"]
	check(SaveManager.save_game(), "an old-style save is written")
	var old := FileAccess.get_file_as_string(SaveManager.path())
	Profiles.migrate()
	check(Profiles.list() == [{"id": 1, "name": "Player 1"}], "it becomes Player 1")
	check(not FileAccess.file_exists(SaveManager.path()) and FileAccess.get_file_as_string(Profiles.save_file(1)) == old, "moved, not changed")
	SaveManager.new_game()
	check(Profiles.choose(1) and GameState.has_flag("power_on") and Inventory.has("flashlight") and GameState.play_time == 777.0, "and loads as it was")
	Profiles.migrate()
	check(Profiles.list().size() == 1, "it is moved only once")
	SaveManager.player = 0
	DirAccess.remove_absolute(SaveManager.root + "profiles.json")
	Profiles.migrate()
	check(Profiles.list().size() == 1 and Profiles.summary(1).time == 777.0, "a lost list is rebuilt from the saves")
	SaveManager.slot = 99

	# names
	wipe.call()
	check(Profiles.add("") == 0 and Profiles.add("   ") == 0 and Profiles.add("seventeen letters") == 0, "a name is not empty and at most 16 long")
	var ann := Profiles.add("  Ann ")
	var ben := Profiles.add("Ben")
	check(ann > 0 and ben > 0 and ann != ben and Profiles.name_of(ann) == "Ann", "two players")
	check(Profiles.add("ann") == 0 and Profiles.add("Ben") == 0, "no two with one name")

	# each has their own game
	check(Profiles.choose(ann) and GameState.flags.is_empty() and Inventory.items.is_empty() and Journal.found.is_empty() and GameState.play_time == 0.0, "a new player starts from nothing")
	_progress_at(5)
	Journal.found = ["note_password", "evidence_coat"]
	GameState.play_time = 3900.0
	SaveManager.save_game()
	var ann_flags := GameState.flags.keys()
	var ann_items := Inventory.items.duplicate()
	check(Profiles.choose(ben) and GameState.flags.is_empty() and Journal.found.is_empty(), "nothing of Ann's is left when Ben sits down")
	GameState.flags["intro"] = true
	GameState.play_time = 60.0
	SaveManager.save_game()
	check(Profiles.choose(ann) and GameState.flags.keys() == ann_flags and Inventory.items == ann_items and Journal.found == ["note_password", "evidence_coat"] and GameState.play_time == 3900.0, "Ann loads Ann's game")
	check(Profiles.choose(ben) and GameState.flags.keys() == ["intro"] and Inventory.items.is_empty() and GameState.play_time == 60.0, "Ben loads Ben's")
	check(Profiles.summary(ann).door == 5 and Profiles.summary(ann).time == 3900.0 and Profiles.summary(ben).door == 1, "the cards show the door and time")

	# a replay stays with its player
	var ben_file := FileAccess.get_file_as_string(Profiles.save_file(ben))
	Profiles.choose(ann)
	Replay.start(2, null, false)
	check(Replay.active, "Ann replays a door")
	check(Profiles.choose(ben) and not Replay.active and GameState.flags.keys() == ["intro"], "switching in the middle of it leaves Ann's replay behind")
	check(FileAccess.get_file_as_string(Profiles.save_file(ben)) == ben_file and Profiles.summary(ann).door == 5, "and neither game changed")

	# rename
	var ann_file := FileAccess.get_file_as_string(Profiles.save_file(ann))
	check(not Profiles.rename(ann, "BEN") and not Profiles.rename(ann, ""), "a rename obeys the same rules")
	check(Profiles.rename(ann, "Annie") and Profiles.name_of(ann) == "Annie" and Profiles.rename(ann, "annie"), "rename works, also to fix a capital")
	check(FileAccess.get_file_as_string(Profiles.save_file(ann)) == ann_file and Profiles.name_of(ben) == "Ben", "the game is the same, and Ben is Ben")

	# delete
	Profiles.remove(ann)
	check(Profiles.list().size() == 1 and Profiles.name_of(ben) == "Ben" and not FileAccess.file_exists(Profiles.save_file(ann)), "deleting removes that player")
	check(FileAccess.get_file_as_string(Profiles.save_file(ben)) == ben_file, "and Ben's save is untouched")
	var cat := Profiles.add("Cat")
	check(cat != ann and Profiles.choose(cat) and GameState.flags.is_empty(), "a new player never gets a deleted game")

	# a save that cannot be read is left alone
	var f := FileAccess.open(Profiles.save_file(cat), FileAccess.WRITE)
	f.store_string("{ broken")
	f.close()
	check(Profiles.summary(cat).damaged and not Profiles.choose(cat) and SaveManager.player == 0, "a damaged save is not opened")
	check(FileAccess.get_file_as_string(Profiles.save_file(cat)) == "{ broken", "nor written over")

	# the screen
	var picked: Array = []
	var panel := PlayersPanel.new(false)
	add_child(panel)
	panel.chosen.connect(func(id): picked.append(id))
	await get_tree().process_frame
	var card: Node = panel.find_child("Player%d" % ben, true, false)
	check(card != null and card.get_node("Play").text.contains("Ben") and card.get_node("Play").text.contains("Door 001") and card.get_node("Play").text.contains("1 min"), "a card shows name, door and time")
	check(panel.find_child("Player%d" % cat, true, false).get_node("Play").disabled, "the damaged one cannot be chosen")
	check(panel.find_children("*", "Button", true, false).all(func(b): return b.custom_minimum_size.y >= 72), "every button is big enough for a finger")
	await _click(card.get_node("Play"))
	check(picked == [ben], "clicking a card chooses that player")
	panel.find_child("NewPlayer", true, false).pressed.emit()
	var field: LineEdit = panel.find_child("NameField", true, false)
	check(field != null and field.max_length == 16, "New player asks for a name")
	field.text = "ben"
	panel.find_child("Accept", true, false).pressed.emit()
	check(panel.find_child("Problem", true, false).text != "" and Profiles.list().size() == 2, "a taken name is refused, and says why")
	field.text = "Dee"
	panel.find_child("Accept", true, false).pressed.emit()
	check(Profiles.list().size() == 3 and picked.size() == 2 and Profiles.name_of(picked[1]) == "Dee", "a good one makes the player and starts them")
	panel.show_cards()
	panel.find_child("Player%d" % picked[1], true, false).find_child("Delete", true, false).pressed.emit()
	check(panel.find_child("Question", true, false).text == "Delete Dee? This can't be undone.", "Delete asks first")
	panel.find_child("Keep", true, false).pressed.emit()
	check(Profiles.list().size() == 3, "Keep keeps")
	panel.find_child("Player%d" % picked[1], true, false).find_child("Delete", true, false).pressed.emit()
	panel.find_child("Confirm", true, false).pressed.emit()
	check(Profiles.list().size() == 2 and Profiles.name_of(ben) == "Ben", "Delete removes only that player")
	panel.find_child("Player%d" % ben, true, false).find_child("Rename", true, false).pressed.emit()
	panel.find_child("NameField", true, false).text = "Benny"
	panel.find_child("Accept", true, false).pressed.emit()
	check(Profiles.name_of(ben) == "Benny", "Rename renames")
	panel.free()

	# the menus
	SaveManager.player = 0
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu._players != null and not menu._main.visible, "the game starts at Who's playing?")
	menu.free()
	Profiles.choose(ben)
	menu = load("res://scenes/main/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	check(menu._players == null and menu._main.get_node_or_null("SwitchPlayer") != null, "the main menu has Switch player")
	menu._main.get_node("SwitchPlayer").pressed.emit()
	check(menu._players != null and menu._players.can_go_back, "which shows the players, with a way back")
	menu.free()
	Audio.stop_all()
	await _start()
	game.pause_view.quit_to_menu.disconnect(game._leave)      # the real one would leave the test for the menu
	GameState.set_flag("power_on")
	game.pause_view.show_page("journal")
	game.pause_view._tabs.get_node("Switchplayer").pressed.emit()
	check(Profiles.ask and SaveManager.read(Profiles.save_file(ben)).flags.has("power_on"), "Switch player in the pause menu saves first")
	Profiles.ask = false
	game.pause_view.close()
	Narrative.clear()
	game.free()

	wipe.call()
	SaveManager.player = 0
	SaveManager.root = usual
	SaveManager.new_game()
