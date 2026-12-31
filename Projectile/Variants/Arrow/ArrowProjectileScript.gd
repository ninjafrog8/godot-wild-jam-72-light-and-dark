extends AnimatedProjectile
class_name ArrowProjectile

func _setup():
	scene = load("res://Projectile/Variants/Arrow/ArrowProjectileScene.tscn")

	entity_piercing = false
	damage = 15.0

	acceleration = 1.5
	min_speed = 10.0
	max_speed = 30.0

	super()

func _on_entity_hit(entity):
	var effect = StunEffect.new(damage * 0.75, damage / 100.0)#FireEffect.new(entity)
	#var effect = FreezeEffect.new(entity, 50.0, 0.8)

	entity.apply_effect(effect)
	#entity.apply_effect(WeaknessEffect.new(entity, 1000.0, 1.0))
