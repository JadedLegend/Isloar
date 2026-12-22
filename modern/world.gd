extends Node3D

const Craft = preload("res://ferry/harbor.gd")
enum Era { PRESENT, PAST, POSSIBLE }
const HOME := Vector2(2.5, 8.0)
const GARDEN := Vector2(-3.6, 7.0)
const MART := Vector2(-5.7, -5.4)
const LIBRARY := Vector2(5.55, -7.3)
const LAMP := Vector2(0.7, -2.6)
const TRAIL := Vector2(-10.05, -4.15)
const ERA_SITE := Vector2(0, -2.3)
const SHORTCUT_GATE := Rect2(-6.21, 3.66, 1.4, 0.29)

var craft := Craft.new()
var layers: Array[Node3D] = []
var barriers: Array[Rect2] = []
var seedlings: Node3D
var greens: Node3D
var irrigation: Node3D
var footpath: Node3D
var fence_gate: MeshInstance3D
var produce: Node3D
var mill_delivery: Node3D
var grove_saplings: Node3D
var lamp_head: MeshInstance3D
var lamp_wire: Node3D
var lamp_light: OmniLight3D
var librarian: Node3D
var service_arm: Node3D
var service_cue: Label3D
var environment: Environment
var era := Era.PRESENT
var repaired := false

func _ready() -> void:
	craft.add_child(craft.span)
	for name_part in ["Present", "Past", "Possible"]:
		var area := Node3D.new()
		area.name = name_part
		add_child(area)
		layers.append(area)
	_light()
	_town(layers[Era.PRESENT])
	_past(layers[Era.PAST])
	_possible(layers[Era.POSSIBLE])
	show_era(Era.PRESENT)

func _exit_tree() -> void:
	craft.free()

func show_era(value: Era) -> void:
	era = value
	for index in layers.size():
		layers[index].visible = index == era
	environment.fog_light_color = Color(["827c88", "819c86", "576f92"][era])
	environment.ambient_light_color = Color(["c4c8d9", "e1e7ce", "b9d8f4"][era])

func update_state(state: Dictionary, ripe: bool) -> void:
	repaired = state["repair"]
	lamp_wire.visible = repaired
	seedlings.visible = int(state["ready"]) > 0 and not ripe
	greens.visible = ripe
	irrigation.visible = int(state["bank"]) == 1
	footpath.visible = int(state["bank"]) == 2
	fence_gate.visible = not footpath.visible
	produce.visible = state["shared"]

func set_hollowmere_outcome(route: int) -> void:
	mill_delivery.visible = route in [1, 3]
	grove_saplings.visible = route in [2, 3]

func _process(_delta: float) -> void:
	if era == Era.PRESENT:
		var interval := fmod(float(Time.get_ticks_msec()) * 0.001, 5.4)
		var lit := repaired or interval < 3.6
		lamp_head.visible = lit
		lamp_light.visible = lit

func constrain(before: Vector2, next: Vector2, at_era: Era) -> Vector2:
	var limit := Rect2(-11.5, -12.5, 23.0, 25.0) if at_era == Era.PRESENT else Rect2(-6.2, -6.0, 12.4, 12.0)
	var point := next.clamp(limit.position, limit.end)
	if at_era != Era.PRESENT:
		return point
	for wall in barriers:
		if wall == SHORTCUT_GATE and footpath.visible:
			continue
		if wall.has_point(point):
			if not wall.has_point(Vector2(before.x, point.y)):
				point.x = before.x
			elif not wall.has_point(Vector2(point.x, before.y)):
				point.y = before.y
			else:
				point = before
	return point

