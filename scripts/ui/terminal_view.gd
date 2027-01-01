class_name TerminalView
extends Overlay
## The in-game computer. Reads data/terminals/<id>.json. Commands can be typed or clicked.

var data: Dictionary = {}
var terminal: Terminal
var network := NetworkView.new()
var _log := RichTextLabel.new()
var _line := LineEdit.new()
var _mark := UiKit.label(">", 25, UiKit.PHOSPHOR, "mono")
var _header := UiKit.label("", 22, Color(UiKit.PHOSPHOR, 0.6), "mono")
var _buttons := HFlowContainer.new()
var _entry := UiKit.row(12)
var _shown := 0.0
var _puzzle := NetworkPuzzle.new()     ## kept, so leaving the screen does not undo the player's work

func build() -> void:
	var back := ColorRect.new()
	back.material = ShaderMaterial.new()
	back.material.shader = load("res://shaders/crt.gdshader")
	add_child(UiKit.fill(back))
	var v := UiKit.column(20)
	add_child(UiKit.fill(v, 90))
	v.add_child(_header)
	_log.bbcode_enabled = false
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.scroll_following = true
	_log.add_theme_font_override("normal_font", UiKit.font("mono"))
	_log.add_theme_font_size_override("normal_font_size", 25)
	_log.add_theme_color_override("default_color", UiKit.PHOSPHOR)
	_log.add_theme_constant_override("line_separation", 5)
	v.add_child(_log)
	network.visible = false
	network.size_flags_vertical = Control.SIZE_EXPAND_FILL
	network.solved.connect(_on_network_solved)
	v.add_child(network)
	_line.flat = true
	_line.caret_blink = true
	_line.max_length = 40
	_line.context_menu_enabled = false
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_line.add_theme_font_override("font", UiKit.font("mono"))
	_line.add_theme_font_size_override("font_size", 25)
	_line.add_theme_color_override("font_color", Color.WHITE)
	_line.add_theme_color_override("caret_color", UiKit.PHOSPHOR)
	for state in ["normal", "focus"]:
		_line.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_line.text_submitted.connect(func(t): _line.clear(); submit(t); _line.grab_focus.call_deferred())
	_line.text_changed.connect(func(_t): Audio.sfx("key", -10.0, randf_range(0.9, 1.1)))
	_entry.add_child(_mark)
	_entry.add_child(_line)
	v.add_child(_entry)
	_buttons.add_theme_constant_override("h_separation", 8)
	v.add_child(_buttons)
	var glass := ColorRect.new()
	glass.material = ShaderMaterial.new()
	glass.material.shader = load("res://shaders/scanlines.gdshader")
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiKit.fill(glass))
	EventBus.open_terminal.connect(show_terminal)

func show_terminal(t: Terminal) -> void:
	terminal = t
	data = LevelManager.read_json("res://data/terminals/%s.json" % t.id)
	_header.text = data.header
	_log.clear()
	_shown = 0.0
	_log.visible_characters = 0
	network.visible = false
	_log.visible = true
	_entry.visible = true
	_print(data.boot)
	if logged_in() and data.has("login"):
		_print("\nSession restored.")
	_refresh()
	Audio.sfx("beep")
	open()
	_line.clear()
	_line.grab_focus.call_deferred()

func logged_in() -> bool:
	return not data.has("login") or GameState.has_flag(data.login.flag)

func submit(text: String) -> void:
	text = text.strip_edges()
	if text == "":
		return
	if not logged_in():
		_print("\n%s: %s" % [data.login.prompt, "*".repeat(text.length())])
		if text.to_upper() in data.login.answers:
			Audio.sfx("success")
			_print("\n" + data.welcome)
			Journal.add(data.welcome_clue)
			GameState.set_flag(data.login.flag)
			Narrative.say(data.login.line)
		else:
			EventBus.puzzle_failed.emit()
			Audio.sfx("error")
			_print(data.login.fail)
		_refresh()
		return
	_print("\n> " + text)
	_run(text.to_lower())
	_refresh()

