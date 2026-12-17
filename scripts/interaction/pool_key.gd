class_name PoolKey
extends Pickup
## The key on the bottom of the crab pool. It can only be taken once the water has sunk.

@export var flag := "pools_solved"

func _ready() -> void:
	super()
	_show(GameState.has_flag(flag))
	EventBus.flag_set.connect(func(f): if f == flag: _show(true))

func _show(on: bool) -> void:
	visible = on
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", not on)
