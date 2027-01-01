class_name SecurityCore
extends Node3D
## Door 020, part 2: the round room. Three taps, in order: the visitor badge is refused, the hand scanner says yes, the printer
## prints the experiment record. The record is opened for the player and has to be closed again, so the World 1 reveal cannot be
## missed. Then the wall of monitors comes on, the lights go down, and the end of World 1 follows. The node stands at the world origin.
## Children it uses: Screen (Label3D), Paper (the sheet in the printer), Feeds (Feed0..), HandGlow, CoreLight, CoreLamp, Printer, Scanner.

const BADGE := "badge_refused"
const SCANNED := "hand_scanned"
const READ := "record_read"
const DONE := "world1_complete"
const NEXT := "door_021_open"
const RECORD := "evidence_record"
const SHEET := "evidence_sheet"
const SHEET_FROM := 6          ## this much evidence (the record counts) and a second sheet prints beside the record

var _player: Player
var _world: Node
var _busy := false
var _paper_home := Vector3.ZERO
var _on: StandardMaterial3D
var _off: StandardMaterial3D
@onready var screen: Label3D = $Screen
@onready var paper: Node3D = $Paper
@onready var feeds: Node3D = $Feeds
@onready var hand_glow: MeshInstance3D = $HandGlow
@onready var core_light: OmniLight3D = $CoreLight
@onready var core_lamp: OmniLight3D = $CoreLamp
@onready var printer_at: Node3D = $Printer

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_world = owner
	_paper_home = paper.position
	_off = _screen_material(Color(0.02, 0.03, 0.03), 0.0)
	_on = _screen_material(Color(0.5, 0.54, 0.52), 1.6)
	for f in feeds.get_children():
		f.material_override = _off
	hand_glow.material_override = _screen_material(Color(0.5, 0.9, 1.0), 0.0)
	paper.visible = GameState.has_flag(SCANNED) and GameState.has_flag(READ)
	if GameState.has_flag(SCANNED):
		_glow_hand(1.2)
	if GameState.has_flag(DONE):
		_lights_down(true)
		_feeds_on(false)
		screen.text = "SUBJECT 001"

func _screen_material(c: Color, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = glow > 0.0
	m.emission = c
	m.emission_energy_multiplier = glow
	return m

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout

func _glow_hand(energy: float) -> void:
	hand_glow.material_override.emission_enabled = true
	hand_glow.material_override.emission_energy_multiplier = energy

func station_used(kind: String) -> void:
	if _busy:
		return
	match kind:
		"badge": _badge()
		"hand": _hand()
		"printer": _printer()

func _badge() -> void:
	if not Inventory.has("visitor_badge"):
		Narrative.think("The reader wants a card. The visitor's badge from the reception desk would fit.")
		return
	Audio.at("badge_deny", $Reader.global_position, 0.0)
	screen.text = "VISITOR.\nNO ACCESS BEYOND RECEPTION."
	Narrative.think("VISITOR. NO ACCESS BEYOND RECEPTION.")
	GameState.set_flag(BADGE)

func _hand() -> void:
	_busy = true
	screen.text = "SCANNING..."
	Audio.at("hand_scan", $Scanner.global_position, 0.0)
	_glow_hand(2.4)
	await _wait(2.3)
	screen.text = "ACCESS LEVEL 5.\nIDENTITY CONFIRMED."
	Narrative.think("ACCESS LEVEL 5. IDENTITY CONFIRMED. No name.")
	GameState.set_flag(SCANNED)
	Narrative.say("eva_scanner")
	_glow_hand(1.2)
	_busy = false

func _printer() -> void:
	if GameState.has_flag(READ):
		EventBus.open_document.emit(RECORD)
		return
	_busy = true
	screen.text = "PRINTING..."
	Audio.at("printer", printer_at.global_position, 0.0)
	paper.visible = true
	paper.position = _paper_home + Vector3(-0.14, 0, 0)
	create_tween().tween_property(paper, "position", _paper_home, 2.6)
	await _wait(3.1)
	await _open_and_wait(RECORD)
	if Journal.evidence_count() >= SHEET_FROM:
		Journal.catalog[SHEET].text = sheet_text()
		await _open_and_wait(SHEET)
	screen.text = "SUBJECT 001"
	GameState.set_flag(READ)
	await _finale()

## Opens a document and waits for it to be closed.
func _open_and_wait(clue: String) -> void:
	EventBus.open_document.emit(clue)
	Journal.add(clue)
	for i in 4:
		await get_tree().process_frame
	while GameState.ui_open:
		await get_tree().process_frame
	await _wait(0.4)

## The second sheet: each piece of evidence the player has, beside the line of the record it matches.
static func sheet_text() -> String:
	var lines: Dictionary = LevelManager.read_json("res://data/record_matches.json").get("lines", {})
	# grouped by the line of the record, so the sheet stays short enough to read
	var groups := {}
	for id in Journal.found:
		var c: Dictionary = Journal.catalog[id]
		if id == RECORD or not c.get("evidence", false) or int(c.get("world", 1)) != 1:
			continue
		groups.get_or_add(lines.get(id, "NO MATCH ON RECORD"), []).append(c.title)
	var out := "YOUR EVIDENCE, BESIDE THE RECORD"
	for line in groups:
		out += "\n%s  matches:\n  %s" % [line, "\n  ".join(groups[line])]
	return out

func _finale() -> void:
	Narrative.say("eva_twice")
	await _wait(3.5)
	Audio.at("monitors_on", feeds.global_position + Vector3(2.0, 1.5, 0), 0.0)
	await _feeds_on(true)
	_lights_down(false)
	await _wait(7.0)
	GameState.set_flag(DONE)
	GameState.set_flag(NEXT)
	SaveManager.save_game(_player)
	await _wait(1.0)
	_busy = false
	if _world:
		_world.finished.emit()

func _feeds_on(animated: bool) -> void:
	for f in feeds.get_children():
		if f.name == "Feed100":
			continue
		f.material_override = _on
		if animated:
			await _wait(0.1)

func _lights_down(instant: bool) -> void:
	var hall := get_tree().get_first_node_in_group("security_hall") as SecurityHall
	if instant:
		core_light.light_energy = 0.12
		core_lamp.light_energy = 0.3
		if hall:
			hall.dim = 0.05
		return
	var t := create_tween().set_parallel()
	t.tween_property(core_light, "light_energy", 0.12, 5.0)
	t.tween_property(core_lamp, "light_energy", 0.3, 5.0)
	if hall:
		t.tween_property(hall, "dim", 0.05, 5.0)

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	var kind: String = {"flag:" + BADGE: "badge", "flag:" + SCANNED: "hand", "flag:" + READ: "printer"}.get(goal, "")
	if kind == "":
		return {}
	if _busy:
		return {"say": "Wait a moment."}
	var say: String = {"badge": "Try your badge on the reader.", "hand": "Put your hand on the scanner.", "printer": "Take what the printer prints."}[kind]
	return {"say": say, "at": StepHelp.find(self, func(n): return n is CoreStation and n.kind == kind)}
