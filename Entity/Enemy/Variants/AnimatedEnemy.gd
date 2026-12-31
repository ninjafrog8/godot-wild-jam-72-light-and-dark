extends EnemyEntity
class_name AnimatedEnemy

# Called when the node enters the scene tree for the first time.
func _ready():
	sprite.get_node("Animations").play("Legs")
	sprite.get_node("Animations2").play("Mandible")
	super()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	super(delta)

	var d = damage_multiplier
	if can_attack == false:
		d = 0.1
	get_sprite("Eye").modulate = Color.WHITE.lerp(Color.BLACK, (1 - d) * 0.9)
