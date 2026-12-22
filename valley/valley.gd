extends Node3D

const World = preload("res://valley/world.gd")
const Progress = preload("res://valley/progress.gd")
const CompanionLife = preload("res://valley/companion_life.gd")
const Checkpoint = preload("res://opening/checkpoint.gd")
const UI = preload("res://opening/ui.gd")
const Controls = preload("res://opening/input.gd")
const Feel = preload("res://exploration/feel.gd")
@export var feel: Feel

enum Site { ROAD, MILL, GROVE, PUMP, CAMP, RIDGE, IVO, NONE }
const LANDMARKS := [World.START, World.MILL, World.GROVE, World.PUMP, World.CAMP, World.RIDGE, World.IVO]

var path := Checkpoint.playthrough_path(str(ProjectSettings.get_setting("crucible/valley_checkpoint_path", Progress.DEFAULT_PATH)))
var reedbank_path := Checkpoint.playthrough_path(str(ProjectSettings.get_setting("crucible/opening_checkpoint_path", Checkpoint.DEFAULT_PATH)))
var clock: Callable
var state: Dictionary
var world: World
var ui: UI
var inputs: Controls
var camera: Camera3D
var actors: Array[Node3D] = []
var choosing_assignment := false
var show_party := false
var save_failed := false
var event_line := ""
var last_site := Site.NONE
var last_hud := ""
var lead_velocity := Vector2.ZERO
var companion_decisions := CompanionLife.new()
var viewing_possible := false
var present_poses: Array[Transform3D] = []

func _ready() -> void:
	if feel == null:
		feel = Feel.new()
	var from_datura := get_tree().has_meta(&"hollowmere_road_arrival")
	if from_datura:
		get_tree().remove_meta(&"hollowmere_road_arrival")
	var reedbank := Checkpoint.load_state(reedbank_path)
	var starter_complete := from_datura or bool(reedbank.get("starter_complete", false))
	state = Progress.load_state(path, int(reedbank.get("decision", 0)) == 1, int(reedbank.get("route", 0)), int(reedbank.get("active", 0)), starter_complete)
	world = World.new()
	add_child(world)
	for member in range(Progress.NAMES.size()):
		actors.append(world.make_person(Progress.NAMES[member], Color(World.CLOAKS[member])))
	world.set_flow(int(state["route"]))
	var starting_point: Vector2 = World.START if from_datura else LANDMARKS[int(state["stop"])]
	var leading := int(state["leader"])
	for member in range(actors.size()):
		var standing := starting_point
		if member == 2 and not bool(state["ivo"]):
			standing = World.IVO
		elif member != leading:
			standing = world.safe_pace_position(starting_point, Vector2(-0.7 - 0.45 * member, 0.7))
		actors[member].position = Vector3(standing.x, 0, standing.y)
	_update_actors()
	camera = Camera3D.new()
	camera.fov = 58
	add_child(camera)
	camera.current = true
	_move_camera(0)
	inputs = Controls.new()
	add_child(inputs)
	inputs.choice_requested.connect(choose)
	inputs.switch_requested.connect(switch_leader)
	ui = UI.new()
	ui.place_title = "HOLLOWMERE  /  THE PRESENT"
	add_child(ui)
	ui.attach_movement(inputs)
	ui.choice_requested.connect(choose)
	ui.switch_requested.connect(switch_leader)
	_check_assignment()
	_update_hud()

func _physics_process(delta: float) -> void:
	walk(inputs.movement(), delta)
	if not viewing_possible:
		_check_assignment()

func walk(direction: Vector2, delta: float) -> void:
	var lead := int(state["leader"])
	var speed := feel.valley_pace + minf(0.85, 0.12 * float(state["fieldcraft"][lead]))
	var dt := minf(delta, 0.14)
	var point := _position(lead)
	lead_velocity = feel.velocity(lead_velocity, direction, speed, dt)
	_move_actor(lead, point + lead_velocity * dt, dt, direction)
	var leader_point := _position(lead)
	for member in Progress.members(state):
		if member == lead:
			continue
		var old := _position(member)
		var next := world.follow_target(old, leader_point)
		if old.distance_to(leader_point) > 1.55 or next != leader_point:
			_move_actor(member, old.move_toward(next, speed * dt * 1.13), dt)
			if _position(member).distance_to(old) < speed * dt * 0.15:
				var around := (next - old).normalized().orthogonal()
				_move_actor(member, old + around * speed * dt, dt)
	_move_camera(dt)
	var site := _site()
	if site != last_site:
		event_line = ""
		choosing_assignment = false
		show_party = false
		last_site = site
	_update_hud()

