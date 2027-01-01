class_name UiKit
extends RefCounted
## Shared look for every screen: colours, fonts and the few widgets the game uses.

const INK := Color(0.045, 0.055, 0.056)
const TEXT := Color(0.86, 0.85, 0.79)
const DIM := Color(0.56, 0.58, 0.55)
const LINE := Color(0.32, 0.36, 0.35)
const YELLOW := Color(0.93, 0.70, 0.20)   ## Mara's colour: current choice and evidence only
const PHOSPHOR := Color(0.72, 0.95, 0.88)
const RED := Color(0.95, 0.38, 0.28)

static func font(id := "regular") -> Font:
	return load("res://assets/fonts/" + {"regular": "barlow-condensed-latin-400-normal", "bold": "barlow-condensed-latin-600-normal", "mono": "ibm-plex-mono-latin-400-normal", "hand": "caveat-latin-500-normal"}[id] + ".woff2")

static func label(text: String, size := 26, color := TEXT, face := "regular") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(face))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func shadowed(l: Label) -> Label:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("shadow_outline_size", 8)
	return l

static func style(bg: Color, border := Color.TRANSPARENT, width := 0, pad := Vector2(18, 10)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s

## Text button. A yellow rule appears at its left edge when it is hovered or focused.
static func button(text: String, action: Callable, size := 30) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", font("bold"))
	b.add_theme_font_size_override("font_size", size)
	for state in ["font_color", "font_pressed_color"]:
		b.add_theme_color_override(state, TEXT)
	for state in ["font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.55))
	var plain := style(Color.TRANSPARENT)
	var lit := style(Color(1, 1, 1, 0.06))
	lit.border_color = YELLOW
	lit.border_width_left = 4
	for state in ["normal", "disabled"]:
		b.add_theme_stylebox_override(state, plain)
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, lit)
	b.mouse_entered.connect(func(): if not b.disabled: Audio.sfx("key", -14.0))
	b.pressed.connect(func(): Audio.sfx("key", -4.0))
	b.pressed.connect(action)
	return b

static func fill(c: Control, margin := 0) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, margin)
	return c

static func column(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func row(gap := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h

static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

static func settings_panel() -> VBoxContainer:
	var v := column(14)
	var slider := func(text: String, key: String, low: float, high: float) -> void:
		var r := row(24)
		var name_label := label(text, 26)
		name_label.custom_minimum_size.x = 260
		var s := HSlider.new()
		s.min_value = low
		s.max_value = high
		s.step = 0.05
		s.value = Settings.values[key]
		s.custom_minimum_size = Vector2(320, 32)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var number := label("%d%%" % roundi(s.value * 100), 24, DIM)
		s.value_changed.connect(func(value): Settings.change(key, value); number.text = "%d%%" % roundi(value * 100))
		for c in [name_label, s, number]:
			r.add_child(c)
		v.add_child(r)
	slider.call("Mouse sensitivity", "sensitivity", 0.2, 3.0)
	slider.call("Volume", "volume", 0.0, 1.0)
	slider.call("Brightness", "brightness", 0.7, 1.6)
	var cycle := func(text: String, key: String, options: Array) -> void:
		var r := row(24)
		var name_label := label(text, 26)
		name_label.custom_minimum_size.x = 260
		r.add_child(name_label)
		var b: Button
		b = button(options[int(Settings.values[key])], func(): pass, 26)
		b.custom_minimum_size.x = 200
		b.pressed.connect(func():
			var next := (int(Settings.values[key]) + 1) % options.size()
			Settings.change(key, bool(next) if Settings.values[key] is bool else next)
			b.text = options[next])
		r.add_child(b)
		v.add_child(r)
	cycle.call("Graphics", "quality", ["Fast", "Balanced", "Best"])
	cycle.call("Subtitles", "subtitles", ["Off", "On"])
	cycle.call("Full screen", "fullscreen", ["Off", "On"])
	cycle.call("Calm scares", "calm_scares", ["Off", "On"])
	cycle.call("Tips", "tips", ["Off", "On"])
	cycle.call("Show next step help", "step_help", ["Off", "On"])
	return v
