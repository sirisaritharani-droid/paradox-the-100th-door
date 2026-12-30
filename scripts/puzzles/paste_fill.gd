class_name PasteFill
extends RefCounted
## Rules for Door 052, with no drawing code. Copies of two small pieces are pasted into a gap, turned any way, at most
## four of each. Done when every square is covered. Data in data/paste_fill.json.

var width := 6
var height := 4
var each := 4
var shapes := {}             ## kind -> squares round its own middle
var picked := "straight"
var turns := {}              ## kind -> quarter turns, 0 to 3
var pasted: Array = []       ## {"kind": String, "cells": Array of Vector2i}

func _init() -> void:
	var data: Dictionary = LevelManager.read_json("res://data/paste_fill.json")
	width = int(data.width)
	height = int(data.height)
	each = int(data.each)
	for kind in data.pieces:
		shapes[kind] = data.pieces[kind].map(func(p): return Vector2i(int(p[0]), int(p[1])))
		turns[kind] = 0

## The squares of the sample as it is turned now.
func shape(kind: String) -> Array:
	return shapes[kind].map(func(p: Vector2i):
		for i in turns[kind]:
			p = Vector2i(-p.y, p.x)
		return p)

func left(kind: String) -> int:
	return each - pasted.filter(func(p): return p.kind == kind).size()

## Which pasted piece covers the square, or -1.
func at(cell: Vector2i) -> int:
	for i in pasted.size():
		if cell in pasted[i].cells:
			return i
	return -1

func inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height

func pick(kind: String) -> void:
	picked = kind

func turn() -> void:
	turns[picked] = (turns[picked] + 1) % 4

func paste(cell: Vector2i) -> bool:
	var cells: Array = shape(picked).map(func(p): return cell + p)
	if left(picked) <= 0 or not cells.all(func(c): return inside(c) and at(c) < 0):
		return false
	pasted.append({"kind": picked, "cells": cells})
	return true

func delete(cell: Vector2i) -> bool:
	var i := at(cell)
	if i < 0:
		return false
	pasted.remove_at(i)
	return true

func reset() -> void:
	pasted = []
	picked = "straight"
	for kind in turns:
		turns[kind] = 0

func solved() -> bool:
	var filled := 0
	for p in pasted:
		filled += p.cells.size()
	return filled == width * height

## The pastes that finish it from an empty gap: [kind, turns, square] each. Empty if there is no way.
func solution() -> Array:
	var trial := PasteFill.new()
	var taps: Array = []
	return taps if trial._search(taps) else []

func _search(taps: Array) -> bool:
	var hole := Vector2i(-1, -1)
	for y in height:
		for x in width:
			if hole.x < 0 and at(Vector2i(x, y)) < 0:
				hole = Vector2i(x, y)
	if hole.x < 0:
		return true
	for kind in shapes:
		for t in 4:
			turns[kind] = t
			for part in shape(kind):
				picked = kind
				turns[kind] = t
				var cell: Vector2i = hole - part
				if inside(cell) and paste(cell):
					taps.append([kind, t, cell])
					if _search(taps):
						return true
					taps.pop_back()
					pasted.pop_back()
				turns[kind] = t
	return false

func finish() -> void:
	reset()
	for tap in solution():
		picked = tap[0]
		turns[tap[0]] = tap[1]
		paste(tap[2])
