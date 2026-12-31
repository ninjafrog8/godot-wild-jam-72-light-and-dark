extends AbstractEffect
class_name PushEffect

var collided_with = []

func over_time(deltaTime):
	if entity_owner is PlayerEntity:
		var b = entity_owner.move_and_collide(entity_owner.linear_velocity * deltaTime, true)#.get_collider()
		if b != null and b.get_collider() is EnemyEntity and not(b.get_collider() in collided_with):
			collided_with.append(b.get_collider())
			var e = StunEffect.new(duration, effect_strength)
			e.dir = (b.get_collider().global_position - entity_owner.global_position).normalized()
			b.get_collider().apply_effect(e)

			b.get_collider().damage(5.0)
