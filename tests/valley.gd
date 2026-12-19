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
	print("Valley campaign: %d checks, %d failed" % [checks, failed])
	quit(0 if failed == 0 else 1)

func _play(together: bool) -> void:
	var prefix := "user://test_valley_%d_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec(), int(together)]
	var reedbank := prefix + ".reedbank"
	var valley := prefix + ".state"
	ProjectSettings.set_setting("crucible/opening_checkpoint_path", reedbank)
	ProjectSettings.set_setting("crucible/valley_checkpoint_path", valley)
	_check(Checkpoint.save_state({"stage": 5, "route": 2 if together else 1, "decision": 1 if together else 2, "active": 1 if together else 0, "starter_complete": true}, reedbank), "isolated Reedbank checkpoint")
	var opening = load(str(ProjectSettings.get_setting("application/run/main_scene"))).instantiate()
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
	_key(KEY_F if together else KEY_E)
	_check(game.state["route"] == (2 if together else 1), "both regulator routes can be chosen by the same active character")
	_check(game.world.mill_race.visible != together and game.world.grove_basin.visible == together, "the chosen service visibly runs and the other stays dry")
	var bridge_from := Vector2(World.WEST_BANK - 0.1, World.NORTH_BRIDGE)
	var bridge_to := Vector2(World.WEST_BANK + 0.2, World.NORTH_BRIDGE)
	_check((game.world.constrain(bridge_from, bridge_to).x > World.WEST_BANK) == together, "the grove route physically enables the north bridge")
	if together:
		var bridge_edge := Vector2(5, World.NORTH_BRIDGE + 0.8)
		for index in range(20):
			bridge_edge = game.world.constrain(bridge_edge, bridge_edge + Vector2(0, 0.2))
		_check(absf(bridge_edge.y - World.NORTH_BRIDGE) < 1.17, "holding movement against the north span's edge keeps the traveler on that span")
	_check(game.state["stewardship"][0] == 1, "repair work develops a second skill")
	_check(game.state["standing"][0][1 if together else 0] == 2, "individual standing reflects the service the traveler helped")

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

	var crossing := World.NORTH_BRIDGE if together else World.SOUTH_BRIDGE
	_walk(game, [Vector2(1.2, crossing), Vector2(9.0, crossing), Vector2(10.8, -16.2), World.RIDGE])
	_key(KEY_E)
	_check(game.state["finished"] and game.state["stop"] == 5 and not game.save_failed, "ridge checkpoint ends the Present chapter in either party configuration")
	if not together:
		_check(Progress.members(game.state) == [0] and game.state["leader"] == 0, "the full route is playable with one character")
	current_scene = null
	game.free()

	var restored = load("res://valley/valley.tscn").instantiate()
	restored.clock = func() -> int: return now
	root.add_child(restored)
	_check(restored.state["finished"] and restored.state["route"] == (3 if together else 1), "relaunch keeps world effects and chapter progress")
	_check(restored.state["leader"] == (1 if together else 0), "relaunch keeps the chosen leader")
	if together:
		_check(restored.state["lives"][1]["memory"].contains("mill first"), "Ivo's own survey memory survives quitting")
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
	for file in [valley, valley + ".bak", reedbank, reedbank + ".bak", risky]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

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

