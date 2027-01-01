class_name HeightRoom
extends TimeRoom
## Door 066: taller. A door frame with height marks, looked at then and now.
## Children: Core, Frame, Past (with MarksThen), Present (with MarksNow).

const SOLVED := "marks_seen"
const CLUE := "evidence_marks"

var seen := {}      ## true ("then") or false ("now") once the marks have been looked at

func prompt_for(what: String) -> String:
	if what == "marks":
		return "Now look in the other time" if seen.has(past) and seen.size() < 2 and not GameState.has_flag(SOLVED) else "Look at the marks"
	return super(what)

func press(what: String) -> void:
	if what != "marks":
		super(what)
		return
	seen[past] = true
	Audio.sfx("pencil_tick", -6.0)
	if seen.size() == 2 and not GameState.has_flag(SOLVED):
		GameState.set_flag(SOLVED)
		Journal.add(CLUE)
		EventBus.open_document.emit(CLUE)
	elif GameState.has_flag(SOLVED):
		EventBus.open_document.emit(CLUE)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if seen.has(past):
		return _cross()
	return _tap("marks", "Look at the marks.")
