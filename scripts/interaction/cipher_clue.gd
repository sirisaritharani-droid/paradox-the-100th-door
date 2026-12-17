class_name CipherClue
extends Interactable
## Something in the party room that says a word in Mara's letters. Looking at it copies the word into the card's view.

@export var source := ""

func use(_player: Player) -> void:
	var room := get_parent() as PartyRoom
	Audio.sfx("paper", -4.0)
	room.see(source)
	Narrative.think(CipherPuzzle.sources()[source].look)
