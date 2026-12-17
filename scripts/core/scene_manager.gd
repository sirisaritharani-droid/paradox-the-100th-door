extends CanvasLayer
## Fades between scenes.

var _rect := ColorRect.new()

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.color = Color.BLACK
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)

func go(path: String, color := Color.BLACK, seconds := 0.8) -> void:
	await fade_out(color, seconds)
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await fade_in(seconds)

func fade_out(color := Color.BLACK, seconds := 0.8) -> void:
	_rect.color = color
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 1.0, seconds)
	await t.finished

func fade_in(seconds := 0.8) -> void:
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 0.0, seconds)
	await t.finished

func start_game() -> void:
	go("res://scenes/main/game_root.tscn")

func main_menu() -> void:
	go("res://scenes/main/main_menu.tscn")
