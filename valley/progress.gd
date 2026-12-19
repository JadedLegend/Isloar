extends RefCounted

const Checkpoint = preload("res://opening/checkpoint.gd")
const Life = preload("res://valley/companion_life.gd")
const RECRUIT_LEVEL := 3
const DEFAULT_PATH := "user://hollowmere-valley.json"
const SURVEY_SECONDS := 90
const VERSION := 1
const NAMES := ["Traveler", "Mara", "Ivo"]

static func new_state(mara: bool, reedbank_route: int) -> Dictionary:
	return {
		"mara": mara, "ivo": false, "reedbank_route": clampi(reedbank_route, 0, 2),
		"leader": 0, "survey": 0, "route": 0, "pin": false, "finished": false,
		"stop": 0, "xp": [0, 0, 0], "fieldcraft": [0, 0, 0], "stewardship": [0, 0, 0],
		"standing": [[0, 0], [0, 0], [0, 0]],
		"assignment": 0, "ends": 0, "report": "", "assignment_outlet": 0,
		"lives": Life.defaults(),
	}

static func load_state(path: String, mara: bool, reedbank_route: int, reedbank_leader: int = 0, starter_complete: bool = false) -> Dictionary:
	var loaded := Checkpoint.load_document(path, VERSION, _validate)
	if not loaded.is_empty():
		return loaded
	var state := new_state(mara, reedbank_route)
	state["leader"] = 1 if mara and reedbank_leader == 1 else 0
	if starter_complete:
		state["xp"][0] = 10
	return state

static func save_state(path: String, state: Dictionary) -> bool:
	return Checkpoint.save_document(state, path, VERSION, _validate)

static func members(state: Dictionary) -> Array[int]:
	var available: Array[int] = [0]
	if bool(state["mara"]):
		available.append(1)
	if bool(state["ivo"]):
		available.append(2)
	if int(state["assignment"]) > 0:
		available.erase(int(state["assignment"]))
	return available

static func survey(state: Dictionary, outlet: int) -> bool:
	if outlet not in [1, 2]:
		return false
	var bit := 1 << (outlet - 1)
	var explored := int(state["survey"])
	if (explored & bit) != 0:
		if int(state["route"]) in [1, 2] and int(state["route"]) != outlet and not bool(state["pin"]):
			state["pin"] = true
			_earn(state, int(state["leader"]), "stewardship", 5)
			return true
		return false
	state["survey"] = explored | bit
	_earn(state, int(state["leader"]), "fieldcraft", 10)
	return true

static func route_water(state: Dictionary, route: int) -> bool:
	if int(state["survey"]) != 3 or int(state["route"]) != 0 or route not in [1, 2]:
		return false
	state["route"] = route
	var leader := int(state["leader"])
	_earn(state, leader, "stewardship", 15)
	state["standing"][leader][route - 1] += 2
	return true

static func repair(state: Dictionary) -> bool:
	if not bool(state["pin"]) or int(state["route"]) not in [1, 2]:
		return false
	state["pin"] = false
	state["route"] = 3
	var leader := int(state["leader"])
	_earn(state, leader, "stewardship", 15)
	for outlet in range(2):
		state["standing"][leader][outlet] += 1
	return true

static func level(state: Dictionary, member: int = 0) -> int:
	return 1 + int(floorf(float(state["xp"][member]) / 20.0))

static func can_invite_ivo(state: Dictionary) -> bool:
	return level(state) >= RECRUIT_LEVEL and (int(state["survey"]) & 2) != 0 and not bool(state["ivo"])

static func invite_ivo(state: Dictionary) -> bool:
	if not can_invite_ivo(state):
		return false
	state["ivo"] = true
	return true

static func cycle_leader(state: Dictionary) -> void:
	var available := members(state)
	var current := available.find(int(state["leader"]))
	state["leader"] = available[(current + 1) % available.size()]

