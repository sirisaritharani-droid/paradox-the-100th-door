class_name MirrorWatch
extends RefCounted
## Door 017: how near the reflection stands. It comes one step closer each time the player looks away from the mirror after
## really looking at it, and never more than MAX steps. It never moves while it is being looked at. Nothing here draws.

const MAX := 3
const LOOK := 0.6       ## seconds of looking before it counts
const AWAY := 0.4       ## seconds of looking elsewhere before it steps

var step := 0
var _looked := 0.0
var _away := 0.0
var _armed := false

## Call every frame. True on the frame the reflection steps closer, which is always while it is out of view.
func update(looking: bool, delta: float) -> bool:
	if looking:
		_away = 0.0
		_looked += delta
		if _looked >= LOOK:
			_armed = true
		return false
	_looked = 0.0
	if not _armed:
		return false
	_away += delta
	if _away < AWAY:
		return false
	_armed = false
	_away = 0.0
	if step >= MAX:
		return false
	step += 1
	return true
