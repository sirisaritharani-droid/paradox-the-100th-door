class_name RollingStone
extends RefCounted
## Door 030: a stone let go at the top left of a board. No drawing here. Cells are (column, row), row 0 at the top.
## "R" and "L" are ramps: the stone rolls down and across to that side. "B" is a bridge: a stone already rolling
## sideways is carried over one empty cell. Anywhere else it falls straight down.

const PATH := "res://data/rolling_stone.json"

var width: int
var height: int
var bowl: int                  ## the column the bowl is under
var fixed := {}                ## cell -> piece carved into the board
var grid := {}                 ## cell -> piece, carved ones too
var tray: Array = []

func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	width = int(data.width)
	height = int(data.height)
	bowl = int(data.bowl)
	tray = data.tray
	for f in data.fixed:
		fixed[Vector2i(int(f[0]), int(f[1]))] = String(f[2])
	grid = fixed.duplicate()

func inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height

func place(cell: Vector2i, piece: String) -> bool:
	if not inside(cell) or grid.has(cell):
		return false
	grid[cell] = piece
	return true

## Lifts a loose piece off the board.
func take(cell: Vector2i) -> bool:
	if fixed.has(cell) or not grid.has(cell):
		return false
	grid.erase(cell)
	return true

## Where the stone goes: {"path": the cells it passes, "used": the cells whose pieces moved it, "home": it lands in the bowl}.
## A stone that meets a side wall stops there.
func run() -> Dictionary:
	var at := Vector2i.ZERO
	var way := 0
	var path: Array[Vector2i] = [at]
	var used: Array[Vector2i] = []
	while true:
		var piece: String = grid.get(at, "")
		if piece == "R" or piece == "L":
			way = 1 if piece == "R" else -1
			used.append(at)
			at += Vector2i(way, 1)
		elif piece == "B" and way != 0 and not grid.has(at + Vector2i(way, 0)) and inside(at + Vector2i(way * 2, 0)):
			used.append(at)
			at += Vector2i(way * 2, 0)
		else:
			at.y += 1
		if at.x < 0 or at.x >= width:
			return {"path": path, "used": used, "home": false}
		path.append(at)
		if at.y >= height:
			break
	return {"path": path, "used": used, "home": at.x == bowl}

func solved() -> bool:
	return run().home
