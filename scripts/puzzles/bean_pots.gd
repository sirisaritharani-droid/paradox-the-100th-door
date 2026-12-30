class_name BeanPots
extends RefCounted
## Door 063: four pots on crates of different heights. A seed grows one, two or three steps.
## The vine tops must climb one step at a time towards the shelf. No drawing here.

const STEP := 0.32            ## metres in one step
const POT := 0.25             ## height of a pot
const BASES := [0, 1, 0, 2]   ## steps of crate under each pot, the one nearest the shelf last
const ANSWER := [1, 1, 3, 2]

## `planted` is the seed in each pot, 0 for an empty one.
static func solved(planted: Array) -> bool:
	for i in BASES.size():
		if planted[i] == 0 or BASES[i] + planted[i] != i + 1:
			return false
	return true
