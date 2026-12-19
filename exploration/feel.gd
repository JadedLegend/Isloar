extends Resource

@export_range(1.0, 9.0, 0.1) var opening_pace := 4.1
@export_range(1.0, 9.0, 0.1) var valley_pace := 5.0
@export_range(8.0, 70.0, 1.0) var acceleration := 33.0
@export_range(8.0, 90.0, 1.0) var braking := 52.0
@export_range(180.0, 1440.0, 5.0) var turn_degrees_per_second := 720.0
@export_range(2.0, 10.0, 0.05) var camera_height := 4.85
@export_range(3.0, 13.0, 0.05) var camera_distance := 6.9
@export_range(0.0, 42.0, 0.5) var camera_tilt := 22.0

func velocity(current: Vector2, input: Vector2, pace: float, delta: float) -> Vector2:
	var requested := input.limit_length() * pace
	var rate := acceleration
	if requested.length_squared() < current.length_squared() or current.dot(requested) < 0.0:
		rate = braking
	return current.move_toward(requested, rate * delta)

func animate(actor: Node3D, motion: Vector2, heading: Vector2, delta: float, pace: float) -> void:
	if heading.length_squared() > 0.0004:
		var facing := atan2(-heading.x, -heading.y)
		actor.rotation.y = rotate_toward(actor.rotation.y, facing, deg_to_rad(turn_degrees_per_second) * delta)
	var phase := float(actor.get_meta("gait", 0.0)) + motion.length() * 3.6
	actor.set_meta("gait", phase)
	var fraction := clampf(motion.length() / maxf(delta * pace, 0.001), 0.0, 1.0)
	var stride := sin(phase) * fraction * 0.47
	actor.get_node("BootL").rotation.x = stride
	actor.get_node("BootR").rotation.x = -stride

