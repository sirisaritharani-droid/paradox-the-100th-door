class_name Shunting
extends RefCounted
## Door 067: a toy train and one siding. Cars are numbered by their place in the finished train, 1 is the engine.
## `line` is waiting (front first), `siding` is a stack (last in, first out), `train` is being built. No drawing here.

const START := [4, 2, 1, 3, 6, 5]
const HOLDS := 3
const DONE := [1, 2, 3, 4, 5, 6]

var line := START.duplicate()
var siding := []
var train := []
var _history := []

func can_pull() -> bool:
	return not line.is_empty() and siding.size() < HOLDS

func can_push() -> bool:
	return not siding.is_empty()

func pull() -> void:
	if can_pull():
		_keep()
		siding.append(line.pop_front())

func push() -> void:
	if can_push():
		_keep()
		train.append(siding.pop_back())

func can_undo() -> bool:
	return not _history.is_empty()

func undo() -> void:
	if can_undo():
		var last: Array = _history.pop_back()
		line = last[0]
		siding = last[1]
		train = last[2]

func again() -> void:
	line = START.duplicate()
	siding = []
	train = []
	_history = []

func finish() -> void:
	line = []
	siding = []
	train = DONE.duplicate()

func solved() -> bool:
	return train == DONE

func _keep() -> void:
	_history.append([line.duplicate(), siding.duplicate(), train.duplicate()])
