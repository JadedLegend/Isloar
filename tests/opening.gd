extends SceneTree

const World = preload("res://opening/world.gd")
const Checkpoint = preload("res://opening/checkpoint.gd")
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	var scene_path := str(ProjectSettings.get_setting("application/run/main_scene"))
	var scene := load(scene_path) as PackedScene
	if scene == null:
		_check(false, "normal game entry loads")
		quit(1)
		return
	var prefix := "user://test_hollowmere_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	await _play(scene, prefix + "_alone.json", false)
	await _play(scene, prefix + "_quay_route.json", true)
	await _check_solo_replay(scene, prefix + "_replay.json")
	await _walk_gate_from_checkpoint(scene, prefix + "_gate.json")
	print("Opening checks: %d failed" % failed)
	quit(0 if failed == 0 else 1)

func _play(scene: PackedScene, path: String, quay_route: bool) -> void:
	var game = scene.instantiate()
	game.checkpoint_path = path
	root.add_child(game)
	await process_frame
	_check(game.stage == game.Stage.ARRIVAL and not game.joined(), "one traveler starts on the near quay")
	_check(game.feel.resource_path == "res://exploration/exploration.tres", "the opening uses the editable movement resource")
	_check_motion_profile(game)
	_key(KEY_E)
	_check(game.stage == game.Stage.ARRIVAL, "bridge signal requires reaching the posts")
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(180, 420)
	touch.pressed = true
	root.push_input(touch, true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(180, 330)
	root.push_input(drag, true)
	_check(game.inputs.movement().y < -0.95, "touch drag moves the traveler")
	game.inputs.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(game.inputs.movement() == Vector2.ZERO, "focus loss releases the touch stick")
	_walk(game, World.SIGNAL_POST)
	_key(KEY_E)
	_check(game.stage == game.Stage.CROSSING, "keyboard signals a reachable bridge")
	game.walk(Vector2.UP, 0.5)
	_check(game.controlled().position.z >= 0.0, "raised span blocks crossing")
	_walk(game, Vector3(0, 0, -11.3))
	_check(game.stage == game.Stage.ERRAND, "arriving on the far bank starts the errand")
	_key(KEY_F)
	_check(game.stage == game.Stage.ERRAND, "sluice choice requires being on site")
	_walk(game, World.SLUICE)
	_check(game.ui.first.visible and game.ui.second.visible, "both sluice choices are exposed as buttons")
	_key(KEY_E if quay_route else KEY_F)
	_check(game.world.quay_lamp.visible == quay_route and game.world.garden_water.visible != quay_route, "the choice visibly changes the quay or garden")
	_key(KEY_E)
	_check(game.stage == game.Stage.PRACTICE and game.feedback.contains("beds"), "the chosen water state can be checked again")
	_walk(game, World.MARA_POST)
	await process_frame
	if quay_route:
		_click(game.ui.first)
	else:
		var movement_start := InputEventScreenTouch.new()
		movement_start.position = Vector2(150, 410)
		movement_start.pressed = true
		root.push_input(movement_start, true)
		_touch_button(game.ui.first)
		_check(game.inputs.finger == 0, "second-finger action leaves the movement touch in place")
		game.inputs.release_touch()
	_check(game.drill.phase == game.Drill.Phase.STRIKE and not game.ui.second.visible, "the solo drill begins with a single action")
	_key(KEY_E)
	_check(game.ui.second.visible and not game.ui.third.visible, "guard is taught after the first strike")
	if quay_route:
		_key(KEY_F)
		for step in range(30):
			game.walk(Vector2.ZERO, 0.05)
		_check(game.drill.health == 30, "an early guard misses and the coat reduces the hit")
	for step in range(11):
		game.walk(Vector2.ZERO, 0.05)
	_check(game.drill.cue() == "GUARD NOW", "the warning calls out the defense window")
	_key(KEY_F)
	for step in range(16):
		game.walk(Vector2.ZERO, 0.05)
	_check(game.ui.third.visible and game.drill.health == (28 if quay_route else 38), "a timely guard unlocks Riposte and limits damage")
	_key(KEY_R)
	_check(game.stage == game.Stage.DEPARTURE and game.starter_complete and not game.joined(), "the finished drill leads into solo travel")
	_key(KEY_TAB)
	_check(game.active == 0, "the starter introduces no party switching")
	_walk(game, World.ROAD)
	game.checkpoint_path = path.path_join("unwritable.json")
	_key(KEY_E)
	_check(game.stage == game.Stage.DEPARTURE and game.failed_to_save and game.ui.first.visible, "failed road save has a retry path")
	game.checkpoint_path = path
	_key(KEY_E)
	_check(game.stage == game.Stage.FINISHED and not game.joined(), "the road completes the solo chapter")
	_check(game.world.gate_open and game.feedback.contains("gate is opening"), "a successful save visibly and explicitly opens the exit")
	game.free()

	var restored = scene.instantiate()
	restored.checkpoint_path = path
	root.add_child(restored)
	_check(restored.stage == restored.Stage.FINISHED and not restored.joined(), "resume restores the real end state")
	_check(restored.active == 0 and restored.starter_complete, "resume restores the completed solo lesson")
	_check(restored.world.quay_lamp.visible == quay_route and restored.world.garden_water.visible != quay_route, "resume restores the world consequence")
	restored.free()
	var corrupt := FileAccess.open(path, FileAccess.WRITE)
	if corrupt:
		corrupt.store_string("{truncated")
		corrupt.close()
	var backup := Checkpoint.load_state(path)
	_check(not backup.is_empty() and int(backup.get("decision", 0)) == 2 and backup.get("starter_complete") == true, "corrupt primary recovers the previous valid checkpoint")
	for suffix in ["", ".bak", ".tmp"]:
		var file: String = path + suffix
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

func _check_motion_profile(game) -> void:
	var dt := 1.0 / 60.0
	var pace: float = game.feel.opening_pace
	var velocity: Vector2 = game.feel.velocity(Vector2.ZERO, Vector2.UP, pace, dt)
	_check(velocity.length() > 0.0 and velocity.length() < pace, "starting movement accelerates over several frames")
	for frame in range(20):
		velocity = game.feel.velocity(velocity, Vector2.UP, pace, dt)
	_check(is_equal_approx(velocity.length(), pace), "steady input reaches the expected pace")
	for frame in range(8):
		velocity = game.feel.velocity(velocity, Vector2.ZERO, pace, dt)
	_check(velocity.is_zero_approx(), "released input brakes to a stop")
	var actor: Node3D = game.controlled()
	actor.rotation.y = 0.0
	game.feel.animate(actor, Vector2.ZERO, Vector2.DOWN, dt, pace)
	_check(absf(actor.rotation.y) > 0.0 and absf(actor.rotation.y) < PI * 0.5, "a reversal starts turning without snapping around")

func _check_solo_replay(scene: PackedScene, path: String) -> void:
	_check(Checkpoint.save_state({"stage": 5, "route": 1, "decision": 1, "active": 1}, path), "main save fixture for replay")
	ProjectSettings.set_setting("crucible/opening_checkpoint_path", path)
	var main = scene.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	_key(KEY_R)
	await process_frame
	await process_frame
	var replay = current_scene
	_check(replay != null and replay.stage == replay.Stage.ARRIVAL and not replay.joined(), "Solo Replay starts at the river with one traveler")
	if replay != null:
		_walk(replay, World.SIGNAL_POST)
		_key(KEY_E)
		_check(Checkpoint.load_state(path + ".starter").get("stage") == replay.Stage.CROSSING, "replay progress gets its own checkpoint")
		_check(Checkpoint.load_state(path).get("active") == 1 and Checkpoint.load_state(path).get("stage") == 5, "starting the replay preserves the main save")
		current_scene = null
		replay.free()
	ProjectSettings.set_setting(Checkpoint.REPLAY_SETTING, false)
	for file in [path, path + ".starter"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

func _walk_gate_from_checkpoint(scene: PackedScene, path: String) -> void:
	_check(Checkpoint.save_state({"stage": 5, "route": 2, "decision": 1, "active": 1}, path), "old-format completion fixture is written in isolation")
	ProjectSettings.set_setting("crucible/opening_checkpoint_path", path)
	ProjectSettings.set_setting("crucible/valley_checkpoint_path", path + ".valley")
	var saved = scene.instantiate()
	root.add_child(saved)
	current_scene = saved
	await process_frame
	_check(saved.stage == saved.Stage.FINISHED and saved.active == 1 and saved.world.gate_passable(), "an old saved gate reopens with Mara still leading")
	saved.checkpoint_path = path.path_join("unwritable.json")
	_key(KEY_TAB)
	_check(saved.ui.first.visible and not saved.ui.status.text.contains("Your progress is saved"), "a previous party save can retry a failed leader change")
	saved.checkpoint_path = path
	_key(KEY_TAB)
	_check(not saved.failed_to_save and saved.active == 1, "the old active leader survives a retry")
	_walk(saved, Vector3(0, 0, -11.3))
	_walk(saved, Vector3(0, 0, 1.4))
	_walk(saved, Vector3(3.9, 0, 3.0))
	for step in range(220):
		saved.walk(Vector2.ZERO, 1.0 / 60.0)
	_check(saved.traveler.position.z > 0.2, "a legacy follower can still cross when the leader turns away")
	_walk(saved, Vector3(0, 0, 1.0))
	_walk(saved, Vector3(0, 0, -11.3))
	_walk(saved, World.ROAD)
	var destination := Vector3(0, 0, World.VALLEY_THRESHOLD - 0.28)
	for i in range(210):
		if saved.transitioning:
			break
		var distance: Vector3 = destination - saved.controlled().position
		saved.walk(Vector2(distance.x, distance.z).normalized(), 1.0 / 60.0)
	await process_frame
	await process_frame
	await process_frame
	var valley = current_scene
	_check(valley != null and valley.scene_file_path == "res://valley/valley.tscn", "walking through the arch continues without a key press")
	if valley != null and valley.scene_file_path == "res://valley/valley.tscn":
		_check(valley.state["leader"] == 1 and valley.state["mara"], "the next scene preserves Mara and the selected leader")
	for readback in [path, path + ".bak", path + ".valley"]:
		if FileAccess.file_exists(readback):
			DirAccess.remove_absolute(readback)

func _walk(game, target: Vector3) -> void:
	for step in range(450):
		var offset: Vector3 = target - game.controlled().position
		if offset.length() < 0.12:
			return
		var direction := Vector2(offset.x, offset.z).limit_length()
		game.walk(direction, 1.0 / 60.0)
	_check(false, "reachable walking destination %s" % str(target))

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release, true)

func _click(button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.position = button.get_global_rect().get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event, true)
	var release := event.duplicate() as InputEventMouseButton
	release.pressed = false
	root.push_input(release, true)

func _touch_button(button: Button) -> void:
	var event := InputEventScreenTouch.new()
	event.position = button.get_global_rect().get_center()
	event.index = 1
	event.pressed = true
	root.push_input(event, true)
	var release := event.duplicate() as InputEventScreenTouch
	release.pressed = false
	root.push_input(release, true)

func _check(result: bool, description: String) -> void:
	if not result:
		failed += 1
		push_error("FAIL " + description)