func _run(command: String) -> void:
	Audio.sfx("beep", -6.0)
	if command in ["exit", "quit"]:
		close()
	elif command in ["help", "?"]:
		_print("Commands: files, %s, exit" % ", ".join(data.actions.keys()))
	elif command in ["files", "ls", "dir"]:
		_print("\n".join(data.files.keys()) + "\nType a file name to open it.")
	elif data.files.has(command.trim_prefix("open ")):
		_print(data.files[command.trim_prefix("open ")])
	elif data.actions.has(command):
		_action(data.actions[command])
	else:
		EventBus.puzzle_failed.emit()
		Audio.sfx("error")
		_print("Unknown command. Type help.")

func _action(a: Dictionary) -> void:
	if a.has("needs") and not GameState.check(a.needs):
		EventBus.puzzle_failed.emit()
		Audio.sfx("error")
		_print(a.denied)
	elif GameState.has_flag(a.flag):
		_print(a.done)
	elif a.has("puzzle"):
		_log.visible = false
		_entry.visible = false
		network.visible = true
		network.start(_puzzle)
	else:
		Audio.sfx("success")
		_print(a.text)
		GameState.set_flag(a.flag)

func _on_network_solved() -> void:
	await get_tree().create_timer(1.1).timeout
	network.visible = false
	_log.visible = true
	_entry.visible = true
	var a: Dictionary = data.actions.route
	_print("\n" + a.text)
	GameState.set_flag(a.flag)
	Narrative.say(a.line)
	_refresh()
	_line.grab_focus.call_deferred()

func _refresh() -> void:
	UiKit.clear(_buttons)
	var choices: Array = ["exit"]
	if network.visible:
		_buttons.add_child(UiKit.label("Click a tile to turn it. Carry the signal from SOURCE to ARCHIVE.", 22, Color(UiKit.PHOSPHOR, 0.75), "mono"))
	elif logged_in():
		choices = data.files.keys() + data.actions.keys() + choices
	for c in choices:
		var b := UiKit.button(c, func(): _click(c), 22)
		b.add_theme_font_override("font", UiKit.font("mono"))
		b.add_theme_color_override("font_color", Color(UiKit.PHOSPHOR, 0.75))
		b.focus_mode = Control.FOCUS_NONE
		_buttons.add_child(b)
	_mark.text = ">" if logged_in() else data.login.prompt + ":"
	_line.secret = false

func _click(command: String) -> void:
	if command == "exit":
		close()
	elif not network.visible:
		submit(command)
		_line.grab_focus.call_deferred()

func _print(text: String) -> void:
	_log.add_text(text + "\n")

func _process(delta: float) -> void:
	if visible and _log.visible_characters != -1:
		_shown = minf(_shown + delta * 190.0, _log.get_total_character_count())
		_log.visible_characters = int(_shown)

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	var goal: String = LevelManager.current_objective().get("done", "")
	if not logged_in():
		var answer: String = data.login.answers[0]
		var typed := _line.text.to_upper()
		if not answer.begins_with(typed):
			return {"say": "Delete what you have typed.", "at": _line, "act": func(): _line.text = ""}
		if typed == answer:
			return {"say": "Press Enter.", "at": _line, "act": func(): _line.clear(); submit(typed)}
		return {"say": "Type %s next." % answer[typed.length()], "at": _line, "key": "type%d" % typed.length(), "act": func(): _line.text += answer[typed.length()]}
	if network.visible:
		return network.help_step()
	if goal == "flag:door_001_unlocked" and terminal.id == "lab":
		return {"say": "Press unlock 001.", "at": StepHelp.button(_buttons, "unlock 001")}
	if goal == "flag:relay_solved" and terminal.id == "relay":
		return {"say": "Press route.", "at": StepHelp.button(_buttons, "route")}
	return {"say": "Close this screen (Esc).", "act": close}
