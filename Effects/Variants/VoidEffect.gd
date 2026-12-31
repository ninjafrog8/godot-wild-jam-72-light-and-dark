extends AbstractEffect
class_name VoidEffect

var original = false
var time_passed = 0.0
var original_scale = Vector2.ZERO

func setup():
	super()
	interval = duration / 5.0

func upon_apply():
	if original:
		var d = ShadowDeath.new()
		d.setup(entity_owner.global_position, 2.0, -0.8)
		entity_owner.add_to_root(d)

	entity_owner.apply_effect(SimpleSpeedEffect.new(duration, 0.0))
	original_scale = entity_owner.scale

func upon_finish():
	pass

func over_time(deltaTime):
	time_passed += deltaTime * 20.0

	var fraction = 1.0 - (time_passed / duration)

	entity_owner.scale = original_scale * fraction

func per_interval():
	if entity_owner.power <= 10:
		if entity_owner is EnemyEntity:
			var idk : EnemyEntity = entity_owner
			idk.kill(false)
	else:
		entity_owner.damage(10.0)
