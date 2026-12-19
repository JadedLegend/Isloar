extends Node3D

const Craft = preload("res://ferry/harbor.gd")
const Combat = preload("res://tower/combat.gd")
const CLOAKS := ["953b35", "388a80", "927440", "76638b"]
const STONES := ["68676f", "565763", "79757a", "62636c"]

var camera: Camera3D
var craft := Craft.new()
var structure: Node3D
var pieces: Node3D
var actor_layer: Node3D
var effects: Node3D
var actors: Dictionary = {}
var labels: Dictionary = {}
var cover_meshes: Node3D
var circles: Array[MeshInstance3D] = []
var active_ring: MeshInstance3D
var target_ring: MeshInstance3D
var angle := 0.0
var zoom := 1.0

func _ready() -> void:
	craft.add_child(craft.span)
	structure = Node3D.new()
	add_child(structure)
	pieces = Node3D.new()
	add_child(pieces)
	actor_layer = Node3D.new()
	add_child(actor_layer)
	effects = Node3D.new()
	add_child(effects)
	camera = Camera3D.new()
	camera.fov = 48.0
	add_child(camera)
	camera.current = true
	_build_landscape()
	active_ring = _ring(effects, Color("ffe096"), 0.9)
	target_ring = _ring(effects, Color("ff835f"), 0.86)

func _exit_tree() -> void:
	craft.free()

func setup(cover: Array[Vector2]) -> void:
	for child in actor_layer.get_children():
		child.queue_free()
	actors.clear()
	labels.clear()
	if cover_meshes:
		cover_meshes.queue_free()
	cover_meshes = Node3D.new()
	pieces.add_child(cover_meshes)
	for point in cover:
		var place := _point(point)
		for level in range(4):
			var block := craft.block(cover_meshes, place + Vector3.UP * (0.36 + level * 0.49), Vector3(1.43, 0.46, 1.43), STONES[level])
			block.rotation_degrees.y = level * 8.0 - 12.0
		craft.block(cover_meshes, place + Vector3.UP * 2.16, Vector3(0.85, 0.19, 0.85), "75ccc1")

func draw_battle(model: Combat, delta: float) -> void:
	for unit in model.party:
		_draw_fighter(unit, delta)
	for unit in model.enemies:
		_draw_fighter(unit, delta)
	var leader_position := model.party[model.active].position
	active_ring.position = _point(leader_position) + Vector3.UP * 0.055
	active_ring.visible = model.party[model.active].alive
	var target := model.find_enemy(model.focus)
	target_ring.visible = target != null and target.alive
	if target_ring.visible:
		target_ring.position = _point(target.position) + Vector3.UP * 0.072
	_draw_zones(model)
	var center := _point(leader_position) * 0.74
	var offset := Vector3(0, 13.5, 13.6).rotated(Vector3.UP, angle) * zoom
	var target_camera := center + offset
	camera.position = target_camera if delta <= 0.0 else camera.position.lerp(target_camera, 1.0 - exp(-9.0 * delta))
	camera.look_at(center + Vector3.UP * 0.14)

func target_at(model: Combat, cursor: Vector2) -> int:
	var best_distance := 58.0
	var best := -1
	for unit in model.enemies:
		if not unit.alive:
			continue
		var point := _point(unit.position) + Vector3.UP * 0.9
		if camera.is_position_behind(point):
			continue
		var distance := cursor.distance_to(camera.unproject_position(point))
		if distance < best_distance:
			best_distance = distance
			best = unit.id
	return best

func _build_landscape() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("313247")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bfcbff")
	env.ambient_light_energy = 0.58
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-44, 36, 0)
	moon.light_color = Color("ffcda7")
	moon.light_energy = 0.78
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 38
	add_child(moon)
	craft.block(structure, Vector3(0, -0.48, 0), Vector3(52, 0.65, 48), "384743")
	for x in range(-5, 5):
		for z in range(-5, 4):
			var stone := STONES[posmod(x * 5 + z * 7, STONES.size())] as String
			craft.block(structure, Vector3(x * 2.15 + 1.075, -0.13, z * 2.08 + 0.7), Vector3(2.11, 0.24, 2.04), stone)
	for index in range(14):
		var yaw := TAU * index / 14.0
		if index in [5, 6, 7]:
			continue
		var base := Vector3(0, 0, -14) + Vector3(0, 0, 4.5).rotated(Vector3.UP, yaw)
		var height := float(4 + posmod(index * 5, 8))
		var ruin := craft.block(structure, base + Vector3.UP * height * 0.5, Vector3(2.15, height, 0.9), "565563")
		ruin.rotation.y = yaw
		for floor in range(1, int(height), 2):
			var ridge := craft.block(structure, base + Vector3.UP * floor, Vector3(2.18, 0.09, 0.99), "8b7773")
			ridge.rotation.y = yaw
	craft.taper(structure, Vector3(0, 2.3, -13.0), 4.6, 0.35, 0.0, Craft.SIGNAL, 4)
	for index in range(12):
		var side := -1 if index % 2 == 0 else 1
		var position := Vector3(float(side) * (11.0 + float(index % 4) * 1.4), 0, -9.0 + 2.1 * index)
		craft.taper(structure, position + Vector3.UP * 0.9, 1.8, 0.18, 0.12, "564840")
		craft.taper(structure, position + Vector3.UP * 2.5, 3.1, 1.48, 0.05, "3b6154", 6)
	for x in [-8.0, 0.0, 8.0]:
		var torch := craft.block(structure, Vector3(x, 0.19, 7.9), Vector3(0.65, 0.6, 0.76), "454753")
		craft.taper(torch, Vector3.UP * 0.32, 0.24, 0.16, 0.11, Craft.WARM, 8)

