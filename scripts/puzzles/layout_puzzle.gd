class_name LayoutPuzzle
extends RefCounted
## Door 010: a dollhouse and the real room it was copied from. Moving a miniature moves its twin in the real room,
## but the real room is the model turned round. The floor plan says where everything stood on the day.
## Cells are Vector2i(column, row). Column 0 is on the left, row 0 is nearest the player. Two pieces are glued down.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/dollhouse.json")
	return _data

static func columns() -> int:
	return int(data().columns)

static func rows() -> int:
	return int(data().rows)

static func pieces() -> Array:
	return data().pieces.keys()

static func piece_name(id: String) -> String:
	return data().pieces[id].name

static func is_locked(id: String) -> bool:
	return data().pieces[id].locked

static func _cell(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))

static func start(id: String) -> Vector2i:
	return _cell(data().pieces[id].start)

## Where the piece stood in the real room on the day.
static func target(id: String) -> Vector2i:
	return _cell(data().pieces[id].target)

## Where a model cell shows in the real room.
static func twin(cell: Vector2i) -> Vector2i:
	return Vector2i(columns() - 1 - cell.x, rows() - 1 - cell.y)

static func inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < columns() and cell.y < rows()

## The floor plan as text, far row first, to compare with the plan clue.
static func plan_text() -> String:
	var lines := []
	for r in range(rows() - 1, -1, -1):
		var line := ""
		for c in columns():
			var here := "."
			for id in pieces():
				if target(id) == Vector2i(c, r):
					here = id[0].to_upper()
			line += "  " + here
		lines.append(line)
	return "\n".join(lines)

## piece -> model cell
var cells := {}
var moves := 0

func _init() -> void:
	for id in LayoutPuzzle.pieces():
		cells[id] = LayoutPuzzle.start(id)

func at(cell: Vector2i) -> String:
	for id in cells:
		if cells[id] == cell:
			return id
	return ""

## Where the twin stands in the real room.
func real_cell(id: String) -> Vector2i:
	return LayoutPuzzle.twin(cells[id])

## false if the piece is glued, or the cell is outside the house or already taken.
func place(id: String, cell: Vector2i) -> bool:
	if LayoutPuzzle.is_locked(id) or not LayoutPuzzle.inside(cell) or at(cell) != "":
		return false
	cells[id] = cell
	moves += 1
	return true

func solved() -> bool:
	for id in cells:
		if real_cell(id) != LayoutPuzzle.target(id):
			return false
	return true

## How many pieces already stand where the plan says. Only the tests and the lamp use this.
func standing() -> int:
	return cells.keys().filter(func(id): return real_cell(id) == LayoutPuzzle.target(id)).size()
