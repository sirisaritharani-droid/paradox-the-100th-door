class_name ScreenPicture
extends Readable
## Door 041: the picture on the screen. It cannot be looked at until the computer is on.

func prompt_text() -> String:
	return prompt if GameState.has_flag(SwitchRoom.ON) else ""

func use(player: Player) -> void:
	if GameState.has_flag(SwitchRoom.ON):
		super(player)
