class_name HandPrint
extends Interactable
## Door 016: a handprint in the wet concrete. "large" is the father's: kneel and lay a hand in it. "small" is hers.
## "patch" is the square of much newer concrete beside the large print, with the writing under it.

@export var which := "large"

func room() -> ConcreteRoom:
	return get_parent() as ConcreteRoom

func prompt_text() -> String:
	match which:
		"large":
			return "Look at the handprints" if room().matched() else "Kneel and lay your hand in the large print"
		"small":
			return "Look at the small print"
		_:
			return "Look at the square of newer concrete"

func use(player: Player) -> void:
	match which:
		"large":
			if room().matched():
				Audio.sfx("paper", -6.0, 0.8)
				EventBus.open_document.emit("evidence_handprints")
				Journal.add("evidence_handprints")
			else:
				room().match_hand(player)
		"small":
			Narrative.think("Hers. A smear of yellow crayon is still in the palm.")
		_:
			Narrative.think("A square of concrete, much newer than the floor around it, smoothed by hand. Someone came back to cover something.")
