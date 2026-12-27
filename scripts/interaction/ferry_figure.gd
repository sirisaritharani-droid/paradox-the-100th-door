class_name FerryFigure
extends Interactable
## Door 028: the rabbit, the fox or the lettuce.

@export var index := 0

func room() -> FerryRoom:
	return get_parent() as FerryRoom

func prompt_text() -> String:
	var r := room()
	if r.busy or r.puzzle.solved():
		return ""
	var who: String = r.puzzle.names[index]
	if r.puzzle.aboard == index:
		return "Put the %s ashore" % who
	if r.puzzle.aboard == -1 and r.puzzle.banks[index] == r.puzzle.boat:
		return "Put the %s on the boat" % who
	return ""

func use(_player: Player) -> void:
	room().tap(index)
