extends Control

@onready var party := $"../Party"
var buttons: Array[Button] = []
var finger := -1
var origin := Vector2.ZERO
var stick := Vector2.ZERO
var direction: Vector2:
	get:
		if finger >= 0: return stick
		var x := int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A))
		var y := int(Input.is_physical_key_pressed(KEY_S)) - int(Input.is_physical_key_pressed(KEY_W))
		return (Vector2(x,y) + Input.get_vector("ui_left","ui_right","ui_up","ui_down")).limit_length()

func _ready() -> void:
	var row := HBoxContainer.new()
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_top = -98
	row.offset_bottom = -24
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",12)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	for i in 4:
		var b := Button.new()
		b.custom_minimum_size = Vector2(214,74)
		b.focus_mode = FOCUS_NONE
		b.text = "%d   %s" % [i+1, party.ROLES[i]]
		b.add_theme_font_size_override("font_size",23)
		b.pressed.connect(choose.bind(i))
		buttons.append(b)
		row.add_child(b)
	choose(0)

func choose(index: int) -> void:
	party.select_member(index)
	for i in 4:
		var style := StyleBoxFlat.new()
		var accent := Color(party.COLORS[i])
		style.bg_color = accent if index == i else Color("101b2df5")
		style.border_color = accent
		style.border_width_bottom = 4
		style.set_corner_radius_all(12)
		var ink := Color("101b2d") if index == i else accent
		for state in ["normal","hover","pressed"]:
			buttons[i].add_theme_stylebox_override(state,style)
			buttons[i].add_theme_color_override("font_"+state+"_color",ink)
		buttons[i].add_theme_color_override("font_color",ink)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			choose(event.keycode - KEY_1)
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			for i in 4:
				if buttons[i].get_global_rect().has_point(event.position):
					choose(i)
					get_viewport().set_input_as_handled()
					return
			if finger == -1 and event.position.x < size.x * 0.55:
				finger = event.index
				origin = event.position
				queue_redraw()
		elif event.index == finger:
			release_stick()
	elif event is InputEventScreenDrag and event.index == finger:
		var shift: Vector2 = event.position - origin
		stick = (shift/78.0).limit_length() if shift.length() > 9 else Vector2.ZERO
		queue_redraw()

func release_stick() -> void:
	finger = -1
	stick = Vector2.ZERO
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_stick()

func _draw() -> void:
	if finger >= 0:
		draw_circle(origin,78,Color("10203988"))
		draw_arc(origin,78,0,TAU,60,Color("fff1bda0"),3,true)
		draw_circle(origin+stick*78,31,Color("fff1bdcc"))
	var caption := "Drag left side to move    /    Tap a role to switch" if DisplayServer.is_touchscreen_available() else "WASD   Move     /     1 – 4   Switch party member"
	draw_rect(Rect2(size.x/2-270,18,540,44),Color("101b2dda"))
	draw_string(ThemeDB.fallback_font,Vector2(0,48),caption,HORIZONTAL_ALIGNMENT_CENTER,size.x,20,Color("fff2ce"))
