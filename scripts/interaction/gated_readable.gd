class_name GatedReadable
extends Readable
## A World 3 document that is only there once something has happened: its owner hides it and its body until then.

func prompt_text() -> String:
	return prompt if visible else ""

func use(player: Player) -> void:
	if visible:
		super(player)
