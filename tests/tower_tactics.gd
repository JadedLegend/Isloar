extends SceneTree

const Combat = preload("res://tower/combat.gd")
const Kits = preload("res://tower/loadouts.gd")
const Profile = preload("res://tower/profile.gd")
const Checkpoint = preload("res://opening/checkpoint.gd")
var failed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	_check_rules()
	_check_kits()
	await _check_menu_and_save()
	print("Tower tactics: %d checks, %d failed" % [checks, failed])
	quit(0 if failed == 0 else 1)

func _check_rules() -> void:
	var model := Combat.new()
	model.reset(0)
	var healer := model.party[1]
	var leader := model.party[0]
	leader.hp = 55
	var rule := {"condition": "injured", "threshold": 65, "slot": 1}
	var heal_rule := {"condition": "injured", "threshold": 65, "slot": 0}
	model.set_loadout(1, {"rules": [rule, heal_rule]})
	model.tick(0.1)
	_check(leader.regeneration > 0.0 and leader.hp == 55, "higher priority regeneration chooses a different response than Heal")
	_check(model.decisions[1].contains("Vanguard") and model.decisions[1].contains("65%"), "automatic action states which ally and threshold triggered it")
	model.reset(0)
	leader = model.party[0]
	leader.hp = 55
	model.set_loadout(1, {"rules": [heal_rule, rule]})
	model.tick(0.1)
	_check(leader.hp > 55 and leader.regeneration == 0.0, "reordering identical rules changes which runs first")
	model.reset(0)
	leader = model.party[0]
	leader.hp = 55
	model.set_loadout(1, {"reserve": 95, "rules": [heal_rule]})
	model.tick(0.1)
	_check(leader.hp == 55 and model.decisions[1].is_empty(), "automatic abilities respect the focus reserve")
	_check(model.use_ability(0, 1) and leader.hp > 55 and model.decisions[1].contains("You issued"), "manual orders can spend the reserved focus")

	model.reset(0)
	var ranger := model.party[2]
	ranger.position = Vector2(0, 2)
	model.enemies[1].marked = 8
	model.enemies[1].position = Vector2(3, -2)
	model.set_loadout(2, {"rules": [{"condition": "marked", "threshold": 50, "slot": 1}]})
	var alternative := model.enemies[1]
	var before := alternative.hp
	model.tick(0.1)
	_check(alternative.hp < before and model.decisions[2].contains(alternative.title), "marked-target rule attacks the marked foe independently of player focus")
	model.reset(0)
	model.select_member(2)
	model.set_loadout(0, {"rules": [{"condition": "casting", "threshold": 50, "slot": 1}]})
	var fallen := model.enemies[0]
	fallen.position = model.party[0].position + Vector2.RIGHT
	fallen.hp = 0
	model.telegraphs.append({"source": fallen.id, "kind": &"hex", "radius": 0.0, "center": fallen.position})
	model.tick(0.1)
	_check(model.party[0].shield == 0.0 and model.decisions[0].is_empty(), "a dead caster does not trigger a companion rule")

func _check_kits() -> void:
	var model := Combat.new()
	for alternate in [false, true]:
		model.reset(0)
		model.set_loadout(0, {"gear": 1 if alternate else 0})
		model.party[1].position = model.party[0].position + Vector2(3.5, 0)
		model.use_ability(1)
		_check((model.party[1].shield > 0.0) == alternate, "buckler extends the protective effect")
		model.reset(0)
		model.set_loadout(0, {"gear": 2 if alternate else 0})
		model.party[1].position = model.party[0].position + Vector2(8.5, 0)
		model.party[1].hp = 4
		model.use_ability(2)
		_check((model.party[1].guardian == 0) == alternate, "escort harness intercepts farther away")
		model.reset(0)
		model.set_loadout(1, {"gear": 1 if alternate else 0})
		model.party[0].poisoned = 5.0
		model.use_ability(2, 1)
		_check(model.party[0].poisoned == 0 and (model.party[0].regeneration > 0.0) == alternate, "satchel adds regeneration after Cleanse")
		model.reset(0)
		model.set_loadout(1, {"gear": 2 if alternate else 0})
		model.party[0].position = model.party[1].position + Vector2(9, 0)
		model.party[0].hp = 4
		model.use_ability(0, 1)
		_check((model.party[0].hp > 4) == alternate, "flask allows a heal outside the standard reach")
		model.reset(0)
		model.set_loadout(2, {"gear": 1 if alternate else 0})
		model.party[2].position = Vector2(0, 3)
		model.enemies[1].position = Vector2(1.2, -3)
		var second := model.enemies[1]
		model.use_ability(1, 2)
		_check((second.hp < second.max_hp) == alternate, "split fletching hits a foe beside the ordinary pierce line")
		model.reset(0)
		model.set_loadout(2, {"gear": 2 if alternate else 0})
		model.use_ability(2, 2)
		_check((not model.frost_fields.is_empty()) == alternate, "barbed snare leaves a slowing area")
		model.reset(0)
		model.set_loadout(3, {"gear": 1 if alternate else 0})
		model.telegraphs.append({"source": model.enemies[0].id, "kind": &"hex"})
		model.use_ability(1, 3)
		_check((model.party[0].shield > 0.0) == alternate, "grounding rod protects nearby allies after an interrupt")
		model.reset(0)
		model.set_loadout(3, {"gear": 2 if alternate else 0})
		model.use_ability(2, 3)
		_check(not model.frost_fields.is_empty() and is_equal_approx(float(model.frost_fields[0]["radius"]), 4.0 if alternate else 2.9), "rime prism expands the frost effect")

