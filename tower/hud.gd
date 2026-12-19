extends CanvasLayer

signal command_requested(command: int)

var title: Label
var detail: Label
var return_summary: Label
var notice: Label
var alert: Label
var instruction: Label
var primary: Button
var pause_button: Button
var interrupt_button: Button
var replay_button: Button
var trial_picker: HBoxContainer
var skill_row: HBoxContainer
var trials: Array[Button] = []
var actors: Array[Button] = []
var abilities: Array[Button] = []
var buttons: Array[Button] = []
var action_finger := -1
var touch_button: Button

func _ready() -> void:
	var theme := Theme.new()
	theme.default_font_size = 22
	var panel := _style("111922", "8b7558")
	theme.set_stylebox("panel", "PanelContainer", panel)
	theme.set_stylebox("normal", "Button", _style("284049", "83ae9f"))
	theme.set_stylebox("hover", "Button", _style("365963", "d1cc9d"))
	theme.set_stylebox("pressed", "Button", _style("496e70", "f3d39c"))
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.theme = theme
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var top_left := _panel(layer, Control.PRESET_TOP_LEFT, Vector4(18, 16, 482, 18))
	title = _label(top_left, "RUINED TOWER", 22)
	title.modulate = Color("f3cc8a")
	detail = _label(top_left, "", 18)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return_summary = _label(top_left, "", 18)
	return_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return_summary.add_theme_color_override("font_color", Color("b9e6d3"))
	notice = _label(top_left, "", 18)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.modulate = Color("ffb691")
	alert = _label(top_left, "", 20)
	alert.modulate = Color("ffb691")

	var top_right := _panel(layer, Control.PRESET_TOP_RIGHT, Vector4(-500, 16, -18, 18))
	trial_picker = HBoxContainer.new()
	top_right.add_child(trial_picker)
	var trial_names := ["Gate", "Ambush", "Hex", "Warden"]
	for index in trial_names.size():
		var trial := _button(trial_picker, 30 + index, trial_names[index])
		trial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		trials.append(trial)
	for member in 4:
		actors.append(_button(top_right, member, ""))
	_button(top_right, 26, "Tactics / Why?")

	var bottom_right := _panel(layer, Control.PRESET_BOTTOM_RIGHT, Vector4(-672, -135, -18, -18))
	var encounter_row := HBoxContainer.new()
	bottom_right.add_child(encounter_row)
	primary = _button(encounter_row, 22, "Begin encounter")
	primary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_button = _button(encounter_row, 25, "Replay this trial")
	skill_row = HBoxContainer.new()
	bottom_right.add_child(skill_row)
	for slot in 3:
		abilities.append(_button(skill_row, 10 + slot, ""))
		abilities.back().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var orders := HBoxContainer.new()
	bottom_right.add_child(orders)
	pause_button = _button(orders, 20, "Pause")
	interrupt_button = _button(orders, 21, "Interrupt")
	_button(orders, 24, "Rotate")
	_button(orders, 23, "Reedbank")
	instruction = _label(layer, "", 18)
	instruction.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	instruction.offset_left = 22
	instruction.offset_top = -63
	instruction.offset_bottom = -16
	instruction.mouse_filter = Control.MOUSE_FILTER_IGNORE
	instruction.add_theme_color_override("font_outline_color", Color("101725"))
	instruction.add_theme_constant_override("outline_size", 8)

