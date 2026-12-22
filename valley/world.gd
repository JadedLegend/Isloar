extends Node3D

const Craft = preload("res://ferry/harbor.gd")
const START := Vector2(-1.8, 9.1)
const MILL := Vector2(-7.1, 1.6)
const GROVE := Vector2(-11.9, -12.0)
const PUMP := Vector2(0.7, -7.4)
const CAMP := Vector2(-1.35, 1.0)
const RIDGE := Vector2(12.0, -22.1)
const IVO := Vector2(-10.8, -15.3)
const WEST_BANK := 2.6
const EAST_BANK := 7.65
const SOUTH_BRIDGE := 0.45
const NORTH_BRIDGE := -14.8
const SPAN_HALF := 1.16
const BOUNDS := Rect2(-16.8, -26.0, 35.4, 37.5)
const CLOAKS := ["953b35", "357f79", "a48850"]

var craft := Craft.new()
var wheel: Node3D
var mill_race: Node3D
var grove_basin: Node3D
var north_span: Node3D
var pump_signal: MeshInstance3D
var ridge_signal: Node3D
var ivo_marker: Label3D
var miller: Node3D
var valley_environment: Environment
var future_mill: Node3D
var future_closed_mill: Node3D
var future_nursery: Node3D
var future_empty_nursery: Node3D
var future_tower: Node3D
var flow := 0
var obstacles: Array[Rect2] = []
var trees: Array[Node3D] = []

func _ready() -> void:
	craft.add_child(craft.span)
	_light_valley()
	_ground()
	_settlement()
	_forest()
	_regulator()
	_ridge()
	set_flow(0)
	_possible_landmarks()
	set_possible(false)

func _exit_tree() -> void:
	craft.free()

func _process(delta: float) -> void:
	if flow in [1, 3]:
		wheel.rotate_z(delta * 1.3)
		var shift := sin(float(Time.get_ticks_msec()) / 1000.0) * 0.55
		miller.position.x = MILL.x - 0.8 + shift

func _ground() -> void:
	_block(Vector2(-9, -7), 0.94, Vector2(23.2, 45), "5d7469")
	_block(Vector2(16, -7), 0.94, Vector2(16.6, 45), "687a64")
	var river := craft.block(self, Vector3(5.1, -0.50, -8.0), Vector3(5.4, 0.1, 46.0), Craft.IRON)
	var water := ShaderMaterial.new()
	water.shader = preload("res://ferry/tide.gdshader")
	river.material_override = water
	_path([START, CAMP, Vector2(-4, -3), Vector2(-8, -8), GROVE, IVO], 1.42, "8d8470")
	for index in range(13):
		var width := 5.0 + float(index % 4)
		var height := 4.8 + float(posmod(index * 7, 6)) * 1.32
		var point := Vector2(float(index - 6) * 5.8, -33.0 - posmod(index * 4, 9))
		craft.taper(self, _point(point, height * 0.35 - 0.4), height, width, width * 0.05, "637f84" if index % 2 == 0 else "526b79", 7)
	_path([MILL, CAMP, Vector2(8, SOUTH_BRIDGE), Vector2(10.8, -9), Vector2(11.5, -15.6), RIDGE], 1.75, "a19680")
	_path([Vector2(-4.1, -3.0), PUMP, Vector2(0.8, NORTH_BRIDGE), Vector2(8.0, NORTH_BRIDGE), Vector2(11.5, -15.6)], 1.25, "807a6d")
	_path([Vector2(-8.0, -8.0), Vector2(-3.0, -11.0), Vector2(0.8, NORTH_BRIDGE)], 1.13, "7b796a")
	_span(SOUTH_BRIDGE)
	north_span = _span(NORTH_BRIDGE)
	for bank in [WEST_BANK - 0.43, EAST_BANK + 0.43]:
		for z in [SOUTH_BRIDGE - 1.5, NORTH_BRIDGE + 1.5]:
			_lantern(Vector2(bank, z))
	_campfire(CAMP + Vector2(1.15, 0.0))
	_label("Camp", CAMP + Vector2(0.0, 0.35), 0.9)
	_lantern(Vector2(-3.55, 6.4))
	_label("←  Mill road", Vector2(-3.62, 6.4), 1.48)
	var road_sign := START + Vector2(1.12, -0.42)
	craft.block(self, _point(road_sign, 0.57), Vector3(0.12, 1.14, 0.13), "6c5f53")
	craft.block(self, _point(road_sign, 1.17), Vector3(1.62, 0.34, 0.14), "4e625e")
	_label("Datura Street", road_sign + Vector2(0, 0.09), 1.42)

