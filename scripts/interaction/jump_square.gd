class_name JumpSquare
extends Interactable
## Door 044: one square of the toy table. Its parent is the JumpRoom.

@export var cell := Vector2i.ZERO
var _post: CollisionShape3D

func prompt_text() -> String:
	var room := get_parent() as JumpRoom
	if GameState.has_flag(JumpRoom.SOLVED):
		return ""
	var toy := room.puzzle.toy_at(cell)
	if toy >= 0:
		return "Put it down" if toy == room.picked else "Pick up the %s" % JumpRoom.NAMES[toy]
	return "Jump here" if cell in room.puzzle.targets(room.picked) else ""

func use(_player: Player) -> void:
	(get_parent() as JumpRoom).tap(cell)

## A square with a toy on it also has a thin post as tall as the toy, so tapping the toy taps the square. The post is
## narrow, so the squares behind can still be seen past it.
func occupied(yes: bool) -> void:
	if _post == null:
		_post = CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.13, 0.17, 0.13)
		_post.shape = box
		_post.position.y = 0.085
		(find_children("*", "StaticBody3D", true, false)[0] as Node3D).add_child(_post)
	# the body sits at half the tile's height, so the post is set against it
	_post.position.y = 0.085 - _post.get_parent().position.y
	_post.disabled = not yes
