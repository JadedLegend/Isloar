extends Node3D

const Checkpoint = preload("res://opening/checkpoint.gd")
const ValleyProgress = preload("res://valley/progress.gd")
const Controls = preload("res://opening/input.gd")
const Interface = preload("res://opening/ui.gd")
const World = preload("res://modern/world.gd")
const Feel = preload("res://exploration/feel.gd")
const Drill = preload("res://opening/drill.gd")

const SAVE_VERSION := 1
const SAVE_PATH := "user://datura-street.json"
const GROW_SECONDS := 55
const WATER_SECONDS := 28
enum Site { HOME, GARDEN, MART, LIBRARY, LAMP, TRAIL, NONE }
enum Escort { NONE, WALK, OFFER, JOINED, DECLINED }
enum Service { STRIKE, GUARD, RIPOSTE, TARGET, RETRY, SAVE, NOTE, BACK }
const SERVICE_LABELS := ["Strike", "Guard", "Riposte", "Target the service arm", "Try the arm again", "Retry saving the repair", "Copy the repair note", "Return to the Present"]
const SITES := [World.HOME, World.GARDEN, World.MART, World.LIBRARY, World.LAMP, World.TRAIL]
@export var feel: Feel

var path := str(ProjectSettings.get_setting("crucible/modern_checkpoint_path", SAVE_PATH))
var clock: Callable
var state: Dictionary
var world: World
var ui: Interface
var controls: Controls
var actor: Node3D
var traveler: Node3D
var len: Node3D
var service_drill := Drill.new()
var camera: Camera3D
var era := World.Era.PRESENT
var here := Site.NONE
var velocity := Vector2.ZERO
var feedback := ""
var last_hud := ""
var valley_route := 0

func _ready() -> void:
	if feel == null:
		feel = Feel.new()
	state = Checkpoint.load_document(path, SAVE_VERSION, _validate)
	if state.is_empty():
		state = _validate({"ready": 0, "watered": false, "basket": false, "shared": false, "ledger": 0, "archive": false, "bank": 0, "repair": false})
	var valley_path := str(ProjectSettings.get_setting("crucible/valley_checkpoint_path", ValleyProgress.DEFAULT_PATH))
	valley_route = int(ValleyProgress.load_state(valley_path, false, 0)["route"])
	var arrived_from_valley := get_tree().has_meta(&"datura_trail_arrival")
	if arrived_from_valley:
		get_tree().remove_meta(&"datura_trail_arrival")
	world = World.new()
	add_child(world)
	world.set_hollowmere_outcome(valley_route)
	traveler = world.person(self, "52777d")
	len = world.person(self, "7474a0")
	var spawn := Vector3(World.TRAIL.x, 0, World.TRAIL.y) if arrived_from_valley else Vector3(0, 0, 8.65)
	traveler.position = spawn
	len.position = spawn + Vector3(-0.65, 0, 0.6)
	actor = len if state["leading_len"] else traveler
	if arrived_from_valley:
		here = _site()
		feedback = _hollowmere_news()
	if int(state["escort"]) in [Escort.WALK, Escort.OFFER]:
		len.position = _len_meeting_position(int(state["escort"]))
	service_drill.target_name = "service arm"
	service_drill.windup_duration = 1.8
	service_drill.guard_duration = 1.25
	service_drill.finish_message = "Riposte caught the joint. The service arm is stopped."
	camera = Camera3D.new()
	camera.fov = 57
	add_child(camera)
	camera.current = true
	controls = Controls.new()
	add_child(controls)
	controls.choice_requested.connect(choose)
	controls.switch_requested.connect(_switch_leader)
	ui = Interface.new()
	ui.place_title = "DATURA STREET  /  THE PRESENT"
	add_child(ui)
	ui.attach_movement(controls)
	ui.choice_requested.connect(choose)
	ui.switch_requested.connect(_switch_leader)
	_move_camera(0.0)
	_refresh()

