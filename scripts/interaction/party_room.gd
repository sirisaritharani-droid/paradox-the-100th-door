class_name PartyRoom
extends Node3D
## The party room in Door 009. It holds the card's state. Things the player has looked at are flags, so they are saved.
## When the card is read, the candles light, the song starts where it stopped, and Door 010 opens.
## Child it moves: Flames (hidden until the card is read).

signal changed

const SOLVED := "card_decoded"
const OPEN := "door_010_open"
var puzzle := CipherPuzzle.new()
@onready var flames: Node3D = $Flames

func _ready() -> void:
	flames.visible = solved()
	if solved():
		for s in CipherPuzzle.symbols():
			puzzle.guesses[s] = s
	EventBus.flag_set.connect(_on_flag)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

func seen(source: String) -> bool:
	return GameState.has_flag("cipher_" + source)

func see(source: String) -> void:
	if not seen(source):
		GameState.set_flag("cipher_" + source)
		changed.emit()

func assign(symbol: String, letter: String) -> void:
	if solved():
		return
	puzzle.assign(symbol, letter)
	Audio.sfx("scribble", -8.0)
	changed.emit()
	if puzzle.solved():
		GameState.set_flag(SOLVED)

func clear(symbol: String) -> void:
	puzzle.clear(symbol)
	changed.emit()

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	flames.visible = true
	Audio.at("candle_light", flames.global_position, 0.0)
	Audio.at("party_song", flames.global_position, -2.0)
	var t := create_tween()
	t.tween_interval(4.0)
	t.tween_callback(func(): GameState.set_flag(OPEN))
	changed.emit()
