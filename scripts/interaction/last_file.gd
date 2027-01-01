class_name LastFile
extends Node3D
## Door 059: a huge empty store, and one file left. Tap it and it asks its question; then the way on opens.
## Children: File (a RoomTap), Sheet (a RoomTap, seen once the file has been played), Glow (a light).

const SOLVED := "file_played"
const CLUE := "evidence_delete_log"
const VOICE := "child_remember"
const ASKING := 5.0          ## seconds for the question

var busy := false

func _ready() -> void:
	(get_node("Sheet") as Node3D).visible = GameState.has_flag(SOLVED)

func prompt_for(what: String) -> String:
	if busy:
		return ""
	if what == "sheet":
		return "Read the delete list" if GameState.has_flag(SOLVED) else ""
	return "Play it again" if GameState.has_flag(SOLVED) else "Play it"

func press(what: String) -> void:
	if prompt_for(what) == "":
		return
	if what == "sheet":
		Audio.sfx("paper")
		EventBus.open_document.emit(CLUE)
		Journal.add(CLUE)
		return
	busy = true
	var first := not GameState.has_flag(SOLVED)
	Narrative.say(VOICE)
	var glow: OmniLight3D = get_node("Glow")
	var usual := glow.light_energy
	var t := create_tween()
	t.tween_property(glow, "light_energy", usual * 2.5, 1.2).set_trans(Tween.TRANS_SINE)
	t.tween_interval(ASKING - 2.4)
	t.tween_property(glow, "light_energy", usual, 1.2).set_trans(Tween.TRANS_SINE)
	await t.finished
	busy = false
	if first:
		(get_node("Sheet") as Node3D).visible = true
		GameState.set_flag(SOLVED)
		Audio.at("lift_ride", (get_node("File") as Node3D).global_position, -10.0)
		GameState.set_flag("eva_059_said")
		Narrative.say("eva_059")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	if busy:
		return {"say": "Listen.", "frames": 40}
	return {"say": "Play the file.", "at": StepHelp.find(self, func(n): return "what" in n and n.what != "sheet")}
