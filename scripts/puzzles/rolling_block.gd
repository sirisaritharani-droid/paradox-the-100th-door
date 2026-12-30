class_name RollingBlock
extends RefCounted
## Rules for Door 058, with no drawing code. A block two squares long is tipped end over end across a floor with gaps,
## until it stands in the hole. A state is (x, y, how it lies); x and y are its first square. Data in data/rolling_block.json.

enum { STANDING, ACROSS, ALONG }       ## ACROSS covers (x+1, y) too, ALONG covers (x, y+1) too
const DIRS := ["up", "down", "left", "right"]

var floor_at := {}            ## Vector2i -> true, the hole included
var width := 0
var height := 0
var start := Vector3i.ZERO
var hole := Vector2i.ZERO
var state := Vector3i.ZERO

func _init() -> void:
	var rows: Array = LevelManager.read_json("res://data/rolling_block.json").rows
	height = rows.size()
	width = String(rows[0]).length()
	for y in height:
		for x in width:
			var c: String = String(rows[y])[x]
			if c != ".":
				floor_at[Vector2i(x, y)] = true
			if c == "S":
				start = Vector3i(x, y, STANDING)
			if c == "O":
				hole = Vector2i(x, y)
	state = start

static func covers(s: Vector3i) -> Array:
	var a := Vector2i(s.x, s.y)
	if s.z == ACROSS:
		return [a, a + Vector2i(1, 0)]
	if s.z == ALONG:
		return [a, a + Vector2i(0, 1)]
	return [a]

## Where a tip would put it.
static func tipped(s: Vector3i, dir: String) -> Vector3i:
	match s.z:
		STANDING:
			return {"right": Vector3i(s.x + 1, s.y, ACROSS), "left": Vector3i(s.x - 2, s.y, ACROSS),
				"down": Vector3i(s.x, s.y + 1, ALONG), "up": Vector3i(s.x, s.y - 2, ALONG)}[dir]
		ACROSS:
			return {"right": Vector3i(s.x + 2, s.y, STANDING), "left": Vector3i(s.x - 1, s.y, STANDING),
				"down": Vector3i(s.x, s.y + 1, ACROSS), "up": Vector3i(s.x, s.y - 1, ACROSS)}[dir]
	return {"down": Vector3i(s.x, s.y + 2, STANDING), "up": Vector3i(s.x, s.y - 1, STANDING),
		"right": Vector3i(s.x + 1, s.y, ALONG), "left": Vector3i(s.x - 1, s.y, ALONG)}[dir]

## Whether all of it would be over floor.
func holds(s: Vector3i) -> bool:
	for c in covers(s):
		if not floor_at.has(c):
			return false
	return true

func solved() -> bool:
	return state == Vector3i(hole.x, hole.y, STANDING)

## Tips the block. Off the floor, it goes back to the start and this returns false.
func tip(dir: String) -> bool:
	if solved():
		return false
	var next := tipped(state, dir)
	if not holds(next):
		state = start
		return false
	state = next
	return true

func reset() -> void:
	state = start

func finish() -> void:
	state = Vector3i(hole.x, hole.y, STANDING)

## The fewest tips from the start, as a list of directions.
func solution() -> Array:
	var seen := {start: []}
	var queue: Array = [start]
	var goal := Vector3i(hole.x, hole.y, STANDING)
	while not queue.is_empty():
		var s: Vector3i = queue.pop_front()
		if s == goal:
			return seen[s]
		for dir in DIRS:
			var next := tipped(s, dir)
			if holds(next) and not seen.has(next):
				seen[next] = seen[s] + [dir]
				queue.append(next)
	return []
