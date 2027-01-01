class_name SkyRoom
extends TimeRoom
## Door 072: mixing blue. Match the sky painted then. Flat, unlit colour, so two that match look the same.
## Children: Core, Past (Jar0-2, Empty, Sky, Mine, Liquid), Present (FadedSky).

const SOLVED := "sky_mixed"

var mix := SkyMix.new()
var _paint := StandardMaterial3D.new()

func _ready() -> void:
	if GameState.has_flag(SOLVED):
		mix.scoops = [3, 1, 0]
	var sky := StandardMaterial3D.new()
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.albedo_color = SkyMix.sky()
	(get_node("Past/Sky") as MeshInstance3D).material_override = sky
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	super()
	_dress()

func _dress() -> void:
	_paint.albedo_color = mix.colour()
	var full := mix.total() > 0
	var mine: MeshInstance3D = get_node("Past/Mine")
	var liquid: MeshInstance3D = get_node("Past/Liquid")
	for part in [mine, liquid]:
		part.visible = full
		part.material_override = _paint
	liquid.scale.y = maxf(mix.total(), 1) / float(SkyMix.HOLDS)

func prompt_for(what: String) -> String:
	var done := GameState.has_flag(SOLVED)
	if what.begins_with("jar"):
		if done:
			return ""
		return "Pour a scoop of " + ["blue", "white", "green"][int(what.right(1))] if mix.can_pour() else "The jar is full"
	if what == "empty":
		return "" if done or mix.total() == 0 else "Empty the jar"
	return super(what)

func press(what: String) -> void:
	var said := prompt_for(what)
	if said == "" or said == "The jar is full":
		return
	if what == "core":
		super(what)
		return
	if what == "empty":
		mix.empty()
		Audio.sfx("jar_empty", -8.0)
	else:
		mix.pour(int(what.right(1)))
		Audio.sfx("scoop_pour", -8.0)
	_dress()
	if mix.matches():
		GameState.set_flag(SOLVED)
		Narrative.say("eva_072")

# --- Show me the next step (StepHelp) ---
func help_step(goal: String) -> Dictionary:
	if goal != "flag:" + SOLVED:
		return {}
	var key := "sky%s" % [mix.scoops]
	for k in [1, 2]:
		if mix.scoops[0] <= 3 * k and mix.scoops[1] <= k and mix.scoops[2] == 0:
			if mix.scoops[0] < 3 * k:
				return _tap("jar0", "Pour a scoop of blue.", key)
			if mix.scoops[1] < k:
				return _tap("jar1", "Pour a scoop of white.", key)
	return _tap("empty", "Empty the jar.", key)
