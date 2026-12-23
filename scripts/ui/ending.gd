extends Control
## The card at the end of World 1.

const TOTAL_DOORS := 100

## Doors still to come: the total minus the doors that have a level file.
static func doors_left() -> int:
	return TOTAL_DOORS - LevelManager.levels.size()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.cutscene = false
	var back := ColorRect.new()
	back.color = Color(0.93, 0.92, 0.87)
	add_child(UiKit.fill(back))
	var v := UiKit.column(14)
	v.position = Vector2(140, 190)
	add_child(v)
	v.add_child(UiKit.label("WORLD 1   THE FORGOTTEN LABORATORY", 30, Color(0.35, 0.36, 0.34), "bold"))
	v.add_child(UiKit.label("World 1 is complete.", 120, UiKit.INK, "bold"))
	var seconds := int(GameState.play_time)
	v.add_child(UiKit.label("Time  %d:%02d" % [seconds / 60, seconds % 60], 34, UiKit.INK))
	v.add_child(UiKit.label("Evidence  %d of %d" % [Journal.evidence_count(), Journal.evidence_total()], 34, UiKit.INK))
	if Journal.evidence_count() < Journal.evidence_total():
		v.add_child(UiKit.label("Something is still hidden in the rooms behind you. Look low.", 30, Color(0.35, 0.36, 0.34)))
	v.add_child(UiKit.label("World 2 is coming.", 48, UiKit.INK, "bold"))
	v.add_child(UiKit.label("%d doors left." % doors_left(), 28, Color(0.35, 0.36, 0.34)))
	var gap := Control.new()
	gap.custom_minimum_size.y = 40
	v.add_child(gap)
	var b := UiKit.button("Back to the menu", SceneManager.main_menu, 36)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color", "font_pressed_color"]:
		b.add_theme_color_override(state, UiKit.INK)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(b)
