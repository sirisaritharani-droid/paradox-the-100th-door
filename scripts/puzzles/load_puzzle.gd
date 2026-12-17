class_name LoadPuzzle
extends RefCounted
## Rules for the breaker panel in Door 004, with no drawing code, so it can be tested on its own.
## Every appliance goes on one of three circuits. No circuit may carry more than its limit, and
## some pairs must not share a circuit. The night light is wired to the last circuit and cannot move.

const CIRCUITS := ["A", "B", "C"]
const LIMITS := [10, 8, 4]                 ## amps
const FIXED := {"night_light": 2}          ## appliance -> circuit index, cannot be moved
const DRAWS := {"heater": 8, "kettle": 6, "fridge": 3, "radio": 2, "hall_lamp": 1, "night_light": 1}
const APPLIANCES := ["heater", "kettle", "fridge", "radio", "hall_lamp", "night_light"]
const NAMES := {"heater": "Heater", "kettle": "Kettle", "fridge": "Fridge", "radio": "Radio", "hall_lamp": "Hall lamp", "night_light": "Night light"}
const APART := [["radio", "heater"], ["fridge", "kettle"]]   ## must not share a circuit

var placed: Dictionary = {}                ## appliance -> circuit index, or missing when not placed

func _init() -> void:
	reset()

func reset() -> void:
	placed = FIXED.duplicate()

func place(appliance: String, circuit: int) -> bool:
	if FIXED.has(appliance) or not appliance in APPLIANCES or circuit < 0 or circuit >= CIRCUITS.size():
		return false
	placed[appliance] = circuit
	return true

func remove(appliance: String) -> void:
	if not FIXED.has(appliance):
		placed.erase(appliance)

func load_on(circuit: int, assignment := placed) -> int:
	var total := 0
	for a in assignment:
		if assignment[a] == circuit:
			total += DRAWS[a]
	return total

func overloaded(circuit: int, assignment := placed) -> bool:
	return load_on(circuit, assignment) > LIMITS[circuit]

## Pairs that share a circuit although they must not.
func clashes(assignment := placed) -> Array:
	return APART.filter(func(p): return assignment.has(p[0]) and assignment.has(p[1]) and assignment[p[0]] == assignment[p[1]])

func is_valid(assignment := placed) -> bool:
	if assignment.size() != APPLIANCES.size():
		return false
	for a in FIXED:
		if assignment.get(a, -1) != FIXED[a]:
			return false
	for c in CIRCUITS.size():
		if overloaded(c, assignment):
			return false
	return clashes(assignment).is_empty()

func solved() -> bool:
	return is_valid(placed)

## Every valid assignment, found by trying all of them. Used by tests, and to prove the room has an answer.
func solutions() -> Array[Dictionary]:
	var free: Array = APPLIANCES.filter(func(a): return not FIXED.has(a))
	var out: Array[Dictionary] = []
	var total := int(pow(CIRCUITS.size(), free.size()))
	for n in total:
		var assignment := FIXED.duplicate()
		var rest := n
		for a in free:
			assignment[a] = rest % CIRCUITS.size()
			rest /= CIRCUITS.size()
		if is_valid(assignment):
			out.append(assignment)
	return out
