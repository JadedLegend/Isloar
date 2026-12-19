extends Node3D

const IRON := "263249"
const ROOF := "30425a"
const BRASS := "b57847"
const CORAL := "953b35"
const SIGNAL := "64fff2"
const WARM := "ffbb64"
var materials := {}
var span := Node3D.new()
var rng := RandomNumberGenerator.new()
var beacons: Array[MeshInstance3D] = []

func piece(parent: Node3D, shape: Mesh, pos: Vector3, color: String) -> MeshInstance3D:
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.82
		if color in [SIGNAL,WARM,"ff7759","ffe2a6"]: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[color] = mat
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = materials[color]
	part.position = pos
	parent.add_child(part)
	return part

func block(p: Node3D, pos: Vector3, size: Vector3, c: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return piece(p,mesh,pos,c)

func taper(p: Node3D, pos: Vector3, h: float, b: float, t: float, c: String, sides := 10) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.height = h
	mesh.bottom_radius = b
	mesh.top_radius = t
	return piece(p,mesh,pos,c)

func lamp(pos: Vector3, color: String, radius: float, power: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = Color(color)
	light.omni_range = radius
	light.light_energy = power
	add_child(light)

func _ready() -> void:
	rng.seed = 811
	var sky := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("264569")
	sky_mat.sky_horizon_color = Color("dd7792")
	sky_mat.sky_curve = 0.36
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("adc4ff")
	env.ambient_light_energy = 0.25
	env.fog_enabled = true
	env.fog_light_color = Color("625f91")
	env.fog_density = 0.009
	env.fog_sky_affect = 0.18
	sky.environment = env
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-26,55,0)
	sun.light_color = Color("ffb478")
	sun.light_energy = 0.48
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50
	add_child(sun)
	var sea := block(self,Vector3(0,-1.3,-5),Vector3(120,0.1,12),IRON)
	var water := ShaderMaterial.new()
	water.shader = preload("res://ferry/tide.gdshader")
	sea.material_override = water
	for i in 28:
		var x := rng.randf_range(-68,68)
		var h := rng.randf_range(15,43)
		taper(self,Vector3(x,0,-68-rng.randf()*28),h,16,0,"34445c",6)
	for side in [-1,1]:
		for i in 7:
			spire(side*(6+i*3.8),-27-rng.randf()*20,rng.randf_range(5,17))
		for i in 5:
			house(side*(7+i*5.2),-13.2-rng.randf()*4,rng.randf_range(3,6))
		house(side*7,-21,6)
		for z in [1,6,-11,-16]:
			lantern(Vector3(side*4.85,0,z))
		for z in [0,-10]:
			post(Vector3(side*2.08,0,z),z==0)
		lamp(Vector3(side*2,1,0),SIGNAL,4,2.1)
		lamp(Vector3(side*4.55,1.9,5.6),WARM,6,2.4)
		lamp(Vector3(side*4.6,1.9,-12),WARM,6,3)
		# Suspended service cables converge above the far landing.
		for i in 18:
			var x := i+0.5
			var line := block(self,Vector3(side*x,6.4+0.018*x*x,-19),Vector3(1.25,0.046,0.046),IRON)
			line.rotation.z = atan(side*0.036*x)
			if i%3==2: block(self,Vector3(side*x,6.12+0.018*x*x,-19),Vector3(0.15,0.54,0.15),WARM)
	spire(-2.5,-34,12)
	spire(2,-45,16)
	for i in 2:
		var z := 0 if i == 0 else -20
		block(self,Vector3(0,-1.04,z+5),Vector3(100,1.8,10),"4d5361")
		for j in 10:
			for k in 5:
				block(self,Vector3((k-2)*2.1,-0.085,z+j+0.5),Vector3(2.08,0.17,0.982),["66636b","545668","676674"][rng.randi()%3])
		for side in [-1,1]:
			block(self,Vector3(side*1.75,0.004,z+5),Vector3(0.06,0.009,10),BRASS)
			block(self,Vector3(side*4.92,0.25,z+5),Vector3(0.4,0.5,10),IRON)
			block(self,Vector3(side*4.92,0.53,z+5),Vector3(0.46,0.06,10),BRASS)
	gatehouse()
	add_child(span)
	span.position.z = -10
	block(span,Vector3(0,-0.18,5),Vector3(3.6,0.28,10),IRON)
	for x in [-1.5,1.5]:
		block(span,Vector3(x,-0.17,10.01),Vector3(0.53,0.09,0.03),SIGNAL)
	for i in 25:
		block(span,Vector3(0,-0.045,i*0.4+0.2),Vector3(3.5,0.09,0.38),"815442" if i%2 else "996948")
	for side in [-1,1]:
		block(span,Vector3(side*1.73,0.035,5),Vector3(0.074,0.07,10),SIGNAL)

func lower(t: float) -> void:
	span.rotation.x = -0.14 * (1-smoothstep(0,1,t))
	for b in beacons: b.rotation.z = PI/4 + PI/4*t

func lantern(pos: Vector3) -> void:
	var p := Node3D.new()
	p.position = pos
	add_child(p)
	taper(p,Vector3.UP*1.5,3,0.13,0.07,IRON)
	taper(p,Vector3.UP*2.5,0.93,0.22,0.26,WARM,6)
	taper(p,Vector3.UP*3.1,0.3,0.48,0.12,IRON,6)
	taper(p,Vector3.UP*2,0.1,0.3,0.31,BRASS)

func post(pos: Vector3, near_bank: bool) -> void:
	var p := Node3D.new()
	p.position = pos
	add_child(p)
	taper(p,Vector3.UP*0.48,1.84,0.37,0.24,IRON,6)
	for y in [0.18,1.6,1.82]: taper(p,Vector3.UP*y,0.12,0.42,0.42,BRASS,6)
	var jewel := block(p,Vector3.UP*2.27,Vector3.ONE*0.48,SIGNAL)
	if near_bank: beacons.append(jewel)
	block(p,Vector3(0,1,0.33),Vector3(0.055,1.1,0.06),SIGNAL)

func spire(x: float,z: float,h: float) -> void:
	var p := Node3D.new()
	add_child(p)
	p.position = Vector3(x,0,z)
	taper(p,Vector3.UP*h/2,h,2.1,1.4,IRON)
	taper(p,Vector3.UP*h,1,2.25,2.1,BRASS)
	taper(p,Vector3.UP*(h+0.5),0.13,2.22,2.22,SIGNAL)
	taper(p,Vector3.UP*(h+3),5,2.4,0.04,ROOF)
	for i in 5:
		var angle := TAU*i/10
		var pos := Vector3.FORWARD.rotated(Vector3.UP,angle+PI)*1.81
		block(p,pos+Vector3.UP*h*0.73,Vector3(0.12,h*0.42,0.14),WARM if i%2 else SIGNAL)

func house(x: float,z: float,h: float) -> void:
	var pos := Vector3(x,0,z)
	for index in [-2,0,2]:
		block(self,pos+Vector3(index,h/2,2.51),Vector3(0.13,h,0.16),IRON)
	block(self,pos+Vector3(0,2.42,2.58),Vector3(5.1,0.2,0.13),IRON)
	block(self,pos+Vector3.UP*h/2,Vector3(5,h,5),"4e4351")
	for side in [-1,1]:
		var roof := block(self,pos+Vector3(side*1.4,h+1.0,0),Vector3(4,0.28,6),ROOF)
		roof.rotation.z = -side*0.73
		for y in [1.5,h-0.65]:
			block(self,pos+Vector3(side*1.4,y,2.54),Vector3(0.8,0.98,0.08),WARM)
			block(self,pos+Vector3(side*1.4,y,2.6),Vector3(0.08,1.02,0.09),IRON)
	block(self,pos+Vector3(0,h-0.09,2.6),Vector3(5.2,0.18,0.2),BRASS)
	block(self,pos+Vector3(0,h-0.6,2.8),Vector3(1.25,2.6,0.1),CORAL if h > 4.0 else "244b54")
	block(self,pos+Vector3(0,h-0.55,2.88),Vector3(0.55,0.55,0.1),WARM).rotation.z = PI/4

func traveler(p: Node3D) -> void:
	for side in [-1,1]:
		var leg := Node3D.new()
		leg.name = "BootL" if side < 0 else "BootR"
		p.add_child(leg)
		leg.position = Vector3(side*0.14,0.84,0)
		taper(leg,Vector3.DOWN*0.39,0.78,0.085,0.125,"191d2b")
		block(leg,Vector3(0,-0.76,-0.05),Vector3(0.19,0.15,0.34),IRON)
		taper(p,Vector3(side*0.31,1.14,0),0.67,0.076,0.12,IRON).rotation.z = side*0.14
	taper(p,Vector3.UP*1.14,0.59,0.205,0.31,IRON)
	taper(p,Vector3.UP*0.8,0.37,0.36,0.21,"232133")
	taper(p,Vector3.UP*1.58,0.42,0.19,0.14,"202334")
	taper(p,Vector3.UP*1.77,0.16,0.16,0.075,"202334")
	taper(p,Vector3.UP*1.44,0.16,0.36,0.27,CORAL)
	block(p,Vector3(-0.1,1.08,0.26),Vector3(0.44,0.83,0.075),CORAL).rotation.z = -0.14
	block(p,Vector3(-0.1,1.21,0.31),Vector3(0.19,0.19,0.05),WARM).rotation.z = PI/4
	block(p,Vector3(0.04,1.17,0.35),Vector3(0.06,1.73,0.06),BRASS).rotation.z = -0.57
	block(p,Vector3(0.36,1.66,0.35),Vector3(0.36,0.05,0.09),BRASS).rotation.z = -0.57


func gatehouse() -> void:
	# Recessed passage: the warm arch continues through the wall to the ferry hall.
	for side in [-1,1]:
		block(self,Vector3(side*3.5,3.1,-19),Vector3(3.65,6.2,1.5),"484658")
		for level in 6:
			block(self,Vector3(side*1.93,0.29+level*0.56,-18.08),Vector3(0.52,0.53,0.68),"807078")
		block(self,Vector3(side*1.66,1.68,-17.94),Vector3(0.065,3.36,0.06),WARM)
		block(self,Vector3(side*3.48,4.7,-18.1),Vector3(1.33,3.7,0.18),"226166")
		for j in 3:
			block(self,Vector3(side*3.48,4.1+j*0.58,-17.96),Vector3(0.32,0.32,0.06),SIGNAL).rotation.z = PI/4
		for i in 3:
			block(self,Vector3(side*1.69,2,-20-i*2),Vector3(0.15,4,0.15),WARM)
		block(self,Vector3(side*2.15,2.5,-22),Vector3(0.9,5,6),IRON)
	block(self,Vector3(0,5.7,-19),Vector3(10.65,1.37,1.5),"484658")
	block(self,Vector3(0,6.37,-19),Vector3(11,0.32,2.5),BRASS)
	block(self,Vector3(0,6.64,-19),Vector3(11.42,0.26,2.74),ROOF)
	block(self,Vector3(0,5.86,-18),Vector3(0.76,0.76,0.3),WARM).rotation.z = PI/4
	for j in 13:
		var angle := PI * (j+0.5)/13
		var axis := Vector3(cos(angle),sin(angle),0)
		var pivot := Vector3(0,3.36,-18.08)
		block(self,pivot+axis*1.96,Vector3(0.58,0.47,0.68),"807078").rotation.z = angle
		block(self,pivot+axis*1.65,Vector3(0.06,0.43,0.42),WARM).rotation.z = angle
	block(self,Vector3(0,2.55,-25),Vector3(4,5.1,0.4),"ba7051").name = "PassageBackplate"
	block(self,Vector3(0,-0.15,-22),Vector3(4,0.3,6),"836158")
	lamp(Vector3(0,2.2,-18),WARM,6,3)
	lamp(Vector3(0,1.5,-23),WARM,5,4)