func update_state(model, begun: bool, summary: String = "", warning: String = "", finished_all: bool = false) -> void:
	var touch := DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	title.text = "%d  ·  %s" % [model.encounter_index + 1, model.encounter_name]
	detail.text = model.encounter_hint if model.feed.is_empty() else model.feed.back()
	return_summary.text = summary
	return_summary.visible = (not begun or model.outcome != &"live") and not summary.is_empty()
	notice.text = warning
	notice.visible = not warning.is_empty()
	alert.text = ""
	for cast in model.telegraphs:
		var kind: StringName = cast["kind"]
		var foe = model.find_enemy(int(cast["source"]))
		if foe:
			alert.text = "%s  ·  %s  %.1fs" % [foe.title, model.cast_label(kind), float(cast["remaining"])]
			if kind == &"summon":
				break
	alert.visible = not alert.text.is_empty()
	trial_picker.visible = not begun or model.outcome != &"live"
	for index in trials.size():
		trials[index].disabled = index == model.encounter_index

	for member in 4:
		var person = model.party[member]
		var suffix := ("  ·  Lead" if model.active == member else "")
		var prefix := "" if touch else "%d  ·  " % (member + 1)
		actors[member].text = "%s%s  ·  %d/%d HP  ·  %d F%s" % [prefix, person.title, ceili(person.hp), ceili(person.max_hp), floori(person.focus_points), suffix]
		actors[member].disabled = not person.alive
		actors[member].modulate = Color("f5e4b1") if member == model.active else Color.WHITE
	for slot in 3:
		var seconds: float = model.party[model.active].cooldowns[slot]
		var prefix: String = "" if touch else ["Q  ", "E  ", "R  "][slot]
		var suffix := "  %ds" % ceili(seconds) if seconds > 0.0 else ""
		if model.paused and model.orders.has(model.active) and model.orders[model.active].x == slot:
			suffix = "  ·  Queued"
		abilities[slot].text = prefix + model.ABILITIES[model.active][slot] + suffix
		abilities[slot].disabled = not begun or model.outcome != &"live" or seconds > 0.0 or not model.can_spend(model.active, slot)
	pause_button.text = ("Resume orders" if model.paused else "Tactical pause") if touch else ("Space  ·  Resume" if model.paused else "Space  ·  Pause")
	skill_row.visible = begun and model.outcome == &"live"
	pause_button.visible = skill_row.visible
	interrupt_button.text = "Interrupt" if touch else "F  ·  Interrupt"
	interrupt_button.visible = skill_row.visible
	interrupt_button.disabled = not model.interrupt_available()
	primary.visible = not begun or model.outcome != &"live"
	replay_button.visible = model.outcome == &"won"
	if not begun:
		primary.text = "Begin encounter" if touch else "Enter  ·  Begin encounter"
	elif model.outcome == &"lost":
		primary.text = "Retry from checkpoint"
	elif model.outcome == &"won":
		primary.text = "Replay trials" if finished_all else "Next encounter"
	instruction.text = "Drag left  ·  Tap a foe to focus" if touch else "WASD / arrows  ·  Click a foe to focus\nWheel to zoom  ·  C to rotate"

func _panel(parent: Control, anchor: Control.LayoutPreset, offsets: Vector4) -> VBoxContainer:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	panel.set_anchors_and_offsets_preset(anchor)
	if anchor in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT]:
		panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	if anchor == Control.PRESET_BOTTOM_RIGHT:
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_left = offsets.x
	panel.offset_top = offsets.y
	panel.offset_right = offsets.z
	panel.offset_bottom = offsets.w
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)
	return column

func _label(parent: Control, word: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = word
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Control, kind: int, words: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size.y = 44
	button.focus_mode = Control.FOCUS_NONE
	button.text = words
	button.pressed.connect(func() -> void: command_requested.emit(kind))
	parent.add_child(button)
	buttons.append(button)
	return button

func _style(fill: String, border: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(border)
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and action_finger == -1:
			for button in buttons:
				if button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
					action_finger = event.index
					touch_button = button
					get_viewport().set_input_as_handled()
					break
		elif event.index == action_finger:
			var button := touch_button
			_release()
			get_viewport().set_input_as_handled()
			if not event.canceled and not button.disabled and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
				button.pressed.emit()
	elif event is InputEventScreenDrag and event.index == action_finger:
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_release()

func _release() -> void:
	action_finger = -1
	touch_button = null
