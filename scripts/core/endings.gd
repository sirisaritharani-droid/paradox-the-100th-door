class_name Endings
extends RefCounted
## The four ways Door 100 can end. Which have been seen is GameState.endings, in the player's own save: a replay keeps them.

const FREEDOM := "Freedom"
const REPETITION := "Repetition"
const TRUTH := "Truth"
const UNKNOWN := "Unknown"
const ALL := [FREEDOM, REPETITION, TRUTH, UNKNOWN]

static var fresh := false     ## an ending has just played: the card leads on to the credits before anything else

## Notes an ending as seen, and as the one the final card names.
static func see(ending: String) -> void:
	GameState.last_ending = ending
	if not ending in GameState.endings:
		GameState.endings.append(ending)

## The endings seen, in a fixed order.
static func seen() -> Array:
	return ALL.filter(func(e): return e in GameState.endings)

## Ending D needs every piece of evidence in all five worlds.
static func all_found() -> bool:
	return Journal.evidence_count() == Journal.evidence_total()
