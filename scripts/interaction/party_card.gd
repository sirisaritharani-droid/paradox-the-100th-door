class_name PartyCard
extends Interactable
## The card on the table. It stays shut until the three presents are found; after that it reads as evidence.

func prompt_text() -> String:
	return "Read the card" if GameState.has_flag(PartyRoom.SOLVED) else "Look at the card"

func use(_player: Player) -> void:
	if GameState.has_flag(PartyRoom.SOLVED):
		Audio.sfx("paper")
		EventBus.open_document.emit("evidence_card")
		Journal.add("evidence_card")
	else:
		Audio.sfx("paper", -4.0)
		Narrative.think("On the front, in crayon: THEY ARE HIDING. FIND ALL THREE. Then a very large 7. It will not open yet.")