func follow_target(follower: Vector2, leader: Vector2, at_era: Era) -> Vector2:
	if at_era != Era.PRESENT or (follower.y < 3.8) == (leader.y < 3.8):
		return leader
	var gate_x := 0.0
	var shortcut_x := SHORTCUT_GATE.get_center().x
	if footpath.visible and absf(follower.x - shortcut_x) + absf(leader.x - shortcut_x) < absf(follower.x) + absf(leader.x):
		gate_x = shortcut_x
	var direction := 1.0 if leader.y > 3.8 else -1.0
	if absf(follower.x - gate_x) > 0.48:
		return Vector2(gate_x, 3.8 - direction * 0.68)
	return Vector2(gate_x, 3.8 + direction * 0.68)

func show_service(running: bool, cue: String, windup: float) -> void:
	service_arm.rotation.y = -0.95 if not running else windup * 1.2
	service_cue.visible = running and not cue.is_empty() and era == Era.POSSIBLE
	service_cue.text = cue
	service_cue.modulate = Color("ffb86c") if cue == "GUARD NOW" else Color("e2f7ed")

func _town(town: Node3D) -> void:
	_box(town, Vector3(0, -0.32, -2.0), Vector3(50, 0.56, 40), "495c58")
	_box(town, Vector3(0, -0.023, -1.0), Vector3(27, 0.04, 3.6), "353f50")
	for z in [-3.25, 1.18]:
		_box(town, Vector3(0, 0.005, z), Vector3(27, 0.10, 1.0), "8b9199")
	for index in range(10):
		_box(town, Vector3(-12 + index * 2.55, 0.003, -1.0), Vector3(1.2, 0.012, 0.06), "cab896")
	for index in range(6):
		_box(town, Vector3(0, 0.015, -2.38 + index * 0.55), Vector3(1.69, 0.015, 0.23), "beafa1")
	_box(town, Vector3(0, -0.004, 4.5), Vector3(1.52, 0.05, 6.6), "a3947d")
	for interval in [Vector2(-12.75, -6.21), Vector2(-4.81, -1.35), Vector2(1.35, 12.75)]:
		var width: float = interval.y - interval.x
		_box(town, Vector3((interval.x + interval.y) * 0.5, 0.56, 3.8), Vector3(width, 1.07, 0.15), "716958")
		for picket in range(int(width / 1.3) + 1):
			_box(town, Vector3(interval.x + 0.09 + 1.26 * picket, 0.72, 3.8), Vector3(0.17, 1.44, 0.2), "8a7d6b")
		barriers.append(Rect2(interval.x, 3.66, width, 0.29))
	fence_gate = _box(town, Vector3(SHORTCUT_GATE.get_center().x, 0.56, 3.8), Vector3(1.4, 1.02, 0.14), "716958")
	barriers.append(SHORTCUT_GATE)
	_sign(town, "Residential lane", Vector3(-1.7, 1.65, 3.8), "f4cc94")

	_home(town)
	_box(town, Vector3(-3.6, 0.14, 6.18), Vector3(3.15, 0.30, 1.18), "917450")
	_box(town, Vector3(-3.6, 0.32, 6.18), Vector3(2.9, 0.09, 0.98), "493d34")
	_sign(town, "Garden", Vector3(GARDEN.x, 1.2, 6.25), "e5dbc1")
	seedlings = Node3D.new()
	greens = Node3D.new()
	irrigation = Node3D.new()
	footpath = Node3D.new()
	for variant in [seedlings, greens, irrigation, footpath]:
		town.add_child(variant)
	for index in range(6):
		var x := -4.66 + 0.41 * index
		craft.taper(seedlings, Vector3(x, 0.48, 6.18), 0.27, 0.10, 0.02, "769f6c", 5)
		craft.taper(greens, Vector3(x, 0.64, 6.18), 0.62, 0.19, 0.04, "92bd6c", 6)
		craft.taper(greens, Vector3(x + 0.095, 0.50, 6.05), 0.34, 0.09, 0.02, "aa4f59", 6)
	_box(irrigation, Vector3(-4.4, 0.035, 8.22), Vector3(3.2, 0.08, 0.5), "3d827e")
	for index in range(10):
		var reed := Vector3(-5.75 + 0.3 * index, 0.37, 8.27)
		craft.taper(irrigation, reed, 0.69, 0.062, 0.019, "93a778", 6)
	for index in range(9):
		_box(footpath, Vector3(SHORTCUT_GATE.get_center().x, 0.018, 2.0 + index * 0.55), Vector3(1.14, 0.072, 0.48), "aeb1b8")

	_building(town, MART + Vector2(0, -2.0), Vector3(5.1, 2.65, 3.6), "8a7372", "374457", "629799")
	_box(town, Vector3(MART.x, 2.52, MART.y - 0.13), Vector3(5.32, 0.38, 0.78), "567c81")
	_sign(town, "CORNER MINIMART", Vector3(MART.x, 2.96, MART.y), "ffd6a2")
	var mina := person(town, "92665f")
	mina.position = Vector3(MART.x - 1.01, 0, MART.y + 0.23)
	_sign(town, "Mina", mina.position + Vector3.UP * 1.8, "fff0d9")
	_box(town, Vector3(MART.x + 1.3, 0.22, MART.y + 0.37), Vector3(0.92, 0.44, 0.72), "85664e")
	produce = Node3D.new()
	town.add_child(produce)
	for index in range(4):
		craft.taper(produce, Vector3(MART.x + 1.02 + index * 0.18, 0.54, MART.y + 0.37), 0.30, 0.10, 0.026, "8cc17e", 6)

	_hollowmere_road(town)
	_building(town, LIBRARY + Vector2(0, -2.05), Vector3(5.6, 3.55, 3.7), "68777e", "373b57", "85a5bb")
	_box(town, Vector3(LIBRARY.x, 3.08, LIBRARY.y + 0.05), Vector3(5.85, 0.19, 1.0), "b9a388")
	_sign(town, "PUBLIC LIBRARY", Vector3(LIBRARY.x, 3.49, LIBRARY.y), "fde7c9")
	librarian = person(town, "7474a0")
	librarian.position = Vector3(LIBRARY.x + 1.15, 0, LIBRARY.y + 0.2)
	_sign(librarian, "Len", Vector3.UP * 1.8, "fff0d9")
	_box(town, Vector3(LIBRARY.x - 1.73, 0.58, LIBRARY.y + 0.16), Vector3(0.84, 1.16, 0.49), "484b64")
	_mark(town, Vector3(LIBRARY.x - 1.73, 1.29, LIBRARY.y + 0.18), 0.44)

	var post := Vector3(LAMP.x + 0.52, 0, LAMP.y)
	_box(town, post + Vector3.UP * 1.57, Vector3(0.13, 3.14, 0.13), "444456")
	_box(town, post + Vector3(-0.38, 3.13, 0), Vector3(0.89, 0.12, 0.14), "444456")
	lamp_head = _box(town, post + Vector3(-0.75, 3.04, 0), Vector3(0.58, 0.16, 0.36), "ffe2a6")
	lamp_wire = _box(town, post + Vector3(-0.09, 1.59, 0.06), Vector3(0.05, 2.88, 0.04), Craft.SIGNAL)
	lamp_light = OmniLight3D.new()
	lamp_light.position = lamp_head.position + Vector3.DOWN * 0.25
	lamp_light.light_color = Color("ffd2a0")
	lamp_light.omni_range = 6
	lamp_light.light_energy = 1.05
	town.add_child(lamp_light)

	for index in range(7):
		var x := -22.5 + index * 7.5
		var height := 3.3 + float(posmod(index * 7, 5))
		var block := Vector3(x, height * 0.5, -16.8 - float(index % 2) * 2.8)
		_box(town, block, Vector3(6.35, height, 4.8), "515b6d")
		_box(town, block + Vector3.UP * (height * 0.5 + 0.13), Vector3(6.55, 0.24, 5.0), "3d485b")
		for column in [-1, 0, 1]:
			_box(town, Vector3(x + 1.55 * column, height * 0.68, block.z + 2.42), Vector3(0.75, 0.68, 0.045), "7a8798" if column == 0 else "889095")
	var car := Vector3(-7.5, 0.45, -2.14)
	_box(town, car, Vector3(2.42, 0.50, 1.04), "88616d")
	_box(town, car + Vector3(0.06, 0.34, 0), Vector3(1.34, 0.36, 0.88), "435361")
	for wheel_x in [-0.75, 0.75]:
		for side in [-0.45, 0.45]:
			craft.taper(town, car + Vector3(wheel_x, -0.22, side), 0.24, 0.25, 0.25, "303642", 9).rotation.x = PI * 0.5

	for at in [Vector2(-9.3, 4.9), Vector2(-8.8, 9.6), Vector2(9.5, 4.1), Vector2(9.6, -6.2), Vector2(-9.4, -6.7)]:
		_tree(town, at, "627864")

