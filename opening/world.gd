extends "res://ferry/harbor.gd"

const SIGNAL_POST := Vector3(0, 0, 1.4)
const SLUICE := Vector3(-2.9, 0, -13.5)
const MARA_POST := Vector3(2.85, 0, -15.5)
const PRACTICE_POST := MARA_POST + Vector3(0.85, 0, 0.1)
const ROAD := Vector3(0, 0, -17.9)
const HALF_SPAN := 1.45
const VALLEY_THRESHOLD := -20.25
const QUAY_BELL := Vector3(3.3, 0, -12.25)
const GARDEN_BEDS := Vector3(-3.75, 0, -12.05)

var sluice_marker: MeshInstance3D
var quay_lamp: MeshInstance3D
var garden_water: Node3D
var garden_label: Label3D
var quay_label: Label3D
var gate_marker: MeshInstance3D
var gate_leaf: Node3D
var gate_open := false
var gate_progress := 0.0
var bell_face: MeshInstance3D
var bell_motion := 0.0
var cue: AudioStreamPlayer
var practice_arm: Node3D
var practice_label: Label3D
var practice_impact := 0.0
var cues: Dictionary = {}
@export var signal_tint := Color("8ed8c9")
@export var dark_metal := Color("35424e")

func _ready() -> void:
	super._ready()
	(materials[SIGNAL] as StandardMaterial3D).albedo_color = signal_tint
	(materials[IRON] as StandardMaterial3D).albedo_color = dark_metal
	cue = AudioStreamPlayer.new()
	cue.volume_db = -17.0
	add_child(cue)
	cues[&"bridge"] = _synthesize([185.0, 262.0], 0.54)
	cues[&"water"] = _synthesize([388.0, 524.0, 627.0], 0.55)
	cues[&"bell"] = _synthesize([294.0, 442.0, 593.0], 0.85)
	cues[&"gate"] = _synthesize([247.0, 330.0, 494.0], 0.81)
	cues[&"strike"] = _synthesize([128.0, 207.0], 0.18)
	cues[&"block"] = _synthesize([249.0, 417.0], 0.26)
	cues[&"hit"] = _synthesize([90.0, 134.0], 0.2)
	var mill := Node3D.new()
	mill.position = Vector3(-3.6, 0, -13.5)
	add_child(mill)
	block(mill, Vector3(-0.2, 0.48, 0), Vector3(1.15, 0.96, 1.0), IRON)
	block(mill, Vector3(-0.15, 0.94, 0), Vector3(1.35, 0.14, 1.16), BRASS)
	sluice_marker = taper(mill, Vector3(0, 1.07, 0), 0.13, 0.25, 0.25, "cdb389")
	label_at("Sluice", Vector3(-3.7, 1.68, -13.5))
	for i in 5:
		var bed_z := -12.0 - i * 0.33
		block(self, Vector3(-3.85, 0.08, bed_z), Vector3(1.48, 0.12, 0.23), "614740")
		for x in [-4.36, -4.04, -3.72, -3.4]:
			taper(self, Vector3(x, 0.2, bed_z), 0.17, 0.04, 0.13, "60704f", 5)
	garden_water = Node3D.new()
	add_child(garden_water)
	var current := ShaderMaterial.new()
	current.shader = preload("res://ferry/tide.gdshader")
	for i in 5:
		var garden_z := -12.0 - i * 0.33
		var furrow := block(garden_water, Vector3(-3.85, 0.173, garden_z - 0.10), Vector3(1.37, 0.035, 0.15), SIGNAL)
		furrow.material_override = current
		for x in [-4.32, -4.0, -3.68, -3.36]:
			taper(garden_water, Vector3(x, 0.25, garden_z), 0.20, 0.06, 0.12, "85b47a", 6)
	block(garden_water, Vector3(-3.04, 0.12, -12.76), Vector3(0.12, 0.08, 1.79), SIGNAL)
	garden_label = label_at("Beds watered", Vector3(-3.85, 0.85, -11.7))
	var gong := Node3D.new()
	gong.position = Vector3(3.75, 0, -12.25)
	add_child(gong)
	for side in [-1, 1]:
		block(gong, Vector3(0.52 * side, 0.65, 0), Vector3(0.13, 1.3, 0.14), IRON)
	block(gong, Vector3(0, 1.29, 0), Vector3(1.22, 0.18, 0.18), BRASS)
	bell_face = taper(gong, Vector3(0, 0.93, 0), 0.53, 0.32, 0.16, BRASS)
	quay_lamp = taper(gong, Vector3(0, 1.43, 0), 0.2, 0.13, 0.06, WARM)
	quay_label = label_at("Bell ready", Vector3(3.75, 1.68, -12.25))
	gate_marker = taper(self, ROAD + Vector3(0, 0.022, 0), 0.035, 0.58, 0.58, WARM, 10)
	gate_marker.visible = false
	apply_route(0)
	var post := Node3D.new()
	post.position = PRACTICE_POST
	add_child(post)
	taper(post, Vector3.UP * 0.68, 1.36, 0.23, 0.16, "685148")
	taper(post, Vector3.UP * 1.30, 0.22, 0.22, 0.22, BRASS)
	practice_arm = Node3D.new()
	post.add_child(practice_arm)
	practice_arm.position.y = 0.93
	block(practice_arm, Vector3(-0.46, 0, 0.02), Vector3(1.04, 0.15, 0.18), "a27356")
	taper(practice_arm, Vector3(-0.94, 0, 0.02), 0.2, 0.15, 0.13, BRASS)
	practice_label = label_at("", PRACTICE_POST + Vector3.UP * 1.75)

