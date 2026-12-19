extends "res://opening/input.gd"

signal command_requested(command: int)
signal target_requested(point: Vector2)
signal zoom_requested(amount: float)

var left_dragged := false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode if event.physical_keycode else event.keycode
		match key:
			KEY_1, KEY_2, KEY_3, KEY_4:
				command_requested.emit(key - KEY_1)
			KEY_Q:
				command_requested.emit(10)
			KEY_E:
				command_requested.emit(11)
			KEY_R:
				command_requested.emit(12)
			KEY_SPACE:
				command_requested.emit(20)
			KEY_F:
				command_requested.emit(21)
			KEY_ENTER:
				command_requested.emit(22)
			KEY_ESCAPE:
				command_requested.emit(23)
			KEY_C:
				command_requested.emit(24)
			KEY_T:
				command_requested.emit(26)
		return
	if event is InputEventMouseButton:
		if not event.pressed or event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				target_requested.emit(event.position)
			MOUSE_BUTTON_WHEEL_UP:
				zoom_requested.emit(-1.0)
			MOUSE_BUTTON_WHEEL_DOWN:
				zoom_requested.emit(1.0)
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if event.position.x > get_viewport().get_visible_rect().size.x * 0.5:
				target_requested.emit(event.position)
				return
			if finger == -1:
				left_dragged = false
		elif event.index == finger and not event.canceled and not left_dragged:
			if event.position.distance_to(origin) <= 8.0:
				target_requested.emit(event.position)
	elif event is InputEventScreenDrag and event.index == finger:
		left_dragged = left_dragged or event.position.distance_to(origin) > 8.0
	super._unhandled_input(event)
