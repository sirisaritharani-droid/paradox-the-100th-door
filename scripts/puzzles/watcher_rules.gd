class_name WatcherRules
extends RefCounted
## Rules for the watchers of Door 024, with no drawing code. A figure out of view turns its head a little at a time
## toward the player; a figure in view never moves. When every head has turned all the way, they all go back.

const TURN_SECONDS := 3.0      ## unseen, from facing across the hall to facing the player

var turned: Array = []         ## 0 (facing across the hall) to 1 (facing the player), one for each figure
var caught := 0                ## how many times they have all turned

func _init(count := 8) -> void:
	turned.resize(count)
	turned.fill(0.0)

## One moment passes. `seen` says which figures are in view. true if every head had turned, and they have gone back.
func step(delta: float, seen: Array) -> bool:
	for i in turned.size():
		if not seen[i]:
			turned[i] = minf(turned[i] + delta / TURN_SECONDS, 1.0)
	if turned.min() < 1.0:
		return false
	turned.fill(0.0)
	caught += 1
	return true

## Is a point on the screen? tan_h and tan_v are the tangents of half the view's width and height.
static func in_view(camera: Transform3D, point: Vector3, tan_h: float, tan_v: float) -> bool:
	var p := camera.affine_inverse() * point
	return p.z < 0.0 and absf(p.x) <= -p.z * tan_h and absf(p.y) <= -p.z * tan_v
