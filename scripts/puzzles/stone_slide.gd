class_name StoneSlide
extends RefCounted
## Rules for the stone tray of Door 023, with no drawing code. A stone slides one cell at a time into empty space.
## The first stone is the sun-stone: it is free once it stands over the gap in the bottom edge. Layout in data/stone_slide.json.

const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var width := 4
var height := 5
var goal := Vector2i(1, 3)
var blocks: Array = []     ## each {x, y, w, h}
var moves := 0

func _init() -> void:
	var data := LevelManager.read_json("res://data/stone_slide.json")
	width = int(data.width)
	height = int(data.height)
	goal = Vector2i(int(data.goal[0]), int(data.goal[1]))
	for b in data.blocks:
		blocks.append({"x": int(b.x), "y": int(b.y), "w": int(b.w), "h": int(b.h)})

func solved() -> bool:
	return blocks[0].x == goal.x and blocks[0].y == goal.y

## The stone on a cell, or -1.
func block_at(c: Vector2i) -> int:
	for i in blocks.size():
		var b: Dictionary = blocks[i]
		if c.x >= b.x and c.x < b.x + b.w and c.y >= b.y and c.y < b.y + b.h:
			return i
	return -1

func can_move(i: int, dir: Vector2i) -> bool:
	var b: Dictionary = blocks[i]
	var x: int = b.x + dir.x
	var y: int = b.y + dir.y
	if x < 0 or y < 0 or x + b.w > width or y + b.h > height:
		return false
	for dx in b.w:
		for dy in b.h:
			var other := block_at(Vector2i(x + dx, y + dy))
			if other != -1 and other != i:
				return false
	return true

func move(i: int, dir: Vector2i) -> bool:
	if solved() or not can_move(i, dir):
		return false
	blocks[i].x += dir.x
	blocks[i].y += dir.y
	moves += 1
	return true

## The direction that slides stone i one step onto cell c, or zero if it cannot.
func step_to(i: int, c: Vector2i) -> Vector2i:
	var b: Dictionary = blocks[i]
	if block_at(c) == -1:
		for d in DIRS:
			if Rect2i(b.x + d.x, b.y + d.y, b.w, b.h).has_point(c) and can_move(i, d):
				return d
	return Vector2i.ZERO

## The shortest list of [stone, direction] from how the tray stands now (breadth-first search). Empty if already free.
func solution() -> Array:
	var keep := blocks.duplicate(true)
	var queue: Array = [[keep, []]]
	var seen := {_key(): true}
	var out: Array = []
	var head := 0
	while head < queue.size():
		var node: Array = queue[head]
		head += 1
		blocks = node[0]
		if solved():
			out = node[1]
			break
		for i in blocks.size():
			for d in DIRS:
				if not can_move(i, d):
					continue
				blocks[i].x += d.x
				blocks[i].y += d.y
				var k := _key()
				if not seen.has(k):
					seen[k] = true
					queue.append([blocks.duplicate(true), node[1] + [[i, d]]])
				blocks[i].x -= d.x
				blocks[i].y -= d.y
	blocks = keep
	return out

## The fewest moves.
func par() -> int:
	return solution().size()

## Stones of the same shape are alike, so swapping two of them is the same tray.
func _key() -> String:
	var parts: Array = []
	for i in range(1, blocks.size()):
		var b: Dictionary = blocks[i]
		parts.append("%d%d%d%d" % [b.w, b.h, b.x, b.y])
	parts.sort()
	return "%d%d|%s" % [blocks[0].x, blocks[0].y, "".join(parts)]
