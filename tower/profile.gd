extends RefCounted

const Checkpoint = preload("res://opening/checkpoint.gd")
const Kits = preload("res://tower/loadouts.gd")
const Trials = preload("res://tower/encounters.gd")
const VERSION := 1
const DEFAULT_PATH := "user://tower-trials.json"
const NOTE_LIMIT := 160

static func defaults() -> Dictionary:
	var setups: Array[Dictionary] = []
	for member in range(4):
		setups.append(Kits.default_config(member))
	return {"setups": setups, "cleared": [], "next": 0, "note": ""}

static func load_profile(path: String) -> Dictionary:
	var data := Checkpoint.load_document(path, VERSION, _validate)
	return defaults() if data.is_empty() else data

static func save_profile(path: String, data: Dictionary) -> bool:
	return Checkpoint.save_document(data, path, VERSION, _validate)

static func clear_trial(data: Dictionary, index: int) -> void:
	var cleared: Array = data["cleared"]
	if not cleared.has(index):
		cleared.append(index)
		cleared.sort()
	data["next"] = index
	for candidate in range(Trials.WAVES.size()):
		if not cleared.has(candidate):
			data["next"] = candidate
			break

static func _validate(data: Dictionary) -> Dictionary:
	var raw_setups: Variant = data.get("setups")
	var raw_cleared: Variant = data.get("cleared")
	if not raw_setups is Array or not raw_cleared is Array:
		return {}
	var state := defaults()
	for member in range(4):
		if member < raw_setups.size():
			state["setups"][member] = Kits.sanitize(member, raw_setups[member])
	var limit := Trials.WAVES.size()
	for value: Variant in raw_cleared:
		if (value is int or value is float) and float(value) >= 0.0 and float(value) < limit and value == int(value):
			if not state["cleared"].has(int(value)):
				state["cleared"].append(int(value))
	state["cleared"].sort()
	var next_trial: Variant = data.get("next")
	if (next_trial is int or next_trial is float) and float(next_trial) >= 0.0 and float(next_trial) < limit and next_trial == int(next_trial):
		state["next"] = int(next_trial)
	var text: Variant = data.get("note")
	if text is String:
		state["note"] = text.substr(0, NOTE_LIMIT)
	return state

