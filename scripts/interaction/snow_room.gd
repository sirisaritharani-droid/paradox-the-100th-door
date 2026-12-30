class_name SnowRoom
extends PuzzleRoom
## Door 087: her snowflake, yours, and the folded paper. Children: Notch0-5 (RoomTaps, each with a Cut),
## Hers and Yours (each with Hole0-5), Undo, Again.

const SOLVED := "snow_matched"

func solved_flag() -> String:
	return SOLVED

func make(data: Array) -> PuzzleState:
	return SnowCuts.new(data)

func dress() -> void:
	var cuts: SnowCuts = puzzle
	var hers := cuts.hers()
	for i in SnowCuts.PLACES:
		(get_node("Hers/Hole%d" % i) as Node3D).visible = i in hers
		(get_node("Yours/Hole%d" % i) as Node3D).visible = i in cuts.now
		(get_node("Notch%d/Cut" % i) as Node3D).visible = i in cuts.now

func tap_prompt(what: String) -> String:
	return "Mend it" if int(what.right(1)) in puzzle.now else "Snip here"

func tap(what: String) -> void:
	var i := int(what.right(1))
	Audio.sfx("paper" if i in puzzle.now else "snip", -6.0)
	puzzle.apply(i)