func gatehouse() -> void:
	super.gatehouse()
	$PassageBackplate.hide()
	block(self, Vector3(0, -0.14, -26.9), Vector3(4, 0.26, 5), "786758")
	for side in [-1.0, 1.0]:
		var lamp_head := taper(self, Vector3(side * 1.36, 0.58, -22.2), 0.44, 0.2, 0.14, SIGNAL, 6)
		lamp_head.rotation_degrees.z = side * 8.0
	gate_leaf = Node3D.new()
	add_child(gate_leaf)
	gate_leaf.position = Vector3(0, 0.02, -19.19)
	block(gate_leaf, Vector3(0, 1.91, 0), Vector3(2.92, 3.84, 0.26), "41404c")
	for plank in range(6):
		block(gate_leaf, Vector3(-1.1 + 0.44 * plank, 1.89, 0.12), Vector3(0.36, 3.75, 0.09), "6d514f")
	for level in [0.52, 1.66, 3.23]:
		block(gate_leaf, Vector3(0, level, 0.18), Vector3(2.92, 0.12, 0.12), BRASS)
	label_at("Hollowmere", Vector3(0, 4.78, -17.56))

func set_gate_open(value: bool, instant: bool = false) -> void:
	gate_open = value
	if instant:
		gate_progress = 1.0 if value else 0.0
		gate_leaf.position.y = 0.02 + 4.65 * gate_progress

func gate_passable() -> bool:
	return gate_open and gate_progress >= 0.68

func update_feedback(delta: float) -> void:
	gate_progress = move_toward(gate_progress, 1.0 if gate_open else 0.0, 1.35 * delta)
	gate_leaf.position.y = 0.02 + smoothstep(0, 1, gate_progress) * 4.65
	bell_motion = maxf(0.0, bell_motion - delta)
	bell_face.rotation.z = sin(bell_motion * 17.0) * bell_motion * 0.38
	practice_impact = move_toward(practice_impact, 0.0, delta)

func mark_waypoint(at: Vector3) -> void:
	gate_marker.position = at + Vector3.UP * 0.022
	gate_marker.show()

func show_practice(words: String, windup: float) -> void:
	practice_label.visible = not words.is_empty()
	practice_label.text = words
	practice_label.modulate = Color("ffb86c") if words == "GUARD NOW" else Color("e5dcbb")
	practice_arm.rotation.y = windup
	practice_arm.rotation.x = sin(practice_impact * 22.0) * practice_impact * 1.9

