extends AbstractSpell
class_name BlastSpell

var radius := 20.0
#var filter_type : GDScript = EntityObject
var include_player = false

var animation_scene = null

var collided = []

func activate(dir):
	if animation_scene != null:
		var scene = animation_scene.instantiate()
		owner.add_child(scene)
		on_instantiate(scene)

	collided = []
	search()

func search():

	var pos = owner.global_position

	var spawner = owner.get_root().get_node("EnemyGroup/Spawners")

	var entities = _get_entities(pos, spawner)

	if include_player:
		entities.append(owner)

	for e in entities:
		if (e in collided) == false:
			collided.append(e)
			per_entity(e)

func _get_entities(pos, spawner, sort_nodes = false, enemies = spawner.get_parent().enemies):
	return spawner.get_nodes_near_point(pos, enemies, sort_nodes, 0.0, radius, true)


func on_instantiate(node):
	pass

func per_entity(entity):
	pass
