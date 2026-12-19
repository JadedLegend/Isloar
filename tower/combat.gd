extends RefCounted

const Encounters = preload("res://tower/encounters.gd")
const Kits = preload("res://tower/loadouts.gd")
const FOCUS_COSTS := [[18.0, 30.0, 22.0], [26.0, 22.0, 16.0], [15.0, 24.0, 22.0], [22.0, 25.0, 30.0]]
const ROLES := ["Vanguard", "Apothecary", "Ranger", "Arcanist"]
const ABILITIES := [
	["Taunt", "Shield Wall", "Intercept"],
	["Heal", "Regeneration", "Cleanse"],
	["Mark", "Piercing Shot", "Snare"],
	["Arcane Bolt", "Interrupt", "Frost Field"],
]
const COOLDOWNS := [[8.0, 10.0, 9.0], [4.5, 8.0, 5.0], [7.0, 5.0, 8.0], [4.0, 8.0, 9.0]]
const OPENING_POSITIONS := [Vector2(0, 5), Vector2(-2, 6), Vector2(2, 6), Vector2(0, 7)]
const MAXIMA := [145.0, 103.0, 105.0, 100.0]
const PLAY_AREA := Rect2(-10, -9, 20, 17)
const PILLAR_RADIUS := 0.78

class Fighter:
	var id: int
	var title: String
	var kind: StringName
	var position: Vector2
	var hp: float
	var max_hp: float
	var alive: bool:
		get:
			return hp > 0.0
	var cooldowns: Array[float] = [0.0, 0.0, 0.0]
	var basic_in := 0.0
	var focus_points := 100.0
	var guard_range := 6.5
	var cast_in := 2.0
	var cast_number := 0
	var marked := 0.0
	var regeneration := 0.0
	var snared := 0.0
	var shield := 0.0
	var poisoned := 0.0
	var guard_in := 0.0
	var guardian := -1
	var taunt_in := 0.0
	var taunter := -1

	func _init(identity: int, label: String, behavior: StringName, point: Vector2, maximum: float) -> void:
		id = identity
		title = label
		kind = behavior
		position = point
		max_hp = maximum
		hp = maximum

var party: Array[Fighter] = []
var enemies: Array[Fighter] = []
var cover: Array[Vector2] = []
var active := 0
var focus := -1
var paused := false
var outcome: StringName = &"live"
var feed: Array[String] = []
var telegraphs: Array[Dictionary] = []
var frost_fields: Array[Dictionary] = []
var encounter_index := 0
var encounter_name := ""
var encounter_hint := ""
var action_serial := 0
var orders: Dictionary = {}
var loadouts: Array[Dictionary] = []
var decisions: Array[String] = []
var _next_enemy := 10

func reset(index: int) -> void:
	encounter_index = clampi(index, 0, Encounters.WAVES.size() - 1)
	var wave := Encounters.wave(encounter_index)
	encounter_name = wave["name"]
	encounter_hint = wave["hint"]
	party.clear()
	enemies.clear()
	cover.assign(wave["cover"])
	orders.clear()
	feed.clear()
	telegraphs.clear()
	frost_fields.clear()
	_next_enemy = 10
	active = 0
	paused = false
	outcome = &"live"
	action_serial = 0
	decisions.resize(ROLES.size())
	decisions.fill("")
	if loadouts.is_empty():
		for member in ROLES.size():
			loadouts.append(Kits.default_config(member))
	for member in ROLES.size():
		party.append(Fighter.new(member, ROLES[member], &"ally", OPENING_POSITIONS[member], MAXIMA[member]))
	for record: Array in wave["enemies"]:
		_spawn(record[0], record[1], record[2], record[3])
	focus = enemies[0].id

func set_loadout(member: int, configuration: Dictionary) -> void:
	if member >= 0 and member < loadouts.size():
		loadouts[member] = Kits.sanitize(member, configuration)

func can_spend(member: int, slot: int) -> bool:
	return party[member].focus_points >= float(FOCUS_COSTS[member][slot])

func select_member(index: int) -> void:
	if index >= 0 and index < party.size() and party[index].alive:
		active = index

func focus_target(id: int) -> void:
	var foe := find_enemy(id)
	if foe and foe.alive:
		focus = id

func find_enemy(id: int) -> Fighter:
	for foe in enemies:
		if foe.id == id:
			return foe
	return null

func set_paused(value: bool) -> void:
	if outcome != &"live" or paused == value:
		return
	paused = value
	if not paused:
		var pending := orders.duplicate()
		orders.clear()
		for member: int in pending:
			var order: Vector2i = pending[member]
			_cast(member, order.x, order.y, "You queued this order while paused.")