func _settlement() -> void:
	_house(Vector2(-8.7, -0.9), 3.1, 3.1)
	_house(Vector2(-10.0, 3.5), 2.5, 2.9)
	_house(Vector2(-5.0, 4.4), 2.65, 3.1)
	_house(Vector2(-2.9, -0.9), 2.35, 2.6)
	wheel = Node3D.new()
	wheel.position = _point(MILL + Vector2(-1.2, -1.5), 1.3)
	add_child(wheel)
	var rim := TorusMesh.new()
	rim.inner_radius = 1.02
	rim.outer_radius = 1.16
	rim.rings = 24
	rim.ring_segments = 6
	var wheel_rim := craft.piece(wheel, rim, Vector3.ZERO, "866548")
	wheel_rim.rotation.x = PI * 0.5
	for index in range(10):
		var theta := TAU * index / 10.0
		var along := Vector3.RIGHT.rotated(Vector3.BACK, theta)
		var plank := craft.block(wheel, along * 0.66, Vector3(0.91, 0.13, 0.15), "ae8a64")
		plank.rotation.z = theta
		craft.block(wheel, along * 1.11, Vector3(0.16, 0.24, 0.28), Craft.BRASS).rotation.z = theta
	mill_race = _wet_outlet(MILL + Vector2(-0.94, -1.67), Vector2(0.7, 2.75))
	for offset in [Vector2(-8.7, 0.75), Vector2(-5, 2.7), Vector2(-3, 0.45)]:
		_lantern(offset)
	miller = make_person("Nessa", Color("9a7751"))
	miller.position = _point(MILL + Vector2(-0.8, 0.3))
	_label("Mill", MILL + Vector2(0, -0.32), 1.57)

func _forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 641
	for index in 44:
		var point := Vector2(rng.randf_range(-16.0, -3.8), rng.randf_range(-23.0, -5.7))
		if point.distance_to(GROVE) < 2.4 or point.distance_to(IVO) < 1.8:
			continue
		if absf(point.x - (point.y * 0.58 - 4.0)) < 1.1:
			continue
		if (point.y > -14.0 and absf(point.y - (point.x * 0.37 - 9.45)) < 1.5) or point.x < -15.2 and index % 2 == 0:
			continue
		_tree(point, rng.randf_range(0.68, 1.28), index)
	for point in [Vector2(10.7, -2.5), Vector2(15.9, -8.7), Vector2(14.2, -13.0), Vector2(17.1, -18.7), Vector2(11.2, -20.5)]:
		_tree(point, 0.86, 0)
	craft.block(self, _point(GROVE + Vector2(-0.7, -1.0), 0.13), Vector3(2.8, 0.39, 1.35), "3f5754")
	grove_basin = _wet_outlet(GROVE + Vector2(-0.7, -1.02), Vector2(2.6, 1.09))
	for offset in [Vector2(-1.68, -1.4), Vector2(-0.75, -1.5), Vector2(0.28, -1.47)]:
		craft.taper(self, _point(GROVE + offset, 0.72), 0.58, 0.14, 0.02, "85b07e", 6)
	_label("Grove basin", GROVE + Vector2(0, -0.75), 1.35)
	ivo_marker = _label("Ivo", IVO + Vector2(-0.12, 0), 1.75)
	_lantern(IVO + Vector2(-0.8, -0.62))