func _physics_process(delta: float) -> void:
	walk(controls.movement(), delta)

func walk(direction: Vector2, dt: float) -> void:
	dt = minf(dt, 0.14)
	var before := Vector2(actor.position.x, actor.position.z)
	velocity = feel.velocity(velocity, direction, feel.valley_pace, dt)
	var after := world.constrain(before, before + velocity * dt, era)
	actor.position = Vector3(after.x, 0, after.y)
	feel.animate(actor, after - before, direction if direction.length_squared() > 0.01 else after - before, dt, feel.valley_pace)
	_follow_lead(dt, after)
	var current := _site()
	var moved_far := era != World.Era.PRESENT and not _at_anchor()
	if era == World.Era.POSSIBLE and not state["arm_stopped"]:
		service_drill.tick(dt, not moved_far)
	if current != here or (moved_far and feedback.begins_with("At the")):
		here = current
		feedback = ""
	_move_camera(dt)
	_refresh()

func choose(slot: int) -> void:
	var site := _site()
	var actions := _actions(site)
	if slot < 0 or slot >= actions.size():
		return
	if era == World.Era.POSSIBLE:
		_use_service(_service_actions()[slot])
		return
	var next := state.duplicate()
	var message := ""
	if era == World.Era.PAST:
		if slot == actions.size() - 1:
			_change_era(World.Era.PRESENT)
			return
		next["bank"] = slot + 1
		message = "At the stone, water slips into the reeds." if slot == 0 else "At the stone, the new culvert leaves room for a footpath."
	else:
		match site:
			Site.HOME:
				if slot == 1:
					get_tree().call_deferred("change_scene_to_file", "res://opening/present.tscn")
					return
				message = "You take a minute on the porch. Your progress is saved."
			Site.GARDEN:
				if int(state["ready"]) == 0:
					var is_irrigated := int(state["bank"]) == 1
					next["watered"] = is_irrigated
					next["ready"] = _now() + GROW_SECONDS - (WATER_SECONDS if is_irrigated else 0)
					message = "You planted chard. The reed bed feeds water into the soil." if is_irrigated else "You planted a row of chard."
				elif _ripe():
					next["ready"] = 0
					next["watered"] = false
					next["basket"] = true
					message = "You picked a basket of chard."
				elif not bool(state["watered"]):
					next["watered"] = true
					next["ready"] = maxi(_now(), int(state["ready"]) - WATER_SECONDS)
					message = "Water darkens the soil. The chard will be ready sooner."
			Site.MART:
				if slot == 0:
					if int(state["ledger"]) == 0:
						next["ledger"] = 1
						message = "Mina: Len found an old delivery book. Pick it up at the library for me?"
					elif int(state["ledger"]) == 1:
						message = "Mina: Len has the book at the library, across the street."
					elif int(state["ledger"]) == 2:
						next["ledger"] = 3
						message = "Mina signed tomorrow’s order forty years ago. Beside it is a sketch of the streetlamp. Take a look on your way back."
					else:
						message = "Mina has a delivery of flour from Nessa’s mill." if valley_route in [1, 3] else "Mina keeps the strange entry open beside the register."
				else:
					next["basket"] = false
					next["shared"] = true
					message = "Mina puts your chard in the free produce crate by the door."
			Site.LIBRARY:
				if slot > 0:
					_change_era(World.Era.PAST if slot == 1 else World.Era.POSSIBLE)
					return
				message = _talk_at_library(next)
			Site.LAMP:
				message = _visit_lamp(next, slot)
			Site.TRAIL:
				get_tree().set_meta(&"hollowmere_road_arrival", true)
				get_tree().call_deferred("change_scene_to_file", "res://valley/valley.tscn")
				return
	if not message.is_empty():
		_apply_state(next, message, site == Site.HOME)