func use_ability(slot: int, member_index: int = -1) -> bool:
	var member := active if member_index == -1 else member_index
	if member < 0 or member >= party.size() or slot < 0 or slot >= 3 or outcome != &"live":
		return false
	var actor := party[member]
	if not actor.alive or actor.cooldowns[slot] > 0.0 or not can_spend(member, slot):
		return false
	if paused:
		orders[member] = Vector2i(slot, focus)
		return true
	return _cast(member, slot)

func interrupt_available() -> bool:
	return party.size() == ROLES.size() and party[3].alive and party[3].cooldowns[1] == 0.0 and can_spend(3, 1) and _interruptible(party[3]) >= 0

func tick(delta: float, direction: Vector2 = Vector2.ZERO) -> void:
	if paused or outcome != &"live" or party.is_empty() or delta <= 0.0:
		return
	var step := minf(delta, 0.25)
	_tick_fields(step)
	for member in party:
		_tick_status(member, step)
	for foe in enemies:
		_tick_status(foe, step)
	_update_outcome()
	if outcome != &"live":
		return
	var target := _target()
	for member in party:
		if not member.alive:
			continue
		if member.id == active:
			_move(member, member.position + direction.limit_length() * 4.8 * step)
		else:
			_companion_step(member, target, step)
		_basic_attack(member, target)
	_tick_casts(step)
	_update_outcome()
	if outcome != &"live":
		return
	for foe in enemies:
		if foe.alive:
			_enemy_step(foe, step)
	_update_outcome()

func is_covered(from: Vector2, to: Vector2) -> bool:
	for pillar in cover:
		if Geometry2D.get_closest_point_to_segment(pillar, from, to).distance_to(pillar) < PILLAR_RADIUS:
			return true
	return false

func _spawn(title: String, kind: StringName, at: Vector2, hp: float) -> void:
	enemies.append(Fighter.new(_next_enemy, title, kind, at, hp))
	_next_enemy += 1

func _move(fighter: Fighter, point: Vector2) -> void:
	var bounded := point.clamp(PLAY_AREA.position, PLAY_AREA.end)
	for pillar in cover:
		if bounded.distance_to(pillar) < PILLAR_RADIUS + 0.28:
			var outward := (bounded - pillar).normalized()
			if outward == Vector2.ZERO:
				outward = Vector2.RIGHT
			bounded = pillar + outward * (PILLAR_RADIUS + 0.28)
	fighter.position = bounded

func _approach(fighter: Fighter, point: Vector2, distance: float) -> void:
	var previous := fighter.position
	_move(fighter, fighter.position.move_toward(point, distance))
	if fighter.position.distance_squared_to(previous) < pow(distance * 0.25, 2.0):
		var aside := (point - previous).normalized().orthogonal()
		_move(fighter, previous + aside * distance)

func _tick_status(unit: Fighter, delta: float) -> void:
	if not unit.alive:
		return
	if unit.regeneration > 0.0:
		_heal(unit, minf(delta, unit.regeneration) * 6.0)
	if unit.poisoned > 0.0:
		_hurt(unit, minf(delta, unit.poisoned) * 4.0)
	unit.basic_in = maxf(0, unit.basic_in - delta)
	unit.focus_points = minf(100.0, unit.focus_points + delta * 8.0)
	unit.marked = maxf(0, unit.marked - delta)
	unit.regeneration = maxf(0, unit.regeneration - delta)
	unit.poisoned = maxf(0, unit.poisoned - delta)
	unit.snared = maxf(0, unit.snared - delta)
	unit.shield = maxf(0, unit.shield - delta)
	unit.guard_in = maxf(0, unit.guard_in - delta)
	unit.taunt_in = maxf(0, unit.taunt_in - delta)
	for slot in unit.cooldowns.size():
		unit.cooldowns[slot] = maxf(0, unit.cooldowns[slot] - delta)

func _companion_step(actor: Fighter, target: Fighter, delta: float) -> void:
	_follow_tactics(actor)
	for cast in telegraphs:
		var center: Vector2 = cast["center"]
		var radius: float = cast["radius"]
		if radius <= 0.0 or actor.position.distance_to(center) > radius + 0.2:
			continue
		var away := (actor.position - center).normalized()
		if away == Vector2.ZERO:
			away = Vector2.RIGHT.rotated(float(actor.id) * 1.6)
		_approach(actor, center + away * (radius + 0.7), 5.2 * delta)
		return
	if target == null:
		return
	var reach := _range(actor)
	var preferred := reach * 0.77
	var offset := actor.position - target.position
	if offset.length() > preferred or is_covered(actor.position, target.position):
		var lane := offset.normalized()
		if lane == Vector2.ZERO:
			lane = Vector2.DOWN
		var destination := target.position + lane * preferred
		if is_covered(actor.position, target.position):
			destination += lane.orthogonal() * 2.2
		_approach(actor, destination, 4.0 * delta)

