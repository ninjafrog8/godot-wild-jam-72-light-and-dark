extends Node2D

@onready var legy = get_node("Spider/Body/Leg")

@onready var body = get_node("Spider/Body")

@onready var body_limb = body.get_node("LimbObject")

@onready var left_cast = get_node("Spider/left_ray")

@onready var right_cast = get_node("Spider/right_ray")

# Called when the node enters the scene tree for the first time.
func _ready():
	pass



	#get_node("Body/LimbObject").setup_nodes()

	#l.set_state("wait")
	#body.attach(l, get_node("Body/LegIKLimbObject2"), 0, true)

	#var f = curry_raycast(get_node("Ray"), body)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
		#testing

	#for child in body.get_children():
	#	if child is LegIKLimbObject:
	#		child.simple_fabrik(get_global_mouse_position())


	#left_cast.rotation_degrees = 30 + body.main_body.bone_chain[-1].get_bone_rotation()
	#right_cast.rotation_degrees = -30 + body.main_body.bone_chain[-1].get_bone_rotation()

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		body.move_to = get_global_mouse_position()

		get_node("target_body_pos").global_position = get_global_mouse_position()

		get_node("Node2D/NavigationAgent2D").target_position = get_global_mouse_position()
		get_node("Node2D/NavigationAgent2D").get_next_path_position()
		#print(get_global_mouse_position())


	#var rays = get_node("Body/LimbObject/BoneNode/rays")

	if Input.is_action_pressed("right"):
		body.position.x += 100 * delta

		left_cast.local_rotation_offset = lerp(left_cast.local_rotation_offset, -15.0, 0.1)
		right_cast.local_rotation_offset = lerp(right_cast.local_rotation_offset, 45.0, 0.1)
		#rays.rotation_degrees = lerp(rays.rotation_degrees, -15.0, 0.1)

	if Input.is_action_pressed("left"):
		body.position.x -= 100 * delta

		left_cast.local_rotation_offset = lerp(left_cast.local_rotation_offset, -45.0, 0.1)
		right_cast.local_rotation_offset = lerp(right_cast.local_rotation_offset, 15.0, 0.1)
		#rays.rotation_degrees = lerp(rays.rotation_degrees, 15.0, 0.1)

	if Input.is_action_pressed("up"):
		body.position.y -= 100 * delta
	if Input.is_action_pressed("down"):
		body.position.y += 100 * delta



	#var r : RayCast2D = get_node("Ray")
	#r.global_position = l.global_position

	#if Input.is_action_pressed("jump"):
	#	if r.is_colliding():
	#		l.step(r.get_collision_point(), 20.0, 0.075)
	#	else:
	#		l.step(l.global_position + r.target_position, 20.0, 0.075)
	#if Input.is_action_pressed("use"):
	#	l.step(get_global_mouse_position(), 20.0, 0.075)

func curry_raycast(r, cast_owner = null):
	var raycast = r
	var s = cast_owner

	var f = func():
		if raycast.is_colliding():
			return raycast.get_collision_point()
		return s.global_position + raycast.target_position
	return f
