class_name LightFixture
extends Node3D
## A ceiling tube or emergency lamp that follows the facility's power.

@export_enum("mains", "emergency") var circuit := "mains"
@export_enum("steady", "flicker", "dying") var mood := "steady"
@export var energy := 1.6
@export var delay := 0.0

@onready var lamp: Light3D = $Light
@onready var tube: MeshInstance3D = $Tube
var forced_off := false
var _t := randf() * 10.0
var _level := -1.0
var _started := 0.0

func _ready() -> void:
	add_to_group("fixtures")
	tube.material_override = tube.material_override.duplicate()
	_started = 99.0 if GameState.has_flag("power_on") else 0.0

func _process(delta: float) -> void:
	_t += delta
	var powered := GameState.has_flag("power_on")
	var level := 0.0
	if circuit == "emergency":
		level = 0.0 if powered and not forced_off else 0.8 + 0.2 * sin(_t * 2.1)
	elif powered and not forced_off:
		_started += delta
		var s := _started - delay
		if s < 0.0:
			level = 0.0
		elif s < 0.9:
			level = 1.0 if sin(s * 41.0) + sin(s * 67.0) > 0.5 else 0.08   # tubes stutter as they strike
		elif mood == "flicker":
			level = 0.15 if sin(_t * 1.7) + sin(_t * 4.3) > 1.55 and fmod(_t * 13.0, 1.0) > 0.4 else 1.0
		elif mood == "dying":
			level = 0.9 if sin(_t * 0.9) + sin(_t * 2.3) > 1.1 and fmod(_t * 9.0, 1.0) > 0.3 else 0.05
		else:
			level = 1.0
	if level != _level:
		_level = level
		lamp.light_energy = energy * level
		lamp.visible = level > 0.01
		tube.material_override.emission_energy_multiplier = 0.02 + 5.0 * level
