extends RigidBody2D
class_name EntityObject

var math = MathSuperclass.new()

@export var DAMPING : float
@export var SPEED : float

@export var power := 100.0

@onready var effects = []
var queue_effect_delete = []

@onready var sprite = get_node("Sprite")
var shader = preload("res://Visual Effects/Outline Material.tres")

var original_shader_values = null
var shader_layers = 0

var effect_speed = 1.0

var defense_multiplier = 1.0

func _ready():
	setup()

	if sprite != null:
		sprite.material = shader.duplicate()


	set_shader_properties(Color.WHITE, 0.0, false)

	linear_damp = DAMPING
	gravity_scale = 0.0

func if_sprite_exists():
	pass

func setup():
	pass

func _process(delta):
	if sprite != null:
		if_sprite_exists()

	movement()

	_apply_effects(delta)

func movement(dir = _get_dir()):
	apply_force(math.normalised_vector(dir) * SPEED * effect_speed)

func _get_dir():
	pass

func normalised_dir():
	return math.normalised_vector(_get_dir())

func damage(dmg):
	power -= dmg * defense_multiplier
	if power <= 0:
		kill()

func apply_effect(effect : AbstractEffect):
	effect._initialise(self)
	effects.append(effect)

func _apply_effects(delta):
	effect_speed = 1.0
	defense_multiplier = 1.0

	for effect in queue_effect_delete.duplicate():
		effect.upon_finish()
		queue_effect_delete.erase(effect)
		effects.erase(effect)

	for effect in effects:
		effect.over_time(delta)

func kill():
	queue_free()

func highlight(color, width, ticks=null):
	set_shader_properties(color, width, false, ticks)

func glint(color, ticks=null):
	set_shader_properties(color, 100, true, ticks)

func set_shader_properties(color, width, inside, ticks=null):
	var values = [color, width, inside]
	_set_shader_properties(values, ticks)

func _set_shader_properties(array, ticks = null):
	if sprite != null:
		const properties = ["color", "width", "inside"]
		var old_properties = []

		for i in range(3):
			var val = array[i]
			if val != null:
				var path = "shader_parameter/" + properties[i]
				old_properties.append(sprite.material.get(path))
				sprite.material.set(path, val)
			else:
				old_properties.append(null)

		if ticks != null:
			if shader_layers == 0:
				original_shader_values = old_properties
				shader_layers += 1
			await get_tree().create_timer(ticks / 20.0, false).timeout
			_set_shader_properties(original_shader_values)
			shader_layers -= 1

func get_shader_properties():
	const names = ["color", "width", "inside"]
	var properties = []
	for i in range(3):
		var path = "shader_parameter/" + names[i]
		properties.append(sprite.material.get(path))
	return properties


func add_to_root(node):
	get_root().add_child(node)

func get_root():
	return get_tree().root.get_child(0)
