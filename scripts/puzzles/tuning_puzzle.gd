class_name TuningPuzzle
extends RefCounted
## Door 018: a radio dial from 0 to `max_pos` with three hidden stations. The signal is strongest on a station and fades with
## distance. A station is found when the dial comes within `lock` of it, and then the dial snaps onto it. Found stays found.
## Where the stations are lives in data/stations.json. Nothing here draws.

var max_pos := 40
var width := 8.0
var lock := 1
var stations: Array = []
var found: Array = []
var pos := 0

func _init() -> void:
	var d := LevelManager.read_json("res://data/stations.json")
	max_pos = int(d.get("max", 40))
	width = float(d.get("width", 8))
	lock = int(d.get("lock", 1))
	stations = d.get("stations", []).map(func(s): return int(s))
	pos = int(d.get("start", 0))
	found.resize(stations.size())
	found.fill(false)

## 0 to 1: how clear the signal is with the dial at p.
func strength(p: int) -> float:
	var best := 0.0
	for s in stations:
		best = maxf(best, clampf(1.0 - absf(float(p - s)) / width, 0.0, 1.0))
	return best

func current_strength() -> float:
	return strength(pos)

## Turns the dial by `by` places. Returns the index of a station found by this move, or -1.
func move(by: int) -> int:
	pos = clampi(pos + by, 0, max_pos)
	for i in stations.size():
		if not found[i] and absi(pos - stations[i]) <= lock:
			found[i] = true
			pos = stations[i]
			return i
	return -1

func mark_found(i: int) -> void:
	found[i] = true

func found_count() -> int:
	return found.count(true)

func solved() -> bool:
	return found_count() == stations.size()
