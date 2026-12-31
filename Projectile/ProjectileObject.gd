extends CharacterBody2D
class_name AbstractProjectile

@export var direction : Vector2 = Vector2.UP

#Pixels per tick
@export var acceleration : float = 1.0

#Pixels per tick
@export var min_speed : float = 5.0

#Pixels per tick
@export var max_speed : float = 20.0

@export var wall_piercing : bool = false
@export var entity_piercing : bool = false

var area = null

var ignore_collision = []

var math = MathSuperclass.new()

var current_speed = null

var frozen = false

var last_collision : KinematicCollision2D = null

@export var damage = 20.0

func _ready():
	_setup()

	direction = direction.normalized()
	min_speed = min(min_speed, max_speed)
	current_speed = min_speed

	global_rotation_degrees = math.bearing_from_points(Vector2.ZERO, direction)

	if entity_piercing:
		set_collision_mask_value(1, false)
		set_collision_layer_value(1, false)
	if wall_piercing:
		set_collision_mask_value(2, false)
		set_collision_layer_value(2, false)

	area = get_node("Area")

func _process(d):
	if not(frozen):
		_movement(d)

		_collision_detection()

func _movement(d):
	last_collision = move_and_collide(direction * math._val_tick(current_speed, d))

	current_speed = clamp(current_speed + math._val_tick(acceleration, d), min_speed, max_speed)

func _collision_detection():
	for c in area.get_overlapping_bodies():
		if c is EntityObject and not(c in ignore_collision):
			c.damage(damage)
			ignore_collision.append(c)
			_on_entity_hit(c)
			check_piercing(entity_piercing)

		elif c is StaticBody2D or c is AbstractProjectile:
			_on_wall_hit()
			check_piercing(wall_piercing)

func check_piercing(piercing):
	if not(piercing):
		frozen = true
		destroy()

func destroy():
	queue_free()

func _init(projectile_owner=null, local_direction=Vector2.UP):
	ignore_collision.append(projectile_owner)
	add_collision_exception_with(projectile_owner)
	direction = local_direction

func _setup():
	pass

func _on_entity_hit(entity):
	pass

func _on_wall_hit():
	pass
