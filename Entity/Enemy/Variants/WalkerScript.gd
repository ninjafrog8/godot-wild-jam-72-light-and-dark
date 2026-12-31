#extends Node2D
extends EnemyEntity
class_name WalkerEnemy

var body_scene = load("res://Entity/Enemy/Scenes/IKBody.tscn")

@onready var ik_body = body_scene.instantiate()#get_root().get_node("IK/Body")

func setup():
	var death_size = 50.0

	var t = ik_body.get_node("Transform")
	ik_body.global_position = global_position

	get_root().get_node("IK").add_child(ik_body)
	t.remote_path = t.get_path_to(self)
	t.force_update_cache()

	sprite = ik_body

	nav = ik_body.get_node("Navigation")

	ik_body.entity_owner = self
	#area = get_node("Area")
	super()

func if_sprite_exists():
	pass

func _process(delta):
	ik_body.move_to = nav.get_next_path_position()

	super(delta)

func movement(dir = _get_dir()):
	pass
	#super(dir)
	#var diff = get_parent().player.global_position - global_position

	#ik_body.move_to = ik_body.global_position + (dir.normalized() * SPEED * effect_speed)

	#print(dir, " ", ik_body.move_to)

	#ik_body.move_to = #ik_body.global_position.lerp(ik_body.global_position + (dir.normalized() * SPEED * effect_speed), 0.005)

	#apply_force(math.normalised_vector(dir) * SPEED * effect_speed)

func kill(animate_death = true):
	super(animate_death)
	ik_body.queue_free()
