class_name PairsPuzzle
extends RefCounted
## Door 012: memory pairs. Twelve cards face down, six pictures, each on two cards.
## Turn one, then another. A pair stays up. Two that do not match stay up until the next card is turned, then go back.
## There is no limit and no penalty. The layout lives in data/pairs.json. Nothing here draws.

const DATA := "res://data/pairs.json"
static var _data := {}

var matched: Array[bool] = []
var up: Array[int] = []          ## turned but not yet matched: zero, one or two cards
var turns := 0

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json(DATA)
	return _data

static func layout() -> Array:
	return data().layout

static func count() -> int:
	return layout().size()

static func picture(i: int) -> String:
	return layout()[i]

static func columns() -> int:
	return int(data().columns)

static func rows() -> int:
	return int(data().rows)

func _init() -> void:
	matched.resize(count())
	matched.fill(false)

func is_face_up(i: int) -> bool:
	return matched[i] or i in up

## Two cards that did not match are still showing.
func miss_showing() -> bool:
	return up.size() == 2

## Turns the two cards that did not match back down. Returns them.
func hide_miss() -> Array[int]:
	var back: Array[int] = []
	if miss_showing():
		back = up.duplicate()
		up.clear()
	return back

## Turn card i. Returns "" if it cannot be turned, else "first", "pair" or "miss".
## A miss that is still showing is turned back first.
func flip(i: int) -> String:
	if i < 0 or i >= count() or is_face_up(i):
		return ""
	hide_miss()
	up.append(i)
	if up.size() == 1:
		return "first"
	turns += 1
	if picture(up[0]) == picture(up[1]):
		matched[up[0]] = true
		matched[up[1]] = true
		up.clear()
		return "pair"
	return "miss"

func pairs_found() -> int:
	return matched.count(true) / 2

func solved() -> bool:
	return not matched.has(false)

## The other card with the same picture.
static func partner(i: int) -> int:
	for j in count():
		if j != i and picture(j) == picture(i):
			return j
	return -1
