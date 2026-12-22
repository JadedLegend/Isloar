extends SceneTree

const World = preload("res://valley/world.gd")
const Progress = preload("res://valley/progress.gd")
const Checkpoint = preload("res://opening/checkpoint.gd")
var failed := 0
var checks := 0
var now := 1797600000

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	await _play(false)
	await _play(true)
	await _play(false, true)
	print("Valley campaign: %d checks, %d failed" % [checks, failed])
	quit(0 if failed == 0 else 1)

func _play(together: bool, grove_only: bool = false) -> void:
	var choose_grove := together or grove_only
	var prefix := "user://test_valley_%d_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec(), int(together)]
	var reedbank := prefix + ".reedbank"
	var valley := prefix + ".state"
	var modern := prefix + ".datura"
	ProjectSettings.set_setting("crucible/modern_checkpoint_path", modern)
	ProjectSettings.set_setting("crucible/opening_checkpoint_path", reedbank)
	ProjectSettings.set_setting("crucible/valley_checkpoint_path", valley)
	_check(Checkpoint.save_state({"stage": 5, "route": 2 if together else 1, "decision": 1 if together else 2, "active": 1 if together else 0, "starter_complete": true}, reedbank), "isolated Reedbank checkpoint")
	var opening = load("res://opening/present.tscn").instantiate()
	root.add_child(opening)
	current_scene = opening
	await process_frame
	_check(opening.ui.first.text.contains("Enter Hollowmere"), "campaign remains the primary route from Reedbank")
	_key(KEY_E)
	await process_frame
	await process_frame
	var game = current_scene
	_check(game != null and game.name == "Hollowmere", "the main campaign action actually loads Hollowmere")
	if game == null or game.name != "Hollowmere":
		return
	game.clock = func() -> int: return now
	_check(Progress.members(game.state) == ([0, 1] if together else [0]), "Reedbank's companion choice carries through")
	_check(game.state["reedbank_route"] == (2 if together else 1), "earlier sluice choice is carried into the valley")
	_check(game.state["leader"] == (1 if together else 0), "the selected Reedbank leader carries through")
	if together:
		_key(KEY_TAB)

	_walk(game, [World.CAMP, Vector2(0.1, -2.0), World.PUMP])
	_key(KEY_E)
	_check(game.state["route"] == 0 and game.state["survey"] == 0, "regulator offers no consequential action before reading both outlets")
	_walk(game, [Vector2(-0.2, -2.8), World.CAMP, World.MILL])
	_key(KEY_E)
	_check(game.state["survey"] == 1 and game.state["fieldcraft"][0] == 1, "first outlet develops the character actually played")
	_key(KEY_E)
	_check(game.state["fieldcraft"][0] == 1, "repeat inspection does not add experience")
	_walk(game, [Vector2(-5.4, 1.6), Vector2(-4.55, -4.5), Vector2(-8.2, -8.9), World.GROVE])
	_key(KEY_E)
	_check(game.state["survey"] == 3 and game.state["fieldcraft"][0] == 2, "both markers complete personal survey mastery")
	_walk(game, [World.IVO])
	_check(Progress.level(game.state) == 2 and not game.ui.first.visible, "the companion offer is held until level three")
	_key(KEY_E)
	_check(not game.state["ivo"], "pressing the usual action cannot bypass the level")
	_walk(game, [Vector2(-7.8, -10.8), World.PUMP])
	_check(game.ui.first.text.contains("flour") and game.ui.second.text.contains("bridge"), "the first regulator fork shows its stakes before the player chooses")
	_key(KEY_F if choose_grove else KEY_E)
	_check(game.state["route"] == (2 if choose_grove else 1), "both regulator routes can be chosen by the same active character")
	_check(game.world.mill_race.visible != choose_grove and game.world.grove_basin.visible == choose_grove, "the chosen service visibly runs and the other stays dry")
	var bridge_from := Vector2(World.WEST_BANK - 0.1, World.NORTH_BRIDGE)
	var bridge_to := Vector2(World.WEST_BANK + 0.2, World.NORTH_BRIDGE)
	_check((game.world.constrain(bridge_from, bridge_to).x > World.WEST_BANK) == choose_grove, "the grove route physically enables the north bridge")
	if together:
		var bridge_edge := Vector2(5, World.NORTH_BRIDGE + 0.8)
		for index in range(20):
			bridge_edge = game.world.constrain(bridge_edge, bridge_edge + Vector2(0, 0.2))
		_check(absf(bridge_edge.y - World.NORTH_BRIDGE) < 1.17, "holding movement against the north span's edge keeps the traveler on that span")
	_check(game.state["stewardship"][0] == 1, "repair work develops a second skill")
	_check(game.state["standing"][0][1 if choose_grove else 0] == 2, "individual standing reflects the service the traveler helped")

	_check(Progress.level(game.state) == 3 and Progress.can_invite_ivo(game.state), "routing the water reaches the first recruit level")
	if together:
		_check(game.state["lives"][0]["memory"].contains("mill race"), "Mara remembers the dry outlet she witnessed")
	_walk(game, [Vector2(-7.8, -10.8), World.IVO])
	await process_frame
	_key(KEY_E if together else KEY_F)
	_check(bool(game.state["ivo"]) == together, "at level three Ivo can join or be left at work")
	if together:
		_check(game.state["lives"][1]["memory"].contains("we met"), "Ivo begins with a distinct experience")
		_walk(game, [Vector2(-7.8, -10.8), World.PUMP, Vector2(0.3, -4.2), World.CAMP, World.MILL])
		_key(KEY_E)
		_check(game.state["pin"], "revisiting the affected dry mill provides a specific repair")
		_walk(game, [World.CAMP, Vector2(0.1, -2.5), World.PUMP])
		_key(KEY_E)
		_check(game.state["route"] == 3 and game.world.mill_race.visible and game.world.grove_basin.visible, "fitting the repair supplies both services")
		_walk(game, [Vector2(0.2, -3.0), World.CAMP])
		_key(KEY_F)
		_key(KEY_F)
		_check(game.state["assignment"] == 2 and not Progress.members(game.state).has(2), "a player can delegate to Ivo without switching")
		var snapshot := Progress.load_state(valley, false, 0)
		_check(snapshot["assignment"] == 2 and snapshot["ends"] == now + 90 and snapshot["assignment_outlet"] == 1, "a live assignment survives a real Unix-time JSON save")
		var mid_survey = load("res://valley/valley.tscn").instantiate()
		mid_survey.clock = func() -> int: return now
		root.add_child(mid_survey)
		_check(mid_survey.state["assignment"] == 2 and not mid_survey.actors[2].visible, "a restarted scene keeps pending reserve work offstage")
		mid_survey.free()
		_check(not Progress.send_survey(game.state, 0, now), "the leader may remain in control instead of becoming a reserve")
		var before: int = game.state["xp"][2]
		now += 91
		game._check_assignment()
		_check(game.state["assignment"] == 0 and game.state["xp"][2] == before + 10 and game.state["report"].contains("Ivo checked the mill first") and game.state["lives"][1]["rounds"] == 1, "Ivo's experience at the dry mill changes his first stop and earns him progress")
		game._check_assignment()
		_check(game.state["xp"][2] == before + 10, "a resolved assignment cannot award progress a second time")
		_key(KEY_F)
		_key(KEY_E)
		_check(game.state["assignment"] == 1, "Mara can take a later survey too")
		game.actors[1].position = Vector3(-12, 0, -12)
		now += 91
		_key(KEY_E)
		_check(game.state["assignment"] == 0 and game.actors[1].position.distance_to(game.actors[0].position) < 2.0, "resting as the survey finishes brings Mara safely back to the leader")
		_key(KEY_TAB)
		_check(game.state["leader"] == 1, "leading any joined and available character is an option")

	var crossing := World.NORTH_BRIDGE if choose_grove else World.SOUTH_BRIDGE
	_walk(game, [Vector2(1.2, crossing), Vector2(9.0, crossing), Vector2(10.8, -16.2), World.RIDGE])
	_key(KEY_E)
	_check(game.state["finished"] and game.state["stop"] == 5 and not game.save_failed, "ridge checkpoint ends the Present chapter in either party configuration")
	if not together:
		_check(Progress.members(game.state) == [0] and game.state["leader"] == 0, "the full route is playable with one character")
	_check_possible(game, valley, crossing)
	var route := int(game.state["route"])
	_check(game.ui.second.text.contains("Return to Datura Street"), "the ridge offers a clear route home")
	_key(KEY_F)
	await process_frame
	await process_frame
	await process_frame
	var home = current_scene
	_check(home != null and home.name == "DaturaStreet", "the ridge path returns to Datura Street")
	if home != null and home.name == "DaturaStreet":
		_check(home.world.mill_delivery.visible == (route in [1, 3]), "Datura's flour arrives only when the mill receives water")
		_check(home.world.grove_saplings.visible == (route in [2, 3]), "Datura's saplings arrive only when the grove receives water")
		_check(home.ui.status.text.to_lower().contains("flour" if route == 1 else "saplings"), "the return describes the actual consequence")
		current_scene = null
		home.free()

	var restored = load("res://valley/valley.tscn").instantiate()
	restored.clock = func() -> int: return now
	root.add_child(restored)
	_check(restored.state["finished"] and restored.state["route"] == (3 if together else (2 if choose_grove else 1)), "relaunch keeps world effects and chapter progress")
	_check(restored.state["leader"] == (1 if together else 0), "relaunch keeps the chosen leader")
	if together:
		_check(restored.state["lives"][1]["memory"].contains("mill first"), "Ivo's own survey memory survives quitting")
	_check(not restored.viewing_possible and restored.ui.first.text.contains("Look into the Possible"), "restart goes to the Present tower and leaves the glimpse optional")
	restored.free()
	var risky := valley + ".ivo"
	if together:
		var fixture := Progress.load_state(valley, false, 0)
		fixture["leader"] = 2
		fixture["stop"] = 1
		_check(Progress.save_state(risky, fixture), "explicit Ivo-at-mill restart fixture")
		var ivo = load("res://valley/valley.tscn").instantiate()
		ivo.path = risky
		root.add_child(ivo)
		_check(ivo._position(2).distance_to(World.MILL) < 0.05, "Ivo loads centered on the mill checkpoint")
		ivo.walk(Vector2.RIGHT, 0.12)
		_check(ivo._position(2).distance_to(World.MILL) > 0.2, "the resumed leader can walk out of the mill")
		ivo.free()
	for file in [valley, valley + ".bak", reedbank, reedbank + ".bak", risky, modern, modern + ".bak"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

func _check_possible(game, save_path: String, crossing: float) -> void:
	var route := int(game.state["route"])
	var lead := int(game.state["leader"])
	var before: Vector2 = game._position(lead)
	var saved := FileAccess.get_file_as_string(save_path)
	var state_before := JSON.stringify(game.state)
	_check(game.ui.first.text.contains("Look into the Possible"), "the marked tower offers an optional glimpse")
	_key(KEY_E)
	_check(game.viewing_possible and game.ui.place.text.contains("THE POSSIBLE") and game.world.future_tower.visible, "the tower opens an explorable Possible with a distinct skyline")
	_check(game.world.future_mill.visible == (route in [1, 3]) and game.world.future_closed_mill.visible == (route == 2), "the mill's later use follows the water choice")
	_check(game.world.future_nursery.visible == (route in [2, 3]) and game.world.future_empty_nursery.visible == (route == 1), "the nursery's later use follows the water choice")
	_key(KEY_TAB)
	_check(int(game.state["leader"]) == lead, "the viewing path cannot change the saved leader")
	_walk(game, [Vector2(10.8, -16.2), Vector2(9.0, crossing), Vector2(1.2, crossing)])
	if crossing == World.NORTH_BRIDGE:
		_walk(game, [Vector2(0.8, World.NORTH_BRIDGE), Vector2(-3, -11.0)])
	else:
		_walk(game, [World.CAMP, Vector2(-4.55, -4.5), Vector2(-8.2, -8.9)])
	_walk(game, [World.GROVE])
	_key(KEY_F)
	_check(game.ui.status.text.contains("lifted trays" if route in [2, 3] else "stand empty"), "visiting the Possible nursery describes the visible outcome")
	_walk(game, [Vector2(-8.2, -8.9), Vector2(-4.55, -4.5), Vector2(-5.4, 1.6), World.MILL])
	_key(KEY_F)
	_check(game.ui.status.text.contains("rolls sacks" if route in [1, 3] else "unlit"), "visiting the Possible mill describes the visible outcome")
	_key(KEY_E)
	_check(not game.viewing_possible and not game.world.future_tower.visible and game._position(lead).is_equal_approx(before), "returning from a different site restores the Present at the tower")
	_check(JSON.stringify(game.state) == state_before and FileAccess.get_file_as_string(save_path) == saved, "visiting the Possible leaves progress and the checkpoint untouched")

func _walk(game, destinations: Array) -> void:
	for point: Vector2 in destinations:
		var reached := false
		for step in range(550):
			var offset: Vector2 = point - game._position(int(game.state["leader"]))
			if offset.length() < 0.13:
				reached = true
				break
			game.walk(offset.limit_length(), 1.0 / 60.0)
		_check(reached, "walk reachable %s (from %s)" % [point, game._position(int(game.state["leader"]))])

func _key(code: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = code
	press.pressed = true
	root.push_input(press, true)
	var release := press.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release, true)

func _check(ok: bool, name: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error("FAIL " + name)

