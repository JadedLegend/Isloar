extends Node3D

signal chapter_finished

const Checkpoint = preload("res://opening/checkpoint.gd")
const InputLayer = preload("res://opening/input.gd")
const UI = preload("res://opening/ui.gd")
const World = preload("res://opening/world.gd")
const Feel = preload("res://exploration/feel.gd")
const Drill = preload("res://opening/drill.gd")
@export var feel: Feel

enum Stage { ARRIVAL, CROSSING, ERRAND, PRACTICE, DEPARTURE, FINISHED }
enum Route { UNSET, QUAY, GARDEN }
enum Decision { UNSET, TOGETHER, ALONE }

var base_checkpoint_path := str(ProjectSettings.get_setting("crucible/opening_checkpoint_path", Checkpoint.DEFAULT_PATH))
var checkpoint_path := Checkpoint.playthrough_path(base_checkpoint_path)
var replay_button := "Replay solo starter"
var world: World
var ui: UI
var inputs: InputLayer
var camera: Camera3D
var traveler: Node3D
var mara: Node3D
var mara_label: Label3D
var stage := Stage.ARRIVAL
var route := Route.UNSET
var decision := Decision.UNSET
var active := 0
var span := 0.0
var lead_velocity := Vector2.ZERO
var feedback := ""
var feedback_time := 0.0
var transitioning := false
var drill := Drill.new()
var starter_complete := false
var last_hud := ""
var failed_to_save := false

func _ready() -> void:
	if feel == null:
		feel = Feel.new()
	var prior := Checkpoint.load_state(checkpoint_path)
	if Checkpoint.replaying():
		replay_button = "Return to main journey"
	elif not Checkpoint.load_state(base_checkpoint_path + ".starter").is_empty():
		replay_button = "Resume solo replay"
	stage = int(prior.get("stage", Stage.ARRIVAL))
	route = int(prior.get("route", Route.UNSET))
	decision = int(prior.get("decision", Decision.UNSET))
	active = int(prior.get("active", 0))
	starter_complete = bool(prior.get("starter_complete", false))
	world = World.new()
	add_child(world)
	traveler = world.make_actor("Traveler", Color("953b35"))
	mara = world.make_actor("Mara", Color("357f79"))
	mara_label = world.label_at("Mara", World.MARA_POST + Vector3(-0.95, 2.05, -0.55))
	_restore_positions()
	world.set_gate_open(stage == Stage.FINISHED, true)
	span = 1.0 if stage >= Stage.CROSSING else 0.0
	world.lower(span)
	world.apply_route(route)
	camera = Camera3D.new()
	camera.fov = 57.0
	add_child(camera)
	camera.current = true
	_move_camera(0.0, true)
	inputs = InputLayer.new()
	add_child(inputs)
	inputs.choice_requested.connect(choose)
	inputs.switch_requested.connect(switch_leader)
	ui = UI.new()
	if Checkpoint.replaying():
		ui.place_title = "REEDBANK  /  STARTER REPLAY"
	add_child(ui)
	ui.attach_movement(inputs)
	ui.choice_requested.connect(choose)
	ui.switch_requested.connect(switch_leader)
	_update_hud()

func _restore_positions() -> void:
	match stage:
		Stage.ARRIVAL, Stage.CROSSING:
			traveler.position = Vector3(0, 0, 6.0)
		Stage.ERRAND:
			traveler.position = Vector3(0, 0, -10.8)
		Stage.PRACTICE:
			traveler.position = World.SLUICE + Vector3(0.6, 0, 0.8)
		Stage.DEPARTURE, Stage.FINISHED:
			traveler.position = World.ROAD + Vector3(0.9, 0, 1.25)
	if joined():
		var position := traveler.position
		if active == 1:
			mara.position = position
			traveler.position = position + Vector3(0.7, 0, 1.4)
		else:
			mara.position = position + Vector3(-1.0, 0, 1.3)
	else:
		mara.position = World.MARA_POST + Vector3(-0.95, 0, -0.55)

func _physics_process(delta: float) -> void:
	walk(inputs.movement(), delta)

