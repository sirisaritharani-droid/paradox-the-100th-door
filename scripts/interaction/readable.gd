class_name Readable
extends Interactable
## Opens a document and files it in the journal.

@export var clue := ""

func use(_player: Player) -> void:
	Audio.sfx("paper")
	EventBus.open_document.emit(clue)
	Journal.add(clue)