func _hollowmere_road(town: Node3D) -> void:
	_box(town, Vector3(TRAIL.x - 1.05, 0.012, TRAIL.y), Vector3(3.72, 0.048, 1.22), "827c69")
	_box(town, Vector3(TRAIL.x, 0.83, TRAIL.y - 0.55), Vector3(0.12, 1.66, 0.15), "4c5354")
	_box(town, Vector3(TRAIL.x, 1.51, TRAIL.y - 0.55), Vector3(1.85, 0.46, 0.17), "526268")
	_sign(town, "←  Hollowmere trail", Vector3(TRAIL.x, 1.73, TRAIL.y - 0.38), "ffe2a6")

	mill_delivery = Node3D.new()
	town.add_child(mill_delivery)
	for index in range(3):
		var sack := Vector3(MART.x + 1.43 + 0.46 * index, 0.34, MART.y - 0.26)
		craft.taper(mill_delivery, sack, 0.61, 0.22, 0.19, "c5aa80", 7)
		_box(mill_delivery, sack + Vector3(0, 0.04, 0.20), Vector3(0.20, 0.13, 0.03), "678079")

	grove_saplings = Node3D.new()
	town.add_child(grove_saplings)
	for index in range(3):
		var root := Vector3(TRAIL.x - 0.95 + 0.82 * index, 0, TRAIL.y - 1.25)
		craft.taper(grove_saplings, root + Vector3.UP * 0.22, 0.38, 0.19, 0.28, "9b7261", 7)
		craft.taper(grove_saplings, root + Vector3.UP * 0.63, 0.77, 0.061, 0.037, "745849", 6)
		craft.taper(grove_saplings, root + Vector3.UP * 1.04, 0.79, 0.29, 0.045, "8cac73", 8)

