class_name ChalkLine
extends RefCounted
## Door 027: the chalk line across the gallery floor, in the room's x and z. No drawing here.

const PATH := "res://data/gallery.json"

var points: Array[Vector2] = []

func _init() -> void:
	for p in JSON.parse_string(FileAccess.get_file_as_string(PATH)).line:
		points.append(Vector2(p[0], p[1]))

func length() -> float:
	var total := 0.0
	for i in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	return total

## How far a point is from the nearest part of the line.
func distance(p: Vector2) -> float:
	var best := INF
	for i in points.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, points[i], points[i + 1])))
	return best

## The glow of the chalk for someone this far off it: faint on it, bright when lost.
func brightness(off: float) -> float:
	return 0.55 + clampf((off - 0.8) * 1.1, 0.0, 3.0)
