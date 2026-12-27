class_name Scatter
extends MultiMeshInstance3D
## Many copies of one mesh. Their places are kept here, not in the MultiMesh: the scene builders run headless, where a
## MultiMesh forgets what it is given.

@export var places: Array[Transform3D] = []

func _ready() -> void:
	multimesh.instance_count = places.size()
	for i in places.size():
		multimesh.set_instance_transform(i, places[i])
