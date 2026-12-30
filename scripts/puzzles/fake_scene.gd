class_name FakeScene
extends RefCounted
## Rules for Door 050, with no drawing code. Each round shows four scenes and one could not happen. Tapping it goes on to
## the next round; tapping another shuffles the screens and the round starts again. Data in data/fake_scenes.json.

var rounds: Array = []
var turn := 0              ## rounds done
var order: Array = []      ## which scene of this round is on each screen

func _init() -> void:
	rounds = LevelManager.read_json("res://data/fake_scenes.json").rounds
	_deal()

func _deal() -> void:
	if solved():
		return
	var before := order.duplicate()
	order = range(rounds[turn].scenes.size())
	while true:
		order.shuffle()
		if order != before:
			break

func solved() -> bool:
	return turn >= rounds.size()

func scene_on(screen: int) -> String:
	return rounds[mini(turn, rounds.size() - 1)].scenes[order[screen]]

## The screen showing the false one.
func fake_screen() -> int:
	for screen in order.size():
		if scene_on(screen) == rounds[turn].fake:
			return screen
	return -1

func tap(screen: int) -> bool:
	if solved():
		return false
	var right := screen == fake_screen()
	if right:
		turn += 1
	_deal()
	return right

## Start the round again, with the screens moved.
func reset() -> void:
	_deal()

func finish() -> void:
	turn = rounds.size()