func walk(direction: Vector2, delta: float) -> void:
	if transitioning:
		return
	feedback_time = maxf(0.0, feedback_time - delta)
	world.update_feedback(delta)
	if stage == Stage.PRACTICE:
		var health := drill.health
		drill.tick(delta, _near(World.MARA_POST))
		if drill.health < health:
			world.play_cue(&"block" if drill.phase == Drill.Phase.OPEN else &"hit")
		var windup := drill.timer * 1.35 if drill.phase == Drill.Phase.WINDUP else 0.0
		world.show_practice(drill.cue(), windup)
	if stage >= Stage.CROSSING:
		span = move_toward(span, 1.0, delta / 1.15)
		world.lower(span)
	var lead := controlled()
	lead_velocity = feel.velocity(lead_velocity, direction, feel.opening_pace, delta)
	var step := Vector3(lead_velocity.x, 0, lead_velocity.y) * delta
	_move_actor(lead, lead.position + step, delta, direction)
	if joined():
		var follower := traveler if active == 1 else mara
		var gap := lead.position - follower.position
		var destination := world.follow_target(follower.position, lead.position)
		if gap.length() > 1.7 or destination != lead.position:
			var pace := feel.opening_pace * delta * (1.28 if gap.length() > 3.0 else 1.0)
			_move_actor(follower, follower.position.move_toward(destination, pace), delta)
	if stage == Stage.CROSSING and lead.position.z <= -10.65:
		_change_stage(Stage.ERRAND)
		_show_feedback("East quay. The sluice is beside the garden.")
	if stage == Stage.FINISHED and not failed_to_save and lead.position.z <= World.VALLEY_THRESHOLD:
		_enter("res://valley/valley.tscn")
		return
	_move_camera(delta)
	_update_hud()

func _move_actor(actor: Node3D, destination: Vector3, delta: float, intent: Vector2 = Vector2.ZERO) -> void:
	var old := actor.position
	actor.position = world.constrain(old, destination, span >= 1.0, world.gate_passable())
	var travel := actor.position - old
	var motion := Vector2(travel.x, travel.z)
	var heading := intent if intent.length_squared() > 0.01 else motion
	feel.animate(actor, motion, heading, delta, feel.opening_pace)

func _move_camera(delta: float, immediate: bool = false) -> void:
	var point := controlled().position
	var target := point + Vector3(0, feel.camera_height, feel.camera_distance)
	camera.position = target if immediate else camera.position.lerp(target, 1.0 - exp(-10.0 * delta))
	camera.rotation_degrees.x = -feel.camera_tilt

func choose(slot: int) -> void:
	if transitioning or slot < 0 or slot >= _options().size():
		return
	if _story_options().is_empty():
		_inspect()
		_update_hud()
		return
	match stage:
		Stage.ARRIVAL:
			world.play_cue(&"bridge")
			_show_feedback("Signal sent. The bridge is lowering.")
			_change_stage(Stage.CROSSING)
		Stage.ERRAND:
			route = Route.QUAY if slot == 0 else Route.GARDEN
			world.apply_route(route)
			world.play_cue(&"bell" if route == Route.QUAY else &"water")
			_show_feedback("You rang the ferry bell." if route == Route.QUAY else "Water ran down the furrows. The beds are wet.")
			_change_stage(Stage.PRACTICE)
		Stage.PRACTICE:
			if drill.phase in [Drill.Phase.READY, Drill.Phase.RESET]:
				drill.begin()
			else:
				var previous := drill.phase
				drill.use(slot, _near(World.MARA_POST))
				if previous != drill.phase:
					world.play_cue(&"strike")
			if drill.phase == Drill.Phase.COMPLETE:
				starter_complete = true
				decision = Decision.ALONE
				world.show_practice("", 0.0)
				_show_feedback("Strike, guard, then counter. You can head to Hollowmere on your own.")
				_change_stage(Stage.DEPARTURE)
			else:
				_update_hud()
		Stage.DEPARTURE:
			stage = Stage.FINISHED
			_save()
			if failed_to_save:
				stage = Stage.DEPARTURE
			else:
				world.set_gate_open(true)
				world.play_cue(&"gate")
				_show_feedback("Checkpoint saved. The gate is opening.")
				chapter_finished.emit()
			_update_hud()
		Stage.FINISHED:
			if failed_to_save:
				_save()
				if not failed_to_save:
					world.set_gate_open(true)
				_update_hud()
			elif slot == 2:
				ProjectSettings.set_setting(Checkpoint.REPLAY_SETTING, not Checkpoint.replaying())
				_enter("res://opening/present.tscn")
			else:
				var destination := "res://valley/valley.tscn" if slot == 0 else "res://tower/tower.tscn"
				_enter(destination)

func _enter(destination: String) -> void:
	if transitioning or failed_to_save:
		return
	transitioning = true
	get_tree().call_deferred("change_scene_to_file", destination)

func _show_feedback(message: String) -> void:
	feedback = message
	feedback_time = 3.5

func _inspection() -> String:
	if stage >= Stage.PRACTICE:
		if _near(World.GARDEN_BEDS) or _near(World.SLUICE):
			return "garden"
		if _near(World.QUAY_BELL):
			return "bell"
	if stage == Stage.CROSSING and span >= 1.0 and _near(World.SIGNAL_POST):
		return "bridge"
	return ""

