extends AbstractEffect
class_name DefenseEffect

func setup():
	pass

func upon_apply():
	var c = Color.TRANSPARENT.lerp(Color.DIM_GRAY, 0.7)
	entity_owner.glint(c, duration)

func upon_finish():
	pass

func over_time(deltaTime):
	entity_owner.defense_multiplier *= (1.0 - effect_strength)

func per_interval():
	pass