static func send_survey(state: Dictionary, member: int, now: int, outlet: int = 0) -> bool:
	if member not in [1, 2] or member == int(state["leader"]) or not members(state).has(member):
		return false
	if int(state["survey"]) != 3 or int(state["assignment"]) != 0 or now < 0:
		return false
	state["assignment"] = member
	state["assignment_outlet"] = outlet if outlet in [1, 2] else 0
	state["ends"] = now + SURVEY_SECONDS
	state["report"] = ""
	return true

static func resolve_survey(state: Dictionary, now: int) -> bool:
	var member := int(state["assignment"])
	if member == 0 or now < int(state["ends"]):
		return false
	var first := int(state["assignment_outlet"])
	state["assignment"] = 0
	state["assignment_outlet"] = 0
	state["ends"] = 0
	_earn(state, member, "fieldcraft", 10)
	state["report"] = "%s returned. Both outlet marks still match the survey." % NAMES[member]
	if first in [1, 2]:
		state["report"] = "%s checked the %s first. Both outlet marks still match." % [NAMES[member], "mill" if first == 1 else "grove"]
	return true

static func finish(state: Dictionary) -> bool:
	if int(state["route"]) == 0 or bool(state["finished"]):
		return false
	state["finished"] = true
	_earn(state, int(state["leader"]), "fieldcraft", 10)
	return true

static func _earn(state: Dictionary, member: int, discipline: String, points: int) -> void:
	state["xp"][member] = mini(int(state["xp"][member]) + points, 999999)
	state[discipline][member] = mini(int(state[discipline][member]) + 1, 99999)

static func _validate(raw: Dictionary) -> Dictionary:
	var state := new_state(false, 0)
	for key in state:
		if key not in ["lives", "assignment_outlet"] and not raw.has(key):
			return {}
	for key in ["mara", "ivo", "pin", "finished"]:
		if not raw[key] is bool:
			return {}
		state[key] = raw[key]
	var caps := {"reedbank_route": 2, "leader": 2, "survey": 3, "route": 3, "stop": 6, "assignment": 2, "ends": 9999999999}
	for key: String in caps:
		if not _integer(raw[key], int(caps[key])):
			return {}
		state[key] = int(raw[key])
	for key in ["xp", "fieldcraft", "stewardship"]:
		var series := _series(raw[key], 3)
		if series.is_empty():
			return {}
		state[key] = series
	if not raw["standing"] is Array or raw["standing"].size() != 3:
		return {}
	for member in range(3):
		var pair := _series(raw["standing"][member], 2)
		if pair.is_empty():
			return {}
		state["standing"][member] = pair
	if not raw["report"] is String or raw["report"].length() > 240:
		return {}
	state["report"] = raw["report"]
	state["lives"] = Life.restore(raw.get("lives"))
	var first: Variant = raw.get("assignment_outlet", 0)
	if _integer(first, 2):
		state["assignment_outlet"] = int(first)
	var assignment := int(state["assignment"])
	if not members(state).has(int(state["leader"])):
		return {}
	if assignment > 0 and (int(state["survey"]) != 3 or not bool(state["mara"] if assignment == 1 else state["ivo"])):
		return {}
	if (assignment == 0) != (int(state["ends"]) == 0):
		return {}
	var route := int(state["route"])
	if route != 0 and int(state["survey"]) != 3:
		return {}
	if (bool(state["finished"]) and route == 0) or (bool(state["pin"]) and route not in [1, 2]):
		return {}
	return state

static func _series(value: Variant, size: int) -> Array[int]:
	var numbers: Array[int] = []
	if not value is Array or value.size() != size:
		return numbers
	for item in value:
		if not _integer(item, 999999):
			return []
		numbers.append(int(item))
	return numbers

static func _integer(value: Variant, cap: int) -> bool:
	return (value is int or value is float) and float(value) >= 0.0 and float(value) <= float(cap) and float(value) == floorf(float(value))

