extends Button

var touch_down := false
var release_cue: Panel
var release_tween: Tween

static func style_theme(theme: Theme, horizontal: float, vertical: float) -> void:
	var face := StyleBoxFlat.new()
	face.set_corner_radius_all(8)
	face.set_border_width_all(1)
	face.content_margin_left = horizontal
	face.content_margin_right = horizontal
	face.content_margin_top = vertical
	face.content_margin_bottom = vertical
	var faces := {
		"normal": ["253b43", "83ae9f", 1, 3],
		"hover": ["315158", "bad5bf", 1, 3],
		"pressed": ["162c32", "f3cc8a", 3, 1],
		"disabled": ["202a30", "56666a", 1, 1],
	}
	for state: String in faces:
		var spec: Array = faces[state]
		var style := face.duplicate() as StyleBoxFlat
		style.bg_color = Color(spec[0])
		style.border_color = Color(spec[1])
		style.border_width_top = spec[2]
		style.border_width_bottom = spec[3]
		theme.set_stylebox(state, "Button", style)
	theme.set_color("font_color", "Button", Color("f1f4e9"))
	theme.set_color("font_hover_color", "Button", Color("ffffff"))
	theme.set_color("font_pressed_color", "Button", Color("fff1d0"))
	theme.set_color("font_disabled_color", "Button", Color("a3b0b3"))

func _ready() -> void:
	var border := StyleBoxFlat.new()
	border.draw_center = false
	border.border_color = Color("f3cc8a")
	border.set_border_width_all(2)
	border.set_corner_radius_all(8)
	release_cue = Panel.new()
	release_cue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	release_cue.add_theme_stylebox_override("panel", border)
	add_child(release_cue)
	release_cue.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	release_cue.hide()
	pressed.connect(_acknowledge)
	visibility_changed.connect(_reset_if_hidden)

func set_touch_down(down: bool) -> void:
	down = down and not disabled and is_visible_in_tree()
	if touch_down == down:
		return
	touch_down = down
	if down:
		_clear_release_cue()
		var inset := get_theme_stylebox("pressed")
		for state: String in ["normal", "hover"]:
			add_theme_stylebox_override(state, inset)
	else:
		for state: String in ["normal", "hover"]:
			remove_theme_stylebox_override(state)

func _acknowledge() -> void:
	if disabled or not is_visible_in_tree():
		return
	_clear_release_cue()
	release_cue.modulate.a = 0.9
	release_cue.show()
	release_tween = create_tween().set_ignore_time_scale(true)
	release_tween.tween_property(release_cue, "modulate:a", 0.0, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	release_tween.tween_callback(release_cue.hide)

func _clear_release_cue() -> void:
	if release_tween and release_tween.is_valid():
		release_tween.kill()
	release_cue.hide()

func _reset_if_hidden() -> void:
	if not is_visible_in_tree():
		set_touch_down(false)
		_clear_release_cue()