func _follow_tactics(actor: Fighter) -> void:
	var configuration := loadouts[actor.id]
	var reserve := float(configuration["reserve"])
	for rule: Dictionary in configuration["rules"]:
		var slot := int(rule["slot"])
		if actor.cooldowns[slot] > 0.0 or actor.focus_points - float(FOCUS_COSTS[actor.id][slot]) < reserve:
			continue
		var match_result := _rule_match(actor, rule)
		if not match_result.is_empty():
			if _cast(actor.id, slot, int(match_result.get("target", -1)), str(match_result["reason"])):
				return

func _rule_match(actor: Fighter, rule: Dictionary) -> Dictionary:
	var threshold := float(rule["threshold"])
	var slot := int(rule["slot"])
	match str(rule["condition"]):
		"injured":
			var reach := 10.0 if actor.id == 1 and slot == 0 and _gear(actor) == 2 else 7.0
			var ally := _lowest_ally(actor, -1, reach)
			if ally and ally.hp < ally.max_hp * threshold / 100.0:
				return {"reason": "%s had %d%% health, below the %d%% rule." % [ally.title, floori(100.0 * ally.hp / ally.max_hp), threshold]}
		"poison":
			for ally in party:
				if ally.alive and ally.poisoned > 0.0 and actor.position.distance_to(ally.position) <= 7.0:
					return {"reason": "%s was poisoned." % ally.title}
		"casting":
			if actor.id == 3 and slot == 1:
				var index := _interruptible(actor)
				if index >= 0:
					return _caster_match(telegraphs[index])
			else:
				for cast in telegraphs:
					var foe := find_enemy(int(cast["source"]))
					if foe and foe.alive and _within(actor, foe, 9.0):
						return _caster_match(cast)
		"nearby", "marked":
			var marked_only: bool = rule["condition"] == "marked"
			var chosen := _nearest_target(actor, marked_only)
			if chosen:
				var detail := "carried a mark" if marked_only else "was the nearest enemy in range"
				return {"reason": "%s %s." % [chosen.title, detail], "target": chosen.id}
		"focus":
			if actor.focus_points > threshold:
				return {"reason": "Focus was above the %d%% rule." % threshold}
	return {}

func _caster_match(cast: Dictionary) -> Dictionary:
	var foe := find_enemy(int(cast["source"]))
	return {"reason": "%s was casting %s." % [foe.title, cast_label(cast["kind"])], "target": foe.id}

func _nearest_target(actor: Fighter, marked_only: bool) -> Fighter:
	var best: Fighter
	for foe in enemies:
		if not foe.alive or (marked_only and foe.marked <= 0.0) or not _within(actor, foe, 8.0):
			continue
		if best == null or actor.position.distance_squared_to(foe.position) < actor.position.distance_squared_to(best.position):
			best = foe
	return best

func _gear(actor: Fighter) -> int:
	return int(loadouts[actor.id]["gear"])

func _range(actor: Fighter) -> float:
	match actor.id:
		0:
			return 2.15
		1:
			return 5.7
		_:
			return 7.3

func _basic_attack(actor: Fighter, target: Fighter) -> void:
	if target == null or not target.alive or actor.basic_in > 0.0:
		return
	if not _within(actor, target, _range(actor)):
		return
	actor.basic_in = 0.94
	var damage: float = [16.0, 8.0, 14.0, 13.0][actor.id]
	_hurt(target, damage)

func _enemy_step(foe: Fighter, delta: float) -> void:
	var prey := _prey_for(foe)
	if prey == null:
		return
	var distance := prey.position.distance_to(foe.position)
	if foe.kind in [&"brute", &"caster", &"warden"] and distance <= 9.0:
		foe.cast_in -= delta
		if foe.cast_in <= 0.0 and not _casting(foe.id):
			_start_cast(foe, prey)
	if _casting(foe.id):
		return
	var reach := 7.5 if foe.kind in [&"ranged", &"caster"] else 2.0
	if not _within(foe, prey, reach):
		var speed := 1.2 if foe.snared > 0.0 else 2.7
		_approach(foe, prey.position, speed * delta)
	elif foe.basic_in == 0.0:
		foe.basic_in = 1.28
		_hurt(prey, 15.0 if foe.kind == &"warden" else 9.0)

