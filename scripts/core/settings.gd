extends Node
## Player options, kept apart from save games.

const PATH := "user://settings.cfg"
var values := {"sensitivity": 1.0, "volume": 0.9, "brightness": 1.0, "quality": 1, "subtitles": true, "fullscreen": false, "calm_scares": false, "tips": true, "step_help": true}

func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		for key in values:
			values[key] = file.get_value("settings", key, values[key])
	get_window().size_changed.connect(_scale_to_window)
	apply.call_deferred()

func change(key: String, value) -> void:
	values[key] = value
	var file := ConfigFile.new()
	for k in values:
		file.set_value("settings", k, values[k])
	file.save(PATH)
	apply()

func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(values.volume, 0.0001)))
	var window := get_window()
	if DisplayServer.get_name() != "headless":
		var want := Window.MODE_FULLSCREEN if values.fullscreen else Window.MODE_MAXIMIZED
		if (window.mode == Window.MODE_FULLSCREEN) != values.fullscreen:
			window.mode = want
	_scale_to_window()
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][values.quality]
	EventBus.settings_changed.emit()

## A Retina screen has far more pixels than the 3D view needs, so cap its height per quality level.
func _scale_to_window() -> void:
	var target: float = [720.0, 1080.0, 1600.0][values.quality]
	get_viewport().scaling_3d_scale = clampf(target / maxf(get_window().size.y, 1.0), 0.35, 1.0)

## Applies the quality options that live on a scene's Environment.
func apply_environment(env: Environment) -> void:
	env.adjustment_enabled = true
	env.adjustment_brightness = values.brightness
	env.ssao_enabled = values.quality > 0
	env.ssil_enabled = values.quality > 1
	env.ssr_enabled = values.quality > 0
	env.volumetric_fog_enabled = values.quality > 0
