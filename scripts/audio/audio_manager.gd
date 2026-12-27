extends Node
## One place to play sounds. sfx() is heard everywhere, at() comes from a point in the world.

const STINGS := ["sting", "flicker_thump"]     ## the sounds made to startle

var _loops: Dictionary = {}

## With Calm scares on, a sound made to startle is swapped for a soft one.
func calmed(id: String) -> String:
	return "soft_sigh" if Settings.values.calm_scares and id in STINGS else id

func sfx(id: String, volume_db := 0.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://assets/audio/sfx/%s.ogg" % calmed(id))
	p.bus = "SFX"
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func at(id: String, where: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = load("res://assets/audio/sfx/%s.ogg" % id)
	p.bus = "SFX"
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.unit_size = 5.0
	p.finished.connect(p.queue_free)
	add_child(p)
	p.global_position = where
	p.play()

func ambience(id: String, volume_db := -8.0, fade := 2.0) -> void:
	if _loops.has(id):
		return
	var p := AudioStreamPlayer.new()
	var stream: AudioStreamOggVorbis = load("res://assets/audio/ambient/%s.ogg" % id)
	stream.loop = true
	p.stream = stream
	p.bus = "Ambience"
	p.volume_db = -60.0
	add_child(p)
	p.play()
	create_tween().tween_property(p, "volume_db", volume_db, fade)
	_loops[id] = p

func stop_ambience(id: String, fade := 1.0) -> void:
	if not _loops.has(id):
		return
	var p: AudioStreamPlayer = _loops[id]
	_loops.erase(id)
	var t := create_tween()
	t.tween_property(p, "volume_db", -60.0, fade)
	t.tween_callback(p.queue_free)

func stop_all() -> void:
	for id in _loops.keys():
		stop_ambience(id)
