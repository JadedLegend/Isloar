extends "res://tests/movement.gd"

func run(world) -> bool:
	if not world.has_node("Controls"):
		check(false, "Missing controls")
		return true
	var c = world.get_node("Controls")
	var p = world.get_node("Party")
	var key := InputEventKey.new()
	key.keycode = KEY_4
	key.pressed = true
	root.push_input(key, true)
	check(p.active == 3, "Number key switches")
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(120,400)
	touch.pressed = true
	root.push_input(touch, true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(240,400)
	root.push_input(drag, true)
	check(c.direction == Vector2.RIGHT, "Stick drag")
	for i in 4:
		var rect: Rect2 = c.buttons[i].get_global_rect()
		check(root.get_visible_rect().encloses(rect), "Button in view")
		var tap := InputEventScreenTouch.new()
		tap.index = 1
		tap.position = rect.get_center()
		tap.pressed = true
		root.push_input(tap, true)
		tap.pressed = false
		root.push_input(tap, true)
		check(p.active == i and c.direction == Vector2.RIGHT, "Switch while moving")
	c.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(c.direction == Vector2.ZERO, "Interrupted stick stops")
	return true
