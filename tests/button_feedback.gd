extends SceneTree

const FieldUI = preload("res://opening/ui.gd")
const TowerHUD = preload("res://tower/hud.gd")
const TacticsBook = preload("res://tower/tactics_book.gd")
const Combat = preload("res://tower/combat.gd")
const ActionButton = preload("res://ui/action_button.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var field := FieldUI.new()
	field.place_title = "DATURA STREET  /  THE PRESENT"
	root.add_child(field)
	field.update_content("Ask Mina about the delivery book", "", "", ["Talk to Mina"])
	await _play_button(field.first, "Datura / Reedbank / Hollowmere")
	field.free()

	var hud := TowerHUD.new()
	root.add_child(hud)
	var model := Combat.new()
	model.reset(0)
	hud.update_state(model, false, "", "", false)
	await _play_button(hud.primary, "Tower trial")
	hud.free()

	var book := TacticsBook.new()
	root.add_child(book)
	book.open(model, "", false)
	await _play_button(book.reserve_button, "Tactics")
	book.free()

	print("Button feedback: %d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)

func _play_button(button: ActionButton, screen: String) -> void:
	await process_frame
	await process_frame
	var area := button.get_global_rect()
	var at := area.get_center()
	var outside := Vector2(-10, -10)
	var activations := [0]
	button.pressed.connect(func() -> void: activations[0] += 1)
	var hover := button.get_theme_stylebox("hover")
	var inset := button.get_theme_stylebox("pressed")
	_check(hover != inset, screen + ": hover and press are distinct")
	_touch(at, true)
	_check(button.touch_down and button.get_theme_stylebox("normal") == inset, screen + ": fingertip shows the inset")
	_check(activations[0] == 0 and button.get_global_rect() == area, screen + ": press neither activates nor moves the target")
	if OS.has_environment("ISLOAR_CAPTURE_DIR"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("ISLOAR_CAPTURE_DIR") + "/pressed-%d.png" % checks)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = outside
	root.push_input(drag, true)
	_check(not button.touch_down, screen + ": drag off removes the inset")
	_touch(outside, false)
	_check(activations[0] == 0 and not button.release_cue.visible, screen + ": release outside is silent")
	_touch(at, true)
	_touch(at, false, true)
	_check(activations[0] == 0 and not button.touch_down, screen + ": canceled gesture clears the press")
	_touch(at, true)
	_touch(at, false)
	_check(activations[0] == 1 and button.release_cue.visible, screen + ": valid tap activates once with visible feedback")
	_mouse(at, true, InputEvent.DEVICE_ID_EMULATION)
	_mouse(at, false, InputEvent.DEVICE_ID_EMULATION)
	_check(activations[0] == 1, screen + ": emulated click cannot activate again")
	_mouse(at, true)
	_check(button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED], screen + ": mouse shows a pressed state")
	_mouse(at, false)
	_check(activations[0] == 2 and button.release_cue.visible, screen + ": mouse release plays the same cue")
	await create_timer(0.25).timeout
	_check(not button.release_cue.visible and not button.touch_down, screen + ": repeated clicks settle")
	button.disabled = true
	_touch(at, true)
	_touch(at, false)
	_check(activations[0] == 2 and not button.release_cue.visible and not button.touch_down, screen + ": disabled button stays quiet")
	button.disabled = false
	_touch(at, true)
	button.hide()
	_check(not button.touch_down and not button.release_cue.visible, screen + ": hiding clears the cue")
	_touch(at, false)

func _touch(at: Vector2, down: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 1
	event.position = at
	event.pressed = down
	event.canceled = canceled
	root.push_input(event, true)

func _mouse(at: Vector2, down: bool, device := 0) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = down
	event.device = device
	root.push_input(event, true)

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
