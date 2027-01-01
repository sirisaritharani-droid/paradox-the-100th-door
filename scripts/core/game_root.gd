extends Node
## Puts the world, the player and the screens together.

var player: Player
var world: Node3D
var hud: Control
var pause_view := PauseView.new()
var document_view := DocumentView.new()
var terminal_view := TerminalView.new()
var keypad_view := KeypadView.new()
var breaker_view := BreakerView.new()
var jugs_view := JugsView.new()
var shadow_view := ShadowView.new()
var knock_view := KnockView.new()
var hiding_view := HidingView.new()
var choice_view := ChoiceView.new()
var intro_view := IntroView.new()
var step_help := StepHelp.new()

func _ready() -> void:
	GameState.cutscene = false
	GameState.ui_open = false
	if Worlds.card_pending() > 0 and not Replay.active:     # saved on the end card of a world: go back to the card
		SceneManager.go("res://scenes/main/ending.tscn", Color(1, 0.98, 0.94), 1.0)
		return
	Audio.stop_all()      # the ambience of the world just left
	player = load("res://scenes/player/player.tscn").instantiate()
	world = load(Worlds.scene(Worlds.current())).instantiate()
	var spawn: Node3D = world.get_node("Spawn")
	player.transform = spawn.transform
	var first_time := not GameState.has_flag("intro") and not Replay.active and not Profiles.has_seen("intro")
	add_child(player)      # first, so the world can find the player
	add_child(world)
	world.finished.connect(_ending)
	var post := CanvasLayer.new()
	post.layer = 1
	add_child(post)
	var film := ColorRect.new()
	film.material = ShaderMaterial.new()
	film.material.shader = load("res://shaders/screen_post.gdshader")
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post.add_child(UiKit.fill(film))
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = load("res://scripts/ui/hud.gd").new()
	hud.player = player
	hud.pause_view = pause_view
	ui.add_child(hud)
	for view in [terminal_view, keypad_view, breaker_view, jugs_view, shadow_view, knock_view, hiding_view, choice_view, pause_view, document_view, intro_view]:
		ui.add_child(view)
	step_help.world = world
	step_help.player = player
	step_help.pause_view = pause_view
	add_child(step_help)
	pause_view.step_help = step_help
	pause_view.player = player
	pause_view.quit_to_menu.connect(_leave)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	LevelManager.refresh(true)
	if first_time:
		intro_view.open()      # the world waits behind it

func _unhandled_input(event: InputEvent) -> void:
	if GameState.ui_open or GameState.cutscene:
		return
	if event.is_action_pressed("pause"):
		pause_view.show_page("journal")
	elif event.is_action_pressed("journal"):
		pause_view.show_page("journal")
	elif event.is_action_pressed("inventory"):
		pause_view.show_page("inventory")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and player and not GameState.ui_open and not GameState.cutscene:
		pause_view.show_page("journal")

func _leave() -> void:
	Narrative.clear()
	SceneManager.main_menu()

func _ending() -> void:
	if Replay.active:
		Replay.leave(not Replay.headless)
		return
	Narrative.clear()
	Audio.stop_all()
	SceneManager.go("res://scenes/main/ending.tscn", world.get("fade") if world.get("fade") != null else Color(1, 0.98, 0.94), 3.2)