func _home(town: Node3D) -> void:
	_box(town, Vector3(5.2, 0.036, 8.69), Vector3(4.6, 0.14, 3.9), "ac8b72")
	_box(town, Vector3(2.76, 0.028, 8.0), Vector3(0.74, 0.095, 1.47), "a38b76")
	_box(town, Vector3(5.25, 1.26, 6.68), Vector3(4.6, 2.46, 0.22), "a58b79")
	_box(town, Vector3(7.58, 0.92, 8.66), Vector3(0.22, 1.8, 4.03), "a58b79")
	_box(town, Vector3(3, 1.2, 7.04), Vector3(0.2, 2.4, 0.74), "a58b79")
	_box(town, Vector3(3, 0.46, 9.52), Vector3(0.2, 0.92, 2.10), "a58b79")
	_box(town, Vector3(5.2, 2.55, 6.68), Vector3(4.86, 0.19, 0.66), "3e4a5f")
	_box(town, Vector3(6.45, 0.3, 7.20), Vector3(1.53, 0.58, 0.79), "7d706d")
	_box(town, Vector3(6.45, 0.74, 6.895), Vector3(1.53, 0.55, 0.18), "7d706d")
	_box(town, Vector3(5.27, 0.12, 8.47), Vector3(1.78, 0.065, 1.18), "738b8b")
	_box(town, Vector3(3.94, 0.56, 7.25), Vector3(0.94, 0.14, 0.60), "65594e")
	for corner in [Vector2(3.57, 7.03), Vector2(4.31, 7.03), Vector2(3.57, 7.47), Vector2(4.31, 7.47)]:
		_box(town, Vector3(corner.x, 0.29, corner.y), Vector3(0.083, 0.56, 0.083), "65594e")
	_box(town, Vector3(3.91, 0.68, 7.21), Vector3(0.23, 0.075, 0.17), "57637b")
	_sign(town, "Home", Vector3(HOME.x, 1.95, HOME.y), "ffd5a2")
	barriers.append(Rect2(2.9, 6.57, 4.81, 0.23))
	barriers.append(Rect2(7.47, 6.75, 0.25, 3.9))
	barriers.append(Rect2(2.88, 6.8, 0.24, 0.64))
	barriers.append(Rect2(2.88, 8.44, 0.24, 2.22))

