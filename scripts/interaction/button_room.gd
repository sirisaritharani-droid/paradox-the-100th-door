class_name ButtonRoom
extends TimeRoom
## Door 076: the last button. The game is only on the table then.
## Children: Core, Past (Button0-9, Take1-3, Again, Said).

const SOLVED := "button_won"
const THINKING := 0.9    ## seconds before she moves

var buttons := LastButton.new()
var _wait := 0.0

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		buttons.left = 0
	super()
	_say("Take the last one and you lose.")

func _say(text: String) -> void:
	(get_node("Past/Said") as Label3D).text = "She took the last one. You win." if GameState.has_flag(SOLVED) else text
	for i in 10:
		(get_node("Past/Button%d" % i) as Node3D).visible = i < buttons.left

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("take"):
		var n := int(what.right(1))
		return "Take %d" % n if not done and buttons.can_take(n) else ""
	if what == "again":
		return "" if done or buttons.left == LastButton.START else "Start again"
	return super(what)

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "core":
		super(what)
		return
	Audio.sfx("button_take", -6.0)
	if what == "again":
		EventBus.puzzle_failed.emit()
		buttons.again()
		_wait = 0.0
		_say("Take the last one and you lose.")
		return
	buttons.take(int(what.right(1)))
	if buttons.left == 0:
		_say("You took the last one. Start again.")
	else:
		_wait = THINKING
		_say("Her turn.")

func _process(delta: float) -> void:
	if _wait <= 0.0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	var n := buttons.reply()
	Audio.sfx("button_take", -10.0)
	if buttons.won():
		GameState.set_flag(SOLVED)
	_say("She took %d. Your turn." % n)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "buttons%d%s%d" % [buttons.left, buttons.your_turn, buttons.game]
	if buttons.left == 0:
		return _tap("again", "Start again.", key)
	if not buttons.your_turn:
		return {"say": "Wait for her move.", "frames": 30}
	var n := (buttons.left - 1) % (LastButton.MOST + 1)
	if n == 0 and buttons.game > 0 and buttons.left < LastButton.START:
		return _tap("again", "Start again.", key)
	n = maxi(n, 1)
	return _tap("take%d" % n, "Take %d." % n, key)