func _check_menu_and_save() -> void:
	var path := "user://test_loadouts_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var scene := load("res://tower/tower.tscn") as PackedScene
	var game = scene.instantiate()
	game.profile_path = path
	root.add_child(game)
	await process_frame
	_key(KEY_T)
	await process_frame
	_check(game.book.visible and not game.hud.visible, "Tactics opens from the normal tower controls")
	_click(game.book.role_buttons[1])
	await process_frame
	_click(game.book.row_controls[0]["action"])
	_click(game.book.row_controls[1]["up"])
	_click(game.book.gear_button)
	_click(game.book.gear_button)
	game.book.note.text = "Try the first guard as healer."
	_click(game.book.done_button)
	_check(not game.book.visible and game.hud.visible, "Save closes tactics and restores play")
	var data := Profile.load_profile(path)
	var healer: Dictionary = data["setups"][1]
	_check(healer["gear"] == 2 and healer["rules"][0]["slot"] == 2 and healer["rules"][1]["slot"] == 1, "gear and ordered rules survive a JSON round trip")
	_check(data["note"] == "Try the first guard as healer.", "optional note is saved locally")

	game.command(22)
	game.command(26)
	_check(game.model.paused and game.book.gear_button.disabled, "tactics pause an active trial and lock gear until a break")
	game.book.done_button.pressed.emit()
	_check(not game.model.paused, "closing a menu opened midfight resumes combat")
	for foe in game.model.enemies:
		foe.hp = 0
	game.model.tick(0.1)
	game.command(22)
	_check(game.model.encounter_index == 1, "next trial can be started through the normal controls")
	game.free()

	var returned = scene.instantiate()
	returned.profile_path = path
	root.add_child(returned)
	_check(returned.model.encounter_index == 1 and returned.profile["cleared"].has(0), "a fresh session resumes at the next uncleared trial")
	_check(returned.hud.return_summary.text.contains("Try the first guard as healer."), "the return summary restores the player’s note")
	returned.command(33)
	returned.command(22)
	for foe in returned.model.enemies:
		foe.hp = 0
	returned.model.tick(0.1)
	returned.command(22)
	_check(returned.model.encounter_index == 1, "an out-of-order win advances to the same unfinished trial recommended by the summary")
	returned.free()

	var damaged := FileAccess.open(path, FileAccess.WRITE)
	if damaged:
		damaged.store_string("{partial")
		damaged.close()
	var recovered := Profile.load_profile(path)
	_check(recovered["setups"][1]["gear"] == 2, "a corrupt primary preserves saved loadouts from the backup")
	for suffix in ["", ".bak"]:
		DirAccess.remove_absolute(path + suffix)

	var opening_path := path + ".opening"
	_check(Checkpoint.save_state({"stage": 0, "route": 0, "decision": 0, "active": 0}, opening_path), "opening checkpoint remains writable")
	_check(not Checkpoint.save_state({}, opening_path) and Checkpoint.load_state(opening_path).get("stage") == 0, "an invalid write leaves the opening's valid primary in place")
	DirAccess.remove_absolute(opening_path)
	var empty := Kits.sanitize(1, {"gear": 1.0, "rules": []})
	_check(empty["gear"] == 1 and empty["rules"].is_empty(), "an intentional empty rule list and whole JSON numbers stay intact")

func _key(code: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = code
	press.pressed = true
	root.push_input(press, true)
	var release := press.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release, true)

func _click(button: Button) -> void:
	var press := InputEventMouseButton.new()
	press.position = button.get_global_rect().get_center()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	root.push_input(press, true)
	var release := press.duplicate() as InputEventMouseButton
	release.pressed = false
	root.push_input(release, true)

func _check(ok: bool, name: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error("FAIL " + name)

