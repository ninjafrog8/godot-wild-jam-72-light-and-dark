extends ProjectileSpell
class_name SnowballSpell

func _setup(player_ref):
	super(player_ref)
	TEXTURE = load("res://Art/snowball_icon.png")
	TEXTURE_SIZE = 0.75
	corruption = 0.4

func activate(dir: Vector2):
	super(dir)

	create_projectile(SnowballProjectile, dir, [-10.0, 10.0], Vector2.RIGHT, false)