func choose(index: int) -> void:
	var site := _site()
	var options := _options(site)
	if index < 0 or index >= options.size():
		return
	event_line = ""
	if viewing_possible:
		if index == 0:
			_set_possible(false)
		else:
			event_line = _possible_observation(site)
			_update_hud()
		return
	var changed := false
	match site:
		Site.ROAD:
			if save_failed and not _save():
				_update_hud()
				return
			if index == 0:
				_return_to_datura()
			else:
				get_tree().change_scene_to_file("res://opening/present.tscn")
			return
		Site.MILL, Site.GROVE:
			changed = _visit_outlet(1 if site == Site.MILL else 2)
		Site.PUMP:
			changed = _use_regulator(index)
		Site.CAMP:
			changed = _visit_camp(index)
		Site.RIDGE:
			if state["finished"]:
				if save_failed:
					if _save():
						event_line = "The tower mark is saved."
					_update_hud()
				elif index == 0:
					_set_possible(true)
				else:
					_return_to_datura()
				return
			changed = Progress.finish(state)
			event_line = "The tower answers the restored current. You can look into the Possible here." if changed else "The regulator needs water before the tower will answer."
		Site.IVO:
			if index == 0:
				changed = Progress.invite_ivo(state)
				if changed:
					companion_decisions.observe(state["lives"][1], &"joined")
					event_line = "Ivo joins you. He keeps the old trails by choice."
			else:
				event_line = "Ivo stays by the grove. You can ask again if you come back."
	if changed:
		state["stop"] = site
		_save()
	world.set_flow(int(state["route"]))
	_update_actors()
	_update_hud()

func _set_possible(enabled: bool) -> void:
	viewing_possible = enabled
	if enabled:
		for actor in actors:
			present_poses.append(actor.transform)
		actors[2].visible = bool(state["ivo"]) and Progress.members(state).has(2)
		world.ivo_marker.hide()
		ui.place.text = "HOLLOWMERE  /  THE POSSIBLE"
	else:
		for member in actors.size():
			actors[member].transform = present_poses[member]
		present_poses.clear()
		_update_actors()
		ui.place.text = ui.place_title
	lead_velocity = Vector2.ZERO
	last_site = _site()
	world.set_possible(enabled)
	_move_camera(0.0)
	_update_hud()

func _possible_observation(site: Site) -> String:
	var route := int(state["route"])
	if site == Site.MILL:
		if route in [1, 3]:
			return "A water-fed loader rolls sacks out of Nessa's mill. The old wheel still turns beneath it."
		return "The loader is unlit. The mill has become a storehouse for flour brought up from Reedbank."
	if route in [2, 3]:
		return "Young trees grow in lifted trays. The nursery sends them downriver to hold the banks."
	return "The nursery trays stand empty. Stone holds the bank where the roots would have spread."

func _return_to_datura() -> void:
	ProjectSettings.set_setting(Checkpoint.REPLAY_SETTING, false)
	get_tree().set_meta(&"datura_trail_arrival", true)
	get_tree().change_scene_to_file("res://modern/present.tscn")

func switch_leader() -> void:
	if viewing_possible or Progress.members(state).size() < 2:
		return
	Progress.cycle_leader(state)
	lead_velocity = Vector2.ZERO
	_save()
	_update_hud()

func _visit_outlet(outlet: int) -> bool:
	var had_pin := bool(state["pin"])
	var changed := Progress.survey(state, outlet)
	if changed and not had_pin and bool(state["pin"]):
		_observe_party(&"pin_found", outlet)
		event_line = "You found an old gate pin in the dry outlet. Fit it at the regulator to serve both places."
	elif changed:
		if outlet == 1:
			event_line = "You marked the mill race. Without a current, Nessa can't turn the wheel."
		else:
			event_line = "You marked the grove basin. Water here fills the nursery beds and lifts the north bridge."
	elif int(state["route"]) in [outlet, 3]:
		event_line = "Nessa has the wheel turning." if outlet == 1 else "Water reaches the nursery. The north bridge has lifted into place."
	else:
		event_line = "This outlet is on your survey. Its channel is still dry."
	return changed

func _use_regulator(choice: int) -> bool:
	if int(state["survey"]) != 3:
		event_line = "Follow both channels to find out who depends on the water."
		return false
	if int(state["route"]) == 0:
		var destination := choice + 1
		if Progress.route_water(state, destination):
			_observe_party(&"water_routed", destination)
			event_line = "The mill wheel starts below you. The grove remains dry." if destination == 1 else "The basin fills and raises the north bridge. The mill remains still."
			if Progress.can_invite_ivo(state):
				event_line += " Level 3. You can ask Ivo to join near the grove."
			return true
	if Progress.repair(state):
		_observe_party(&"both_restored")
		event_line = "The pin holds both gates open. The mill and grove each have water now."
		return true
	return false

