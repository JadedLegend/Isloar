extends RefCounted

const ActionButton = preload("res://ui/action_button.gd")

var finger := -1
var button: ActionButton

# These screens handle native touch separately so a movement finger and a button
# finger can coexist. Keep activation on release, like a normal mouse click.
func handle(event: InputEvent, buttons: Array, viewport: Viewport) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and finger == -1:
			for candidate: ActionButton in buttons:
				if _contains(candidate, event.position):
					finger = event.index
					button = candidate
					button.set_touch_down(true)
					viewport.set_input_as_handled()
					return
		elif event.index == finger and (not event.pressed or event.canceled):
			var target := button
			cancel()
			viewport.set_input_as_handled()
			if not event.canceled and _contains(target, event.position) and not target.disabled:
				target.pressed.emit()
	elif event is InputEventScreenDrag and event.index == finger:
		if is_instance_valid(button):
			button.set_touch_down(_contains(button, event.position))
		viewport.set_input_as_handled()

func cancel() -> void:
	if is_instance_valid(button):
		button.set_touch_down(false)
	finger = -1
	button = null

func _contains(candidate: ActionButton, at: Vector2) -> bool:
	return is_instance_valid(candidate) and candidate.is_visible_in_tree() and candidate.get_global_rect().has_point(at)
