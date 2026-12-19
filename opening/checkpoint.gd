extends RefCounted

const VERSION := 1
const DEFAULT_PATH := "user://hollowmere.json"
const REPLAY_SETTING := "crucible/starter_replay"

static func replaying() -> bool:
	return bool(ProjectSettings.get_setting(REPLAY_SETTING, false))

static func playthrough_path(path: String) -> String:
	return path + ".starter" if replaying() else path

static func load_state(path: String = DEFAULT_PATH) -> Dictionary:
	return load_document(path, VERSION, _opening_state)

static func save_state(state: Dictionary, path: String = DEFAULT_PATH) -> bool:
	return save_document(state, path, VERSION, _opening_state)

static func load_document(path: String, version: int, validate: Callable) -> Dictionary:
	var primary := _read(path, version, validate)
	return _read(path + ".bak", version, validate) if primary.is_empty() else primary

static func save_document(state: Dictionary, path: String, version: int, validate: Callable) -> bool:
	var candidate: Dictionary = validate.call(state)
	if candidate.is_empty():
		return false
	var temporary := "%s.%d.%d.tmp" % [path, OS.get_process_id(), Time.get_ticks_usec()]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version": version, "state": candidate}))
	file.flush()
	var status := file.get_error()
	file.close()
	if status == OK and _read(temporary, version, validate).is_empty():
		status = ERR_FILE_CORRUPT
	if status == OK and not _read(path, version, validate).is_empty():
		status = DirAccess.copy_absolute(path, path + ".bak")
	if status == OK:
		status = DirAccess.rename_absolute(temporary, path)
	if status != OK:
		DirAccess.remove_absolute(temporary)
	return status == OK

static func _read(path: String, version: int, validate: Callable) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	var parsed: Variant = json.data
	if not parsed is Dictionary or parsed.get("version") != version:
		return {}
	var state: Variant = parsed.get("state")
	return validate.call(state) if state is Dictionary else {}

static func _opening_state(state: Dictionary) -> Dictionary:
	for key in ["stage", "route", "decision", "active"]:
		var value: Variant = state.get(key)
		if not (value is int or value is float) or value != int(value):
			return {}
	var stage := int(state["stage"])
	var route := int(state["route"])
	var decision := int(state["decision"])
	var active := int(state["active"])
	if stage < 0 or stage > 5 or route not in [0, 1, 2] or decision not in [0, 1, 2]:
		return {}
	if (stage >= 3) != (route > 0) or (stage >= 4) != (decision > 0):
		return {}
	if active not in [0, 1] or (active == 1 and decision != 1):
		return {}
	if state.has("starter_complete") and not state["starter_complete"] is bool:
		return {}
	return state

