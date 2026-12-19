extends RefCounted

# Enemy records are name, behavior, starting position and maximum health.
const WAVES := [
	{
		"name": "Broken Gate",
		"hint": "Move into range. Step out of a marked swing.",
		"cover": [],
		"enemies": [
			["Towerling", &"brute", Vector2(0, -1), 81.0],
			["Gate Guard", &"melee", Vector2(4, -4), 67.0],
		],
	},
	{
		"name": "The Ambush",
		"hint": "Use the old pillars for cover, then close on the bowmen.",
		"cover": [Vector2(-2, 0), Vector2(3, -1)],
		"enemies": [
			["West Bow", &"ranged", Vector2(-5, -3), 64.0],
			["East Bow", &"ranged", Vector2(5, -4), 64.0],
			["Raider", &"melee", Vector2(1, -1), 77.0],
		],
	},
	{
		"name": "Hexed Crossing",
		"hint": "Leave the marked ground. Send an interrupt when the Hexer casts.",
		"cover": [Vector2(-4, -1)],
		"enemies": [
			["Hexer", &"caster", Vector2(-3, -5), 100.0],
			["Hollow Guard", &"brute", Vector2(1, -3), 116.0],
			["Watcher", &"ranged", Vector2(5, -4), 72.0],
		],
	},
	{
		"name": "The Tower Warden",
		"hint": "Clear its marked ground. Interrupt the channel or face the reinforcements.",
		"cover": [Vector2(-4, -2), Vector2(4, -2)],
		"enemies": [
			["Tower Warden", &"warden", Vector2(0, -6), 380.0],
			["Sentinel", &"melee", Vector2(4, -5), 86.0],
		],
	},
]

static func wave(index: int) -> Dictionary:
	return WAVES[clampi(index, 0, WAVES.size() - 1)]
