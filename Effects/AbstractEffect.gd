extends RefCounted
class_name AbstractEffect

var entity_owner : EntityObject = null

##Duration of the effect in ticks
var duration : float = 200.0

##Duration of the interval in ticks
var interval = null

var effect_strength : float = 0.0

func _wait_interval():
	if interval != null:
		await timer(interval).timeout
		per_interval()
		_wait_interval()

func _finish():
	entity_owner.queue_effect_delete.append(self)

func _wait_finish():
	await timer(duration).timeout
	_finish()

func timer(ticks):
	return entity_owner.get_tree().create_timer(ticks / 20.0)

func _init(effect_duration = duration, strength = effect_strength):
	#entity_owner = entity
	duration = effect_duration
	effect_strength = strength

func _initialise(entity):
	entity_owner = entity
	setup()
	upon_apply()
	_wait_interval()
	_wait_finish()

func setup():
	pass

func upon_apply():
	pass

func upon_finish():
	pass

func over_time(deltaTime):
	pass

func per_interval():
	pass
