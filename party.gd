extends Node3D

const ROLES := ["Vanguard", "Apothecary", "Ranger", "Arcanist"]
const COLORS := ["ef7950", "48dfbe", "c0db59", "b793ff"]
const SLOTS := [Vector3(0,0,1.65), Vector3(-2,0,0), Vector3(2,0,0), Vector3(0,0,-1.65)]
var members: Array[Node3D] = []
var active := 0
var center := Vector3.ZERO
var step_phase := 0.0

func _ready() -> void:
	for i in 4:
		var actor := Node3D.new()
		actor.name = ROLES[i]
		actor.position = SLOTS[i]
		add_child(actor)
		members.append(actor)

func select_member(index: int) -> void:
	if index >= 0 and index < members.size():
		active = index
		center = members[index].position - SLOTS[index]

func advance(direction: Vector2, delta: float) -> void:
	# Derive the formation center from the controlled actor, never swap positions.
	var leader := members[active]
	var offset := Vector3(direction.x,0,direction.y).limit_length() * 4.8 * delta
	var before := leader.position
	if not offset.is_zero_approx():
		center = (before + offset - SLOTS[active]).limit_length(7.99)
		leader.position = center + SLOTS[active]
	step_phase += before.distance_to(leader.position) * 3.2
	for i in 4:
		var actor := members[i]
		var old := before if i == active else actor.position
		if i != active:
			actor.position = actor.position.lerp(center + SLOTS[i], 1.0 - exp(-9.0 * delta))
		var motion := actor.position - old
		if motion.length_squared() > 0.000001:
			actor.rotation.y = atan2(motion.x, motion.z)
		if actor.has_node("Body"):
			var gait := sin(step_phase + i) * minf(1, motion.length() / maxf(delta * 3, 0.001))
			actor.get_node("Body").position.y = absf(gait) * 0.09
			actor.get_node("Body/Left").position.z = gait * 0.18
			actor.get_node("Body/Right").position.z = -gait * 0.18

