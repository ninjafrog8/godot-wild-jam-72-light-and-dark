extends ProjectileSpell
class_name ArrowSpell

func _setup(player_ref):
	super(player_ref)
	TEXTURE = load("res://Art/Arrow_icon.png")
	TEXTURE_SIZE = 1.0

	pitch_lower = 5.0
	pitch_higher = 5.1

func activate(dir: Vector2):
	super(dir)

	create_projectile(ArrowProjectile, dir)
