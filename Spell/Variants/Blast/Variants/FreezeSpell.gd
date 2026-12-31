extends BlastSpell
class_name FreezeSpell

func _setup(p):
	super(p)
	radius = 150.0
	TEXTURE = load("res://Art/Icons/freeze_icon.png")
	TEXTURE_SIZE = 1.0
	include_player = true
	animation_scene = load("res://Visual Effects/ice_blast.tscn")

	pitch_lower = 9.5
	pitch_higher = 10.5

func per_entity(e):
	e.apply_effect(FreezeEffect.new(50.0, 1.0))

func on_instantiate(node):
	node.z_index = -1
	node.get_node("Anim").play("explode", -1, 1.25)

	await node.get_node("Anim").animation_finished
	node.queue_free()