func _casting(id: int) -> bool:
	for cast in telegraphs:
		if int(cast["source"]) == id:
			return true
	return false

func _start_cast(foe: Fighter, prey: Fighter) -> void:
	var kind: StringName = &"swing"
	var radius := 2.25
	var duration := 1.55
	if foe.kind == &"caster":
		kind = &"hex"
		radius = 2.8
		duration = 2.25
	elif foe.kind == &"warden":
		kind = &"slam" if foe.cast_number % 2 == 0 else &"summon"
		radius = 3.3 if kind == &"slam" else 0.0
		duration = 2.2 if kind == &"slam" else 3.3
	foe.cast_number += 1
	foe.cast_in = 3.2 if foe.kind == &"warden" else 6.2
	telegraphs.append({
		"source": foe.id, "center": foe.position if kind == &"summon" else prey.position,
		"radius": radius, "remaining": duration, "total": duration, "kind": kind,
	})
	_note("%s: %s" % [foe.title, cast_label(kind)])

static func cast_label(kind: StringName) -> String:
	match kind:
		&"swing":
			return "Heavy swing"
		&"hex":
			return "River hex"
		&"slam":
			return "Tower slam"
		_:
			return "Call reinforcements"

func _tick_casts(delta: float) -> void:
	for index in range(telegraphs.size() - 1, -1, -1):
		var cast := telegraphs[index]
		var source := find_enemy(int(cast["source"]))
		if source == null or not source.alive:
			telegraphs.remove_at(index)
			continue
		cast["remaining"] = maxf(0, float(cast["remaining"]) - delta)
		if float(cast["remaining"]) > 0.0:
			continue
		telegraphs.remove_at(index)
		var kind: StringName = cast["kind"]
		var center: Vector2 = cast["center"]
		if kind == &"summon":
			for offset in [Vector2(-2, 1), Vector2(2, 1)]:
				_spawn("Reinforcement", &"melee", center + offset, 56)
			_note("Two reinforcements reached the Warden.")
			continue
		for ally in party:
			if not ally.alive or ally.position.distance_to(center) > float(cast["radius"]):
				continue
			_hurt(ally, 34.0 if kind == &"slam" else 21.0)
			if kind == &"hex":
				ally.poisoned = 7.0

func _tick_fields(delta: float) -> void:
	for index in range(frost_fields.size() - 1, -1, -1):
		var frost := frost_fields[index]
		frost["remaining"] = float(frost["remaining"]) - delta
		if float(frost["remaining"]) <= 0.0:
			frost_fields.remove_at(index)
			continue
		var center: Vector2 = frost["center"]
		for foe in enemies:
			if foe.alive and foe.position.distance_to(center) < float(frost["radius"]):
				foe.snared = maxf(foe.snared, 0.35)

func _cast(member: int, slot: int, ordered_target: int = -1, reason: String = "You issued this order.") -> bool:
	var actor := party[member]
	if not actor.alive or actor.cooldowns[slot] > 0.0 or not can_spend(member, slot):
		return false
	var ability: String = ABILITIES[member][slot]
	var target := find_enemy(ordered_target) if ordered_target >= 0 else _target()
	var gear := _gear(actor)
	var ally := _lowest_ally(actor, -1, 10.0 if ability == "Heal" and gear == 2 else 7.0)
	match ability:
		"Taunt":
			for foe in enemies:
				if foe.alive and actor.position.distance_to(foe.position) < 8.0:
					foe.taunter = member
					foe.taunt_in = 5.0
		"Shield Wall":
			actor.shield = 5.0
			for neighbor in party:
				if actor.position.distance_to(neighbor.position) <= (4.6 if gear == 1 else 2.7):
					neighbor.shield = 5.0
		"Intercept":
			var reach := 10.0 if gear == 2 else 6.5
			var other := _lowest_ally(actor, member, reach)
			if other == null:
				return false
			other.guardian = member
			other.guard_range = reach
			other.guard_in = 6.0
		"Heal":
			if ally == null or ally.hp >= ally.max_hp:
				return false
			_heal(ally, 39.0)
		"Regeneration":
			if ally == null:
				return false
			ally.regeneration = 7.0
		"Cleanse":
			var cleaned := false
			for neighbor in party:
				if neighbor.alive and neighbor.poisoned > 0.0 and actor.position.distance_to(neighbor.position) <= 7.0:
					neighbor.poisoned = 0.0
					if gear == 1:
						neighbor.regeneration = maxf(4.0, neighbor.regeneration)
					cleaned = true
			if not cleaned:
				return false
		"Interrupt":
			var index := _interruptible(actor)
			if index < 0:
				return false
			var source := find_enemy(int(telegraphs[index]["source"]))
			telegraphs.remove_at(index)
			_hurt(source, 13.0)
			if gear == 1:
				for neighbor in party:
					if neighbor.alive and actor.position.distance_to(neighbor.position) <= 4.0:
						neighbor.shield = maxf(2.5, neighbor.shield)
			_note("%s's cast was stopped." % source.title)
		_:
			if target == null or not target.alive or not _within(actor, target, 9.0):
				return false
			_targeted_ability(ability, actor, target)
	actor.cooldowns[slot] = COOLDOWNS[member][slot]
	actor.focus_points -= float(FOCUS_COSTS[member][slot])
	decisions[member] = "%s · %s" % [ability, reason]
	_note("%s used %s." % [actor.title, ability])
	return true

