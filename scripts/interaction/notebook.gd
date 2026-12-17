class_name Notebook
extends Interactable
## The notebook on the table. Using it opens the list of places, with the notes beside it.

func use(_player: Player) -> void:
	EventBus.open_hiding.emit(get_parent())
