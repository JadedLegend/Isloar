extends SceneTree

const World = preload("res://modern/world.gd")
const ValleyWorld = preload("res://valley/world.gd")
const ValleyProgress = preload("res://valley/progress.gd")
var checks := 0
var failures := 0
var now := 1797810000

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	await process_frame
	var scene_path := str(ProjectSettings.get_setting("application/run/main_scene"))
	_check(scene_path == "res://modern/present.tscn", "the normal game opens in the modern Present")
	var scene := load(scene_path) as PackedScene
	if scene == null:
		quit(1)
		return
	await _play(scene, true)
	await _play(scene, false)
	_check_earlier_checkpoint(scene)
	print("Modern opening: %d checks, %d failed" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _play(scene: PackedScene, reeds: bool) -> void:
	var path := "user://test_datura_%d_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec(), int(reeds)]
	ProjectSettings.set_setting("crucible/modern_checkpoint_path", path)
	ProjectSettings.set_setting("crucible/opening_checkpoint_path", path + ".reedbank")
	ProjectSettings.set_setting("crucible/valley_checkpoint_path", path + ".valley")
	var game = scene.instantiate()
	game.path = path
	game.clock = func() -> int: return now
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	_check(game.era == World.Era.PRESENT and game.ui.place.text.contains("DATURA STREET"), "a fresh game starts on the residential lane")
	_check(game.level() == 1 and not game.len.visible, "the first journey starts solo at level 1")
	_check(game._actions(game.Site.TRAIL).is_empty(), "the trail points ahead to the post-intro expedition")
	_walk(game, World.HOME)
	_walk(game, Vector2(3.73, 8.0))
	_check(game.actor.position.x > 3.5, "the porch doorway leads into the house")
	_walk(game, World.HOME)
	_walk(game, World.GARDEN)
	game.path = path.path_join("unwritable")
	_key(KEY_E)
	_check(game.state["ready"] == 0 and game.ui.status.text.contains("could not save"), "a failed save leaves soil empty and keeps the action available")
	game.path = path
	_tap(game.ui.first)
	var before := int(game.state["ready"])
	_check(before == now + game.GROW_SECONDS and game.world.seedlings.visible, "planting exposes seedlings and survives a touch action")
	_key(KEY_E)
	_check(game.state["watered"] and int(game.state["ready"]) < before, "watering shortens the wait once")
	_key(KEY_E)
	_check(game.state["ready"] == before - game.WATER_SECONDS, "repeat input cannot stack water")
	game.free()

	game = scene.instantiate()
	game.path = path
	now += 300
	game.clock = func() -> int: return now
	root.add_child(game)
	game.set_physics_process(false)
	_check(game.world.greens.visible, "growth is ready after a break and does not expire")
	_walk(game, World.GARDEN)
	_key(KEY_E)
	_check(game.state["basket"] and not game.world.greens.visible and not game.ui.first.visible, "one harvest fills one basket")
	_walk(game, Vector2(0, 5.0))
	_walk(game, Vector2(0, 2.1))
	_walk(game, World.MART)
	_key(KEY_E)
	_key(KEY_F)
	_check(game.level() == 2 and game.state["ledger"] == 1 and not game.state["basket"] and game.world.produce.visible, "Mina gives a book errand and puts the chard outside")
	_walk(game, Vector2(0, -4.45))
	_walk(game, World.LIBRARY)
	_key(KEY_E)
	_check(game.level() == 3 and game.state["ledger"] == 2 and game.state["archive"], "Len supplies the book and opens the street records")
	_check(not game.ui.third.visible, "the service room is introduced through the book errand")
	_key(KEY_F)
	_check(game.era == World.Era.PAST, "the old map leads into the Past")
	_walk(game, World.ERA_SITE)
	_key(KEY_E if reeds else KEY_F)
	_check(game.state["bank"] == (1 if reeds else 2), "either drainage decision is recorded")
	_key(KEY_E)
	_check(game.era == World.Era.PRESENT and game.world.irrigation.visible == reeds and game.world.footpath.visible != reeds, "the Past changes the residential lane in the Present")
	_walk(game, Vector2(0, -4.45))
	_walk(game, World.MART)
	_key(KEY_E)
	_check(game.level() == 4 and game.ui.status.text.contains("forty years"), "bringing the book back pays off the ordinary errand")
	_walk(game, World.LAMP)
	_key(KEY_E)
	_check(game.level() == 5 and game.state["lamp_checked"], "matching the lamp mark makes a practical clue")
	_walk(game, World.LIBRARY)
	_key(KEY_E)
	_check(game.level() == 6 and game.ui.status.text.contains("wrench") and game.ui.third.visible, "Len loans gear and the second map opens the old service room")
	_key(KEY_R)
	_check(game.era == World.Era.POSSIBLE, "the service records lead into the Possible")
	_walk(game, World.ERA_SITE)
	_key(KEY_E)
	_check(game.ui.first.text.contains("Strike") and not game.ui.second.text.contains("Guard"), "targeting the arm introduces the strike")
	_key(KEY_E)
	_check(game.ui.second.text.contains("Guard"), "the first swing introduces defense")
	_hold(game, 0.80)
	_check(game.service_drill.cue() == "GUARD NOW" and game.world.service_cue.visible, "the arm telegraphs a guard window")
	_key(KEY_F)
	_hold(game, 1.06)
	_check(game.service_drill.health == game.Drill.MAX_HEALTH - 2 and game.ui.third.text.contains("Riposte"), "a successful guard limits damage and opens the counter")
	if reeds:
		game.path = path.path_join("unwritable")
		_key(KEY_R)
		_check(game.level() == 6 and game.ui.first.text.contains("Retry saving"), "a failed arm checkpoint keeps a retry action")
		game.path = path
		_key(KEY_E)
	else:
		_key(KEY_R)
	_check(game.level() == 7 and game.state["arm_stopped"], "the counter makes the note reachable")
	_key(KEY_E)
	_check(game.level() == 8 and game.state["repair"], "the service panel supplies a repair for the Present")
	_key(KEY_E)
	_check(game.era == World.Era.PRESENT and game.world.lamp_wire.visible, "the repaired lamp shows in the Present")
	_key(KEY_E)
	_check(game.state["escort"] == game.Escort.WALK and game.len.visible and not game.ui.switcher.visible, "Len walks over for his own reason before he becomes playable")
	_walk(game, World.LAMP)
	_check(game.len.position.distance_to(game.actor.position) < 2.3, "Len actually walks with the traveler to the lamp")
	_key(KEY_E)
	_check(game.level() == 9 and game.state["escort"] == game.Escort.OFFER and game.ui.status.text.contains("mother"), "reading the tag together leads to the first invitation at level 9")
	_key(KEY_E if reeds else KEY_F)
	_check(game.state["escort"] == (game.Escort.JOINED if reeds else game.Escort.DECLINED), "the player can invite Len or keep traveling solo")
	if reeds:
		_key(KEY_TAB)
		_check(game.actor == game.len and game.ui.switcher.text.contains("Len"), "the joined companion can be controlled")
	else:
		_check(not game.ui.switcher.visible and not game.len.visible, "declining preserves solo control")
	_walk(game, Vector2(0, 1.15))
	_check(game.ui.status.text.is_empty() and game.ui.objective.text == "Datura Street", "onboarding guidance fades after the choice in either direction")
	game.free()

	var restored = scene.instantiate()
	restored.path = path
	restored.clock = func() -> int: return now
	root.add_child(restored)
	restored.set_physics_process(false)
	_check(restored.era == World.Era.PRESENT and restored.state["repair"] and restored.state["ledger"] == 3 and restored.world.produce.visible, "restart keeps the community changes and returns home")
	_check(restored.world.irrigation.visible == reeds and restored.world.footpath.visible != reeds, "both Past outcomes survive restart")
	_check(restored.level() == 9 and restored.state["leading_len"] == reeds, "restart keeps the opening completion and the chosen leader")
	_check((restored.actor == restored.len) == reeds, "normal startup restores the correct actor")
	if not reeds:
		_walk(restored, Vector2(0, 5.0))
		_walk(restored, Vector2(0, 2.1))
		_walk(restored, World.LIBRARY)
		_key(KEY_E)
		_check(restored.state["escort"] == restored.Escort.JOINED, "Len can still join at the library after being declined")
		_walk(restored, Vector2(0, 2.1))
		_walk(restored, Vector2(0, 5.0))
	var across := restored.world.constrain(Vector2(-5.5, 3.89), Vector2(-5.5, 3.8), World.Era.PRESENT) as Vector2
	_check((across.y < 3.88) != reeds, "the rebuilt shortcut actually opens a route through the fence")
	_walk(restored, World.GARDEN)
	_key(KEY_E)
	_check(bool(restored.state["watered"]) == reeds and int(restored.state["ready"]) == now + restored.GROW_SECONDS - (restored.WATER_SECONDS if reeds else 0), "a preserved reed bed actually waters new crops")
	await _check_trail(restored, path)
	for file in [path, path + ".bak", path + ".valley", path + ".valley.bak"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)

func _check_trail(game, path: String) -> void:
	var valley_path := path + ".valley"
	var fixture := ValleyProgress.new_state(false, 0)
	ValleyProgress.survey(fixture, 1)
	ValleyProgress.survey(fixture, 2)
	ValleyProgress.route_water(fixture, 1)
	ValleyProgress.finish(fixture)
	fixture["stop"] = 5
	_check(ValleyProgress.save_state(valley_path, fixture), "the trail fixture has an earlier ridge checkpoint")
	var datura_before := FileAccess.get_file_as_string(path)
	var valley_before := FileAccess.get_file_as_string(valley_path)
	_walk(game, Vector2(0, 5.0))
	_walk(game, Vector2(0, 2.1))
	_walk(game, Vector2(-7.25, -4.1))
	_walk(game, World.TRAIL)
	await process_frame
	_check(game.ui.first.text.contains("Take the trail to Hollowmere"), "you can walk up to a signposted exit after the intro")
	current_scene = game
	_tap(game.ui.first)
	await process_frame
	await process_frame
	await process_frame
	var valley = current_scene
	_check(valley != null and valley.name == "Hollowmere", "the visible trail button opens Hollowmere directly")
	if valley == null or valley.name != "Hollowmere":
		return
	_check(valley._position(int(valley.state["leader"])).distance_to(ValleyWorld.START) < 0.1, "arriving from Datura uses the road and keeps the old ridge checkpoint")
	_check(valley.ui.first.text.contains("Return to Datura Street") and valley.ui.second.text.contains("Back to Reedbank"), "both roads are signposted and have clear destinations")
	_tap(valley.ui.first)
	await process_frame
	await process_frame
	await process_frame
	var returned = current_scene
	_check(returned != null and returned.name == "DaturaStreet", "the road action returns to Datura")
	if returned == null or returned.name != "DaturaStreet":
		return
	_check(Vector2(returned.actor.position.x, returned.actor.position.z).distance_to(World.TRAIL) < 1.25, "returning lands at the Datura trailhead")
	_check(returned.world.mill_delivery.visible and not returned.world.grove_saplings.visible, "a previously saved choice shows up when you return")
	_check(FileAccess.get_file_as_string(path) == datura_before and FileAccess.get_file_as_string(valley_path) == valley_before, "walking between scenes does not rewrite either checkpoint")
	current_scene = null
	returned.free()

func _check_earlier_checkpoint(scene: PackedScene) -> void:
	var path := "user://test_datura_old_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 1, "state": {"ready": 0, "watered": false, "basket": false, "shared": true, "ledger": 3, "archive": true, "bank": 2, "repair": true}}))
	file.close()
	var game = scene.instantiate()
	game.path = path
	root.add_child(game)
	_check(game.level() == 4 and game.world.lamp_wire.visible and game.world.footpath.visible, "an earlier campaign keeps its original repairs and picks up the new guided quests")
	game.free()
	DirAccess.remove_absolute(path)

func _hold(game, seconds: float) -> void:
	for unused in range(ceili(seconds * 60.0)):
		game.walk(Vector2.ZERO, 1.0 / 60.0)

func _walk(game, target: Vector2) -> void:
	for step in range(480):
		var offset: Vector2 = target - Vector2(game.actor.position.x, game.actor.position.z)
		if offset.length() < 0.13:
			return
		game.walk(offset.limit_length(), 1.0 / 60.0)
	_check(false, "walk to %s" % str(target))

func _key(code: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = code
	press.pressed = true
	root.push_input(press, true)
	var release := press.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release, true)

func _tap(button: Button) -> void:
	var press := InputEventScreenTouch.new()
	press.position = button.get_global_rect().get_center()
	press.pressed = true
	root.push_input(press, true)
	var release := press.duplicate() as InputEventScreenTouch
	release.pressed = false
	root.push_input(release, true)

func _check(ok: bool, words: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL " + words)