func _regulator() -> void:
	var post := craft.block(self, _point(PUMP + Vector2(0.35, -0.53), 0.53), Vector3(1.35, 1.1, 0.9), "445668")
	craft.block(post, Vector3.UP * 0.56, Vector3(1.54, 0.18, 1.0), Craft.BRASS)
	pump_signal = craft.taper(post, Vector3.UP * 0.73, 0.3, 0.16, 0.16, "fa9677", 4)
	_label("River regulator", PUMP + Vector2(0.15, -0.53), 1.65)
	_lantern(PUMP + Vector2(0.92, 0.74))

func _ridge() -> void:
	for index in range(10):
		if index in [3, 4, 5]:
			continue
		var angle := TAU * index / 10.0
		var point := RIDGE + Vector2(0.0, -3.1) + Vector2(0, 2.75).rotated(angle)
		var height := float(2 + posmod(index * 11, 5))
		var stone := craft.block(self, _point(point, height * 0.5), Vector3(1.82, height, 0.84), "64666c")
		stone.rotation.y = -angle
		craft.block(stone, Vector3.UP * height * 0.48, Vector3(1.88, 0.13, 1.0), "8f8375")
	ridge_signal = Node3D.new()
	ridge_signal.position = _point(RIDGE + Vector2(0, -1.4), 0.75)
	add_child(ridge_signal)
	craft.taper(ridge_signal, Vector3.ZERO, 1.45, 0.21, 0.02, Craft.SIGNAL, 4)
	craft.taper(ridge_signal, Vector3.UP * 0.78, 0.18, 0.07, 0.07, Craft.SIGNAL, 4)
	_label("Ridge tower", RIDGE + Vector2(0, -1.65), 1.8)
	_label("Datura trail", RIDGE + Vector2(2.08, -0.26), 1.25)
	for point in [RIDGE + Vector2(-0.9, 0.25), RIDGE + Vector2(1.2, 0.05)]:
		_lantern(point)

func _possible_landmarks() -> void:
	future_tower = _future_prop(RIDGE + Vector2(0, -2.15))
	var tower_beam := craft.block(future_tower, Vector3.UP * 3.65, Vector3(0.18, 6.6, 0.18), Craft.SIGNAL)
	_glow(tower_beam)
	for offset in [-1.05, 1.05]:
		craft.block(future_tower, Vector3(offset, 1.65, 0), Vector3(0.42, 3.3, 0.53), "415e68")
		_glow(craft.block(future_tower, Vector3(offset, 3.34, 0), Vector3(0.56, 0.14, 0.6), Craft.SIGNAL))
	craft.block(future_tower, Vector3.UP * 3.2, Vector3(2.55, 0.21, 0.6), "739a9f")

	future_mill = _future_prop(MILL + Vector2(1.5, -1.0))
	future_closed_mill = _future_prop(MILL + Vector2(1.5, -1.0))
	craft.block(future_mill, Vector3.UP * 0.37, Vector3(1.75, 0.72, 1.16), "476068")
	_glow(craft.block(future_mill, Vector3(0, 0.63, 0.59), Vector3(1.68, 0.08, 0.05), Craft.SIGNAL))
	for index in range(3):
		var sack := Vector3(-0.57 + 0.52 * index, 0.92, 0)
		craft.taper(future_mill, sack, 0.47, 0.23, 0.19, "dbbc8e", 7)
		craft.block(future_closed_mill, Vector3(sack.x, 0.23, 0), Vector3(0.45, 0.46, 0.65), "846e56")

	future_nursery = _future_prop(GROVE + Vector2(1.0, -1.15))
	future_empty_nursery = _future_prop(GROVE + Vector2(1.0, -1.15))
	for index in range(3):
		var x := -0.67 + float(index) * 0.60
		craft.block(future_nursery, Vector3(x, 0.42, 0), Vector3(0.48, 0.20, 0.81), "4c6965")
		_glow(craft.block(future_nursery, Vector3(x, 0.50, 0.41), Vector3(0.41, 0.075, 0.045), Craft.SIGNAL))
		craft.taper(future_nursery, Vector3(x, 0.79, 0), 0.53, 0.065, 0.035, "695346", 6)
		craft.taper(future_nursery, Vector3(x, 1.05, 0), 0.58, 0.23, 0.035, "8cbe84", 6)
		craft.block(future_empty_nursery, Vector3(x, 0.19, 0), Vector3(0.54, 0.38, 0.81), "777673")

