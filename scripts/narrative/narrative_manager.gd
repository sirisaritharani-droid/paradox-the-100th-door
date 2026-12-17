extends Node
## Plays voice lines in order and sends matching subtitles. Lines live in data/voice_lines.json.

var lines: Dictionary = {}
var _queue: Array = []
var _busy := false
var _player := AudioStreamPlayer.new()
var _run := 0     ## goes up on clear(), so a line from an old scene cannot carry on

func _ready() -> void:
	lines = LevelManager.read_json("res://data/voice_lines.json")
	_player.bus = "Voice"
	add_child(_player)

func say(id: String) -> void:
	_queue.append(id)
	if not _busy:
		_next()

## A short unspoken thought from the player character.
func think(text: String) -> void:
	EventBus.subtitle.emit("", text, 2.0 + text.length() * 0.045)

func clear() -> void:
	_queue.clear()
	_run += 1
	_busy = false
	_player.stop()

func _next() -> void:
	if _queue.is_empty():
		_busy = false
		return
	_busy = true
	var run := _run
	var line: Dictionary = lines[_queue[0]]
	_player.stream = load("res://assets/audio/voice/%s.ogg" % _queue.pop_front())
	_player.play()
	var total := _player.stream.get_length()
	for part in split_sentences(line.text):
		var seconds: float = maxf(total * part.length() / float(line.text.length()), 0.9)
		EventBus.subtitle.emit(line.speaker, part, seconds + 0.25)
		await get_tree().create_timer(seconds, false).timeout
		if run != _run:
			return
	await get_tree().create_timer(0.5, false).timeout
	if run == _run:
		_next()

## Joins short sentences so each subtitle is a comfortable length to read.
static func split_sentences(text: String) -> Array[String]:
	var out: Array[String] = []
	var current := ""
	for sentence in text.replace(". ", ".|").split("|"):
		if current != "" and current.length() + sentence.length() > 62:
			out.append(current)
			current = sentence
		else:
			current = sentence if current == "" else current + " " + sentence
	out.append(current)
	return out
