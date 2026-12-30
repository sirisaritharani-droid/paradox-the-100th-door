class_name SkyMix
extends RefCounted
## Door 072: pour scoops of blue, white and green into one jar until it is the colour of the painted sky.
## The sky is three blue to one white. No drawing here.

const PAINTS := [Color(0.10, 0.22, 0.75), Color(0.92, 0.93, 0.95), Color(0.15, 0.55, 0.30)]   ## blue, white, green
const HOLDS := 8

var scoops := [0, 0, 0]

func total() -> int:
	return scoops[0] + scoops[1] + scoops[2]

func can_pour() -> bool:
	return total() < HOLDS

func pour(paint: int) -> void:
	if can_pour():
		scoops[paint] += 1

func empty() -> void:
	scoops = [0, 0, 0]

func colour() -> Color:
	return of(scoops)

static func of(counts: Array) -> Color:
	var sum := Color(0, 0, 0)
	var n := 0
	for i in 3:
		sum += PAINTS[i] * float(counts[i])
		n += counts[i]
	sum /= maxf(n, 1)
	sum.a = 1.0
	return sum

static func sky() -> Color:
	return of([3, 1, 0])

func matches() -> bool:
	return scoops[1] > 0 and scoops[2] == 0 and scoops[0] == 3 * scoops[1]
