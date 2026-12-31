extends AbstractEffect
class_name SimpleSpeedEffect

#var original_speed = null

func setup():
	interval = null

func upon_apply():
	#original_speed = entity_owner.effect_speed
	pass

func upon_finish():
	pass

func over_time(deltaTime):
	#entity_owner.effect_speed = min(entity_owner.effect_speed, original_speed * effect_strength)
	entity_owner.effect_speed *= effect_strength

func per_interval():
	pass
