extends BlastSpell
class_name ExplosionSpell

func _setup(p):
	super(p)
	radius = 150.0
	TEXTURE = load("res://Art/Objects/explosion_icon.png")
	TEXTURE_SIZE = 0.7
	include_player = true
	animation_scene = load("res://Visual Effects/explosion_particle.tscn")

func per_entity(e):
	var stun = StunEffect.new(10.0, 0.2)
	stun.dir = (e.global_position - owner.global_position).normalized()

	e.apply_effect(stun)
	e.apply_effect(FireEffect.new())
	if e is EnemyEntity:
		e.damage(5.0)

func on_instantiate(node):
	node.z_index = -1
	node.get_node("Anim").play("explode", -1, 1.25)

	await node.get_node("Anim").animation_finished
	node.queue_free()