func _past(area: Node3D) -> void:
	_box(area, Vector3(0, -0.33, 0), Vector3(16, 0.64, 16), "667a5b")
	_box(area, Vector3(-1, -0.008, 1.4), Vector3(2.2, 0.033, 8.5), "99936c")
	_box(area, Vector3(1.9, 0.014, -0.95), Vector3(1.16, 0.05, 10.6), "527f80")
	for index in range(14):
		var z := 4 - 0.69 * index
		craft.taper(area, Vector3(2.52, 0.35, z), 0.64, 0.08, 0.022, "a8aa75", 6)
	for at in [Vector2(-4.4, -3), Vector2(4.3, -4), Vector2(-4.2, 1), Vector2(4.5, 1.6)]:
		_tree(area, at, "648560")
	_box(area, Vector3(0, 0.44, -3.11), Vector3(1.54, 0.85, 0.58), "7a7f72")
	_mark(area, Vector3(0, 0.99, -3.0), 0.5)
	_sign(area, "Drainage stone", Vector3(0, 1.79, -3.1), "ede0b7")

func _possible(area: Node3D) -> void:
	_box(area, Vector3(0, -0.33, 0), Vector3(16, 0.64, 16), "3c4860")
	_box(area, Vector3(0, 2.0, -5.4), Vector3(11.9, 3.5, 0.6), "4f5970")
	for side in [-1.0, 1.0]:
		_box(area, Vector3(side * 5.7, 1.1, -0.75), Vector3(0.58, 2.2, 9.5), "52617b")
		for index in range(4):
			_box(area, Vector3(side * 4.6, 1.0, -4.4 + 2.4 * index), Vector3(0.32, 1.96, 0.43), "779196")
	_box(area, Vector3(0, 0.027, 0.1), Vector3(0.15, 0.09, 6.8), Craft.SIGNAL)
	_box(area, Vector3(0, 1.0, -3.2), Vector3(2.4, 1.95, 0.6), "465268")
	_mark(area, Vector3(0, 2.1, -3.0), 0.66)
	_sign(area, "Service panel", Vector3(0, 2.72, -3.15), "f0c8a7")
	_box(area, Vector3(1.65, 0.73, -2.7), Vector3(0.58, 1.46, 0.65), "58617a")
	service_arm = Node3D.new()
	service_arm.position = Vector3(1.65, 1.34, -2.7)
	area.add_child(service_arm)
	_box(service_arm, Vector3(-0.68, 0, 0), Vector3(1.5, 0.23, 0.22), "b68d68")
	_box(service_arm, Vector3(-1.38, 0, 0), Vector3(0.29, 0.37, 0.37), "ffe2a6")
	service_cue = _sign(area, "", Vector3(1.38, 2.05, -2.54), "e2f7ed")

