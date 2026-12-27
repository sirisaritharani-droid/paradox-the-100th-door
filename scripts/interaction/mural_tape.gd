class_name MuralTape
extends Readable
## Door 026: the strip of tape over the crack. It is only there once the mural is whole.

func _ready() -> void:
	_show()
	EventBus.flag_set.connect(func(_flag): _show())

func _show() -> void:
	visible = GameState.has_flag(MuralRoom.SOLVED)
	for shape in find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", not visible)

func prompt_text() -> String:
	return prompt if GameState.has_flag(MuralRoom.SOLVED) else ""
