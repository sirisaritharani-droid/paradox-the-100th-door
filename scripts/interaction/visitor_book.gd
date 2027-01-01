class_name VisitorBook
extends Interactable
## Door 011: the visitor book on the reception desk. Signing it writes her name, in her letters, by itself.
## After that it reads as evidence. Child it shows: Letters (hidden until signed).

const SIGNED := "visitor_signed"
@onready var letters: Node3D = $Letters

func _ready() -> void:
	letters.visible = GameState.has_flag(SIGNED)

func prompt_text() -> String:
	return "Read the visitor book" if GameState.has_flag(SIGNED) else "Sign the visitor book"

func use(_player: Player) -> void:
	if not GameState.has_flag(SIGNED):
		GameState.set_flag(SIGNED)
		Audio.at("scribble", global_position, -2.0)
		letters.visible = true
		Narrative.think("The pen moves before you do. It does not write your name. In her letters, it writes MARA.")
		return
	Audio.sfx("paper")
	EventBus.open_document.emit("evidence_visitor")
	Journal.add("evidence_visitor")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	return {"say": "Sign the visitor book.", "at": self} if goal == "flag:" + SIGNED else {}