func _targeted_ability(ability: String, actor: Fighter, target: Fighter) -> void:
	match ability:
		"Mark":
			target.marked = 7.0
		"Piercing Shot":
			_hurt(target, 27.0)
			var ray := (target.position - actor.position).normalized()
			var end := actor.position + ray * 11.0
			var width := 1.65 if _gear(actor) == 1 else 0.9
			for foe in enemies:
				if foe.alive and foe != target and not is_covered(actor.position, foe.position):
					if Geometry2D.get_closest_point_to_segment(foe.position, actor.position, end).distance_to(foe.position) < width:
						_hurt(foe, 20.0)
		"Snare":
			target.snared = 5.0
			if _gear(actor) == 2:
				frost_fields.append({"center": target.position, "radius": 2.1, "remaining": 4.0})
			_hurt(target, 8.0)
		"Arcane Bolt":
			_hurt(target, 32.0)
		"Frost Field":
			var radius := 4.0 if _gear(actor) == 2 else 2.9
			frost_fields.append({"center": target.position, "radius": radius, "remaining": 6.0})
			for foe in enemies:
				if foe.alive and foe.position.distance_to(target.position) < radius:
					_hurt(foe, 12.0)

func _interruptible(actor: Fighter) -> int:
	for index in telegraphs.size():
		var cast := telegraphs[index]
		var source := find_enemy(int(cast["source"]))
		if source and source.alive and cast["kind"] in [&"hex", &"summon"] and _within(actor, source, 12.0):
			return index
	return -1

func _within(actor: Fighter, target: Fighter, range_limit: float) -> bool:
	return actor.position.distance_to(target.position) <= range_limit and not is_covered(actor.position, target.position)

func _lowest_ally(actor: Fighter, skip_id: int = -1, reach: float = 7.0) -> Fighter:
	var best: Fighter
	for member in party:
		if not member.alive or member.id == skip_id or member.position.distance_to(actor.position) > reach:
			continue
		if best == null or member.hp / member.max_hp < best.hp / best.max_hp:
			best = member
	return best

func _prey_for(foe: Fighter) -> Fighter:
	if foe.taunt_in > 0.0 and foe.taunter >= 0 and party[foe.taunter].alive:
		return party[foe.taunter]
	var nearest: Fighter
	for member in party:
		if member.alive and (nearest == null or member.position.distance_squared_to(foe.position) < nearest.position.distance_squared_to(foe.position)):
			nearest = member
	return nearest

func _target() -> Fighter:
	var picked := find_enemy(focus)
	if picked and picked.alive:
		return picked
	for foe in enemies:
		if foe.alive:
			focus = foe.id
			return foe
	focus = -1
	return null

func _hurt(unit: Fighter, amount: float) -> void:
	if not unit.alive:
		return
	var dealt := amount * (1.28 if unit.marked > 0.0 else 1.0)
	if unit.shield > 0.0:
		dealt *= 0.48
	if unit.guard_in > 0.0 and unit.guardian >= 0:
		var guard := party[unit.guardian]
		if guard.alive and guard.position.distance_to(unit.position) <= unit.guard_range:
			guard.hp = maxf(0.0, guard.hp - dealt * 0.35)
			dealt *= 0.52
	unit.hp = maxf(0.0, unit.hp - dealt)

func _heal(unit: Fighter, amount: float) -> void:
	if unit.alive:
		unit.hp = minf(unit.max_hp, unit.hp + amount)

func _update_outcome() -> void:
	if not party[active].alive:
		for member in party:
			if member.alive:
				active = member.id
				break
	if not party[active].alive:
		outcome = &"lost"
		_note("The party fell. Return to the checkpoint to try again.")
	elif _target() == null:
		outcome = &"won"
		_note("The ground is clear.")

func _note(message: String) -> void:
	feed.append(message)
	action_serial += 1
	if feed.size() > 10:
		feed.pop_front()
