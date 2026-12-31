extends AbstractEffect
class_name WeaknessEffect

func setup():
	interval = null

func upon_apply():
	pass

func upon_finish():
	pass

func over_time(deltaTime):
	if entity_owner is EnemyEntity:
		entity_owner.damage_multiplier *= 1.0 - effect_strength

func per_interval():
	pass
