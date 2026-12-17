class_name NetworkPuzzle
extends RefCounted
## Rules for the relay puzzle, with no drawing code, so it can be tested on its own.
## Each tile is a set of open sides: 1 = north, 2 = east, 4 = south, 8 = west.

const STEPS := {1: Vector2i(0, -1), 2: Vector2i(1, 0), 4: Vector2i(0, 1), 8: Vector2i(-1, 0)}
const OPPOSITE := {1: 4, 2: 8, 4: 1, 8: 2}

var width: int
var height: int
var tiles: PackedInt32Array
var answer: PackedInt32Array      ## a known solution, used for tests
var source: Vector2i
var target: Vector2i

func _init(w := 6, h := 5, seed_value := 17) -> void:
	width = w
	height = h
	source = Vector2i(0, h / 2)
	target = Vector2i(w - 1, h / 2)
	_generate(seed_value)

func index(c: Vector2i) -> int:
	return c.y * width + c.x

func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height

func turn(c: Vector2i) -> void:
	var t := tiles[index(c)]
	tiles[index(c)] = ((t << 1) & 15) | (t >> 3)

## Every tile the signal reaches from the source.
func powered() -> Dictionary:
	var seen := {}
	if not tiles[index(source)] & 8:
		return seen
	seen[source] = true
	var todo: Array[Vector2i] = [source]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for side in STEPS:
			var n: Vector2i = c + STEPS[side]
			if tiles[index(c)] & side and inside(n) and not seen.has(n) and tiles[index(n)] & OPPOSITE[side]:
				seen[n] = true
				todo.append(n)
	return seen

func solved() -> bool:
	return powered().has(target) and bool(tiles[index(target)] & 2)

## Grows a random tree over the grid, so a path from source to target always exists, then turns the tiles.
func _generate(seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	tiles = PackedInt32Array()
	tiles.resize(width * height)
	tiles[index(source)] = 8
	tiles[index(target)] = 2
	var seen := {source: true}
	var stack: Array[Vector2i] = [source]
	while not stack.is_empty():
		var c: Vector2i = stack[-1]
		var options: Array = STEPS.keys().filter(func(s): return inside(c + STEPS[s]) and not seen.has(c + STEPS[s]))
		if options.is_empty():
			stack.pop_back()
			continue
		var side: int = options[rng.randi() % options.size()]
		var n: Vector2i = c + STEPS[side]
		tiles[index(c)] |= side
		tiles[index(n)] |= OPPOSITE[side]
		seen[n] = true
		stack.append(n)
	answer = tiles.duplicate()
	while true:
		for y in height:
			for x in width:
				for i in rng.randi() % 4:
					turn(Vector2i(x, y))
		if powered().size() < 3:
			break