func _draw_fighter(fighter: Combat.Fighter, delta: float) -> void:
	var body: Node3D = actors.get(fighter.id)
	if body == null:
		body = _actor(fighter)
	body.visible = fighter.alive
	if not body.visible:
		return
	var foot := _point(fighter.position)
	var travel := foot - body.position
	if travel.length_squared() > 0.00008 and delta > 0.0:
		var turn := atan2(-travel.x, -travel.z)
		body.rotation.y = lerp_angle(body.rotation.y, turn, 1.0 - exp(-13.0 * delta))
		var pace := float(body.get_meta("pace", 0.0)) + travel.length() * 3.0
		body.set_meta("pace", pace)
		body.get_node("BootL").rotation.x = sin(pace) * 0.48
		body.get_node("BootR").rotation.x = -sin(pace) * 0.48
	else:
		body.get_node("BootL").rotation.x = 0.0
		body.get_node("BootR").rotation.x = 0.0
	body.position = foot
	if fighter.id >= 10:
		var label: Label3D = labels[fighter.id]
		label.text = "%s  %d" % [fighter.title, ceili(fighter.hp)]

func _actor(fighter: Combat.Fighter) -> Node3D:
	var person := Node3D.new()
	person.position = _point(fighter.position)
	actor_layer.add_child(person)
	craft.traveler(person)
	var enemy := fighter.id >= 10
	var color: String = ("684f72" if fighter.kind == &"warden" else "563e4c") if enemy else CLOAKS[fighter.id]
	var fabric := StandardMaterial3D.new()
	fabric.albedo_color = Color(color)
	for part in person.get_children():
		var mesh := part as MeshInstance3D
		if mesh and mesh.material_override == craft.materials[Craft.CORAL]:
			mesh.material_override = fabric
	if fighter.kind == &"warden":
		person.scale = Vector3.ONE * 1.58
		for side in [-1.0, 1.0]:
			craft.taper(person, Vector3(side * 0.34, 1.78, 0), 0.56, 0.18, 0.025, "ff7759")
	elif not enemy:
		match fighter.id:
			0:
				craft.block(person, Vector3(-0.48, 0.95, -0.1), Vector3(0.36, 0.79, 0.16), "bd9b6d")
			1:
				craft.taper(person, Vector3(0.42, 1.06, 0.08), 1.61, 0.055, 0.055, "749586")
			2:
				craft.taper(person, Vector3(0, 0.68, 0.35), 0.58, 0.13, 0.15, "bd8855")
			3:
				craft.taper(person, Vector3(0, 1.78, 0), 0.18, 0.29, 0.19, "76638b")
				craft.taper(person, Vector3(0.43, 1.08, 0.09), 1.84, 0.056, 0.05, Craft.SIGNAL)
	if enemy:
		var label := Label3D.new()
		label.position = Vector3.UP * 2.12
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 45
		label.outline_size = 12
		label.pixel_size = 0.0073
		label.modulate = Color("ffe1cc")
		person.add_child(label)
		labels[fighter.id] = label
	actors[fighter.id] = person
	return person

func _draw_zones(model: Combat) -> void:
	var slot := 0
	for cast in model.telegraphs:
		var radius := float(cast["radius"])
		var extent := radius if radius > 0.0 else 1.8
		_set_zone(slot, cast["center"], extent, Color("f28359"), 0.64)
		slot += 1
	for field in model.frost_fields:
		_set_zone(slot, field["center"], float(field["radius"]), Color("7af5e6"), 0.46)
		slot += 1
	for index in range(slot, circles.size()):
		circles[index].hide()

func _set_zone(index: int, center: Vector2, radius: float, tint: Color, alpha: float) -> void:
	if index >= circles.size():
		circles.append(_ring(effects, tint, 1.0))
	var zone := circles[index]
	var material := zone.material_override as StandardMaterial3D
	material.albedo_color = Color(tint, alpha)
	zone.position = _point(center) + Vector3.UP * 0.047
	zone.scale = Vector3(radius, 0.55, radius)
	zone.show()

func _ring(parent: Node3D, color: Color, radius: float) -> MeshInstance3D:
	var marker := MeshInstance3D.new()
	var surface := TorusMesh.new()
	surface.inner_radius = radius - 0.08
	surface.outer_radius = radius
	surface.rings = 36
	surface.ring_segments = 6
	marker.mesh = surface
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	marker.material_override = material
	parent.add_child(marker)
	return marker

func _point(position: Vector2) -> Vector3:
	return Vector3(position.x, 0, position.y)
