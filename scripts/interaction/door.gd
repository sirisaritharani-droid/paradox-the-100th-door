class_name Door
extends Interactable
## A numbered steel door. The lamp above it is red while its condition is not met.

@export var number := 1
@export var opens_flag := ""
@export var angle := 100.0

@onready var pivot: Node3D = $Pivot
@onready var lamp: MeshInstance3D = $Lamp
@onready var lamp_light: OmniLight3D = $Lamp/Light

func _ready() -> void:
	lamp.material_override = StandardMaterial3D.new()
	lamp.material_override.emission_enabled = true
	if is_open():
		pivot.rotation.y = deg_to_rad(angle)
	EventBus.flag_set.connect(func(_f): _update_lamp())
	EventBus.item_added.connect(func(_i): _update_lamp())
	_update_lamp()

func is_open() -> bool:
	return GameState.has_flag(opens_flag)

func prompt_text() -> String:
	return "" if is_open() else "Open door %03d" % number

func _update_lamp() -> void:
	var powered := GameState.has_flag("power_on")
	var color := Color(0.25, 1.0, 0.45) if GameState.check(needs) else Color(1.0, 0.12, 0.06)
	lamp.material_override.albedo_color = color * 0.3
	lamp.material_override.emission = color
	lamp.material_override.emission_energy_multiplier = 4.0 if powered else 0.0
	lamp_light.light_color = color
	lamp_light.visible = powered

func use(_player: Player) -> void:
	Audio.at("door_open", global_position + Vector3.UP, 2.0)
	var shape: CollisionShape3D = $Pivot/Leaf/Shape
	shape.disabled = true
	GameState.set_flag(opens_flag)
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(0.15)
	t.tween_property(pivot, "rotation:y", deg_to_rad(angle), 1.7)
	t.tween_callback(func(): shape.disabled = false)
