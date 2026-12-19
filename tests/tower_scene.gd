extends SceneTree

const Checkpoint = preload("res://opening/checkpoint.gd")
var failed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	var checkpoint := "user://test_tower_entry_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	ProjectSettings.set_setting("crucible/tower_profile_path", checkpoint + ".profile")
	_check(Checkpoint.save_state({"stage": 5, "route": 1, "decision": 2, "active": 0}, checkpoint), "test checkpoint saved in isolation")
	var opening = load(str(ProjectSettings.get_setting("application/run/main_scene"))).instantiate()
	opening.checkpoint_path = checkpoint
	root.add_child(opening)
	current_scene = opening
	await process_frame
	_check(opening.ui.second.text.contains("tower trial"), "completed opening exposes an optional tower trial")
	_key(KEY_F)
	await process_frame
	await process_frame
	var scene = current_scene
	_check(scene != null and scene.name == "RuinedTower", "opening action reaches the real tower scene")
	if scene == null or scene.name != "RuinedTower":
		_finish(checkpoint)
		return
	_check(not scene.begun and scene.model.party.size() == 4, "tower begins in a safe readiness state")
	_check(root.get_visible_rect().encloses(scene.hud.primary.get_global_rect()), "ready button fits within the viewport")
	_key(KEY_ENTER)
	await process_frame
	for button in scene.hud.buttons:
		if button.is_visible_in_tree():
			_check(root.get_visible_rect().encloses(button.get_global_rect()), "visible tower control fits: %s within %s (%s)" % [str(button.get_global_rect()), str(root.get_visible_rect()), button.text])
	_check(scene.begun, "Enter starts the encounter")
	_key(KEY_SPACE)
	_check(scene.model.paused, "Space enters tactical pause")
	_key(KEY_Q)
	_check(scene.model.orders.has(0), "player queues an ability for the leader while paused")
	_key(KEY_SPACE)
	_check(not scene.model.paused and scene.model.orders.is_empty(), "resume releases queued commands")
	var drag_start := InputEventScreenTouch.new()
	drag_start.position = Vector2(150, 465)
	drag_start.pressed = true
	root.push_input(drag_start, true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(150, 375)
	root.push_input(drag, true)
	_check(scene.controls.movement().y < -0.9, "tower uses the left touchscreen movement stick")
	_touch_button(scene.hud.actors[1])
	_check(scene.model.active == 1 and scene.controls.finger == 0, "a second finger can choose a different leader")
	scene.controls.release_touch()
	_key(KEY_1)
	for index in range(4):
		_play_encounter(scene, index)
	scene.command(32)
	_check(scene.model.encounter_index == 2 and not scene.begun, "a completed run lets the player revisit any trial")
	scene.command(22)
	scene.command(25)
	_check(scene.model.encounter_index == 2 and not scene.begun, "replay resets the current trial")
	scene.command(31)
	scene.command(22)
	var west = scene.model.enemies[0]
	var east = scene.model.enemies[1]
	scene.model.focus_target(east.id)
	var west_screen: Vector2 = scene.view.camera.unproject_position(Vector3(west.position.x, 0.9, west.position.y))
	_check(west_screen.x < root.get_visible_rect().size.x * 0.5, "targeting fixture is on the movement side")
	_tap(west_screen, 0)
	_check(scene.model.focus == west.id, "a short left-side gesture targets an enemy")
	for member in scene.model.party:
		member.hp = 0
	scene.model.tick(0.1)
	scene.command(22)
	_check(not scene.begun and scene.model.outcome == &"live" and scene.model.encounter_index == 1, "defeat retries the same trial from a clean readiness state")
	scene.command(23)
	await process_frame
	await process_frame
	_check(current_scene != null and current_scene.scene_file_path == "res://opening/present.tscn", "return leads to Reedbank")
	print("Tower scene checks: %d checks, %d failed" % [checks, failed])
	_finish(checkpoint)

func _play_encounter(scene, index: int) -> void:
	var model = scene.model
	if not scene.begun:
		scene.command(22)
	_check(model.encounter_index == index and scene.begun, "encounter %d starts through the tower commands" % index)
	var observed_casts: Array[StringName] = []
	for step in 2200:
		if model.outcome != &"live":
			break
		var leader = model.party[model.active]
		var target = model.find_enemy(model.focus)
		var heading := Vector2.ZERO
		if target:
			var offset: Vector2 = target.position - leader.position
			if offset.length() > 1.79:
				heading = offset.normalized()
				if model.is_covered(leader.position, target.position):
					heading = (heading + heading.orthogonal() * 1.04).normalized()
		for cast: Dictionary in model.telegraphs:
			var kind: StringName = cast["kind"]
			if kind not in observed_casts:
				observed_casts.append(kind)
			var at: Vector2 = cast["center"]
			if float(cast["radius"]) > 0.0 and leader.position.distance_to(at) < float(cast["radius"]) + 0.45:
				heading = (leader.position - at).normalized()
				if heading == Vector2.ZERO:
					heading = Vector2.DOWN
		if model.interrupt_available():
			scene.command(21)
		if leader.hp < leader.max_hp * 0.62:
			scene.command(11)
		model.tick(1.0 / 30.0, heading)
	print("Encounter ", index + 1, " finished ", model.outcome, " · casts ", observed_casts, " · final lead ", model.active)
	_check(model.outcome == &"won" and model.active == 0, "encounter %d can be cleared with the original leader" % (index + 1))
	if index == 3:
		_check(&"slam" in observed_casts and &"summon" in observed_casts, "the authored Warden produces both its slam and summon")
	if model.outcome == &"won":
		scene.command(22)
		_check(not scene.begun, "next trial opens at a safe readiness point")
	else:
		scene._prepare(index + 1)

func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	root.push_input(key, true)
	var release := key.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release, true)

func _touch_button(button: Button) -> void:
	_tap(button.get_global_rect().get_center(), 1)

func _tap(point: Vector2, finger: int) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = point
	touch.index = finger
	touch.pressed = true
	root.push_input(touch, true)
	var release := touch.duplicate() as InputEventScreenTouch
	release.pressed = false
	root.push_input(release, true)

func _check(result: bool, label: String) -> void:
	checks += 1
	if not result:
		failed += 1
		push_error("FAIL " + label)

func _finish(path: String) -> void:
	for suffix in ["", ".bak", ".profile", ".profile.bak"]:
		var file: String = path + suffix
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)
	quit(0 if failed == 0 else 1)

