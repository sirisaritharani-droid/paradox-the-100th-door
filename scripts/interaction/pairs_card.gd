class_name PairsCard
extends Interactable
## One of the twelve cards on the canteen table in Door 012. Using it turns it over.
## Once every pair is up, the two cards with the man on them can be read. Child it moves: Pivot.

const LIFT := 0.14
@export var index := 0
@onready var pivot: Node3D = $Pivot
var _tween: Tween

func room() -> PairsRoom:
	return get_parent() as PairsRoom

func is_man() -> bool:
	return PairsPuzzle.picture(index) == "faceless"

func prompt_text() -> String:
	var r := room()
	if r.solved():
		return "Read the back of the card" if is_man() else ""
	return "" if r.puzzle.is_face_up(index) else "Turn the card over"

func use(_player: Player) -> void:
	var r := room()
	if r.solved():
		if is_man():
			Audio.sfx("paper")
			EventBus.open_document.emit("evidence_pairs")
			Journal.add("evidence_pairs")
		return
	r.flip(index)

func show_face(up: bool, animated: bool) -> void:
	var angle := PI if up else 0.0
	if _tween:
		_tween.kill()
	if not animated:
		pivot.rotation.z = angle
		pivot.position.y = 0.0
		return
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(pivot, "rotation:z", angle, 0.32)
	_tween.tween_property(pivot, "position:y", LIFT, 0.16).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_property(pivot, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN)
