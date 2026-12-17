class_name CipherPuzzle
extends RefCounted
## Door 009: a message in Mara's alphabet. The key on the back of the card is only partly there.
## The rest comes from three things in the room whose words are obvious, and from reading the message itself.
## Symbols are named by the letter they stand for. The player never sees that name, only the shape.

static var _data := {}

static func data() -> Dictionary:
	if _data.is_empty():
		_data = LevelManager.read_json("res://data/cipher.json")
	return _data

static func message() -> String:
	return data().message

## The message split into words.
static func words() -> Array:
	return message().split(" ")

## Letters of the message, each once, in the order they first appear.
static func symbols() -> Array:
	var out := []
	for ch in message():
		if ch != " " and ch not in out:
			out.append(ch)
	return out

## Letters the card's key already gives.
static func known() -> Array:
	return data().known

static func sources() -> Dictionary:
	return data().sources

## How often a symbol appears in the message. The most common one is a hint in itself.
static func count(symbol: String) -> int:
	return message().count(symbol)

## symbol -> the letter the player has put under it.
var guesses := {}

func _init() -> void:
	for k in known():
		guesses[k] = k

func is_known(symbol: String) -> bool:
	return symbol in known()

## Put a letter under a symbol. A letter can stand for only one symbol, so it moves if it was used already.
func assign(symbol: String, letter: String) -> void:
	if is_known(symbol) or symbol not in symbols():
		return
	for s in guesses.keys():
		if guesses[s] == letter and not is_known(s):
			guesses.erase(s)
	guesses[symbol] = letter

func clear(symbol: String) -> void:
	if not is_known(symbol):
		guesses.erase(symbol)

## The message as the player has it so far, with _ where nothing is guessed.
func reading() -> String:
	var out := ""
	for ch in message():
		out += ch if ch == " " else guesses.get(ch, "_")
	return out

func solved() -> bool:
	return reading() == message()