func _future_prop(at: Vector2) -> Node3D:
	var prop := Node3D.new()
	prop.position = _point(at)
	add_child(prop)
	return prop

func _glow(mesh: MeshInstance3D) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("98ece4")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = material

func set_possible(enabled: bool) -> void:
	future_tower.visible = enabled
	future_mill.visible = enabled and flow in [1, 3]
	future_closed_mill.visible = enabled and flow == 2
	future_nursery.visible = enabled and flow in [2, 3]
	future_empty_nursery.visible = enabled and flow == 1
	miller.visible = not enabled
	ridge_signal.visible = not enabled and flow > 0
	valley_environment.fog_light_color = Color("657da2") if enabled else Color("7b8c89")
	valley_environment.ambient_light_color = Color("c4d9f3") if enabled else Color("d4dbc1")

func set_flow(route: int) -> void:
	flow = route
	mill_race.visible = route in [1, 3]
	grove_basin.visible = route in [2, 3]
	north_span.rotation.z = -0.28 if route not in [2, 3] else 0.0
	ridge_signal.visible = route > 0
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(["dc7769", "ffbc64", "78eccd", "64fff2"][route])
	pump_signal.material_override = material

func constrain(old: Vector2, next: Vector2) -> Vector2:
	var result := next.clamp(BOUNDS.position, BOUNDS.end)
	if old.x > WEST_BANK and old.x < EAST_BANK:
		var bridge := _nearer_bridge(old.y)
		result.y = clampf(result.y, bridge - SPAN_HALF, bridge + SPAN_HALF)
	if result.x > WEST_BANK and result.x < EAST_BANK and not _on_bridge(result.y):
		result.x = WEST_BANK if old.x <= WEST_BANK else EAST_BANK
	for obstacle in obstacles:
		if not obstacle.has_point(result):
			continue
		if not obstacle.has_point(Vector2(old.x, result.y)):
			result.x = old.x
		elif not obstacle.has_point(Vector2(result.x, old.y)):
			result.y = old.y
		else:
			result = old
	return result

func follow_target(follower: Vector2, leader: Vector2) -> Vector2:
	if follower.x > WEST_BANK and follower.x < EAST_BANK:
		var crossing := _nearer_bridge(follower.y)
		var shore := WEST_BANK - 0.4 if leader.x <= WEST_BANK else EAST_BANK + 0.4
		return leader if leader.x > WEST_BANK and leader.x < EAST_BANK else Vector2(shore, crossing)
	var across := (follower.x <= WEST_BANK and leader.x >= EAST_BANK) or (follower.x >= EAST_BANK and leader.x <= WEST_BANK)
	if not across:
		return leader
	var crossing := SOUTH_BRIDGE
	if flow in [2, 3] and absf(follower.y - NORTH_BRIDGE) + absf(leader.y - NORTH_BRIDGE) < absf(follower.y - SOUTH_BRIDGE) + absf(leader.y - SOUTH_BRIDGE):
		crossing = NORTH_BRIDGE
	if absf(follower.y - crossing) > 0.8:
		return Vector2(WEST_BANK - 0.6 if follower.x < WEST_BANK else EAST_BANK + 0.6, crossing)
	return Vector2(EAST_BANK + 0.6 if follower.x <= WEST_BANK else WEST_BANK - 0.6, crossing)

