extends Node3D

var marker: MeshInstance3D
var materials := {}
var rng := RandomNumberGenerator.new()

func piece(parent: Node3D, mesh: Mesh, pos: Vector3, color: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.87
		materials[color] = mat
	node.material_override = materials[color]
	node.position = pos
	parent.add_child(node)
	return node

func box(parent: Node3D, pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return piece(parent, mesh, pos, color)

func column(parent: Node3D, pos: Vector3, base: float, top: float, height: float, color: String, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = sides
	mesh.rings = 0
	mesh.bottom_radius = base
	mesh.top_radius = top
	mesh.height = height
	return piece(parent, mesh, pos, color)

func ring(radius: float, width: float, y: float, color: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - width
	mesh.outer_radius = radius + width
	mesh.rings = 80
	mesh.ring_segments = 6
	return piece(self,mesh,Vector3.UP*y,color)

func _ready() -> void:
	rng.seed = 1249
	var sky := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("90adbb")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9d6ff")
	env.ambient_light_energy = 0.48
	sky.environment = env
	add_child(sky)
	build_ruins()
	for i in 4:
		dress($Party.members[i], i, $Party.COLORS[i])
	marker = ring(0.84,0.045,0.06,"fff1a5")
	marker.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	$Camera.position = camera_target()
	marker.position = $Party.members[0].position + Vector3.UP * 0.06

func camera_target() -> Vector3:
	var focus: Vector3 = $Party.members[$Party.active].position
	return $Party.center.lerp(focus,0.45) + Vector3(0,9.2,9.5)

func _physics_process(delta: float) -> void:
	$Party.advance($Controls.direction,delta)
	marker.position = $Party.members[$Party.active].position + Vector3.UP * 0.06
	$Camera.position = $Camera.position.lerp(camera_target(),1.0-exp(-8*delta))

func build_ruins() -> void:
	box(self,Vector3(0,-0.26,0),Vector3(68,0.4,68),"405c50")
	column(self,Vector3(0,-0.12,0),10.5,10.5,0.22,"53636a",64)
	for i in 32:
		var angle := i * TAU / 32
		var axis := Vector3.FORWARD.rotated(Vector3.UP,angle)
		var stone := ["89918b","768381","687b79"][i%3] as String
		box(self,axis*10.45,Vector3(2,0.17,0.78),stone).rotation.y = angle
		box(self,axis*6.8,Vector3(0.028,0.01,6.4),"43515a").rotation.y = angle
		if i % 4 == 0:
			box(self,axis*3.55,Vector3(0.35,0.04,0.35),"dcbe7c").rotation.y = angle+PI/4
		if i % 3 == 1:
			var h := rng.randf_range(1.7,4.3) if axis.z < 0 else 0.8
			column(self,axis*11.6+Vector3.UP*h/2,0.7,0.6,h,stone)
			column(self,axis*11.6+Vector3.UP*h,0.83,0.83,0.3,"a7a792")
	for radius in [3.3,3.8,7.1,9.9]:
		ring(radius,0.036,0,"a99c78")
	for i in 8:
		var angle := i*PI/4
		box(self,Vector3.FORWARD.rotated(Vector3.UP,angle)*1.5,Vector3(0.08,0.012,2.8),"a99c78").rotation.y = angle
	# Broken tower, with a gap framing a pale teal beacon.
	for i in 16:
		var angle := i*TAU/16
		if i in [7,8,9]: continue
		var h := rng.randf_range(3.0,7.5)
		var pos := Vector3(0,0,-16)+Vector3.FORWARD.rotated(Vector3.UP,angle)*4
		box(self,pos+Vector3.UP*h/2,Vector3(1.57,h,1.1),"63757b").rotation.y = angle
		box(self,pos+Vector3.UP*h,Vector3(1.64,0.34,1.3),"939987").rotation.y = angle
	column(self,Vector3(0,2,-15),0.5,0,4,"65ffe2",5)
	for i in 115:
		var pos := Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)*rng.randf_range(11,24)
		if pos.z > 15: continue
		var h := rng.randf_range(0.3,1.3)
		if pos.length()>14 and pos.z < 2 and i%2 == 0:
			column(self,pos+Vector3.UP,0.24,0.18,2,"503f39")
			column(self,pos+Vector3.UP*3,1.55,0,4.8,"234941",7)
			column(self,pos+Vector3.UP*4.4,1.13,0,3.4,"397059",7)
		else:
			column(self,pos+Vector3.UP*h/2,0.8,0.34,h,"6d914e" if i%3 else "a48652",5)

func dress(actor: Node3D, role: int, cloth: String) -> void:
	var body := Node3D.new()
	body.name = "Body"
	actor.add_child(body)
	for side in [-1,1]:
		box(body,Vector3(side*0.15,0.23,0),Vector3(0.21,0.46,0.31),"242738").name = "Left" if side < 0 else "Right"
		box(body,Vector3(side*0.36,0.9,0),Vector3(0.21,0.48,0.28),cloth)
	column(body,Vector3(0,0.79,0),0.42,0.28,0.78,cloth)
	column(body,Vector3(0,0.78,0),0.37,0.36,0.115,"523630")
	column(body,Vector3(0,1.18,0),0.45,0.33,0.19,"ffd28a")
	column(body,Vector3(0,1.48,0),0.31,0.32,0.49,"343147")
	for side in [-1,1]:
		box(body,Vector3(side*0.106,1.49,0.297),Vector3(0.06,0.085,0.035),"fff6c6")
	column(body,Vector3(0,1.74,0),0.38,0.23,0.24,cloth)
	match role:
		0:
			box(body,Vector3(0,1.96,0),Vector3(0.15,0.3,0.61),cloth)
			box(body,Vector3(0.44,0.89,0.37),Vector3(0.64,0.88,0.15),"ffd28a")
			box(body,Vector3(0.44,0.89,0.46),Vector3(0.52,0.76,0.06),"9d3932")
			box(body,Vector3(-0.46,1.23,0.25),Vector3(0.13,1.23,0.09),"dee7ef").rotation.z = 0.25
		1:
			column(body,Vector3(0,1.89,0),0.22,0.12,0.23,"ffffdb")
			box(body,Vector3(0,0.94,-0.38),Vector3(0.59,0.57,0.25),"8b563d")
			column(body,Vector3(-0.51,0.8,0.25),0.19,0.13,0.33,"ff9c68")
			column(body,Vector3(-0.51,1.02,0.25),0.07,0.07,0.12,"fff7db")
		2:
			column(body,Vector3(0,1.9,-0.13),0.32,0,0.52,cloth).rotation.x = -0.65
			for side in [-1,1]:
				box(body,Vector3(0.47,0.97+side*0.37,0.25),Vector3(0.08,0.86,0.08),"ffbd62").rotation.z = side*0.5
			box(body,Vector3(0.27,0.97,0.25),Vector3(0.018,1.52,0.018),"fff4c2")
		3:
			column(body,Vector3(0,1.68,0),0.57,0.56,0.07,"774fb5")
			column(body,Vector3(0,2,0),0.38,0,0.75,cloth)
			column(body,Vector3(-0.53,0.97,0.14),0.055,0.055,1.94,"ffce79")
			box(body,Vector3(-0.53,2.05,0.14),Vector3.ONE*0.24,"79edff").rotation.z = PI/4

