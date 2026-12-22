extends Node
## Title screen over the door to Room 100.

var _main := UiKit.column(4)
var _extra := UiKit.column(18)
var _time := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.ui_open = false
	Replay.restore()       # a replay never outlives the game screen
	Narrative.clear()
	Audio.stop_all()
	Audio.ambience("drone", -12.0)
	var env: Environment = $MenuSet/WorldEnvironment.environment
	env.ambient_light_energy = 0.12
	env.volumetric_fog_density = 0.035
	Settings.apply_environment(env)
	EventBus.settings_changed.connect(func(): Settings.apply_environment(env))
	var ui := Control.new()
	$UI.add_child(UiKit.fill(ui))
	var title := UiKit.column(-18)
	title.position = Vector2(96, 120)
	title.add_child(UiKit.label("PARADOX", 168, UiKit.TEXT, "bold"))
	title.add_child(UiKit.label("THE 100TH DOOR", 60, UiKit.DIM))
	ui.add_child(title)
	_main.position = Vector2(82, 440)
	_main.custom_minimum_size.x = 340
	ui.add_child(_main)
	_extra.position = Vector2(100, 440)
	_extra.visible = false
	ui.add_child(_extra)
	_show_main()

func _show_main() -> void:
	_main.visible = true
	_extra.visible = false
	UiKit.clear(_main)
	if SaveManager.exists():
		_main.add_child(UiKit.button("Continue", _continue, 38))
	_main.add_child(UiKit.button("New game", _new_game, 38))
	_main.add_child(UiKit.button("Doors", func(): _show_extra(DoorsPanel.make(func(n): Replay.start(n), _continue, 5)), 38))
	_main.add_child(UiKit.button("Settings", func(): _show_extra(UiKit.settings_panel()), 38))
	_main.add_child(UiKit.button("Controls", func(): _show_extra(_controls()), 38))
	_main.add_child(UiKit.button("Quit", func(): get_tree().quit(), 38))

func _show_extra(content: Control) -> void:
	UiKit.clear(_extra)
	_extra.add_child(content)
	var back := UiKit.button("Back", _show_main, 32)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_extra.add_child(back)
	_main.visible = false
	_extra.visible = true

func _controls() -> Control:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 44)
	for pair in [["W A S D", "Move"], ["Mouse", "Look"], ["Shift", "Run"], ["Ctrl or C", "Crouch"], ["E", "Interact"], ["F", "Flashlight"], ["I", "Inventory"], ["J", "Journal and hints"], ["Esc", "Pause"]]:
		g.add_child(UiKit.label(pair[0], 28, UiKit.TEXT, "bold"))
		g.add_child(UiKit.label(pair[1], 28, UiKit.DIM))
	return g

func _continue() -> void:
	if SaveManager.load_game():
		SceneManager.start_game()

func _new_game() -> void:
	if SaveManager.exists():
		var v := UiKit.column(12)
		v.add_child(UiKit.label("Starting again replaces your saved game.", 30))
		v.add_child(UiKit.button("Start a new game", _begin, 32))
		_show_extra(v)
	else:
		_begin()

func _begin() -> void:
	SaveManager.new_game()
	SceneManager.start_game()

func _process(delta: float) -> void:
	_time += delta
	var cam: Camera3D = $MenuSet/Camera
	cam.position = Vector3(-1.55 + sin(_time * 0.11) * 0.10, 1.35 + sin(_time * 0.17) * 0.03, 5.2 - minf(_time * 0.01, 0.5))
	$MenuSet/Door100/Pivot.rotation_degrees.y = 9.0 + sin(_time * 0.35) * 1.6
