extends Control
## The card at the end of a world. Which world is worked out from the flags (Worlds.card_pending), so loading a save made on the card comes back here.
## If the next world is built there is a "Go on" button. If not, the card says it is coming.

const TOTAL_DOORS := 100

## Doors still to come: the total minus the doors that have a level file.
static func doors_left() -> int:
	return TOTAL_DOORS - LevelManager.levels.size()

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.cutscene = false
	var world := maxi(Worlds.card_pending(), 1)
	if world == Worlds.ids().back():      # the end of the game has a card of its own
		add_child(FinalCard.new())
		return
	var info := Worlds.info(world)
	var dim := Color(0.35, 0.36, 0.34)
	var back := ColorRect.new()
	back.color = Color(0.93, 0.92, 0.87)
	add_child(UiKit.fill(back))
	var v := UiKit.column(14)
	v.position = Vector2(140, 150)
	add_child(v)
	v.add_child(UiKit.label("WORLD %d   %s" % [world, String(info.title).to_upper()], 30, dim, "bold"))
	v.add_child(UiKit.label("World %d is complete." % world, 120, UiKit.INK, "bold"))
	var seconds := int(GameState.play_time)
	v.add_child(UiKit.label("Time  %d:%02d" % [seconds / 60, seconds % 60], 34, UiKit.INK))
	if GameState.world_starts.has(str(world)):
		var here := int(GameState.play_time - float(GameState.world_starts[str(world)]))
		v.add_child(UiKit.label("This world  %d:%02d" % [here / 60, here % 60], 34, UiKit.INK))
	v.add_child(UiKit.label("Evidence  %d of %d" % [Journal.evidence_count(world), Journal.evidence_total(world)], 34, UiKit.INK))
	if Journal.evidence_count(world) < Journal.evidence_total(world):
		v.add_child(UiKit.label(info.get("missing_hint", ""), 30, dim))
	if world == 2:
		_edge()
	var next := Worlds.info(world + 1)
	var gap := Control.new()
	gap.custom_minimum_size.y = 24
	v.add_child(gap)
	if Worlds.exists(world + 1):
		v.add_child(UiKit.label("World %d   %s" % [world + 1, next.title], 48, UiKit.INK, "bold"))
		var go := _solid(UiKit.button("Go on", func(): Worlds.begin(world + 1), 44))
		go.name = "GoOn"
		v.add_child(go)
	else:
		v.add_child(UiKit.label("World %d is coming." % (world + 1), 48, UiKit.INK, "bold"))
		v.add_child(UiKit.label("%d doors left." % doors_left(), 28, dim))
	var gap2 := Control.new()
	gap2.custom_minimum_size.y = 16
	v.add_child(gap2)
	var b := _ink(UiKit.button("Back to the menu", SceneManager.main_menu, 36))
	b.name = "BackToMenu"
	v.add_child(b)

## Something at the edge of the sky behind the card. It is never explained.
func _edge() -> void:
	var slab := ColorRect.new()
	slab.name = "Edge"
	slab.color = Color(0.56, 0.57, 0.58)
	slab.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	slab.offset_left = -64
	slab.offset_right = 0
	slab.offset_top = -230
	slab.offset_bottom = 230
	add_child(slab)
	var cursor := ColorRect.new()
	cursor.name = "Cursor"
	cursor.color = Color.WHITE
	cursor.position = Vector2(24, 210)
	cursor.size = Vector2(14, 34)
	slab.add_child(cursor)
	var blink := create_tween().set_loops()
	blink.tween_callback(func(): cursor.visible = not cursor.visible).set_delay(0.55)

## The way on: a dark box with pale text, big enough to read as a button at rest. The yellow rule of the menus shows on hover and focus.
func _solid(b: Button) -> Button:
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(300, 84)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var rest := UiKit.style(UiKit.INK, UiKit.LINE, 2, Vector2(32, 10))
	var hot := UiKit.style(Color(0.13, 0.15, 0.15), UiKit.YELLOW, 2, Vector2(32, 10))
	hot.border_width_left = 8
	b.add_theme_stylebox_override("normal", rest)
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, hot)
	return b

## Dark text on the pale card.
func _ink(b: Button) -> Button:
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color", "font_pressed_color"]:
		b.add_theme_color_override(state, UiKit.INK)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b
