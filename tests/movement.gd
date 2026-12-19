extends SceneTree

var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	await process_frame
	var world = load("res://training.tscn").instantiate()
	root.add_child(world)
	await process_frame
	check(run(world) == true, "Test did not complete")
	world.free()
	print("Failures: ", failures)
	quit(1 if failures else 0)

func run(world) -> bool:
	if not world.has_node("Party"):
		check(false, "No playable party")
		return true
	var p = world.get_node("Party")
	check(p.members.size() == 4, "Four members")
	var lead: Node3D = p.members[0]
	var start := lead.position
	p.advance(Vector2.RIGHT, 0.1)
	var straight := lead.position.distance_to(start)
	check(straight > 0.1, "Leader responds")
	start = lead.position
	p.advance(Vector2.ONE, 0.1)
	check(is_equal_approx(lead.position.distance_to(start), straight), "No diagonal boost")
	for i in [1,2,3,0]:
		var member: Node3D = p.members[i]
		start = member.position
		p.select_member(i)
		check(p.active == i and member.position == start, "Switch without teleport")
		p.advance(Vector2.UP, 0.1)
		check(member.position.z < start.z, "New leader responds")
	for tick in 30:
		p.advance(Vector2.RIGHT, 1.0/60)
	p.select_member(3)
	for tick in 60:
		p.advance(Vector2.ZERO, 1.0/60)
	check(absf(lead.position.x - p.members[3].position.x) < 0.01, "Regroup around new leader at rest")
	p.select_member(0)
	for dir in [Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT, Vector2.UP]:
		for tick in 300:
			p.advance(dir, 1.0/60)
		for member in p.members:
			check(member.position.length() <= 10.0, "Inside arena")
			check(member.position.distance_to(lead.position) < 4.5, "Followers caught up")
			for other in p.members:
				check(member == other or member.position.distance_to(other.position) > 1.0, "Separate formation slots")
	return true


