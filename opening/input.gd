extends Node

signal choice_requested(slot: int)
signal switch_requested

var finger := -1
var stick := Vector2.ZERO
var origin := Vector2.ZERO

func movement() -> Vector2:
	if finger >= 0:
		return stick
	var keys := Vector2(
		int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
	)
	return (keys + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")).limit_length()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode if event.physical_keycode else event.keycode
		match key:
			KEY_E, KEY_SPACE:
				choice_requested.emit(0)
			KEY_F:
				choice_requested.emit(1)
			KEY_R:
				choice_requested.emit(2)
			KEY_TAB, KEY_2:
				switch_requested.emit()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and finger == -1:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.5:
				finger = event.index
				origin = event.position
		elif event.index == finger:
			release_touch()
	elif event is InputEventScreenDrag and event.index == finger:
		var drag: Vector2 = event.position - origin
		stick = (drag / 72.0).limit_length() if drag.length() > 8.0 else Vector2.ZERO

func release_touch() -> void:
	finger = -1
	stick = Vector2.ZERO

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_touch()