func _talk_at_library(next: Dictionary) -> String:
	next["archive"] = true
	if int(state["ledger"]) == 1:
		next["ledger"] = 2
		return "Len hands you Mina’s book. A map tucked inside shows the street with no houses."
	if state["lamp_checked"] and not state["briefed"]:
		next["briefed"] = true
		return "Len lends you a service wrench and a padded jacket. The second map shows where to find the old service room."
	if state["arm_stopped"] and state["repair"] and int(state["escort"]) == Escort.NONE:
		next["escort"] = Escort.WALK
		return "Len: My mother used to fix this lamp. Walk down with me. I want to see whose name is on the repair tag."
	if int(state["escort"]) == Escort.DECLINED:
		next["escort"] = Escort.JOINED
		return "Len folds both maps into his jacket and joins you."
	if int(state["escort"]) in [Escort.WALK, Escort.OFFER]:
		return "Take Len to the lamp and compare the repair tag."
	return "Len’s maps show the same lamp on two different streets."

func _visit_lamp(next: Dictionary, slot: int) -> String:
	match int(state["escort"]):
		Escort.WALK:
			next["escort"] = Escort.OFFER
			return "Len reads his mother’s name on tomorrow’s repair tag. He asks to travel with you and look for her other work."
		Escort.OFFER:
			if slot == 0:
				next["escort"] = Escort.JOINED
				return "Len joins you. Tap the leader button or press Tab to switch. The Hollowmere trail starts past the minimart."
			next["escort"] = Escort.DECLINED
			return "Len heads back to the library. The Hollowmere trail starts past the minimart."
	if int(state["ledger"]) == 3 and not state["lamp_checked"]:
		next["lamp_checked"] = true
		return "The pole is marked for tomorrow’s repair. The mark matches Len’s map. Take what you found back to him."
	return "The lamp is steady now. The repair tag lists tomorrow’s date." if state["repair"] else "The lamp keeps missing the same beat."

func _apply_state(next: Dictionary, message: String, force_save: bool = false) -> bool:
	if next != state or force_save:
		if not Checkpoint.save_document(next, path, SAVE_VERSION, _validate):
			feedback = "The change could not save. Try the same action again."
			_refresh()
			return false
		var previous := int(state["escort"])
		state = next
		var current := int(state["escort"])
		if previous != current and current in [Escort.WALK, Escort.OFFER]:
			len.position = _len_meeting_position(current)
		if previous == Escort.DECLINED and current == Escort.JOINED:
			len.position = _len_meeting_position(Escort.WALK)
	feedback = message
	_refresh()
	return true

func _use_service(action: int) -> void:
	match action:
		Service.BACK:
			_change_era(World.Era.PRESENT)
			return
		Service.TARGET, Service.RETRY:
			service_drill.begin()
		Service.STRIKE, Service.GUARD, Service.RIPOSTE:
			service_drill.use(action, _at_anchor())
		Service.NOTE:
			var note := state.duplicate()
			note["repair"] = true
			_apply_state(note, "You copy tomorrow’s repair note into the archive. Len can read it back at the library.")
			return
	feedback = ""
	if service_drill.phase == Drill.Phase.COMPLETE and not state["arm_stopped"]:
		var result := state.duplicate()
		result["arm_stopped"] = true
		_apply_state(result, service_drill.finish_message)
	else:
		_refresh()

func _service_actions() -> Array[int]:
	if not _at_anchor():
		return [Service.BACK]
	if state["arm_stopped"]:
		if state["repair"]:
			return [Service.BACK]
		return [Service.NOTE, Service.BACK]
	match service_drill.phase:
		Drill.Phase.READY:
			return [Service.TARGET, Service.BACK]
		Drill.Phase.STRIKE:
			return [Service.STRIKE, Service.BACK]
		Drill.Phase.WINDUP:
			return [Service.STRIKE, Service.GUARD, Service.BACK]
		Drill.Phase.OPEN:
			return [Service.STRIKE, Service.GUARD, Service.RIPOSTE]
		Drill.Phase.RESET:
			return [Service.RETRY, Service.BACK]
	return [Service.SAVE, Service.BACK]

