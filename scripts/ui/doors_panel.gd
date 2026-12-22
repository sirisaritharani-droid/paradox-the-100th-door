class_name DoorsPanel
extends RefCounted
## The "Doors" screen, shared by the main menu and the pause menu: one big numbered tile per built door.
## Finished doors replay when pressed, the current door is outlined, and doors not reached yet are locked.

const TILE := Vector2(210, 132)     ## big enough for a finger

## on_replay(n) is called for a finished door; on_current() for the door the player is really on.
static func make(on_replay: Callable, on_current: Callable, columns := 5) -> Control:
	var box := UiKit.column(14)
	box.add_child(UiKit.label("Play a door again. Your game stays exactly where it is.", 24, UiKit.DIM))
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)
	for level in LevelManager.levels:
		grid.add_child(tile(int(level.id), level.title, Replay.tile_state(int(level.id)), on_replay, on_current))
	return box

static func tile(n: int, title: String, state: String, on_replay: Callable, on_current: Callable) -> Button:
	var b := Button.new()
	b.name = "Door%03d" % n
	b.custom_minimum_size = TILE
	b.focus_mode = Control.FOCUS_ALL
	var line: String = {"done": title, "current": "You are here", "locked": "Locked"}[state]
	b.text = "%03d\n%s" % [n, line]
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_override("font", UiKit.font("bold"))
	b.add_theme_font_size_override("font_size", 24)
	var look: Array = {"done": [UiKit.TEXT, Color(1, 1, 1, 0.07), UiKit.LINE, 2],
		"current": [Color.WHITE, Color(1, 1, 1, 0.10), UiKit.YELLOW, 5],
		"locked": [Color(UiKit.DIM, 0.5), Color(1, 1, 1, 0.02), Color(UiKit.LINE, 0.4), 2]}[state]
	b.add_theme_color_override("font_color", look[0])
	b.add_theme_color_override("font_disabled_color", look[0])
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	var normal := UiKit.style(look[1], look[2], look[3], Vector2(12, 8))
	var hot := UiKit.style(Color(1, 1, 1, 0.16), UiKit.YELLOW, 4, Vector2(12, 8))
	for s in ["normal", "disabled"]:
		b.add_theme_stylebox_override(s, normal)
	for s in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(s, hot if state == "done" else normal)
	b.set_meta("state", state)
	if state == "locked":
		b.disabled = true
	elif state == "done":
		b.pressed.connect(func(): Audio.sfx("key", -4.0); on_replay.call(n))
	else:
		b.pressed.connect(func(): Audio.sfx("key", -4.0); on_current.call())
	return b
