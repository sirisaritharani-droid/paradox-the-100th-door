class_name TwoWalls
extends RefCounted
## Door 038: spot what differs between the drawing and its stone copy. No drawing here; the pictures are in data/two_walls.json.

var common: Array = []
var differences: Array = []
var found: Array = []        ## indexes of the differences found so far

func _init() -> void:
	var data: Dictionary = LevelManager.read_json("res://data/two_walls.json")
	common = data.common
	differences = data.differences

func at(i: int) -> Vector2:
	return Vector2(differences[i].at[0], differences[i].at[1])

## A tap on either picture. The difference it found, or -1: the thing there is the same, or already found.
func tap(point: Vector2) -> int:
	for i in differences.size():
		if not i in found and point.distance_to(at(i)) <= float(differences[i].radius):
			found.append(i)
			return i
	return -1

func solved() -> bool:
	return found.size() == differences.size()
