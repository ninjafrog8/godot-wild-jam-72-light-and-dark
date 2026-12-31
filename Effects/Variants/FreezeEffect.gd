extends AbstractEffect
class_name FreezeEffect

func setup():
	interval = null

func upon_apply():
	entity_owner.apply_effect(SimpleSpeedEffect.new(duration, 1 - effect_strength))
	entity_owner.apply_effect(WeaknessEffect.new(duration * 1.1, effect_strength))

	var c = Color.TRANSPARENT.lerp(Color.AQUA, effect_strength * 0.5)
	entity_owner.glint(c, duration)

func upon_finish():
	pass

func over_time(deltaTime):
	pass

func per_interval():
	pass
