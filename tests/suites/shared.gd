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
	await _test_step_help()
	_test_goals()
	await _test_how_to_play()
	await _test_new_player()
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
	var help := StepHelp.new()      # its button is on the page too
	add_child(help)
	view.step_help = help
	view.show_page("journal")
	view._hint_for = LevelManager.current_objective().text
	view.show_page("journal")
	await _frames(3)
	var scroll: ScrollContainer = view._page.get_parent()
	const HEIGHT := 680.0
	check(is_equal_approx(scroll.size.x, 1050.0), "the journal page is measured at its real width (%s)" % scroll.size)
	var title: Label = view._page.get_child(0)
	var objective: Label = view._page.get_child(1)
	var hint: Label = view._page.get_child(3)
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
	help.free()
	get_tree().paused = false
	SaveManager.new_game()

## "Show me the next step": when it is offered, where it is, and the switch that takes it away.
func _test_step_help() -> void:
	Settings.values.step_help = true
	await _start()
	var help: StepHelp = game.step_help
	var offer: Button = help.get_node("Offer")
	await _frames(3)
	check(not offer.visible, "nothing is offered at first")
	await _key(KEY_H)
	check(not help.step.is_empty() and help.step.say != "", "H shows a step at any time (%s)" % help.step.get("say", ""))
	help.clear()
	for i in StepHelp.FAILS - 1:
		EventBus.puzzle_failed.emit()
	await _frames(3)
	check(not offer.visible, "two fails are not enough")
	EventBus.puzzle_failed.emit()
	await _frames(3)
	check(offer.visible and offer.text.contains("Press H"), "after three fails it is offered")
	GameState.set_flag("power_on")
	await _frames(3)
	check(not offer.visible, "and progress puts it away")
	help.idle = StepHelp.STUCK
	await _frames(3)
	check(offer.visible, "after two minutes with no progress it is offered")
	await _click(offer)
	await _frames(3)
	check(not help.step.is_empty() and not offer.visible, "clicking it shows a step")
	await _key(KEY_ESCAPE)
	check(game.pause_view._tabs.has_node("NextStep"), "the pause menu has it")
	await _click(game.pause_view._tabs.get_node("NextStep"))
	await _frames(3)
	check(not game.pause_view.visible and not help.step.is_empty(), "and it goes back to the game with the step")
	help.clear()
	await _key(KEY_J)
	var button: Node = game.pause_view._page.get_node_or_null("JournalNextStep")
	check(button != null, "the journal page for the door has it")
	await _key(KEY_ESCAPE)
	Settings.values.step_help = false
	help.fails = StepHelp.FAILS
	await _frames(3)
	await _key(KEY_H)
	check(help.step.is_empty() and not offer.visible, "switched off, there is no offer and no step")
	await _key(KEY_ESCAPE)
	check(not game.pause_view._tabs.has_node("NextStep") or not game.pause_view._tabs.get_node("NextStep").visible, "and none in the pause menu")
	await _click(game.pause_view._tabs.get_node("Settings"))
	var rows: Array = game.pause_view._page.find_children("*", "Label", true, false).filter(func(l): return l.text == "Show next step help")
	check(rows.size() == 1, "Settings has the switch")
	game.pause_view.close()
	Settings.values.step_help = true
	Narrative.clear()
	game.free()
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

	# nobody yet: no empty list, a welcome that asks for a name straight away
	wipe.call()
	SaveManager.player = 0
	for had_back in [false, true]:      # true: the one who was playing has just been deleted
		var first := PlayersPanel.new(had_back)
		var made: Array = []
		first.chosen.connect(func(id): made.append(id))
		add_child(first)
		await get_tree().process_frame
		var welcome: Label = first.find_child("Welcome", true, false)
		check(welcome != null and welcome.text.begins_with("Welcome") and first.find_child("Cards", true, false) == null, "with no players there is a welcome, not a list")
		check(first.find_child("NameField", true, false) != null and first.find_child("Back", true, false).text == "Quit" and not first.can_go_back, "which asks for a name, and can only start or quit")
		first.find_child("Accept", true, false).pressed.emit()
		check(made.is_empty() and first.find_child("Problem", true, false).text == "Type a name.", "an empty name is refused")
		first.find_child("NameField", true, false).text = "Eve"
		first.find_child("Accept", true, false).pressed.emit()
		check(made.size() == 1 and Profiles.name_of(made[0]) == "Eve", "a name makes the first player and starts them")
		first.show_cards()
		first.find_child("Player%d" % made[0], true, false).find_child("Delete", true, false).pressed.emit()
		first.find_child("Confirm", true, false).pressed.emit()
		check(first.find_child("Welcome", true, false) != null, "deleting the last player comes back to the welcome")
		first.free()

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

