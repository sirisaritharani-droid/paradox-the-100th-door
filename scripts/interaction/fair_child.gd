class_name FairChild
extends Readable
## Door 029: the small stone figure. It can be looked at once it has been found.

func prompt_text() -> String:
	return prompt if GameState.has_flag(FairSquare.FOUND) else ""