func _at_anchor() -> bool:
	return Vector2(actor.position.x, actor.position.z).distance_to(World.ERA_SITE) < 1.8

func _len_meeting_position(escort: int) -> Vector3:
	var point := World.LIBRARY if escort == Escort.WALK else World.LAMP
	return Vector3(point.x - 0.85, 0, point.y + 0.45)

func _switch_leader() -> void:
	if int(state["escort"]) != Escort.JOINED:
		return
	var next := state.duplicate()
	next["leading_len"] = actor == traveler
	if _apply_state(next, ""):
		actor = len if state["leading_len"] else traveler
		velocity = Vector2.ZERO
		here = _site()
		_refresh()

func _follow_lead(dt: float, leader: Vector2) -> void:
	var walking := int(state["escort"]) == Escort.WALK and era == World.Era.PRESENT
	if not walking and int(state["escort"]) != Escort.JOINED:
		return
	var follower := len if actor == traveler else traveler
	var start := Vector2(follower.position.x, follower.position.z)
	var target := world.follow_target(start, leader, era)
	var after := start
	if start.distance_to(leader) > 1.28 or target != leader:
		var proposed := start.move_toward(target, feel.valley_pace * dt * 1.07)
		after = world.constrain(start, proposed, era)
	follower.position = Vector3(after.x, 0, after.y)
	feel.animate(follower, after - start, after - start, dt, feel.valley_pace)

func level() -> int:
	if not state["lamp_checked"]:
		return 1 + int(state["ledger"])
	if not state["briefed"]:
		return 5
	if not state["arm_stopped"]:
		return 6
	if not state["repair"]:
		return 7
	return 8 if int(state["escort"]) < Escort.OFFER else 9

func _change_era(destination: World.Era) -> void:
	era = destination
	world.show_era(era)
	var point := World.LIBRARY if era == World.Era.PRESENT else Vector2(0, 4.6)
	actor.position = Vector3(point.x, 0, point.y)
	if int(state["escort"]) == Escort.JOINED:
		var follower := len if actor == traveler else traveler
		follower.position = actor.position + Vector3(-1.05, 0, 0.65)
	if era == World.Era.PRESENT and int(state["escort"]) in [Escort.WALK, Escort.OFFER]:
		len.position = _len_meeting_position(int(state["escort"]))
	if not state["arm_stopped"] and service_drill.phase != Drill.Phase.COMPLETE:
		service_drill.phase = Drill.Phase.READY
	velocity = Vector2.ZERO
	here = _site()
	feedback = ""
	_move_camera(0.0)
	_refresh()

func _actions(site: Site) -> PackedStringArray:
	if era == World.Era.POSSIBLE:
		var labels := PackedStringArray()
		for action in _service_actions():
			labels.append(SERVICE_LABELS[action])
		return labels
	if era == World.Era.PAST:
		if _at_anchor() and not state["bank"]:
			return ["Keep reeds for garden water", "Build a lane shortcut", "Return to the Present"]
		return ["Return to the Present"]
	match site:
		Site.HOME:
			return ["Rest on the porch", "Open Reedbank playtest"]
		Site.GARDEN:
			if _ripe() and not state["basket"]:
				return ["Harvest chard"]
			if not state["ready"] and not state["basket"]:
				return ["Plant chard"]
			if int(state["ready"]) > 0 and not _ripe() and not state["watered"]:
				return ["Water the chard"]
		Site.MART:
			var tasks := ["Talk to Mina", "Ask about the book", "Give Mina her book", "Talk to Mina"]
			var choices := PackedStringArray([tasks[int(state["ledger"])]])
			if state["basket"]:
				choices.append("Share the chard")
			return choices
		Site.LIBRARY:
			if int(state["ledger"]) == 1:
				return ["Collect Mina's book"]
			if not state["archive"]:
				return ["Read the street records"]
			var first := "Talk to Len"
			if state["lamp_checked"] and not state["briefed"]:
				first = "Show Len the lamp mark"
			elif state["arm_stopped"] and state["repair"] and int(state["escort"]) == Escort.NONE:
				first = "Show Len the repair note"
			elif int(state["escort"]) == Escort.DECLINED:
				first = "Invite Len to travel"
			elif int(state["escort"]) != Escort.NONE:
				first = "Read the street records"
			var options := PackedStringArray([first, "Visit the Past"])
			if state["briefed"]:
				options.append("Visit the Possible")
			return options
		Site.LAMP:
			if int(state["escort"]) == Escort.WALK:
				return ["Read the tag with Len"]
			if int(state["escort"]) == Escort.OFFER:
				return ["Invite Len to travel", "Continue on your own"]
			return ["Inspect the lamp"]
		Site.TRAIL:
			if int(state["escort"]) in [Escort.JOINED, Escort.DECLINED]:
				return ["Take the trail to Hollowmere"]
	return []