func safe_pace_position(anchor: Vector2, offset: Vector2) -> Vector2:
	for step in [offset, Vector2(-offset.x, offset.y), offset.orthogonal()]:
		var candidate := constrain(anchor, anchor + step)
		if candidate.distance_to(anchor) >= 0.55:
			return candidate
	return anchor

func _nearer_bridge(z: float) -> float:
	return NORTH_BRIDGE if absf(z - NORTH_BRIDGE) < absf(z - SOUTH_BRIDGE) else SOUTH_BRIDGE

func _on_bridge(z: float) -> bool:
	return absf(z - SOUTH_BRIDGE) <= SPAN_HALF or (flow in [2, 3] and absf(z - NORTH_BRIDGE) <= SPAN_HALF)

func reveal_traveler(eye: Vector3, traveler: Vector3) -> void:
	var from := Vector2(eye.x, eye.z)
	var to := Vector2(traveler.x, traveler.z)
	var ray := to - from
	var length_squared := ray.length_squared()
	if length_squared < 0.001:
		return
	for tree in trees:
		var point := Vector2(tree.position.x, tree.position.z)
		var ratio := clampf((point - from).dot(ray) / length_squared, 0.0, 1.0)
		var height := lerpf(eye.y, traveler.y + 1.1, ratio)
		var near_ray := point.distance_squared_to(from + ray * ratio) < pow(float(tree.get_meta("radius")), 2.0)
		tree.visible = not (near_ray and height < float(tree.get_meta("height")) and ratio > 0.1)

func _light_valley() -> void:
	var env := Environment.new()
	valley_environment = env
	env.background_mode = Environment.BG_SKY
	var sky_shader := ProceduralSkyMaterial.new()
	sky_shader.sky_top_color = Color("486d93")
	sky_shader.sky_horizon_color = Color("c9b3a4")
	sky_shader.sky_curve = 0.28
	env.sky = Sky.new()
	env.sky.sky_material = sky_shader
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d4dbc1")
	env.ambient_light_energy = 0.46
	env.fog_enabled = true
	env.fog_light_color = Color("7b8c89")
	env.fog_density = 0.012
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -37, 0)
	sun.light_color = Color("ffd1a6")
	sun.light_energy = 0.92
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)

func _block(center: Vector2, height: float, size: Vector2, material: String) -> void:
	craft.block(self, _point(center, -height * 0.5), Vector3(size.x, height, size.y), material)

func _path(points: Array, width: float, material: String) -> void:
	for index in range(points.size() - 1):
		var before: Vector2 = points[index]
		var after: Vector2 = points[index + 1]
		if before.x <= WEST_BANK and after.x >= EAST_BANK:
			continue
		var strip := craft.block(self, _point((before + after) * 0.5, 0.015), Vector3(width, 0.02, before.distance_to(after) + width * 0.48), material)
		var forward := after - before
		strip.rotation.y = atan2(forward.x, forward.y)

func _span(z: float) -> Node3D:
	var span := Node3D.new()
	span.position = Vector3((WEST_BANK + EAST_BANK) * 0.5, 0.0, z)
	add_child(span)
	craft.block(span, Vector3(0, -0.08, 0), Vector3(5.7, 0.18, 2.55), Craft.IRON)
	for row in 14:
		craft.block(span, Vector3(-2.65 + row * 0.41, 0.025, 0), Vector3(0.39, 0.06, 2.34), "a18362" if row % 2 == 0 else "826849")
	return span

func _wet_outlet(point: Vector2, size: Vector2) -> Node3D:
	var source := Node3D.new()
	source.position = _point(point, 0.35)
	add_child(source)
	var channel := craft.block(source, Vector3.ZERO, Vector3(size.x, 0.04, size.y), Craft.SIGNAL)
	var water := ShaderMaterial.new()
	water.shader = preload("res://ferry/tide.gdshader")
	channel.material_override = water
	craft.block(source, Vector3(0.0, 0.065, size.y * 0.46), Vector3(size.x * 0.92, 0.03, 0.06), Craft.SIGNAL)
	return source

