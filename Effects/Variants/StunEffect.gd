extends AbstractEffect
class_name StunEffect

var ignore_glint = false
var dir = null

func setup():
	interval = null

func upon_apply():
	entity_owner.apply_effect(SimpleSpeedEffect.new(duration, 0.0))
	entity_owner.apply_effect(WeaknessEffect.new(duration * 1.1, 1.0))

	var v = dir
	if dir == null:
		var angle = RandomNumberGenerator.new().randf_range(0.0, 360.0)
		v = entity_owner.math.xy_from_bearing(angle, 1.0)
	#else:
	#	var diff : Vector2 = (entity_owner.global_position - dir)
	#	v = diff.normalized()

	entity_owner.apply_impulse(v * entity_owner.SPEED * effect_strength)

	if ignore_glint == false:
		entity_owner.glint(Color.WHITE, duration / 2.0)

func upon_finish():
	pass

func over_time(deltaTime):
	pass

func per_interval():
	pass
