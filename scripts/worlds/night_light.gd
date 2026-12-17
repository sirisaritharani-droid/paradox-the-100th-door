class_name NightLight
extends Node3D
## The small lamp by the bed in Door 004. It stays dark until the breakers are balanced.

@export var flag := "breakers_solved"
@onready var lamp: OmniLight3D = $Light
@onready var glow: MeshInstance3D = $Glow
const FULL := 0.9

func _ready() -> void:
	glow.material_override = glow.material_override.duplicate()
	_level(1.0 if GameState.has_flag(flag) else 0.0)
	EventBus.flag_set.connect(func(f): if f == flag: _turn_on())

func _turn_on() -> void:
	create_tween().tween_method(_level, 0.0, 1.0, 1.4)

func _level(level: float) -> void:
	lamp.light_energy = FULL * level
	lamp.visible = level > 0.0
	glow.material_override.emission_energy_multiplier = 3.0 * level
	glow.material_override.albedo_color = Color(0.1, 0.1, 0.1).lerp(Color(0.5, 0.48, 0.44), level)