func _house(point: Vector2, size: float, height: float) -> void:
	var half := size * 0.5
	obstacles.append(Rect2(point - Vector2(half + 0.12, 1.43), Vector2(size + 0.24, 2.86)))
	craft.block(self, _point(point, height * 0.49), Vector3(size, height, 2.64), "807061")
	for side in [-1.0, 1.0]:
		var roof := craft.block(self, _point(point + Vector2(0, side * 0.68), height + 0.24), Vector3(size + 0.32, 0.29, 1.68), Craft.ROOF)
		roof.rotation.x = -side * 0.42
		craft.block(self, _point(point + Vector2(side * half * 0.42, 1.335), 1.46), Vector3(0.36, 0.49, 0.035), Craft.WARM)
		craft.block(self, _point(point + Vector2(side * half * 0.89, 1.355), height * 0.52), Vector3(0.15, height, 0.11), "423b3c")
	craft.block(self, _point(point + Vector2(0, 1.35), 0.7), Vector3(0.72, 1.42, 0.08), "50444a")

func _tree(point: Vector2, magnitude: float, seed: int) -> void:
	var tree := Node3D.new()
	tree.position = _point(point)
	tree.set_meta("radius", 1.38 * magnitude)
	tree.set_meta("height", 4.43 * magnitude)
	add_child(tree)
	trees.append(tree)
	craft.taper(tree, Vector3.UP * magnitude * 1.1, magnitude * 2.1, 0.21, 0.12, "53483d", 7)
	craft.taper(tree, Vector3.UP * magnitude * 2.45, magnitude * 2.5, magnitude * 1.25, 0.05, "3c6255" if seed % 2 == 0 else "536b56", 7)
	craft.taper(tree, Vector3.UP * magnitude * 3.34, magnitude * 2.18, magnitude * 0.86, 0.02, "587b63", 7)

func _lantern(point: Vector2) -> void:
	craft.taper(self, _point(point, 0.66), 1.3, 0.083, 0.07, Craft.IRON, 6)
	craft.taper(self, _point(point, 1.31), 0.26, 0.16, 0.12, Craft.WARM, 5)
	craft.taper(self, _point(point, 1.51), 0.18, 0.22, 0.085, Craft.IRON, 5)

func _campfire(point: Vector2) -> void:
	craft.taper(self, _point(point, 0.07), 0.14, 0.39, 0.35, "454650", 8)
	craft.taper(self, _point(point, 0.24), 0.28, 0.18, 0.05, Craft.WARM, 5)

func _label(words: String, point: Vector2, height: float) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.position = _point(point, height)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 40
	label.pixel_size = 0.009
	label.outline_size = 10
	label.modulate = Color("fff1d0")
	add_child(label)
	return label

func make_person(title: String, dye: Color) -> Node3D:
	var person := Node3D.new()
	person.name = title
	add_child(person)
	craft.traveler(person)
	var fabric := StandardMaterial3D.new()
	fabric.albedo_color = dye
	for node in person.get_children():
		var part := node as MeshInstance3D
		if part == null:
			continue
		if part.material_override == craft.materials[Craft.CORAL]:
			part.material_override = fabric
		elif title != "Traveler" and part.material_override == craft.materials[Craft.BRASS]:
			part.hide()
	match title:
		"Mara":
			craft.taper(person, Vector3.UP * 1.68, 0.33, 0.225, 0.16, "31595f")
			craft.taper(person, Vector3(0.31, 1.08, 0.32), 1.63, 0.034, 0.027, "ae9068").rotation.z = -0.21
		"Ivo":
			craft.taper(person, Vector3.UP * 1.70, 0.25, 0.30, 0.19, "7f693e")
			craft.block(person, Vector3(-0.13, 1.09, 0.32), Vector3(0.35, 0.4, 0.24), "af8b57")
	return person

func _point(point: Vector2, height: float = 0.0) -> Vector3:
	return Vector3(point.x, height, point.y)

