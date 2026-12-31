extends AbstractProjectile
class_name InstancedProjectile

var scene = null

func _ready():
	super()

func _setup():
	instance_scene()

func instance_scene():
	var instance = scene.instantiate()
	_setup_from_scene(instance)

func _setup_from_scene(scene_instance):
	add_child(scene_instance)

	var children = scene_instance.get_children().duplicate(false)
	for c in children:
		scene_instance.remove_child(c)
		add_child(c)

	collision_layer = scene_instance.collision_layer
	collision_mask = scene_instance.collision_mask

	scene_instance.queue_free()
