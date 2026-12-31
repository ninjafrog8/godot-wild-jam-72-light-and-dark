extends AnimatedProjectile
class_name FireProjectile

func _setup():
	scene = load("res://Projectile/Variants/Fireball/FireballScene.tscn")

	entity_piercing = true
	damage = 0.0

	acceleration = 1.0
	min_speed = 5.0
	max_speed = 20.0

	death_anim_speed = 3.0
	firing_anim_speed = 1.5

	super()

func _on_entity_hit(entity):
	var effect = FireEffect.new()

	entity.apply_effect(effect)

func destroy():
	super()
