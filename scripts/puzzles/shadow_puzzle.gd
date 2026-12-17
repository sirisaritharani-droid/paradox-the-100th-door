class_name ShadowPuzzle
extends RefCounted
## Rules for the shadow rabbit in Door 006, with no drawing code, so it can be tested on its own.
## A lamp stands on one of a few marks on the floor. Three cut-outs hang between the lamp and the wall.
## Each shadow lands where the line from the lamp through the cut-out meets the wall, so a cut-out near the lamp
## throws a big shadow that moves a lot when the lamp moves. The rabbit appears at exactly one lamp spot
## with every cut-out turned the right way. The shapes live in data/shadow_rabbit.json.
##
## Wall coordinates: u is along the wall (right is +), v is height. Depth is the distance in front of the wall.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/shadow_rabbit.json"))
	return _data

var lamp := Vector2i(0, 0)                  ## index along the wall, index of the distance
var rolls: Array = [0, 0, 0]                ## turns of each cut-out, in steps
var moves := 0

func _init() -> void:
	reset()

func reset() -> void:
	var s: Dictionary = data()["start"]
	lamp = Vector2i(int(s["lamp"][0]), int(s["lamp"][1]))
	rolls = (s["rolls"] as Array).map(func(r): return int(r))
	moves = 0

func set_solution() -> void:
	var s: Dictionary = data()["solution"]
	lamp = Vector2i(int(s["lamp"][0]), int(s["lamp"][1]))
	rolls = (s["rolls"] as Array).map(func(r): return int(r))

static func piece_count() -> int:
	return data()["pieces"].size()

static func piece_name(i: int) -> String:
	return data()["pieces"][i]["name"]

static func steps() -> int:
	return int(data()["roll_steps"])

static func lamp_spots() -> Vector2i:
	return Vector2i(data()["lamp_u"].size(), data()["lamp_d"].size())

## Lamp position: x = along the wall, y = height, z = distance from the wall.
static func lamp_at(spot: Vector2i) -> Vector3:
	return Vector3(data()["lamp_u"][spot.x], data()["lamp_height"], data()["lamp_d"][spot.y])

static func solution_lamp() -> Vector2i:
	return Vector2i(int(data()["solution"]["lamp"][0]), int(data()["solution"]["lamp"][1]))

## How much a shadow is magnified: the nearer the cut-out is to the lamp, the bigger it is.
static func magnify(piece: int, lamp_distance: float) -> float:
	return lamp_distance / (lamp_distance - float(data()["pieces"][piece]["depth"]))

static func target_center(piece: int) -> Vector2:
	var c: Array = data()["pieces"][piece]["center"]
	return Vector2(c[0], c[1])

## Where the cut-out hangs, so that its shadow lands on the target when the lamp is on the right spot.
static func piece_center(piece: int) -> Vector2:
	var l := lamp_at(solution_lamp())
	var k := magnify(piece, l.z)
	var lamp_uv := Vector2(l.x, l.y)
	return lamp_uv + (target_center(piece) - lamp_uv) / k

static func piece_depth(piece: int) -> float:
	return float(data()["pieces"][piece]["depth"])

## The cut-out's outline as it is made: the shadow shape shrunk by the magnification at the right lamp spot.
static func piece_outline(piece: int) -> PackedVector2Array:
	var k := magnify(piece, lamp_at(solution_lamp()).z)
	var out := PackedVector2Array()
	for p in data()["pieces"][piece]["points"]:
		out.append(Vector2(p[0], p[1]) / k)
	return out

func shadow_center(piece: int) -> Vector2:
	var l := lamp_at(lamp)
	var lamp_uv := Vector2(l.x, l.y)
	return lamp_uv + (piece_center(piece) - lamp_uv) * magnify(piece, l.z)

func position_error(piece: int) -> float:
	return shadow_center(piece).distance_to(target_center(piece))

## Turns still needed, from 0 (right) to half a circle.
func roll_error(piece: int) -> int:
	var r: int = int(rolls[piece]) % steps()
	return mini(r, steps() - r)

func piece_ok(piece: int) -> bool:
	return roll_error(piece) == 0 and position_error(piece) <= float(data()["position_tolerance"])

func solved() -> bool:
	for i in piece_count():
		if not piece_ok(i):
			return false
	return true

## 0 to 100. Only a solved rabbit reads 100.
func match_percent() -> int:
	if solved():
		return 100
	var total := 0.0
	for i in piece_count():
		var turn := 1.0 - float(roll_error(i)) / (steps() / 2.0)
		var place := maxf(0.0, 1.0 - position_error(i) / 0.6)
		total += 0.5 * turn + 0.5 * place
	return mini(99, int(100.0 * total / piece_count()))

func turn(piece: int, direction := 1) -> void:
	rolls[piece] = posmod(int(rolls[piece]) + direction, steps())
	moves += 1

## Put the lamp on a spot. False if there is no such spot or it is already there.
func move_lamp(spot: Vector2i) -> bool:
	var n := lamp_spots()
	if spot.x < 0 or spot.y < 0 or spot.x >= n.x or spot.y >= n.y or spot == lamp:
		return false
	lamp = spot
	moves += 1
	return true

## The shadow of a cut-out as it falls on the wall now, for views that draw it.
func shadow_polygon(piece: int) -> PackedVector2Array:
	var k := magnify(piece, lamp_at(lamp).z) / magnify(piece, lamp_at(solution_lamp()).z)    # the points are the shadow at the right spot
	var angle := TAU * float(rolls[piece]) / steps()
	var c := shadow_center(piece)
	var out := PackedVector2Array()
	for p in data()["pieces"][piece]["points"]:
		out.append(Vector2(p[0], p[1]).rotated(angle) * k + c)
	return out
