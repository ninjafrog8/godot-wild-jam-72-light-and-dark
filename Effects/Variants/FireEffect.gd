extends AbstractEffect
class_name FireEffect

const DAMAGE = 5

func setup():
	interval = 15.0
	duration = interval * 5

func upon_apply():
	per_interval()

func upon_finish():
	pass

func over_time(deltaTime):
	pass

func per_interval():
	#entity_owner.modulate = Color.RED
	entity_owner.damage(DAMAGE)

	entity_owner.glint(Color.RED, 5.0)

	#await timer(2.0).timeout
	#entity_owner.modulate = Color.WHITE
