extends RigidBody2D
class_name BoneObject

@export var bone_resource : SimpleBoneResource

@onready var length : float = bone_resource.bone_length
@onready var width : float = bone_resource.bone_width

@onready var constraint_lower : float = bone_resource.constraint_lower
@onready var constraint_upper : float = bone_resource.constraint_upper

var is_start : bool = true
var next_bone_node : BoneObject = null


func _ready():
	pass
func _process(delta):
	pass

##Bone musn't have been setup already, if there is a different next bone set it here otherwise null
func duplicate_bone(next_bone = null):
	if bone_resource == null:
		print("Bone already initialised")
		return -1

	var bone_scene = load("res://Limbs/Bone/BoneNode.tscn")
	var new_bone = bone_scene.instantiate()

	new_bone.bone_resource = bone_resource.duplicate(true)
	next_bone_node = next_bone
	print("next bone is ", next_bone_node)

	new_bone.length = length
	new_bone.width = width
	#new_bone.setup()
	return new_bone

##Called by parent 'LimbObject' type in 'setup_nodes()'
func setup():
	bone_resource.format_node(self, self.get_parent())

	#free memory??
	bone_resource = null

##Called by 'bone_resource.format_node()', if there is a next bone
func set_next_bone_node(bone: BoneObject):

	#In the case that the node was duplicated, it should keep the next bone that was set
	if next_bone_node == null:
		next_bone_node = bone

	bone.is_start = false

	var n = get_node("Pin")

	n.position.y = -length
	n.node_a = self.get_path()
	n.node_b = bone.get_path()

	align_next_bone(bone)

func is_bone_collided():
	var collision = move_and_collide(Vector2.ZERO, true)
	if collision is KinematicCollision2D:
		return true
	return false

func get_collision_normal(as_angle = false) -> Variant:
	var collision = move_and_collide(Vector2.ZERO, true)

	if collision is KinematicCollision2D:
		if as_angle:
			return collision.get_angle()
		return collision.get_normal()
	return null

func align_next_bone(b = next_bone_node):
	if b != null:
		b.set_start_position(self.get_end_position())

##Return -1 = bone is already collided, 0 = full rotation without collisions, 1 = collision occured
func rotate_to_and_collide(target_rotation, direction = null, start_precision = 2, final_precision = 0.1):
	var current_rotation_360 = fposmod(get_bone_rotation(), 360.0)
	#print("input ", target_rotation)
	#print("current ", current_rotation_360)

	var target_rotation_360 = fposmod(target_rotation, 360.0)
	#print("target ", target_rotation_360)

	var clockwise_size = fposmod((target_rotation_360 - current_rotation_360), 360.0)
	#print("cl ", clockwise_size)

	var anticlockwise_size = fposmod((current_rotation_360 - target_rotation_360), 360.0)
	#print("acl ", anticlockwise_size)

	if direction == null:
		direction = [1, -1][int(clockwise_size > anticlockwise_size)]
		#print("dir ", direction)

	var change_degrees = [clockwise_size, anticlockwise_size][int(direction == -1)]
	#print("change ", change_degrees)

	if direction == -1:
		change_degrees = -anticlockwise_size
		#print("change2 ", change_degrees)


	return rotate_by_and_collide(change_degrees)

##Return -1 = bone is already collided, 0 = full rotation without collisions, 1 = collision occured
func rotate_by_and_collide(target_rotation, start_precision = 2, final_precision = 0.1):

	#Cancel check if bone is already collided
	if is_bone_collided():
		return -1

	#Define global vars
	var last_rotation = 0.0
	var current_precision = start_precision

	var exact_start_rotation = get_bone_rotation()

	var dir = 1
	if target_rotation < 0:
		dir = -1

	while last_rotation < abs(target_rotation):
		#Max angle to change
		var change_degrees = current_precision

		#New rotation relative to the check
		var new_degrees = min(last_rotation + change_degrees, abs(target_rotation))

		if rotate_and_check(exact_start_rotation + (new_degrees * dir)):


			#Check if we are at the final precision
			if current_precision == final_precision:

				#Return with collision; this is the last collided rotation with the final precision
				return 1

			#Set the rotation to the last uncollided
			set_bone_rotation(exact_start_rotation + (last_rotation * dir))

			#Continue checking with higher precision
			current_precision = max(current_precision / 2.0, final_precision)

		else:
			#Save last relative uncollided rotation in degrees
			last_rotation = new_degrees

	#Return if the whole rotation is done without collision
	return 0

##Assumes the bone is not currently collided
func rotate_and_check(new_degrees):
	set_bone_rotation(new_degrees)
	return is_bone_collided()


##Returns the starting global_position of this 'BoneObject'
func get_start_position():
	return self.global_position

##Returns the ending global_position of this 'BoneObject'
func get_end_position():
	return get_node("End").global_position



##Sets the starting global_position of this 'BoneObject' to the specified value
func set_start_position(global_pos: Vector2):
	self.global_position = global_pos

##Returns the local rotation of this 'BoneObject' in degrees
func get_bone_rotation():
	return self.rotation_degrees

##Sets the local rotation of this 'BoneObject' in degrees
func set_bone_rotation(d:float):
	self.rotation_degrees = d
