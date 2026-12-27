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
	await _test_keys()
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

## Every built door has a replay entry, in the order the doors are played, across both worlds.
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