func _visit_camp(index: int) -> bool:
	if choosing_assignment:
		var candidates := _candidates()
		choosing_assignment = false
		if index < candidates.size():
			var member := candidates[index]
			var outlet: int = companion_decisions.choose_survey(state["lives"][member - 1], member, int(state["route"]))
			if Progress.send_survey(state, member, _now(), outlet):
				event_line = "%s chose to start at the %s. You can keep exploring." % [Progress.NAMES[member], "mill" if outlet == 1 else "grove"]
				return true
		return false
	if index == 1:
		choosing_assignment = true
		return false
	show_party = true
	var finished_assignment := _settle_assignment()
	event_line = _party_summary()
	if finished_assignment or not str(state["report"]).is_empty():
		event_line = str(state["report"]) + " " + event_line
	return true

func _settle_assignment() -> bool:
	var returning := int(state["assignment"])
	var outlet := int(state["assignment_outlet"])
	if returning == 0 or not Progress.resolve_survey(state, _now()):
		return false
	if outlet > 0:
		companion_decisions.observe(state["lives"][returning - 1], &"survey_returned", outlet)
	var at := _position(int(state["leader"]))
	var landing := world.safe_pace_position(at, Vector2(-1.05, 0.7))
	actors[returning].position = Vector3(landing.x, 0, landing.y)
	event_line = str(state["report"])
	return true

func _check_assignment() -> void:
	if _settle_assignment():
		_save()
		_update_actors()
		_update_hud()

func _observe_party(event: StringName, outlet: int = 0) -> void:
	for member in Progress.members(state):
		if member > 0:
			companion_decisions.observe(state["lives"][member - 1], event, outlet)

func _candidates() -> Array[int]:
	var people: Array[int] = []
	if int(state["survey"]) != 3 or int(state["assignment"]) > 0:
		return people
	for member in Progress.members(state):
		if member != 0 and member != int(state["leader"]):
			people.append(member)
	return people

func _options(site: Site) -> PackedStringArray:
	if viewing_possible:
		var options := PackedStringArray(["Return to the Present"])
		if site == Site.MILL:
			options.append("Look at the mill")
		elif site == Site.GROVE:
			options.append("Look at the nursery")
		return options
	var route := int(state["route"])
	match site:
		Site.ROAD:
			return ["Return to Datura Street", "Back to Reedbank"]
		Site.MILL, Site.GROVE:
			var outlet := 1 if site == Site.MILL else 2
			if (int(state["survey"]) & (1 << (outlet - 1))) == 0:
				return ["Survey the mill race" if outlet == 1 else "Survey the grove basin"]
			if route in [1, 2] and route != outlet and not bool(state["pin"]):
				return ["Salvage a gate pin"]
			return ["Inspect the outlet"]
		Site.PUMP:
			if int(state["survey"]) != 3:
				return ["Inspect the regulator"]
			if route == 0:
				return ["Supply the mill for flour", "Supply the grove and lift the bridge"]
			if route in [1, 2] and bool(state["pin"]):
				return ["Fit the pin and supply both"]
		Site.CAMP:
			if choosing_assignment:
				var choices := PackedStringArray()
				for member in _candidates():
					choices.append("Send " + Progress.NAMES[member])
				if choices.size() < 2:
					choices.append("Cancel")
				return choices
			if not _candidates().is_empty():
				return ["Rest and check progress", "Delegate the survey"]
			return ["Rest and check progress"]
		Site.RIDGE:
			if save_failed and state["finished"]:
				return ["Retry tower checkpoint"]
			if state["finished"]:
				return ["Look into the Possible", "Return to Datura Street"]
			return ["Study the ridge tower"]
		Site.IVO:
			if Progress.can_invite_ivo(state):
				return ["Invite Ivo", "Leave Ivo to his work"]
	return []

func _site() -> Site:
	var point := _position(int(state["leader"]))
	var nearest := 1.75
	var selected := Site.NONE
	for index in LANDMARKS.size():
		if index == Site.IVO and (viewing_possible or bool(state["ivo"])):
			continue
		var distance := point.distance_to(LANDMARKS[index])
		if distance < nearest:
			nearest = distance
			selected = index
	return selected

