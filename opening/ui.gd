extends CanvasLayer

signal choice_requested(slot: int)
signal switch_requested

var place_title := "REEDBANK  /  THE PRESENT"
var place: Label
var objective: Label
var status: Label
var switcher: Button
var first: Button
var second: Button
var third: Button
var root_layer: Control
const Stick = preload("res://opening/stick.gd")
var controls: Label
var action_panel: PanelContainer
var action_finger := -1
var touch_button: Button

func _ready() -> void:
	var theme := Theme.new()
	theme.default_font_size = 23
	var card := StyleBoxFlat.new()
	card.bg_color = Color(0.055, 0.071, 0.09, 0.94)
	card.border_color = Color("7c674c")
	card.set_border_width_all(1)
	card.set_corner_radius_all(8)
	card.content_margin_left = 16
	card.content_margin_right = 16
	card.content_margin_top = 10
	card.content_margin_bottom = 10
	theme.set_stylebox("panel", "PanelContainer", card)
	var button_style := card.duplicate() as StyleBoxFlat
	button_style.bg_color = Color("253b43")
	button_style.border_color = Color("91c8b6")
	theme.set_stylebox("normal", "Button", button_style)
	var hover := button_style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("385c61")
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", hover)

	var layer := Control.new()
	root_layer = layer
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.theme = theme

	var introduction := PanelContainer.new()
	layer.add_child(introduction)
	introduction.offset_left = 22
	introduction.offset_top = 20
	introduction.offset_right = 525
	introduction.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var headings := VBoxContainer.new()
	introduction.add_child(headings)
	place = Label.new()
	place.text = place_title
	place.add_theme_color_override("font_color", Color("e8bb81"))
	place.add_theme_font_size_override("font_size", 18)
	headings.add_child(place)
	objective = Label.new()
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headings.add_child(objective)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", Color("cad9d6"))
	status.add_theme_font_size_override("font_size", 18)
	headings.add_child(status)

	switcher = Button.new()
	layer.add_child(switcher)
	switcher.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	switcher.offset_left = -306
	switcher.offset_right = -22
	switcher.offset_top = 20
	switcher.offset_bottom = 74
	switcher.focus_mode = Control.FOCUS_NONE
	switcher.pressed.connect(func() -> void: switch_requested.emit())
	switcher.hide()

	action_panel = PanelContainer.new()
	layer.add_child(action_panel)
	action_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	action_panel.offset_left = -455
	action_panel.offset_right = -22
	action_panel.offset_top = -188
	action_panel.offset_bottom = -22
	action_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	action_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var options := VBoxContainer.new()
	options.add_theme_constant_override("separation", 9)
	options.alignment = BoxContainer.ALIGNMENT_END
	action_panel.add_child(options)
	first = _button(options, 0)
	second = _button(options, 1)
	third = _button(options, 2)
	third.hide()
	action_panel.hide()

	controls = Label.new()
	layer.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.offset_left = 24
	controls.offset_bottom = -22
	controls.offset_top = -59
	controls.text = "Move  ·  WASD / arrows" if not _touch() else "Drag on the left to move"
	controls.add_theme_color_override("font_outline_color", Color("131a23"))
	controls.add_theme_constant_override("outline_size", 8)

func attach_movement(input: Node) -> void:
	if not _touch():
		return
	var thumbstick := Stick.new()
	thumbstick.input = input
	root_layer.add_child(thumbstick)
	root_layer.move_child(thumbstick, 0)
	thumbstick.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _button(parent: Control, slot: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size.y = 52
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	button.pressed.connect(func() -> void: choice_requested.emit(slot))
	return button

func update_content(goal: String, news: String, lead: String, options: PackedStringArray) -> void:
	objective.text = goal
	status.text = news
	status.visible = not news.is_empty()
	switcher.visible = not lead.is_empty()
	if switcher.visible:
		switcher.text = ("Tab  ·  " if not _touch() else "") + "Leading: " + lead
	action_panel.visible = not options.is_empty()
	action_panel.offset_left = -455.0 if options.size() > 1 else -375.0
	action_panel.offset_top = -91.0 - 57.0 * maxi(0, options.size() - 1)
	first.visible = options.size() > 0
	second.visible = options.size() > 1
	third.visible = options.size() > 2
	if first.visible:
		first.text = ("E  ·  " if not _touch() else "") + options[0]
	if second.visible:
		second.text = ("F  ·  " if not _touch() else "") + options[1]
	if third.visible:
		third.text = ("R  ·  " if not _touch() else "") + options[2]

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and action_finger == -1:
			for button in [first, second, third, switcher]:
				if button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
					action_finger = event.index
					touch_button = button
					get_viewport().set_input_as_handled()
					break
		elif event.index == action_finger:
			var button := touch_button
			_clear_touch()
			get_viewport().set_input_as_handled()
			if not event.canceled and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
				button.pressed.emit()
	elif event is InputEventScreenDrag and event.index == action_finger:
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_clear_touch()

func _clear_touch() -> void:
	action_finger = -1
	touch_button = null

func _touch() -> bool:
	return DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