func _inspect() -> void:
	match _inspection():
		"garden":
			_show_feedback("The channel is running and the beds are watered." if route == Route.GARDEN else "The beds are dry. The water went to the ferry bell.")
		"bell":
			if route == Route.QUAY:
				world.play_cue(&"bell")
				_show_feedback("The last ferry hears the bell.")
			else:
				_show_feedback("The bell is idle. The water went to the garden.")
		"bridge":
			_show_feedback("The bridge is down. You can cross.")

func switch_leader() -> void:
	if joined():
		active = 1 - active
		lead_velocity = Vector2.ZERO
		_save()
		_update_hud()

func controlled() -> Node3D:
	return mara if active == 1 else traveler

func joined() -> bool:
	return decision == Decision.TOGETHER

func _change_stage(next: Stage) -> void:
	stage = next
	_save()
	_update_hud()

func _save() -> void:
	failed_to_save = not Checkpoint.save_state({
		"stage": stage, "route": route, "decision": decision, "active": active,
		"starter_complete": starter_complete,
	}, checkpoint_path)
	if failed_to_save:
		feedback_time = 0.0

func _near(point: Vector3) -> bool:
	return controlled().position.distance_to(point) < 1.8

func _options() -> PackedStringArray:
	var story := _story_options()
	if not story.is_empty():
		return story
	match _inspection():
		"garden":
			return ["Check the garden"]
		"bell":
			return ["Ring the ferry bell" if route == Route.QUAY else "Check the ferry bell"]
		"bridge":
			return ["Check the bridge"]
	return []

func _story_options() -> PackedStringArray:
	match stage:
		Stage.ARRIVAL:
			if _near(World.SIGNAL_POST):
				return ["Signal the bridge"]
		Stage.ERRAND:
			if _near(World.SLUICE):
				return ["Ready the ferry bell", "Water the garden beds"]
		Stage.PRACTICE:
			if _near(World.MARA_POST):
				match drill.phase:
					Drill.Phase.READY:
						return ["Try the practice post"]
					Drill.Phase.RESET:
						return ["Reset practice"]
					Drill.Phase.STRIKE:
						return ["Strike"]
					Drill.Phase.WINDUP:
						return ["Strike", "Guard"]
					Drill.Phase.OPEN:
						return ["Strike", "Guard", "Riposte"]
		Stage.DEPARTURE:
			if _near(World.ROAD):
				return ["Rest and open the gate"]
		Stage.FINISHED:
			if failed_to_save:
				return ["Retry checkpoint"]
			if _inspection().is_empty():
				return ["Enter Hollowmere", "Visit the tower trial", replay_button]
	return []

func _update_hud() -> void:
	mara_label.visible = stage == Stage.PRACTICE
	var waypoint: Vector3 = [World.SIGNAL_POST, Vector3(0, 0, -10.75), World.SLUICE, World.MARA_POST, World.ROAD, World.ROAD][stage]
	world.mark_waypoint(waypoint)
	var goal := ""
	var news := ""
	match stage:
		Stage.ARRIVAL:
			goal = "Cross the river"
			news = "The mill sent for a hand at the sluice. Head to the two signal posts."
		Stage.CROSSING:
			goal = "Cross to the far quay" if span >= 1.0 else "Wait for the span to lower"
		Stage.ERRAND:
			goal = "Check the sluice to the left"
			news = "The quay needs its ferry bell. The garden has gone dry. The sluice can serve one before dusk."
		Stage.PRACTICE:
			goal = "Practice with Mara"
			news = "Try the wooden sparring post beside Mara."
			if drill.active() or drill.phase == Drill.Phase.RESET:
				goal = "%s · %s" % [Drill.WEAPON, Drill.ARMOR]
				news = "%s  Health %d/%d." % [drill.feedback, drill.health, Drill.MAX_HEALTH]
				if not _near(World.MARA_POST):
					news = "Step back to the practice post to continue."
		Stage.DEPARTURE:
			goal = "Follow the lanterns to the valley road"
			news = "Mara will walk with you." if joined() else "Rest at the gate to save and open the way to Hollowmere."
		Stage.FINISHED:
			goal = "Enter Hollowmere"
			news = "Walk through the arch or choose Enter Hollowmere."
			if not failed_to_save:
				news += " Your progress is saved."
	if feedback_time > 0.0:
		news = feedback + "\n" + news
	if failed_to_save:
		news += " The checkpoint couldn't save."
	var lead := ("Mara" if active == 1 else "Traveler") if joined() else ""
	var options := _options()
	var fingerprint := str([goal, news, lead, options])
	if fingerprint != last_hud:
		last_hud = fingerprint
		ui.update_content(goal, news, lead, options)
