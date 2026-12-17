class_name RhythmPuzzle
extends RefCounted
## Door 007: the door knocks a pattern, the player knocks it back. Each round adds one knock.
## No clock in here: taps come in as timestamps in seconds, so tests can feed exact times.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/knock_patterns.json")
	return _data

static func rounds() -> int:
	return data().rounds.size()

## Seconds between one knock and the next, in a round.
static func gaps(round: int) -> Array:
	var out := []
	for g in data().rounds[round]:
		out.append(float(data().quick if g == "q" else data().slow))
	return out

static func knock_count(round: int) -> int:
	return gaps(round).size() + 1

## When each knock of a round sounds, counted from the first.
static func times(round: int) -> Array:
	var out := [0.0]
	for g in gaps(round):
		out.append(out[-1] + g)
	return out

static func idle() -> float:
	return float(data().idle)

## Every gap must be within the tolerance of the real one, and the count must be right.
static func matches(round: int, taps: Array) -> bool:
	var want := gaps(round)
	if taps.size() != want.size() + 1:
		return false
	for i in want.size():
		var gap := float(taps[i + 1]) - float(taps[i])
		if absf(gap - want[i]) > want[i] * float(data().tolerance):
			return false
	return true

var round := 0
var misses := 0

func done() -> bool:
	return round >= rounds()

func submit(taps: Array) -> bool:
	if done():
		return false
	if matches(round, taps):
		round += 1
		return true
	misses += 1
	return false

func reset() -> void:
	round = 0
	misses = 0