func play_cue(name: StringName) -> void:
	if name == &"bell":
		bell_motion = 0.9
	if name in [&"strike", &"block", &"hit"]:
		practice_impact = 0.24
	cue.stream = cues[name]
	cue.play()

func _synthesize(notes: Array, seconds: float) -> AudioStreamWAV:
	const RATE := 16000
	var samples := PackedByteArray()
	var count := int(RATE * seconds)
	samples.resize(count * 2)
	for index in range(count):
		var time := float(index) / RATE
		var value := 0.0
		for note in notes:
			value += sin(TAU * float(note) * time)
		var envelope := minf(1.0, time * 135.0) * exp(-3.1 * time / seconds) * (1.0 - time / seconds)
		samples.encode_s16(index * 2, int(value * envelope * 13500 / notes.size()))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = samples
	return clip

func make_actor(title: String, cloak: Color) -> Node3D:
	var actor := Node3D.new()
	actor.name = title
	add_child(actor)
	traveler(actor)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = cloak
	cloth.roughness = 0.84
	for node in actor.get_children():
		var part := node as MeshInstance3D
		if part == null:
			continue
		if part.material_override == materials[CORAL]:
			part.material_override = cloth
		elif title == "Mara" and part.material_override == materials[BRASS]:
			part.hide()
	if title == "Mara":
		actor.scale = Vector3.ONE * 0.93
		taper(actor, Vector3.UP * 1.68, 0.33, 0.225, 0.16, "31595f")
		block(actor, Vector3(0.09, 1.11, 0.32), Vector3(0.32, 0.39, 0.21), "82624f")
		taper(actor, Vector3(0.31, 1.08, 0.32), 1.63, 0.034, 0.027, "ae9068").rotation.z = -0.21
	return actor

func label_at(title: String, at: Vector3) -> Label3D:
	var label := Label3D.new()
	label.text = title
	label.font_size = 42
	label.outline_size = 11
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ffe7c1")
	label.position = at
	add_child(label)
	return label

func apply_route(route: int) -> void:
	quay_lamp.visible = route == 1
	quay_label.visible = route == 1
	garden_water.visible = route == 2
	garden_label.visible = route == 2
	var light := StandardMaterial3D.new()
	light.albedo_color = [Color("cdb389"), Color(WARM), signal_tint][route]
	if route > 0:
		light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sluice_marker.material_override = light

func follow_target(follower: Vector3, leader: Vector3) -> Vector3:
	if follower.z >= 0.0 and leader.z < 0.0:
		var approach := 0.45 if absf(follower.x) > 0.85 else -0.45
		return Vector3(0, 0, approach)
	if follower.z <= -10.0 and leader.z > -10.0:
		var approach := -10.45 if absf(follower.x) > 0.85 else -9.55
		return Vector3(0, 0, approach)
	if follower.z > -10.0 and follower.z < 0.0:
		if leader.z >= 0.0:
			return Vector3(0, 0, 0.45)
		if leader.z <= -10.0:
			return Vector3(0, 0, -10.45)
	return leader

func constrain(old: Vector3, next: Vector3, span_open: bool, road_open: bool = false) -> Vector3:
	var fixed := next
	fixed.x = clampf(fixed.x, -4.15, 4.15)
	fixed.z = clampf(fixed.z, -21.1 if road_open else -18.25, 8.0)
	if fixed.z < -18.25:
		if old.z < -18.25:
			fixed.x = clampf(fixed.x, -1.36, 1.36)
		elif absf(fixed.x) > 1.36:
			fixed.z = -18.25
	if old.z < 0 and old.z > -10:
		fixed.x = clampf(fixed.x, -HALF_SPAN, HALF_SPAN)
	var crossing := fixed.z < 0 and fixed.z > -10
	if crossing and (not span_open or absf(fixed.x) > HALF_SPAN):
		fixed.z = -10.0 if old.z <= -10.0 else 0.0
	return fixed
