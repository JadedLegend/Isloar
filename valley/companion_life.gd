extends RefCounted

# World events provide observations. The companion chooses what to attend to;
# campaign code still owns the player's irreversible decisions.
static func defaults() -> Array[Dictionary]:
	return [
		{"mill": 2, "grove": 0, "memory": "", "rounds": 0},
		{"mill": 0, "grove": 2, "memory": "", "rounds": 0},
	]

static func restore(raw: Variant) -> Array[Dictionary]:
	var people := defaults()
	if not raw is Array:
		return people
	for index in mini(people.size(), raw.size()):
		if not raw[index] is Dictionary:
			continue
		var entry: Dictionary = raw[index]
		for key in ["mill", "grove", "rounds"]:
			var value: Variant = entry.get(key)
			if (value is int or value is float) and float(value) >= 0 and float(value) <= 1000 and float(value) == floorf(float(value)):
				people[index][key] = int(value)
		var memory: Variant = entry.get("memory")
		if memory is String:
			people[index]["memory"] = memory.substr(0, 90)
	return people

func observe(person: Dictionary, event: StringName, outlet: int = 0) -> void:
	match event:
		&"water_routed":
			var dry := "grove" if outlet == 1 else "mill"
			person[dry] = mini(1000, int(person[dry]) + 4)
			person["memory"] = "I saw the %s left dry." % ("grove" if outlet == 1 else "mill race")
		&"pin_found":
			var place := "mill" if outlet == 1 else "grove"
			person[place] = mini(1000, int(person[place]) + 5)
			person["memory"] = "I remember finding the gate pin at the %s." % place
		&"both_restored":
			person["mill"] = maxi(0, int(person["mill"]) - 2)
			person["grove"] = maxi(0, int(person["grove"]) - 2)
			if str(person["memory"]).is_empty():
				person["memory"] = "I remember when both outlets started running together."
		&"survey_returned":
			person["rounds"] = mini(1000, int(person["rounds"]) + 1)
			person["memory"] = "I checked the %s first on my last round." % ("mill" if outlet == 1 else "grove")
		&"joined":
			person["memory"] = "I showed you the old grove trail when we met."

func choose_survey(person: Dictionary, member: int, route: int) -> int:
	var mill := int(person["mill"]) + (1 if route == 2 else 0)
	var grove := int(person["grove"]) + (1 if route == 1 else 0)
	if mill == grove:
		return 1 if member == 1 else 2
	return 1 if mill > grove else 2

func describe(person: Dictionary, member: int, route: int) -> String:
	var outlet := "mill" if choose_survey(person, member, route) == 1 else "grove"
	var words := str(person["memory"])
	return ("%s " % words if not words.is_empty() else "") + "I'd start my next round at the %s." % outlet