func _building(area: Node3D, point: Vector2, size: Vector3, wall: String, roof: String, glass: String) -> void:
	_box(area, Vector3(point.x, size.y * 0.5, point.y), size, wall)
	_box(area, Vector3(point.x, size.y + 0.13, point.y), Vector3(size.x + 0.34, 0.25, size.z + 0.38), roof)
	var front := point.y + size.z * 0.5
	for side in [-1.0, 1.0]:
		_box(area, Vector3(point.x + side * size.x * 0.3, 1.41, front + 0.035), Vector3(size.x * 0.26, 1.22, 0.082), glass)
		_box(area, Vector3(point.x + side * size.x * 0.3, 1.41, front + 0.087), Vector3(0.057, 1.24, 0.025), roof)
	_box(area, Vector3(point.x, 1.04, front + 0.03), Vector3(0.97, 2.08, 0.11), roof)
	barriers.append(Rect2(point.x - size.x * 0.5 - 0.18, point.y - size.z * 0.5 - 0.18, size.x + 0.36, size.z + 0.36))

func _mark(area: Node3D, at: Vector3, size: float) -> void:
	_box(area, at + Vector3.LEFT * size * 0.22, Vector3(size * 0.11, size * 0.68, 0.07), Craft.SIGNAL).rotation.z = -0.49
	_box(area, at + Vector3.RIGHT * size * 0.21 + Vector3.DOWN * size * 0.18, Vector3(size * 0.11, size * 0.38, 0.07), Craft.SIGNAL).rotation.z = -0.49

func _tree(area: Node3D, at: Vector2, leaf: String) -> void:
	craft.taper(area, Vector3(at.x, 0.92, at.y), 1.84, 0.17, 0.11, "63524d", 7)
	craft.taper(area, Vector3(at.x, 2.04, at.y), 2.26, 0.93, 0.12, leaf, 8)
	craft.taper(area, Vector3(at.x, 2.58, at.y), 1.56, 0.72, 0.021, leaf, 8)

func person(parent: Node3D, coat: String) -> Node3D:
	var person_node := Node3D.new()
	parent.add_child(person_node)
	for side in [-1.0, 1.0]:
		var boot := Node3D.new()
		boot.name = "BootL" if side < 0 else "BootR"
		boot.position = Vector3(side * 0.13, 0.80, 0)
		person_node.add_child(boot)
		craft.taper(boot, Vector3.DOWN * 0.34, 0.69, 0.086, 0.09, "343846", 7)
		_box(boot, Vector3(0, -0.72, -0.04), Vector3(0.16, 0.13, 0.27), "272d37")
		craft.taper(person_node, Vector3(side * 0.28, 1.12, 0), 0.57, 0.071, 0.098, coat, 8).rotation.z = side * 0.12
	craft.taper(person_node, Vector3.UP * 1.13, 0.66, 0.22, 0.26, coat, 8)
	craft.taper(person_node, Vector3.UP * 1.58, 0.31, 0.15, 0.14, "ca9b79", 8)
	craft.taper(person_node, Vector3.UP * 1.76, 0.14, 0.17, 0.145, "423a4d", 8)
	_box(person_node, Vector3(0, 1.12, 0.22), Vector3(0.27, 0.38, 0.10), "b17c56")
	return person_node

func _sign(parent: Node3D, words: String, at: Vector3, tint: String) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.position = at
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 42
	label.outline_size = 10
	label.pixel_size = 0.011
	label.modulate = Color(tint)
	parent.add_child(label)
	return label

func _box(parent: Node3D, point: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	return craft.block(parent, point, size, color)

func _light() -> void:
	environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("4b5875")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_energy = 0.56
	environment.fog_enabled = true
	environment.fog_density = 0.016
	var env := WorldEnvironment.new()
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-53, -32, 0)
	sun.light_color = Color("ffe2c4")
	sun.light_energy = 0.70
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 36.0
	add_child(sun)
