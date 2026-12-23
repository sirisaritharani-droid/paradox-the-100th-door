class_name CameraRoute
extends RefCounted
## Door 020, the security hall: a turn-based route across a grid of floor plates, past cameras.
## Every step (or wait) is one "click" of the floor, and every camera turns one notch on each click. A camera sees the plates in its
## cone, and a console (or the low desk) blocks the view behind it. If a camera sees the player after a click, the player goes
## back to the start plate and the cameras go back to where they began. Nothing here draws. The layout is in data/security_hall.json.

const DIRS := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]    ## the four notches: south, east, north, west

var columns := 7
var rows := 5
var start := Vector2i(0, 2)
var goal := Vector2i(6, 2)
var consoles: Array[Vector2i] = []
var desk := Vector2i(-9, -9)       ## the low desk: she went under it, a grown-up cannot
var cameras: Array = []            ## { cell: Vector2i, start: int, range: int }
var footprints: Array[Vector2i] = []
var pos := Vector2i(0, 2)
var clicks := 0

func _init() -> void:
	var d := LevelManager.read_json("res://data/security_hall.json")
	columns = int(d.columns)
	rows = int(d.rows)
	start = _cell(d.start)
	goal = _cell(d.goal)
	desk = _cell(d.desk)
	for c in d.consoles:
		consoles.append(_cell(c))
	for c in d.cameras:
		cameras.append({"cell": _cell(c.cell), "start": int(c.start), "range": int(c.range)})
	for c in d.footprints:
		footprints.append(_cell(c))
	reset()

static func _cell(a: Array) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))

func reset() -> void:
	pos = start
	clicks = 0

func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < columns and c.y < rows

func blocks_view(c: Vector2i) -> bool:
	return c == desk or consoles.has(c)

func notch(camera: int, at_clicks: int) -> int:
	return (int(cameras[camera].start) + at_clicks) % 4

## Can a camera, in this notch, see this cell? (cone, then line of sight)
func sees(camera: int, at_clicks: int, c: Vector2i) -> bool:
	var cam: Dictionary = cameras[camera]
	var face: Vector2i = DIRS[notch(camera, at_clicks)]
	var v: Vector2i = c - cam.cell
	var ahead := v.x * face.x + v.y * face.y
	if ahead < 1 or ahead > int(cam.range):
		return false
	var side := absi(v.x * face.y - v.y * face.x)
	if side > (ahead + 1) / 2:
		return false
	var n := maxi(absi(v.x), absi(v.y))
	for i in range(1, n):
		var p: Vector2i = cam.cell + Vector2i(floori((2.0 * v.x * i + n) / (2.0 * n)), floori((2.0 * v.y * i + n) / (2.0 * n)))
		if blocks_view(p):
			return false
	return true

func seen_at(at_clicks: int, c: Vector2i) -> bool:
	for i in cameras.size():
		if sees(i, at_clicks, c):
			return true
	return false

## Every plate that is watched at that click.
func watched(at_clicks: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in columns:
		for y in rows:
			if seen_at(at_clicks, Vector2i(x, y)):
				out.append(Vector2i(x, y))
	return out

func can_step(to: Vector2i, from: Vector2i = Vector2i(-99, -99)) -> bool:
	if from == Vector2i(-99, -99):
		from = pos
	return inside(to) and not blocks_view(to) and (to - from).abs() in [Vector2i(1, 0), Vector2i(0, 1)]

## Steps onto a neighbouring plate. Returns "" if that is not allowed, "seen" if a camera caught the player (back to the start),
## "goal" on the last plate, otherwise "ok".
func step(to: Vector2i) -> String:
	if not can_step(to):
		return ""
	return _click(to)

## Stays where it is for one click.
func wait() -> String:
	return _click(pos)

func _click(to: Vector2i) -> String:
	clicks += 1
	if seen_at(clicks, to):
		reset()
		return "seen"
	pos = to
	return "goal" if pos == goal else "ok"

func solved() -> bool:
	return pos == goal

## The fewest clicks from the start, by a search over (plate, click mod 4). Pass allow_desk to see her way (through the desk),
## or allow_wait = false to see how far the player gets without ever waiting. -1 when there is no way.
func par(allow_desk := false, allow_wait := true) -> int:
	return solution(allow_desk, allow_wait).size() - 1

## The plate after each click of a shortest way, starting with the start plate. A repeated plate is a wait. Empty if there is none.
func solution(allow_desk := false, allow_wait := true) -> Array[Vector2i]:
	var seen := {}
	var came := {}
	var queue: Array = [[start, 0]]
	seen[[start, 0]] = true
	while not queue.is_empty():
		var s: Array = queue.pop_front()
		var p: Vector2i = s[0]
		var k: int = s[1]
		if p == goal:
			var out: Array[Vector2i] = []
			var key = s
			while key != null:
				out.push_front(key[0])
				key = came.get(key)
			return out
		var options: Array[Vector2i] = []
		if allow_wait:
			options.append(p)
		for d in DIRS:
			options.append(p + d)
		for to in options:
			if to != p and not (inside(to) and (allow_desk and to == desk or not blocks_view(to))):
				continue
			if seen_at(k + 1, to):
				continue
			var nxt := [to, (k + 1) % 4]
			if seen.has(nxt):
				continue
			seen[nxt] = true
			came[nxt] = s
			queue.append(nxt)
	return []
