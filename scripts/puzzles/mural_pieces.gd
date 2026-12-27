class_name MuralPieces
extends RefCounted
## Door 026: a picture cut into pieces. Each piece has one place on the wall. No drawing here.
## In data/mural.json, "slots" lists the places in the order their pieces stand on the ledge.

const PATH := "res://data/mural.json"

var cols: int
var rows: int
var placed: Array[bool] = []
var _slots: Array = []

func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	cols = int(data.cols)
	rows = int(data.rows)
	_slots = data.slots
	placed.resize(cols * rows)

## The place piece i belongs. Places are numbered row by row from the top left.
func slot_of(piece: int) -> int:
	return int(_slots[piece])

## True if the piece belongs there, and then it stays.
func place(piece: int, slot: int) -> bool:
	if piece < 0 or piece >= placed.size() or placed[piece] or slot_of(piece) != slot:
		return false
	placed[piece] = true
	return true

func solved() -> bool:
	return not placed.has(false)
