extends CanvasLayer

signal accepted(setups: Array, note: String)

const Kits = preload("res://tower/loadouts.gd")
const Combat = preload("res://tower/combat.gd")
const Profile = preload("res://tower/profile.gd")
const CONDITIONS := ["Ally below", "Poisoned ally", "Enemy casting", "Nearest enemy", "Marked enemy", "Focus above"]
const THRESHOLDS := [25, 35, 50, 61, 70, 85, 100]
const RESERVES := [0, 20, 35, 50, 75, 100]

var setups: Array[Dictionary] = []
var recent: Array[String] = []
var member := 0
var gear_locked := false
var role_buttons: Array[Button] = []
var row_controls: Array[Dictionary] = []
var input_buttons: Array[Button] = []
var gear_button: Button
var gear_detail: Label
var reserve_button: Button
var add_button: Button
var why: Label
var note: LineEdit
var done_button: Button
var touch_index := -1
var touch_button: Button

func _ready() -> void:
	layer = 3
	var theme := Theme.new()
	theme.default_font_size = 22
	theme.set_stylebox("panel", "PanelContainer", _style("171f29", "8b735b"))
	theme.set_stylebox("normal", "Button", _style("263944", "738886"))
	theme.set_stylebox("hover", "Button", _style("3b5358", "ded1a1"))
	theme.set_stylebox("pressed", "Button", _style("4d6865", "ded1a1"))
	var panel := PanelContainer.new()
	add_child(panel)
	panel.theme = theme
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 24
	panel.offset_right = -24
	panel.offset_top = 18
	panel.offset_bottom = -18
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 11)
	panel.add_child(stack)

	var heading := HBoxContainer.new()
	stack.add_child(heading)
	var title := _label(heading, "Party tactics", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done_button = _button(heading, "Save and close", _commit)

	var roles := HBoxContainer.new()
	stack.add_child(roles)
	for index in Combat.ROLES.size():
		var pick := _button(roles, Combat.ROLES[index], _select.bind(index))
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick.toggle_mode = true
		role_buttons.append(pick)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	stack.add_child(columns)
	var rule_column := VBoxContainer.new()
	rule_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(rule_column)
	_label(rule_column, "Companions try these rules in order.", 21)

	var presets := HBoxContainer.new()
	rule_column.add_child(presets)
	for index in range(3):
		_button(presets, ["Default", "Proactive", "Manual abilities"][index], _preset.bind(index))
	for index in range(4):
		var row := HBoxContainer.new()
		rule_column.add_child(row)
		var condition := _button(row, "", _edit_rule.bind(index, &"condition"))
		condition.custom_minimum_size.x = 200.0
		var threshold := _button(row, "", _edit_rule.bind(index, &"threshold"))
		var action := _button(row, "", _edit_rule.bind(index, &"slot"))
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var up := _button(row, "Up", _move_rule.bind(index))
		var remove := _button(row, "Remove", _remove_rule.bind(index))
		row_controls.append({"row": row, "condition": condition, "threshold": threshold, "action": action, "up": up, "remove": remove})

	var rule_footer := HBoxContainer.new()
	rule_column.add_child(rule_footer)
	add_button = _button(rule_footer, "Add rule", _add_rule)
	reserve_button = _button(rule_footer, "", _cycle_reserve)

	var information := VBoxContainer.new()
	information.custom_minimum_size.x = 332.0
	columns.add_child(information)
	_label(information, "Equipment", 24)
	gear_button = _button(information, "", _cycle_gear)
	gear_detail = _wrap(information)
	_label(information, "Why did they act?", 24)
	why = _wrap(information)
	_label(information, "Note for next time", 24)
	note = LineEdit.new()
	note.placeholder_text = "Optional"
	note.max_length = Profile.NOTE_LIMIT
	information.add_child(note)
	hide()

func open(model: Combat, current_note: String, equipment_locked: bool) -> void:
	setups.assign(model.loadouts.duplicate(true))
	recent.assign(model.decisions)
	member = model.active
	gear_locked = equipment_locked
	note.text = current_note
	show()
	_refresh()
	if not OS.has_feature("mobile"):
		done_button.grab_focus()

func _commit() -> void:
	note.release_focus()
	hide()
	accepted.emit(setups, note.text)

func _select(index: int) -> void:
	member = index
	_refresh()

func _preset(index: int) -> void:
	var gear := int(setups[member]["gear"])
	setups[member] = Kits.preset(member, index)
	setups[member]["gear"] = gear
	_refresh()

func _cycle_gear() -> void:
	if gear_locked:
		return
	setups[member]["gear"] = (int(setups[member]["gear"]) + 1) % 3
	_refresh()

func _cycle_reserve() -> void:
	setups[member]["reserve"] = _next(RESERVES, int(setups[member]["reserve"]))
	_refresh()

func _add_rule() -> void:
	var rules: Array = setups[member]["rules"]
	if rules.size() < 4:
		rules.append({"condition": "nearby", "threshold": 50, "slot": 0})
	_refresh()

func _remove_rule(index: int) -> void:
	setups[member]["rules"].remove_at(index)
	_refresh()

func _move_rule(index: int) -> void:
	if index > 0:
		var rules: Array = setups[member]["rules"]
		var row: Dictionary = rules.pop_at(index)
		rules.insert(index - 1, row)
	_refresh()

func _edit_rule(index: int, kind: StringName) -> void:
	var rule: Dictionary = setups[member]["rules"][index]
	match kind:
		&"condition":
			var next := (_condition_index(str(rule["condition"])) + 1) % CONDITIONS.size()
			rule["condition"] = Kits.CONDITIONS[next]["id"]
		&"threshold":
			rule["threshold"] = _next(THRESHOLDS, int(rule["threshold"]))
		&"slot":
			rule["slot"] = (int(rule["slot"]) + 1) % 3
	_refresh()

func _condition_index(id: String) -> int:
	for index in Kits.CONDITIONS.size():
		if Kits.CONDITIONS[index]["id"] == id:
			return index
	return 0

func _next(choices: Array, current: int) -> int:
	for number: int in choices:
		if number > current:
			return number
	return choices[0]

func _refresh() -> void:
	var setup := setups[member]
	var gear: Dictionary = Kits.GEAR[member][int(setup["gear"])]
	var rules: Array = setup["rules"]
	for index in role_buttons.size():
		role_buttons[index].set_pressed_no_signal(index == member)
	for index in row_controls.size():
		var controls := row_controls[index]
		controls["row"].visible = index < rules.size()
		if index >= rules.size():
			continue
		var item: Dictionary = rules[index]
		var id := str(item["condition"])
		controls["condition"].text = "%d. %s" % [index + 1, CONDITIONS[_condition_index(id)]]
		controls["threshold"].visible = id in ["injured", "focus"]
		controls["threshold"].text = "%d%%" % int(item["threshold"])
		controls["action"].text = Combat.ABILITIES[member][int(item["slot"])]
		controls["up"].disabled = index == 0
	gear_button.text = str(gear["name"])
	gear_button.disabled = gear_locked
	gear_detail.text = str(gear["description"])
	if gear_locked:
		gear_detail.text += " Change gear between trials."
	reserve_button.text = "Keep %d%% Focus" % int(setup["reserve"])
	add_button.disabled = rules.size() >= 4
	why.text = recent[member] if not recent[member].is_empty() else "No ability used in this trial yet."

func _button(parent: Control, label: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = 45
	button.focus_mode = Control.FOCUS_ALL
	button.pressed.connect(action)
	parent.add_child(button)
	input_buttons.append(button)
	return button

func _label(parent: Control, words: String, font: int) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", font)
	parent.add_child(label)
	return label

func _wrap(parent: Control) -> Label:
	var label := _label(parent, "", 19)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.modulate = Color("dbe4db")
	return label

func _style(fill: String, stroke: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(stroke)
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.content_margin_left = 13
	style.content_margin_right = 13
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		if not note.get_global_rect().has_point(event.position):
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and touch_index == -1:
			for button in input_buttons:
				if button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
					touch_index = event.index
					touch_button = button
					get_viewport().set_input_as_handled()
					break
		elif event.index == touch_index:
			var button := touch_button
			_release()
			get_viewport().set_input_as_handled()
			if not event.canceled and not button.disabled and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
				button.pressed.emit()
	elif event is InputEventScreenDrag and event.index == touch_index:
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_release()

func _release() -> void:
	touch_index = -1
	touch_button = null

