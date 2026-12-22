extends RefCounted

const WEAPON := "Quaywood blade"
const ARMOR := "Quilted coat"
const COAT_MITIGATION := 4
const GUARD_TIME := 0.9
const MAX_HEALTH := 40

enum Phase { READY, STRIKE, WINDUP, OPEN, COMPLETE, RESET }

var phase := Phase.READY
var health := MAX_HEALTH
var timer := 0.0
var guard := 0.0
var feedback := ""
var target_name := "practice post"
var windup_duration := 1.2
var guard_duration := GUARD_TIME
var finish_message := "Riposte landed. Return the practice gear and head for the gate."

func begin() -> void:
	health = MAX_HEALTH
	guard = 0.0
	phase = Phase.STRIKE
	feedback = "Start with a strike against the %s." % target_name

func tick(delta: float, near: bool) -> void:
	guard = move_toward(guard, 0.0, delta)
	if phase not in [Phase.WINDUP, Phase.OPEN] or not near:
		return
	timer = move_toward(timer, 0.0, delta)
	if timer > 0.0:
		return
	if phase == Phase.OPEN:
		_windup("The opening closed. Watch for the next swing.")
	elif guard > 0.0:
		health -= 2
		phase = Phase.OPEN
		timer = 4.0
		feedback = "Blocked. Follow with Riposte while the arm is open."
	else:
		health = maxi(0, health - (14 - COAT_MITIGATION))
		if health == 0:
			phase = Phase.RESET
			feedback = "Step back and catch your breath. Try again when ready."
		else:
			_windup("Your coat softened the hit. Guard as the arm swings.")

func use(slot: int, near: bool) -> void:
	if not near:
		feedback = "Step up to the %s." % target_name
		return
	match slot:
		0:
			if phase == Phase.STRIKE:
				_windup("Strike landed. The arm is winding up. Use Guard.")
			elif phase == Phase.OPEN:
				feedback = "You made an opening. Use Riposte."
		1:
			if phase == Phase.WINDUP and timer <= guard_duration:
				guard = guard_duration
				feedback = "Guard up."
			elif phase == Phase.WINDUP:
				feedback = "Wait for the warning to turn amber."
		2:
			if phase == Phase.OPEN:
				phase = Phase.COMPLETE
				feedback = finish_message
			else:
				feedback = "Block a swing to set up Riposte."

func _windup(message: String) -> void:
	phase = Phase.WINDUP
	timer = windup_duration
	guard = 0.0
	feedback = message

func active() -> bool:
	return phase in [Phase.STRIKE, Phase.WINDUP, Phase.OPEN]

func cue() -> String:
	if phase == Phase.WINDUP:
		if guard > 0:
			return "Guard up"
		return "GUARD NOW" if timer <= guard_duration else "Swing incoming"
	if phase == Phase.OPEN:
		return "OPEN"
	return ""

