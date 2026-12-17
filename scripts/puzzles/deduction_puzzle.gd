class_name DeductionPuzzle
extends RefCounted
## Door 008: six hiding places and five notes about where she was today. Each note rules places out.
## The answer is worked out from the notes, not written down, so a new riddle only needs new data.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/hiding.json")
	return _data

static func places() -> Array:
	return data().places.keys()

static func place_name(id: String) -> String:
	return data().places[id].name

static func statements() -> Array:
	return data().statements

## Places that every note in `notes` allows (all five by default).
static func candidates(notes := []) -> Array:
	if notes.is_empty():
		notes = statements().map(func(s): return s.id)
	var out := []
	for id in places():
		var ok := true
		for s in statements():
			if s.id in notes:
				for attr in s.keep:
					if data().places[id][attr] != s.keep[attr]:
						ok = false
		if ok:
			out.append(id)
	return out

static func answer() -> String:
	var c := candidates()
	return c[0] if c.size() == 1 else ""

## Place a note rules out, for the notebook's hints: all the places it excludes.
static func rules_out(note_id: String) -> Array:
	var out := []
	for s in statements():
		if s.id == note_id:
			for id in places():
				for attr in s.keep:
					if data().places[id][attr] != s.keep[attr] and id not in out:
						out.append(id)
	return out

## What the player has marked: place -> 0 nothing, 1 crossed off.
var crossed := {}
var guesses := 0

func toggle(id: String) -> void:
	crossed[id] = not crossed.get(id, false)

func guess(id: String) -> bool:
	guesses += 1
	return id == answer()
