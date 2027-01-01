class_name PauseView
extends Overlay
## Pause menu with the journal, inventory and settings.

signal quit_to_menu
var player: Player
var step_help: StepHelp
var _help_button: Button
var _tabs := UiKit.column(4)
var _page := UiKit.column(14)
var _hint_for := ""
var _back := UiKit.button("Back to my game", func(): Replay.leave(not Replay.headless), 32)
var _save_button: Button

func build() -> void:
	pauses = true
	dim(0.88)
	_tabs.position = Vector2(90, 150)
	_tabs.custom_minimum_size.x = 260
	add_child(_tabs)
	_back.visible = false
	for item in [["Resume", close], ["Journal", func(): show_page("journal")], ["Inventory", func(): show_page("inventory")], ["Doors", func(): show_page("doors")], ["How to play", func(): show_page("how_to_play")], ["Settings", func(): show_page("settings")], ["Save game", _save], ["Switch player", _switch], ["Quit to menu", _quit]]:
		var b := UiKit.button(item[0], item[1], 32)
		b.name = item[0].replace(" ", "")
		_tabs.add_child(b)
		if item[0] == "Resume":
			_tabs.add_child(_back)
		if item[0] == "Journal":
			_help_button = UiKit.button("Next step (H)", func(): step_help.show_next(), 32)
			_help_button.name = "NextStep"
			_tabs.add_child(_help_button)
		if item[0] == "Save game":
			_save_button = b
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 460
	scroll.offset_top = 150
	scroll.offset_right = -90
	scroll.offset_bottom = -70
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_page)
	add_child(scroll)

func _input(event: InputEvent) -> void:
	if visible and _on_top() and (event.is_action_pressed("journal") or event.is_action_pressed("inventory")):
		get_viewport().set_input_as_handled()
		close()
	else:
		super(event)

func _quit() -> void:
	Replay.restore()       # leaving in the middle of a replay puts the real progress back first
	_save()
	quit_to_menu.emit()

## Saves first, and stays put if the game could not be saved.
func _switch() -> void:
	Replay.restore()
	if not SaveManager.save_game(player):
		show_page("save_failed")
		return
	Profiles.ask = true
	quit_to_menu.emit()

func open() -> void:
	super()
	if _help_button:
		_help_button.visible = step_help != null and step_help.enabled()
	_back.name = "BackToMyGame"
	_back.visible = Replay.active
	if _save_button:
		_save_button.visible = not Replay.active

func _save() -> void:
	var ok := SaveManager.save_game(player)
	show_page("saved" if ok else "save_failed")

func show_page(id: String) -> void:
	if not visible:
		open()
	UiKit.clear(_page)
	match id:
		"journal": _journal()
		"inventory": _inventory()
		"how_to_play": _page.add_child(Guide.how_to_play())
		"settings": _page.add_child(UiKit.settings_panel())
		"doors": _page.add_child(DoorsPanel.make(func(n): Replay.start(n, player, not Replay.headless), close, 4))
		"saved": _page.add_child(UiKit.label("Game saved.", 32))
		"save_failed": _page.add_child(UiKit.label("The game could not be saved. Check that your disk has free space.", 32, UiKit.RED))

## Whether the player has already asked for the hint to what they are doing now.
func hint_shown() -> bool:
	return _hint_for != "" and _hint_for == LevelManager.current_objective().get("text", "")

func _journal() -> void:
	var level := LevelManager.current_level()
	if not level.is_empty():
		_page.add_child(UiKit.label("DOOR %03d   %s" % [int(level.id), level.title], 24, UiKit.DIM, "bold"))
		var objective := LevelManager.current_objective()
		_page.add_child(UiKit.label(objective.text, 36, UiKit.TEXT, "bold"))
		if step_help and step_help.enabled():
			var help := UiKit.button("Show me the next step", func(): step_help.show_next(), 26)
			help.name = "JournalNextStep"
			help.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			_page.add_child(help)
		if _hint_for == objective.text:
			var h := UiKit.label(objective.hint, 26)
			h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_page.add_child(h)
		else:
			var b := UiKit.button("Show a hint", func(): _hint_for = objective.text; show_page("journal"), 26)
			b.name = "ShowHint"
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.custom_minimum_size = Vector2(220, 60)
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.add_theme_stylebox_override("normal", UiKit.style(Color(1, 1, 1, 0.07), UiKit.LINE, 2))
			_page.add_child(b)
	_page.add_child(HSeparator.new())
	if Journal.found.is_empty():
		_page.add_child(UiKit.label("Nothing found yet.", 26, UiKit.DIM))
	for clue in Journal.found:
		var c: Dictionary = Journal.catalog[clue]
		var b := UiKit.button(c.title, func(): EventBus.open_document.emit(clue), 28)
		if c.get("evidence", false):
			b.add_theme_color_override("font_color", UiKit.YELLOW)
		_page.add_child(b)
	_page.add_child(UiKit.label("Evidence: %d of %d" % [Journal.evidence_count(Worlds.current()), Journal.evidence_total(Worlds.current())], 24, UiKit.YELLOW if Journal.evidence_count(Worlds.current()) else UiKit.DIM))

func _inventory() -> void:
	if Inventory.items.is_empty():
		_page.add_child(UiKit.label("Your pockets are empty.", 26, UiKit.DIM))
	for id in Inventory.items:
		_page.add_child(UiKit.label(Inventory.catalog[id].name, 34, UiKit.TEXT, "bold"))
		var about := UiKit.label(Inventory.catalog[id].text, 26, UiKit.DIM)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_page.add_child(about)
