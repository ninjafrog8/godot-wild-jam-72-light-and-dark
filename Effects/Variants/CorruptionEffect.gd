extends AbstractEffect
class_name CorruptionEffect

var purple_pulse_val = 0.0

func upon_apply():
	entity_owner.corruption_health -= effect_strength * (50 * (1.5 - (entity_owner.spell_wheel.spell_count / 6.0)))

func upon_finish():
	pass

func over_time(deltaTime):
	#var dur = 2.0 * effect_strength

	purple_pulse_val += deltaTime * 20.0
	var p = purple_pulse_val / duration
	var l = sin(PI * p)

	entity_owner.purpleness += l * effect_strength
	#set_purple(l * effect_strength)
	#if purple_pulse_val > duration:

#		purple_pulse_val = 0.0
#		set_purple(0.0)
func per_interval():
	pass
