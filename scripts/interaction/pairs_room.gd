class_name PairsRoom
extends Node3D
## Door 012: the canteen table with twelve cards she drew. Turn two at a time; a pair stays up.
## When all six pairs are up, the pale wall sinks and Door 013 opens.
## Children it uses: Card_0 to Card_11 (PairsCard), Panel.

signal changed

const SOLVED := "pairs_solved"
const OPEN := "door_013_open"
const TABLE_Y := 0.78         ## the table top, where the cards lie
const DX := 0.32              ## rows step away from the player along +x
const DZ := 0.36              ## columns step along z
const LOOK := 1.1             ## a miss stays showing this long

var puzzle := PairsPuzzle.new()
var cards: Array[PairsCard] = []
var _miss := 0                ## goes up on every miss, so an old timer cannot turn newer cards back
@onready var panel: Node3D = $Panel

## Where card i lies, relative to the room node (the middle of the table).
static func card_pos(i: int) -> Vector3:
	var col := i % PairsPuzzle.columns()
	var row := i / PairsPuzzle.columns()
	return Vector3((row - (PairsPuzzle.rows() - 1) * 0.5) * DX, TABLE_Y, (col - (PairsPuzzle.columns() - 1) * 0.5) * DZ)

func _ready() -> void:
	for i in PairsPuzzle.count():
		cards.append(get_node("Card_%d" % i))
	if solved():
		puzzle.matched.fill(true)
		panel.position.y -= 2.4
	for i in cards.size():
		cards[i].show_face(puzzle.is_face_up(i), false)
	EventBus.flag_set.connect(_on_flag)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func flip(i: int) -> void:
	if solved():
		return
	for j in puzzle.hide_miss():
		cards[j].show_face(false, true)
	var result := puzzle.flip(i)
	if result == "":
		return
	cards[i].show_face(true, true)
	Audio.at("card_flip", cards[i].global_position, -4.0)
	changed.emit()
	match result:
		"pair":
			var t := create_tween()
			t.tween_interval(0.35)
			t.tween_callback(func(): Audio.at("card_match", cards[i].global_position, -6.0))
			if puzzle.solved():
				t.tween_interval(0.6)
				t.tween_callback(func(): GameState.set_flag(SOLVED))
		"miss":
			_miss += 1
			var mine := _miss
			var t := create_tween()
			t.tween_interval(LOOK)
			t.tween_callback(func(): _turn_back(mine))

func _turn_back(which: int) -> void:
	if which != _miss:
		return
	for j in puzzle.hide_miss():
		cards[j].show_face(false, true)
	changed.emit()

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	Narrative.think("All six. On the back of the man's cards there is writing, in crayon.")
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(4.0)
	t.tween_callback(func(): Audio.at("panel_slide", panel.global_position, 0.0))
	t.tween_property(panel, "position:y", panel.position.y - 2.4, 3.2)
	t.tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN and solved():
		return {"say": "Wait a moment. The wall is opening."}
	if goal != "flag:" + SOLVED:
		return {}
	var i := -1
	if puzzle.up.size() == 1:
		i = PairsPuzzle.partner(puzzle.up[0])
	else:
		for j in cards.size():
			if not puzzle.matched[j]:
				i = j
				break
	if i < 0:
		return {}
	if puzzle.up.size() == 2 and i in puzzle.up:
		for j in cards.size():
			if not puzzle.matched[j] and not j in puzzle.up:
				return {"say": "Turn this card over.", "at": cards[j]}
	return {"say": "Turn this card over.", "at": cards[i]}
