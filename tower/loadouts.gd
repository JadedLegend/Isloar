extends RefCounted

const CONDITIONS: Array[Dictionary] = [
	{"id": "injured", "label": "Ally health"},
	{"id": "poison", "label": "Poisoned ally"},
	{"id": "casting", "label": "Enemy casting"},
	{"id": "nearby", "label": "Enemy in range"},
	{"id": "marked", "label": "Marked target"},
	{"id": "focus", "label": "Focus above threshold"},
]

const GEAR: Array[Array] = [
	[
		{"name": "Standard kit", "description": "A balanced shield and armor set."},
		{"name": "Shelter Buckler", "description": "Shield Wall extends to allies farther away."},
		{"name": "Escort Harness", "description": "Intercept protects an ally from farther away."},
	],
	[
		{"name": "Standard kit", "description": "A dependable field medicine kit."},
		{"name": "Stillwater Satchel", "description": "Cleanse also grants regeneration."},
		{"name": "Field Flask", "description": "Heal reaches farther away."},
	],
	[
		{"name": "Standard kit", "description": "A balanced bow and arrow set."},
		{"name": "Split Fletching", "description": "Pierce travels through a wider line."},
		{"name": "Barbed Line", "description": "Snare leaves a slowing patch."},
	],
	[
		{"name": "Standard kit", "description": "A dependable focus and spell kit."},
		{"name": "Grounding Rod", "description": "Interrupt briefly shields nearby allies."},
		{"name": "Rime Prism", "description": "Frost Field covers a larger area."},
	],
]

static func default_config(member: int) -> Dictionary:
	var rules: Array[Dictionary] = []
	if member == 1:
		rules = [
			{"condition": "injured", "threshold": 61, "slot": 0},
			{"condition": "poison", "threshold": 50, "slot": 2},
		]
	return {"gear": 0, "reserve": 0, "rules": rules}

static func preset(member: int, kind: int) -> Dictionary:
	var config: Dictionary = default_config(member)
	if kind == 1:
		config["reserve"] = 20
		match member:
			0:
				config["rules"] = [{"condition": "injured", "threshold": 55, "slot": 1}, {"condition": "nearby", "threshold": 50, "slot": 0}]
			1:
				config["rules"] = [{"condition": "injured", "threshold": 65, "slot": 0}, {"condition": "poison", "threshold": 50, "slot": 2}]
			2:
				config["rules"] = [{"condition": "marked", "threshold": 50, "slot": 1}, {"condition": "nearby", "threshold": 50, "slot": 2}]
			3:
				config["rules"] = [{"condition": "casting", "threshold": 50, "slot": 1}, {"condition": "nearby", "threshold": 50, "slot": 2}]
	elif kind == 2:
		config["rules"] = []
	return sanitize(member, config)

static func sanitize(member: int, raw: Variant) -> Dictionary:
	var result: Dictionary = default_config(member)
	if typeof(raw) != TYPE_DICTIONARY:
		return result
	var source: Dictionary = raw
	var gear_value: Variant = source.get("gear", 0)
	if _whole(gear_value) and int(gear_value) >= 0 and int(gear_value) < 3:
		result["gear"] = int(gear_value)
	var reserve_value: Variant = source.get("reserve", 0)
	if _whole(reserve_value):
		result["reserve"] = clampi(int(reserve_value), 0, 100)
	var rules_value: Variant = source.get("rules", result["rules"])
	if typeof(rules_value) != TYPE_ARRAY:
		return result
	var clean_rules: Array[Dictionary] = []
	for value: Variant in rules_value:
		if clean_rules.size() >= 4:
			break
		if typeof(value) != TYPE_DICTIONARY:
			continue
		var rule: Dictionary = value
		var condition: Variant = rule.get("condition", "")
		var threshold: Variant = rule.get("threshold", 0)
		var slot: Variant = rule.get("slot", 0)
		if typeof(condition) != TYPE_STRING or not _whole(threshold) or not _whole(slot):
			continue
		if not _has_condition(str(condition)) or int(slot) < 0 or int(slot) > 2:
			continue
		clean_rules.append({"condition": str(condition), "threshold": clampi(int(threshold), 0, 100), "slot": int(slot)})
	result["rules"] = clean_rules
	return result

static func _has_condition(condition: String) -> bool:
	for entry: Dictionary in CONDITIONS:
		if entry["id"] == condition:
			return true
	return false

static func _whole(value: Variant) -> bool:
	if not (value is int or value is float):
		return false
	var number := float(value)
	return absf(number) < 100000000.0 and number == floorf(number)