## Every door has a goal at every step of it, in plain words, and asking for a hint says more than the goal does.
func _test_goals() -> void:
	for level in LevelManager.levels:
		SaveManager.new_game()
		for o in level.objectives:
			check(o.text.split(" ").size() >= 2 and not o.text.ends_with("?") and o.text.length() <= 60, "door %d: \"%s\" is a plain goal" % [int(level.id), o.text])
			check(o.hint.trim_suffix(".") != o.text, "door %d: the hint for \"%s\" adds something" % [int(level.id), o.text])
	SaveManager.new_game()
	var told := JSON.stringify(Guide.data()).to_lower()
	for word in ["mara", "voss", "e.v.a", "stranger", "daughter", "father", "child", "ending", "99", "administrator", "seventeen"]:
		check(not told.contains(word), "nothing a new player is told mentions \"%s\"" % word)
	check(Guide.data().intro.size() in [3, 4], "the intro is 3 or 4 screens")

## The How to play page is in both menus, whole, and so is Settings, now that it has a switch for the tips.
func _test_how_to_play() -> void:
	SaveManager.player = 1
	var menu: Node = load("res://scenes/main/main_menu.tscn").instantiate()
	add_child(menu)
	await _frames(3)
	for name in ["How to play", "Settings", "Doors"]:
		var b: Button = menu._main.get_children().filter(func(c): return c is Button and c.text == name)[0]
		await _click(b)
		await _frames(3)
		check(menu._extra.visible and menu._extra.position.y + menu._extra.size.y <= 900.0 and menu._extra.position.x + menu._extra.size.x <= 1600.0, "%s fits the main menu (%s)" % [name, menu._extra.size])
		if name == "How to play":
			_check_page(menu._extra)
		await _click(menu._extra.get_child(-1))
		check(menu._main.visible and menu._title.visible, "Back goes back from %s" % name)
	menu.free()
	SaveManager.player = 0
	Audio.stop_all()
	await _start()
	await _key(KEY_ESCAPE)
	await _click(game.pause_view._tabs.get_node("Howtoplay"))
	await _frames(3)
	_check_page(game.pause_view._page)
	var page: Control = game.pause_view._page
	check(page.size.y <= 680.0 and page.size.x <= 1050.0, "How to play fits the pause menu (%s)" % page.size)
	var tabs: Control = game.pause_view._tabs
	game.pause_view._back.visible = true      # as in a replay, the tallest the list gets
	await _frames(2)
	check(tabs.position.y + tabs.size.y <= 900.0, "and the list of tabs fits (%s)" % tabs.size)
	await _click(tabs.get_node("Settings"))
	var tips: Array = page.find_children("*", "Label", true, false).filter(func(l): return l.text == "Tips")
	check(tips.size() == 1 and tips[0].get_parent().get_child(1).text == "On", "Settings has a Tips switch, on at first")
	game.pause_view.close()
	Narrative.clear()
	game.free()
	SaveManager.new_game()

func _check_page(where: Node) -> void:
	var words: Array = where.find_children("*", "Label", true, false).map(func(l): return l.text)
	for key in ["W A S D", "Mouse", "E", "J", "H", "I", "F", "Shift", "Ctrl or C", "Esc", "Journal", "Inventory", "Doors", "New game"]:
		check(key in words, "How to play explains %s" % key)
	check(words.any(func(w): return w.contains("erases")), "and says that New game erases progress")

