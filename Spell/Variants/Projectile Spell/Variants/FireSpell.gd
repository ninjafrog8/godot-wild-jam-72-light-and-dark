extends ProjectileSpell
class_name FireSpell

func _setup(player_ref):


	super(player_ref)
	TEXTURE = load("res://Art/fire_icon.png")
	TEXTURE_SIZE = 1.0

	pitch_lower = 2.8
	pitch_higher = 3.5
	corruption = 0.1

func activate(dir: Vector2):
	super(dir)

	create_projectile(FireProjectile, dir, [0.0, 180.0], Vector2.RIGHT, true)
