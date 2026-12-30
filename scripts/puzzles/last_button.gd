class_name LastButton
extends RefCounted
## Door 076: ten buttons. Take one, two or three in turn. Whoever takes the last one loses.
## She plays perfectly, except once in the first game.

const START := 10
const MOST := 3

var left := START
var your_turn := true
var game := 0
var _slipped := false
var _hers_was_last := false

func can_take(n: int) -> bool:
	return your_turn and n >= 1 and n <= MOST and n <= left

func take(n: int) -> void:
	if can_take(n):
		left -= n
		your_turn = false

## Her move. Returns how many she took.
func reply() -> int:
	if your_turn or left == 0:
		return 0
	var n := (left - 1) % (MOST + 1)
	if n == 0:
		n = 1
	elif game == 0 and not _slipped and n != 1:
		n = 1              # the one mistake
		_slipped = true
	left -= n
	_hers_was_last = left == 0
	your_turn = true
	return n

## She was left with no choice but the last one.
func won() -> bool:
	return left == 0 and _hers_was_last

func again() -> void:
	if left < START:
		game += 1
	left = START
	your_turn = true
	_hers_was_last = false