func _update_hud() -> void:
	var site := _site()
	var surveyed := int(state["survey"])
	var route := int(state["route"])
	var goal := ""
	var guidance := ""
	if viewing_possible:
		goal = "One possible Hollowmere"
		guidance = "Follow either route back to the mill or the nursery. You can return to the Present whenever you like."
	elif bool(state["finished"]):
		goal = "The ridge tower is marked"
		guidance = "Look into the Possible from the tower, or take the ridge trail back to Datura Street."
	elif surveyed != 3:
		if surveyed == 0:
			goal = "Survey the mill and grove"
			var old_route := int(state["reedbank_route"])
			guidance = "Nessa needs the mill running. Follow the mill-road lanterns toward the wheel." if old_route != 2 else "The watered beds are doing well in Reedbank. There are two dry outlets ahead."
		else:
			goal = "Survey the grove uphill" if surveyed == 1 else "Survey the mill below"
			guidance = "Ivo works near the northern grove. The water regulator serves both outlets."
	elif route == 0:
		goal = "Find the river regulator"
		guidance = "The mill turns grain into flour. The grove basin waters seedlings and raises the north bridge."
	else:
		goal = "Follow the ridge road to the tower"
		guidance = "The mill is running. Cross by the camp bridge, or repair the grove outlet." if route == 1 else "The north bridge is ready. The mill remains dry." if route == 2 else "Both outlets are running. Either bridge leads to the ridge."
	if not viewing_possible and site == Site.PUMP and surveyed == 3 and route == 0:
		goal = "Choose where the water goes first"
		guidance = "The mill can send flour to Datura Street. The grove can send saplings and open the north bridge."
	elif not viewing_possible and site == Site.ROAD:
		goal = "The valley road"
		guidance = "The sign points home to Datura Street or back through Reedbank."
	elif not viewing_possible and site == Site.IVO and not bool(state["ivo"]):
		if Progress.can_invite_ivo(state):
			guidance = "Ivo has been keeping the grove's trail marks. He offers to travel and keep watch."
		else:
			guidance = "Ivo checks the old trail marks near the grove."
	elif not viewing_possible and site == Site.CAMP:
		if choosing_assignment:
			guidance = "Choose who takes the route you walked."
			for member in _candidates():
				guidance += "\n%s: %s" % [Progress.NAMES[member], companion_decisions.describe(state["lives"][member - 1], member, route)]
		elif int(state["assignment"]) > 0:
			guidance = Progress.NAMES[int(state["assignment"])] + " is out surveying. You can keep exploring."
		elif not str(state["report"]).is_empty() and not show_party:
			guidance = str(state["report"])
		elif surveyed == 3 and not _candidates().is_empty():
			guidance = "You know both outlets. Someone can take this familiar survey while you explore."
	if not event_line.is_empty():
		guidance = event_line
	if save_failed:
		guidance += " The checkpoint couldn't save. Rest at camp to retry."
	var lead: String = Progress.NAMES[int(state["leader"])] if not viewing_possible and Progress.members(state).size() > 1 else ""
	var options := _options(site)
	var fingerprint := str([goal, guidance, lead, options])
	if fingerprint != last_hud:
		last_hud = fingerprint
		ui.update_content(goal, guidance, lead, options)

func _party_summary() -> String:
	var lines: Array[String] = []
	for member in Progress.members(state):
		var favors: Array = state["standing"][member]
		var level := Progress.level(state, member)
		lines.append("%s · Level %d · Trails %d · Repairs %d · Mill %d / Grove %d" % [Progress.NAMES[member], level, state["fieldcraft"][member], state["stewardship"][member], favors[0], favors[1]])
	return "\n".join(lines)

func _update_actors() -> void:
	var available := Progress.members(state)
	for member in range(actors.size()):
		actors[member].visible = available.has(member) or (member == 2 and not bool(state["ivo"]))
	world.ivo_marker.visible = not bool(state["ivo"])

func _position(member: int) -> Vector2:
	var point := actors[member].position
	return Vector2(point.x, point.z)

func _move_actor(member: int, destination: Vector2, delta: float, intent: Vector2 = Vector2.ZERO) -> void:
	var person := actors[member]
	var old := _position(member)
	var next := world.constrain(old, destination)
	var motion := next - old
	person.position = Vector3(next.x, 0, next.y)
	var heading := intent if intent.length_squared() > 0.01 else motion
	feel.animate(person, motion, heading, delta, feel.valley_pace)

func _move_camera(delta: float) -> void:
	var lead := _position(int(state["leader"]))
	var target := Vector3(lead.x, feel.camera_height + 0.4, lead.y + feel.camera_distance + 0.55)
	camera.position = target if delta <= 0.0 else camera.position.lerp(target, 1.0 - exp(-9.0 * delta))
	camera.rotation_degrees = Vector3(-feel.camera_tilt, 0, 0)
	world.reveal_traveler(camera.position, Vector3(lead.x, 0, lead.y))

func _now() -> int:
	return int(clock.call()) if clock.is_valid() else int(Time.get_unix_time_from_system())

func _save() -> bool:
	save_failed = not Progress.save_state(path, state)
	return not save_failed