func _refresh() -> void:
	var ripe := _ripe()
	world.update_state(state, ripe)
	var escort := int(state["escort"])
	var joined := escort == Escort.JOINED
	len.visible = joined or (era == World.Era.PRESENT and escort in [Escort.WALK, Escort.OFFER])
	world.librarian.visible = not len.visible
	world.show_service(not state["arm_stopped"], service_drill.cue(), service_drill.timer if service_drill.phase == Drill.Phase.WINDUP else 0.0)
	var label: String = ["DATURA STREET  /  THE PRESENT", "THE DRAINAGE COMMON  /  THE PAST", "THE SERVICE ROOM  /  THE POSSIBLE"][era]
	var caption := "%s  ·  LV %d" % [label, level()]
	if ui.place.text != caption:
		ui.place.text = caption
	var site := _site()
	var goal := "Walk down to the shops"
	var detail := "Your garden is beside the house. The path by the gate leads to the minimart and library."
	if era == World.Era.PAST:
		goal = "The drainage common"
		detail = "Follow the channel to the stone. Keep the reeds to water the garden, or build a shortcut between the houses and shops."
	elif era == World.Era.POSSIBLE:
		goal = "The old lamp's service room"
		detail = "Follow the cable. The jammed service arm is blocking the repair panel."
		if state["arm_stopped"]:
			detail = "The arm is clear. Check the panel, then take the repair note back to Len."
		elif _at_anchor() and service_drill.phase != Drill.Phase.READY:
			var cue := service_drill.cue()
			var instruction := service_drill.feedback if cue.is_empty() else cue + ". " + service_drill.feedback
			detail = "%s  Health %d/%d." % [instruction, service_drill.health, Drill.MAX_HEALTH]
	else:
		match site:
			Site.HOME:
				goal = "Home"
			Site.GARDEN:
				goal = "Your garden"
				detail = "Plant a row of chard whenever you feel like it."
				if state["ready"]:
					detail = "Your chard is growing. Take a walk and come back whenever you like."
				if ripe:
					detail = "The chard is ready and will wait here." if not state["basket"] else "Share the basket you have with Mina before picking more."
				elif state["basket"]:
					detail = "Mina at the minimart takes produce for the free crate."
			Site.MART:
				goal = "Corner minimart"
				detail = "Flour from Hollowmere is stacked by the door." if valley_route in [1, 3] else "Mina keeps an eye on the street from behind the counter."
			Site.LIBRARY:
				goal = "Public library"
				detail = "Len has two maps of the street. The same lamppost is marked on both."
			Site.LAMP:
				goal = "The streetlamp"
				detail = "A new wire runs down the pole." if state["repair"] else "The light keeps missing the same beat."
			Site.TRAIL:
				goal = "Hollowmere trail"
				if int(state["escort"]) in [Escort.JOINED, Escort.DECLINED]:
					detail = _hollowmere_news()
				else:
					detail = "The trail runs past the old forest. Finish the streetlamp investigation first."
		if site == Site.NONE:
			var current_level := level()
			if current_level >= 2 and current_level <= 3:
				goal = "Mina’s delivery book"
			elif current_level >= 4 and current_level <= 7:
				goal = "Tomorrow’s repair"
			elif current_level == 8 or escort == Escort.OFFER:
				goal = "The name on the tag"
			elif current_level == 9:
				goal = "Datura Street"
			detail = _next_quest_hint(detail)
	if not feedback.is_empty():
		detail = feedback
	var options := _actions(site)
	var lead := ("Len" if state["leading_len"] else "Traveler") if joined else ""
	var fingerprint := str([goal, detail, lead, options])
	if fingerprint != last_hud:
		last_hud = fingerprint
		ui.update_content(goal, detail, lead, options)

