class_name PartyRoom
extends Node3D
## The party room in Door 009. Three presents are hidden low around it; each holds a slip of her writing.
## When the third is found the card can be read, the candles light, the song starts where it stopped, and Door 010 opens.
## Child it moves: Flames (hidden until the third present is found).

const SOLVED := "card_decoded"
const OPEN := "door_010_open"
@onready var flames: Node3D = $Flames

func _ready() -> void:
	flames.visible = solved()
	EventBus.flag_set.connect(_on_flag)

func solved() -> bool:
	return GameState.has_flag(SOLVED)

## Called by a HiddenPresent. The flag is what is kept; the thought tells the player how many are left.
func find_present(id: String) -> void:
	if PresentHunt.is_found(id):
		return
	GameState.set_flag(PresentHunt.flag_for(id))
	Audio.sfx("pickup")
	if PresentHunt.solved():
		Narrative.think("Inside, a slip in crayon: \"%s\". That is all three. They go together: %s." % [PresentHunt.slip(id), PresentHunt.message()])
		GameState.set_flag(SOLVED)
	else:
		Narrative.think("Inside, a slip in crayon: \"%s\". %d more." % [PresentHunt.slip(id), PresentHunt.left()])

func _on_flag(f: String) -> void:
	if f != SOLVED:
		return
	flames.visible = true
	Audio.at("candle_light", flames.global_position, 0.0)
	Audio.at("party_song", flames.global_position, -2.0)
	var t := create_tween()
	t.tween_interval(4.0)
	t.tween_callback(func(): GameState.set_flag(OPEN))

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal == "flag:" + OPEN:
		return {"say": "Wait a moment."}
	if goal != "flag:" + SOLVED:
		return {}
	var present := StepHelp.find(self, func(n): return n is HiddenPresent and not n.is_queued_for_deletion() and not PresentHunt.is_found(n.id))
	return {"say": "Open this present.", "at": present} if present else {}
