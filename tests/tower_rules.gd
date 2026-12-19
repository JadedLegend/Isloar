extends SceneTree

const Combat = preload("res://tower/combat.gd")
var failed := 0
var checks := 0

func _initialize() -> void:
	var fight := Combat.new()
	_encounters(fight)
	_orders_and_abilities(fight)
	_check_targeted_queue(fight)
	_cancellation_and_summoning(fight)
	_outcomes(fight)
	print("Tower rules: %d checks, %d failed" % [checks, failed])
	quit(0 if failed == 0 else 1)

func _encounters(fight: Combat) -> void:
	var names: Array[String] = []
	for index in range(4):
		fight.reset(index)
		names.append(fight.encounter_name)
		_check(fight.party.size() == 4 and fight.enemies.size() >= 2, "encounter %d has a party and enemies" % index)
		_check(fight.party[0].hp == fight.party[0].max_hp and fight.outcome == &"live" and fight.active == 0, "encounter starts from a clean checkpoint")
	_check(names[0] != names[1] and names[1] != names[2] and names[2] != names[3], "four authored encounter definitions")
	fight.reset(1)
	_check(fight.is_covered(Vector2(-2, 2), Vector2(-2, -3)), "pillar blocks a ranged attack path")
	_check(not fight.is_covered(Vector2(0, 3), Vector2(0, -3)), "open lane stays available")
	var first_enemy := fight.enemies[0].id
	fight.focus_target(-40)
	fight.select_member(8)
	_check(fight.focus == first_enemy and fight.active == 0 and not fight.use_ability(3), "invalid inputs leave commands unchanged")

func _orders_and_abilities(fight: Combat) -> void:
	fight.reset(0)
	var actor := fight.party[0]
	var healer := fight.party[1]
	var target := fight.enemies[0]
	actor.position = Vector2(0, 2)
	healer.position = Vector2(-1, 2)
	fight.party[2].position = Vector2(1, 2)
	fight.party[3].position = Vector2(0, 3)
	actor.hp = 40
	fight.set_paused(true)
	var old_pos := actor.position
	fight.tick(0.25, Vector2.LEFT)
	_check(actor.position == old_pos and actor.hp == 40, "pause preserves movement and health")
	_check(fight.use_ability(0, 1) and fight.active == 0 and actor.hp == 40, "orders queue for an ally without changing the leader")
	fight.set_paused(false)
	_check(actor.hp == 79 and healer.cooldowns[0] > 0 and fight.orders.is_empty(), "unpausing resolves the queued heal and starts its cooldown")
	_check(not fight.use_ability(0, 1), "cooldown prevents repeated heal")
	_check(fight.use_ability(1, 1) and actor.regeneration > 0, "regeneration applies to the wounded ally")
	actor.poisoned = 5
	_check(fight.use_ability(2, 1) and actor.poisoned == 0.0, "cleanse removes the poison")
	_check(fight.use_ability(0, 0) and target.taunter == 0 and target.taunt_in > 0, "taunt redirects nearby foes")
	_check(fight.use_ability(1, 0) and actor.shield > 0, "shield wall protects its vanguard")
	fight.party[2].hp = 30
	_check(fight.use_ability(2, 0) and fight.party[2].guardian == 0, "intercept guards another party member")
	_check(fight.use_ability(0, 2) and target.marked > 0.0, "ranger mark primes the focused target")
	var hp := target.hp
	_check(fight.use_ability(1, 2) and target.hp < hp - 27.0, "piercing shot benefits from mark")
	_check(fight.use_ability(2, 2) and target.snared > 0.0, "snare slows the focused enemy")
	_check(fight.use_ability(0, 3), "arcane bolt is available to direct orders")
	fight.focus_target(fight.enemies[1].id)
	_check(fight.use_ability(2, 3) and not fight.frost_fields.is_empty(), "frost field leaves a persistent area")
	fight.select_member(2)
	_check(fight.active == 2, "a player can deliberately change who leads")

func _check_targeted_queue(fight: Combat) -> void:
	fight.reset(0)
	fight.party[2].position = Vector2(0, 2)
	fight.party[3].position = Vector2(0, 2)
	var first := fight.enemies[0]
	var other := fight.enemies[1]
	var other_health := other.hp
	fight.set_paused(true)
	fight.focus_target(first.id)
	fight.use_ability(0, 2)
	fight.focus_target(other.id)
	fight.use_ability(0, 3)
	fight.set_paused(false)
	_check(first.marked > 0.0 and other.marked == 0.0 and other.hp < other_health, "queued targeted orders remember their own selected foes")
	fight.party[0].hp = 40
	fight.party[1].position = fight.party[0].position
	fight.party[2].position = fight.party[0].position + Vector2.RIGHT
	fight.party[2].poisoned = 6.0
	fight.tick(0.1)
	fight.tick(0.1)
	_check(fight.party[2].poisoned == 0.0, "default apothecary cleanses a poisoned ally even when someone else is more injured")

func _cancellation_and_summoning(fight: Combat) -> void:
	for interrupted in [true, false]:
		fight.reset(3)
		var warden := fight.enemies[0]
		warden.hp = 4500
		warden.cast_number = 1
		warden.cast_in = 0
		for member in fight.party:
			member.position = Vector2(float(member.id) - 1.5, -1)
		fight.tick(0.1)
		_check(fight.telegraphs.size() == 1 and fight.telegraphs[0]["kind"] == &"summon", "the Warden publishes a readable summons")
		if interrupted:
			fight.set_paused(true)
			_check(fight.interrupt_available() and fight.use_ability(1, 3), "Arcanist can be ordered to interrupt while paused")
			_check(not fight.telegraphs.is_empty(), "pause freezes the Warden's channel")
			fight.set_paused(false)
			_check(fight.telegraphs.is_empty() and fight.active == 0, "Arcanist cancels the cast without switching leaders")
		for step in range(37):
			fight.tick(0.1)
		_check(fight.enemies.size() == (2 if interrupted else 4), "summons spawns two enemies only when the channel completes")

func _outcomes(fight: Combat) -> void:
	fight.reset(0)
	var original_active := fight.active
	for step in range(450):
		var target := fight.find_enemy(fight.focus)
		if target == null or fight.outcome != &"live":
			break
		var lead := fight.party[fight.active]
		var offset := target.position - lead.position
		fight.tick(1.0 / 30.0, offset.normalized() if offset.length() > 1.82 else Vector2.ZERO)
	_check(fight.outcome == &"won" and fight.active == original_active, "first fight can be won without switching or configuring anything")
	fight.reset(0)
	for member in fight.party:
		member.hp = 0
	fight.tick(0.1)
	_check(fight.outcome == &"lost", "defeat is detected")
	fight.reset(0)
	_check(fight.outcome == &"live" and fight.party[0].hp == fight.party[0].max_hp and fight.telegraphs.is_empty(), "retry restores a clean encounter")

func _check(result: bool, description: String) -> void:
	checks += 1
	if not result:
		failed += 1
		push_error("FAIL " + description)