func _next_quest_hint(default: String) -> String:
	match level():
		2:
			return "Find Len at the library to pick up Mina’s delivery book."
		3:
			return "Bring the delivery book back to the minimart."
		4:
			return "Check the streetlamp by the crossing. Its mark is in Mina’s book."
		5:
			return "Tell Len what you found on the lamp."
		6, 7:
			return "Take the second map at the library to reach the old service room."
		8:
			return "Show Len the repair note at the library." if int(state["escort"]) == Escort.NONE else "Walk out to the lamp with Len."
		9:
			return "Len is waiting at the lamp." if int(state["escort"]) == Escort.OFFER else ""
	return default

func _hollowmere_news() -> String:
	match valley_route:
		1:
			return "Water reached the mill. The minimart has its first flour delivery from Hollowmere."
		2:
			return "Water reached the grove. Saplings from the nursery are planted by the trail."
		3:
			return "Hollowmere sent flour to the minimart and saplings for the trail."
	return "Follow the trail through the forest to Hollowmere."

func _site() -> Site:
	if era != World.Era.PRESENT:
		return Site.NONE
	var point := Vector2(actor.position.x, actor.position.z)
	var closest := 1.72
	var result := Site.NONE
	for index in SITES.size():
		var gap := point.distance_to(SITES[index])
		if gap < closest:
			closest = gap
			result = index
	return result

func _move_camera(dt: float) -> void:
	var target := actor.position + Vector3(0, feel.camera_height + 1.65, feel.camera_distance + 1.8)
	camera.position = target if dt == 0.0 else camera.position.lerp(target, 1.0 - exp(-10.0 * dt))
	camera.rotation_degrees.x = -31.0

func _now() -> int:
	return int(clock.call()) if clock.is_valid() else int(Time.get_unix_time_from_system())

func _ripe() -> bool:
	return int(state["ready"]) > 0 and _now() >= int(state["ready"])

func _validate(raw: Dictionary) -> Dictionary:
	for key in ["watered", "basket", "shared", "archive", "repair"]:
		if not raw.get(key) is bool:
			return {}
	for key in ["ready", "ledger", "bank"]:
		var value: Variant = raw.get(key)
		if not (value is float or value is int) or value != floorf(float(value)) or value < 0:
			return {}
	if raw["ledger"] > 3 or raw["bank"] > 2 or raw["ready"] > 9999999999 or (raw["watered"] and raw["ready"] == 0):
		return {}
	for key in ["lamp_checked", "briefed", "arm_stopped", "leading_len"]:
		if not raw.get(key, false) is bool:
			return {}
		raw[key] = raw.get(key, false)
	var escort: Variant = raw.get("escort", Escort.NONE)
	if not (escort is int or escort is float) or escort != floorf(float(escort)) or escort < Escort.NONE or escort > Escort.DECLINED:
		return {}
	raw["escort"] = int(escort)
	if raw["lamp_checked"] and raw["ledger"] != 3:
		return {}
	if (raw["briefed"] and not raw["lamp_checked"]) or (raw["arm_stopped"] and not raw["briefed"]):
		return {}
	if escort > Escort.NONE and (not raw["arm_stopped"] or not raw["repair"]):
		return {}
	if raw["leading_len"] and escort != Escort.JOINED:
		return {}
	return raw
