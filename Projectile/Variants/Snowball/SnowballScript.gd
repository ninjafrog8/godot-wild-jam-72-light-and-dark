extends AnimatedProjectile
class_name SnowballProjectile

func _setup():
	scene = load("res://Projectile/Variants/Snowball/SnowballScene.tscn")

	entity_piercing = false
	damage = 5.0

	acceleration = 0.5
	min_speed = 7.5
	max_speed = 15.0

	death_anim_speed = 2.0
	firing_anim_speed = 1.5

	super()

func _on_entity_hit(entity):
	var e = StunEffect.new(10.0, 0.05)
	e.ignore_glint = true
	entity.apply_effect(e)
	entity.apply_effect(FreezeEffect.new(50.0, 0.8))
