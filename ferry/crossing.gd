extends Node3D

const WIDTH := 1.45
const REACH := 2.1
const SPEED := 4.1
var hero := Node3D.new()
var open := false
var arrived := false
var progress := 0.0
var finger := -1
var origin := Vector2.ZERO
var stick := Vector2.ZERO
var gait := 0.0

func _ready() -> void:
	add_child(hero)
	hero.position = Vector3(0,0,6)
	$Harbor.traveler(hero)
	move_traveler(Vector2.ZERO, 0)

func in_reach() -> bool:
	return hero.position.z >= 0 and hero.position.z < REACH and absf(hero.position.x) < WIDTH

func activate() -> void:
	if in_reach(): open = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E,KEY_SPACE]:
		activate()
	if event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		activate()
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if event.position.x > get_viewport().get_visible_rect().size.x/2:
				activate()
			elif finger == -1:
				finger = event.index
				origin = event.position
		elif event.index == finger:
			release()
	if event is InputEventScreenDrag and event.index == finger:
		var drag: Vector2 = event.position - origin
		stick = (drag / 80).limit_length() if drag.length() > 10 else Vector2.ZERO

func release() -> void:
	finger = -1
	stick = Vector2.ZERO

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]: release()

func _physics_process(delta: float) -> void:
	var x := int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	var z := int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))
	var keys := Vector2(x,z) + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	move_traveler(stick if finger >= 0 else keys, delta)

func move_traveler(direction: Vector2, delta: float) -> void:
	if open: progress = move_toward(progress, 1, delta / 1.6)
	var old := hero.position
	var next := old + Vector3(direction.x,0,direction.y).limit_length() * SPEED * delta
	# Resolve the two quays and the narrower hinged span separately.
	var on_span := old.z < 0 and old.z > -10
	next.x = clampf(next.x, -WIDTH, WIDTH) if on_span else clampf(next.x,-4.2,4.2)
	next.z = clampf(next.z,-16,8)
	if absf(next.x) > WIDTH or progress < 1:
		next.z = minf(-10,next.z) if old.z <= -10 else maxf(0,next.z)
	hero.position = next
	var motion := next - old
	gait += motion.length() * 4.1
	if not motion.is_zero_approx(): hero.rotation.y = lerp_angle(hero.rotation.y,atan2(-motion.x,-motion.z),1-exp(-16*delta))
	var stride := sin(gait) * minf(1,motion.length()/maxf(delta*SPEED,0.001))
	hero.get_node("BootL").rotation.x = stride * 0.51
	hero.get_node("BootR").rotation.x = -stride * 0.51
	$Camera.position = Vector3(next.x*0.68,3.15,next.z+5.3)
	$Harbor.lower(progress)
	arrived = arrived or next.z <= -11
	var touch := DisplayServer.is_touchscreen_available()
	if arrived:
		$Hint.text = "East bank   ·   The crossing is open."
	elif open:
		$Hint.text = "Lowering the span…" if progress < 1 else "Cross to the east bank"
	elif in_reach():
		$Hint.text = "Tap right to signal the bridge" if touch else "E   ·   Signal the bridge"
	else:
		$Hint.text = ("Drag left side" if touch else "WASD") + "   ·   Approach the two signal posts"


