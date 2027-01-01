class_name KeypadView
extends Overlay

var keypad: Keypad
var entry := ""
var _display := UiKit.label("", 64, UiKit.PHOSPHOR, "mono")
var _busy := false

func build() -> void:
	dim(0.72)
	var center := CenterContainer.new()
	add_child(UiKit.fill(center))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.style(Color(0.10, 0.115, 0.12), UiKit.LINE, 1, Vector2(34, 34)))
	center.add_child(panel)
	var v := UiKit.column(22)
	panel.add_child(v)
	var screen := PanelContainer.new()
	screen.add_theme_stylebox_override("panel", UiKit.style(Color(0.01, 0.02, 0.02), UiKit.LINE, 1, Vector2(18, 8)))
	_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	screen.add_child(_display)
	v.add_child(screen)
	var grid := GridContainer.new()
	grid.columns = 3
	for gap in ["h_separation", "v_separation"]:
		grid.add_theme_constant_override(gap, 10)
	v.add_child(grid)
	for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Clear", "0", "Enter"]:
		var b := UiKit.button(k, func(): press(k), 36 if k.length() == 1 else 26)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(112, 84)
		b.add_theme_stylebox_override("normal", UiKit.style(Color(0.17, 0.19, 0.195)))
		b.focus_mode = Control.FOCUS_NONE
		grid.add_child(b)
	close_hint("0-9   Type      Esc   Close")
	EventBus.open_keypad.connect(func(k): keypad = k; entry = ""; _show(); open())

func _show() -> void:
	_display.text = " ".join((entry + "____").left(4).split(""))
	_display.add_theme_color_override("font_color", UiKit.PHOSPHOR)

func press(k: String) -> void:
	if _busy:
		return
	if k == "Clear":
		entry = ""
	elif k == "Enter":
		if entry.length() == 4:
			_check()
		return
	elif entry.length() < 4:
		entry += k
	_show()
	if entry.length() == 4:
		_check()

func _check() -> void:
	_busy = true
	await get_tree().create_timer(0.25).timeout
	if keypad.submit(entry):
		Audio.sfx("success")
		close()
	else:
		EventBus.puzzle_failed.emit()
		Audio.sfx("error")
		_display.add_theme_color_override("font_color", UiKit.RED)
		await get_tree().create_timer(0.6).timeout
		entry = ""
		_show()
	_busy = false

func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event.pressed or event.echo:
		return
	var text := OS.get_keycode_string(event.keycode).trim_prefix("Kp ")
	if text.length() == 1 and text.is_valid_int():
		Audio.sfx("key")
		press(text)
	elif event.keycode == KEY_BACKSPACE:
		entry = entry.left(-1)
		_show()

# --- Show me the next step (StepHelp) ---
func help_step() -> Dictionary:
	if _busy:
		return {"say": "Wait a moment."}
	if not keypad.code.begins_with(entry):
		return {"say": "Press Clear.", "at": StepHelp.button(self, "Clear")}
	var k: String = keypad.code[entry.length()]
	return {"say": "Press %s." % k, "at": StepHelp.button(self, k), "key": "pad%d" % entry.length()}
