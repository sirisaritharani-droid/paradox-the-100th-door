class_name CipherCard
extends Interactable
## The card on the table. Before it is read it opens the decoding view. After, it shows what it says.

func prompt_text() -> String:
	return "Read the card" if GameState.has_flag(PartyRoom.SOLVED) else "Look at the card"

func use(_player: Player) -> void:
	if GameState.has_flag(PartyRoom.SOLVED):
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_card")
		Journal.add("evidence_card")
	else:
		EventBus.open_cipher.emit(get_parent())
