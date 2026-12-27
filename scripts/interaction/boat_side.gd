class_name BoatSide
extends Readable
## Door 025: the side of the boat, once it has come to rest in the basin.

func prompt_text() -> String:
	return prompt if GameState.has_flag(BoatRun.ARRIVED) else ""
