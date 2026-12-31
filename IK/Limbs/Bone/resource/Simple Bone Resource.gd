extends Resource
class_name SimpleBoneResource

##Length this bone should be
@export var bone_length : float = 60

##Width for collision-shape
@export var bone_width : float = 30

##Global Rotation (clockwise about at (0, -1)
@export var rotation_bearing : float = 0.0

@export var next_bone : NodePath

@export var constraint_lower := 0.0
@export var constraint_upper := 360.0

@export var visible_collision : bool = true

##Called by owner 'BoneObject'
func format_node(self_node : BoneObject, parent_node : LimbObject):

	self_node.get_node("End").position.y = -bone_length

	var collision_node = return_collision_node()
	self_node.add_child.call_deferred(collision_node)

	self_node.rotation_degrees = rotation_bearing

	#self_node.setup_hitbox_remote.call_deferred(self_node.get_children()[-1], collision_node)

	var t : BoneObject = self_node.get_node_or_null(next_bone)
	if t != null:
		self_node.set_next_bone_node(t)


func return_collision_node():
	var c = RectangleShape2D.new()
	c.set_size(Vector2(bone_width, bone_length))

	var n = CollisionShape2D.new()
	n.shape = c

	n.position.y = bone_length * -0.5

	n.visible = (visible_collision)

	return n
