extends Node3D

const Combat = preload("res://tower/combat.gd")
const Arena = preload("res://tower/arena.gd")
const HUD = preload("res://tower/hud.gd")
const Controls = preload("res://tower/controls.gd")
const TacticsBook = preload("res://tower/tactics_book.gd")
const Profile = preload("res://tower/profile.gd")
const Trials = preload("res://tower/encounters.gd")

var encounter_on_load := -1
var profile_path := str(ProjectSettings.get_setting("crucible/tower_profile_path", Profile.DEFAULT_PATH))
var profile: Dictionary
var model := Combat.new()
var view: Arena
var hud: HUD
var controls: Controls
var book: TacticsBook
var begun := false
var win_recorded := false
var resume_after_tactics := false
var save_failed := false

func _ready() -> void:
	profile = Profile.load_profile(profile_path)
	view = Arena.new()
	add_child(view)
	hud = HUD.new()
	add_child(hud)
	controls = Controls.new()
	add_child(controls)
	book = TacticsBook.new()
	add_child(book)
	controls.command_requested.connect(command)
	controls.target_requested.connect(_select_target)
	controls.zoom_requested.connect(_zoom)
	hud.command_requested.connect(command)
	book.accepted.connect(_store_tactics)
	_prepare(encounter_on_load if encounter_on_load >= 0 else int(profile["next"]))

func _physics_process(delta: float) -> void:
	if begun:
		model.tick(delta, controls.movement().rotated(-view.angle))
	_record_win()
	view.draw_battle(model, delta)
	_refresh()

func command(action: int) -> void:
	if book.visible:
		if action in [23, 26]:
			book.done_button.pressed.emit()
		return
	_record_win()
	match action:
		0, 1, 2, 3:
			model.select_member(action)
		10, 11, 12:
			if begun:
				model.use_ability(action - 10)
		20:
			if begun:
				model.set_paused(not model.paused)
		21:
			if begun:
				model.use_ability(1, 3)
		22:
			if not begun:
				begun = true
			elif model.outcome == &"lost":
				_prepare(model.encounter_index)
			elif model.outcome == &"won":
				var finished_all: bool = profile["cleared"].size() == Trials.WAVES.size()
				_prepare(0 if finished_all else int(profile["next"]))
		23:
			get_tree().change_scene_to_file("res://opening/present.tscn")
			return
		24:
			view.angle += PI / 4.0
		25:
			_prepare(model.encounter_index)
		26:
			_open_tactics()
		30, 31, 32, 33:
			if not begun or model.outcome != &"live":
				_prepare(action - 30)
	_refresh()

func _prepare(index: int) -> void:
	begun = false
	win_recorded = false
	model.reset(index)
	for member in model.party.size():
		model.set_loadout(member, profile["setups"][member])
	view.setup(model.cover)
	view.draw_battle(model, 0)
	_refresh()

func _open_tactics() -> void:
	var mid_fight := begun and model.outcome == &"live"
	resume_after_tactics = mid_fight and not model.paused
	if mid_fight:
		model.set_paused(true)
	controls.release_touch()
	hud.hide()
	book.open(model, str(profile["note"]), mid_fight)

func _store_tactics(setups: Array, text: String) -> void:
	for member in model.party.size():
		model.set_loadout(member, setups[member])
	profile["setups"] = model.loadouts.duplicate(true)
	profile["note"] = text
	_save()
	hud.show()
	if resume_after_tactics:
		model.set_paused(false)
	resume_after_tactics = false
	_refresh()

func _record_win() -> void:
	if model.outcome != &"won" or win_recorded:
		return
	win_recorded = true
	Profile.clear_trial(profile, model.encounter_index)
	_save()

func _save() -> void:
	save_failed = not Profile.save_profile(profile_path, profile)

func _refresh() -> void:
	var cleared: Array = profile["cleared"]
	var summary := ""
	if not cleared.is_empty():
		if cleared.size() < Trials.WAVES.size():
			var next_trial := str(Trials.wave(int(profile["next"]))["name"])
			summary = "%d of %d trials cleared. Next: %s." % [cleared.size(), Trials.WAVES.size(), next_trial]
		else:
			summary = "All four trials cleared. Choose any to replay."
	var note_text := str(profile["note"])
	if not note_text.is_empty():
		var short_note := note_text.substr(0, 70)
		if short_note != note_text:
			short_note += "…"
		summary += ("\n" if not summary.is_empty() else "") + short_note
	var warning := "Save failed. Open Tactics to retry." if save_failed else ""
	hud.update_state(model, begun, summary, warning, cleared.size() == Trials.WAVES.size())

func _select_target(at: Vector2) -> void:
	if book.visible:
		return
	var id := view.target_at(model, at)
	if id >= 0:
		model.focus_target(id)

func _zoom(amount: float) -> void:
	if not book.visible:
		view.zoom = clampf(view.zoom + 0.1 * amount, 0.77, 1.3)