## A new player: the intro, then each tip until it is done, once only; the stuck reminder; and the switch in Settings.
func _test_new_player() -> void:
	var usual := SaveManager.root
	var tips_were: bool = Settings.values.tips
	Settings.values.tips = true
	SaveManager.root = usual + "guide/"
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	Profiles.migrate()
	var ann := Profiles.add("Ann")
	var ben := Profiles.add("Ben")
	Profiles.choose(ann)
	await _start()
	var intro: IntroView = game.intro_view
	check(intro.visible and get_tree().paused and GameState.ui_open and intro.page == 0, "a new player gets the intro, and the game waits")
	check(intro._skip.visible, "with a Skip button")
	var time := GameState.play_time
	await _key(KEY_ENTER)
	check(intro.page == 1, "Enter goes on")
	await _key(KEY_E)
	check(intro.page == 2, "so does E")
	await _click(intro._next)
	check(intro.page == 3 and intro._next.text == "Start", "and Next, to the last screen")
	check(not Profiles.has_seen("intro") and GameState.play_time == time, "no time has passed, and it is not over yet")
	await _click(intro._next)
	check(not intro.visible and not get_tree().paused and not GameState.ui_open and Profiles.has_seen("intro"), "Start begins the game")

	var tips: Tips = game.hud.tips
	check(await _until(func(): return tips.showing == "move", 4.0) and tips._box.visible, "first, how to walk")
	check(tips._box.get_global_rect().position.y > get_viewport().get_visible_rect().size.y - 80.0, "at the bottom of the screen")
	check(game.hud._objective.text == "Goal: Find a light" and game.hud._door.text == "DOOR 001", "and the goal in the corner")
	await walk([[-1.6, 3.0], [-2.4, 4.4]])
	check("move" not in tips._todo and Profiles.has_seen("tip_move"), "walking finishes that tip")
	check(await _until(func(): return tips.showing == "look" or tips.showing == "interact", 4.0), "then the next one")
	await _mouse(400)
	check("look" not in tips._todo, "moving the mouse finishes looking")
	player.look_toward(Vector3(-3.52, 0.67, 4.32))
	check(await _until(func(): return tips.showing == "interact", 4.0), "something in reach: how to use it")
	player.look_toward(Vector3(0, 3.0, 4.0))
	check(await _until(func(): return tips.showing == "", 4.0), "looking away puts it off")
	player.look_toward(Vector3(-3.52, 0.67, 4.32))
	await _frames(4)
	await _key(KEY_E)
	check(Inventory.has("flashlight") and "interact" not in tips._todo, "E picks it up and finishes that tip")
	check(game.hud._objective.text == "Goal: Find a power cell for the generator", "and the goal moves on")
	check(await _until(func(): return tips.showing == "inventory", 4.0), "carrying something: the inventory")
	await _key(KEY_I)
	check(game.pause_view.visible and Profiles.has_seen("tip_inventory"), "I opens it and finishes that tip")
	await _key(KEY_I)
	await _frames(70)
	check(tips.showing == "", "nothing more until it is useful")
	Journal.add("note_password")
	check(await _until(func(): return tips.showing == "journal", 4.0), "a note found: the journal")
	await _key(KEY_J)
	check(Profiles.has_seen("tip_journal"), "J finishes that tip")
	await _key(KEY_J)

	# stuck
	tips.idle = Tips.STUCK_EARLY - 0.5
	check(tips.showing == "", "not stuck yet")
	check(await _until(func(): return tips.showing == "stuck", 4.0) and tips._box.find_child("Key", true, false).text == "J", "no progress for a while: a reminder of J")
	await _key(KEY_J)
	await _click(game.pause_view.find_child("ShowHint", true, false))
	check(game.pause_view.hint_shown(), "the journal gives the hint")
	await _key(KEY_J)
	tips.idle = Tips.STUCK_EARLY + 1.0
	await _frames(10)
	check(tips.showing == "", "someone who has the hint is not reminded of it")
	Inventory.add("power_cell")
	check(tips.idle < 1.0, "progress starts the wait again")
	tips.idle = Tips.STUCK_EARLY + 1.0
	await _frames(4)
	check(tips.showing == "stuck", "and the next step can be reminded of")
	GameState.set_flag("power_on")
	check(tips.showing == "", "until something is done")

	# the pause tip, with tips off and on
	Settings.values.tips = false
	GameState.set_flag("door_001_open")
	tips.idle = Tips.STUCK_EARLY + 1.0
	await _frames(70)
	check(tips.showing == "" and not tips._box.visible, "with Tips off, neither a tip nor the reminder")
	Settings.values.tips = true
	tips.idle = 0.0
	check(await _until(func(): return tips.showing == "pause", 4.0), "with Tips on, how to pause")
	await _key(KEY_ESCAPE)
	await _key(KEY_ESCAPE)
	check(tips._todo.is_empty(), "and that was the last of them")
	SaveManager.save_game(player)
	Narrative.clear()
	game.free()

	# once per player, whatever they start again
	SaveManager.new_game()
	await _start()
	await _frames(70)
	check(not game.intro_view.visible and game.hud.tips.showing == "", "a New game does not show Ann any of it again")
	Narrative.clear()
	game.free()
	check(Profiles.rename(ann, "Annie") and Profiles.has_seen("tip_pause"), "nor does a new name")

	# another player has their own, and may skip
	Profiles.choose(ben)
	await _start()
	check(game.intro_view.visible, "Ben gets the intro too")
	await _click(game.intro_view._skip)
	check(not game.intro_view.visible and not get_tree().paused and Profiles.has_seen("intro"), "and can skip it")
	check(await _until(func(): return game.hud.tips.showing == "move", 4.0), "and has tips of his own")
	Narrative.clear()
	game.free()
	SaveManager.new_game()
	await _start()
	check(not game.intro_view.visible, "a skipped intro stays skipped")
	Narrative.clear()
	game.free()
	var cat := Profiles.add("Cat")
	Profiles.choose(cat)
	Replay.headless = true
	GameState.flags = {"intro": true, "power_on": true, "door_001_open": true, "door_002_open": true}
	SaveManager.save_game()
	Replay.start(1, null, false)
	await _start()
	check(not game.intro_view.visible and game.hud.tips._todo.is_empty(), "a replay of Door 001 has neither intro nor tips")
	Narrative.clear()
	game.free()
	Replay.restore()

	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	SaveManager.root = usual
	SaveManager.new_game()
	Settings.values.tips = tips_were

func _mouse(distance: float) -> void:
	for i in 10:
		var e := InputEventMouseMotion.new()
		e.relative = Vector2(distance / 10.0, 0)
		Input.parse_input_event(e)
		await get_tree().process_frame
