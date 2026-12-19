extends SceneTree

func _initialize() -> void:
	await process_frame
	var scene = load("res://ferry/present.tscn").instantiate()
	root.add_child(scene)
	var passed := await crossing(scene)
	scene.free()
	print("Crossing passed: ", passed)
	quit(0 if passed else 1)

func crossing(scene) -> bool:
	if not scene.has_method("move_traveler"):
		print("Missing solo movement")
		return false
	scene.activate()
	if scene.open:
		print("reach with span closed", scene.hero.position)
		return false
	for i in 100: scene.move_traveler(Vector2.UP, 0.02)
	if scene.hero.position.z < 0 or not scene.in_reach():
		print("touch movement", scene.hero.position)
		return false
	var tap := InputEventScreenTouch.new()
	tap.position = Vector2(300,340)
	tap.pressed = true
	root.push_input(tap,true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(300,220)
	root.push_input(drag,true)
	if scene.stick != Vector2.UP:
		print("focus reset", scene.hero.position)
		return false
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	if scene.stick != Vector2.ZERO:
		print("signal key", scene.hero.position)
		return false
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.pressed = true
	root.push_input(e,true)
	if not scene.open:
		print("blocked while lowering", scene.hero.position)
		return false
	scene.move_traveler(Vector2.UP, 0.1)
	if scene.hero.position.z < 0:
		print("far bank arrival", scene.hero.position)
		return false
	for i in 310: scene.move_traveler(Vector2.UP, 0.02)
	if not scene.arrived:
		print("failed at 38", scene.hero.position)
		return false
	for i in 310: scene.move_traveler(Vector2.DOWN, 0.02)
	return scene.hero.position.z > 2 and scene.arrived

