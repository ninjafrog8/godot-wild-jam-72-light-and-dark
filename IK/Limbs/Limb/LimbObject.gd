extends RigidBody2D
class_name LimbObject

var bone_chain : Array[BoneObject] = []
var bone_lengths = []#: Array[float] = []

#var collision_detection : bool = false

var is_setup = false

var py = PythonSuperclass.new()

func _ready():
	#setup_nodes()
	pass

func _process(delta):
	pass

func _integrate_forces(state):
	pass

func get_end_collision_normal(as_angle = false) -> Variant:
	#var collision = move_and_collide(Vector2.ZERO, true)

	#if collision is KinematicCollision2D:
	#	return collision.get_normal()
	#return null

	if len(bone_chain) > 0:
		return bone_chain[-1].get_collision_normal(as_angle)
	return null

func get_end_bone_position() -> Vector2:
	return bone_chain[-1].get_end_position()

func end_bone_collided():
	return bone_chain[-1].is_bone_collided()

func limb_collided():
	for bone in bone_chain:
		if bone.is_bone_collided():
			return true
	return false

func setup_bones() -> void:


	#Initialise the 'BoneObject's

	var childs = get_children()#: Array[BoneObject] = type_convert(get_children(), typeof([] : Array[BoneObject]))

	#if len(childs) == 0:
	#	print("Limb has no children")
	bone_chain = order_bones(childs)

	for c in bone_chain:
		c.setup()

	bone_lengths = py.cmp(bone_chain, func (x,i): return x.length)



func depracate():
	#Find the starting 'BoneObject'
	var start = null
	for c in get_children():
		if c.is_start:
			start = c
			break


	#Add the 'BoneObject's to an array, using the start Bone

	var current = start
	while current != null:
		bone_chain.append(current)
		bone_lengths.append(current.length)
		current = current.next_bone_node


func setup_nodes():
	#print("setting up")
	#print(self)
	is_setup = true

	setup_bones()

	#Create PinJoint so bone chain is correctly affected by this Limb's physics
	var n = PinJoint2D.new()

	n.node_a = self.get_path()
	n.node_b = bone_chain[0].get_path()
	self.add_child(n)


func set_rotation_on_bone(index: int, bone_rotation: float):
	bone_chain[index].set_bone_rotation(bone_rotation)
func get_rotation_from_bone(index: int):
	bone_chain[index].get_bone_rotation()

func get_points(should_get_rotation : bool = false):
	if bone_chain:
		var points = []
		for b in bone_chain:
			var pos = b.get_start_position()

			points.append(pos)

		#I have no clue why this works better than get_end_position but it does so I give up, I already spent hours debugging
		points.append(bone_chain[-1].get_start_position())

		if should_get_rotation:
			var i: int = 0
			for p in points:
				points[i] = _to_v3(p)
				i += 1

		return points

	if is_setup:
		print("No bones in bone chain")
	else:
		print("Limb is not setup for fabrik")

	return []


##Attaches each bone to the last one
func align_all_bones():

	for boneObj in bone_chain:
		boneObj.align_next_bone()


##Keeps 'Vector3' or converts 'Vector2' objects into a 'Vector3' by adding the specified value to the 'z' property if neccesssary
func _to_v3(v, z=0):
	if typeof(v) == TYPE_VECTOR2:
		return Vector3(v.x, v.y, z)
	return v

##Keeps 'Vector2' or converts 'Vector3' objects into a 'Vector2' by keeping the 'x' and 'y' properties only
func _to_v2(v):
	if typeof(v) == TYPE_VECTOR3:
		return Vector2(v.x, v.y)
	return v

func order_bones(all_bones: Array[Node], use_resource : bool = true, parent : LimbObject = self):
	#print(all_bones, " input children")
	for c in py.cmp(all_bones):
		if c is BoneObject == false:
			print("All bones are not 'BoneObject'")
			all_bones.erase(c)


	var start_bone = py.cmp(all_bones)
	for bone in py.cmp(all_bones):
		#Erase all nodes that are pointed at, leaving the start bone
		var next = bone.next_bone_node
		if use_resource:
			#print(bone.bone_resource.next_bone)
			next = bone.get_node_or_null(bone.bone_resource.next_bone)
		# print("erasing ", next)
		start_bone.erase(next)
		#print("current list is ", start_bone)

	if len(start_bone) == 0:
		print("There are no bones")

	if len(start_bone) > 1:
		print("Bones do not point correctly ", start_bone)

	start_bone = start_bone[0]

	var ordered_bones : Array[BoneObject] = []

	var current = start_bone
	while current != null:
		ordered_bones.append(current)

		var next = current.next_bone_node
		if use_resource:
			next = current.get_node_or_null(current.bone_resource.next_bone)
		current = next

	#print(ordered_bones, " final bones")
	return ordered_bones




func duplicate_limb():
	if is_setup:
		print("Limb Object cannot be duplicated, already setup")
		return -1

	var bones = get_children()
	var ordered_bones = order_bones(bones)



	#print(ordered_bones)

	var reversed_bones = py.cmp(range(len(ordered_bones) - 1, -1, -1), func (x,i): return ordered_bones[x])



	#var f = func(x, i):
	#	var next = null
	#	if len(reversed_bones) - 1 != i:
	#		next = reversed_bones[i + 1]
	#	return x.duplicate_bone(next)

	var new_bones = []

	var i = 0
	for bone in reversed_bones:
		var next = null
		if i != 0:
			next = new_bones[0]

		var new = bone.duplicate()

		new_bones.insert(0, new)

		i += 1

	#var new_children = py.cmp(ordered_bones, f)

	#print(new_bones)

	var new = _duplicate_limb_node()

	for child in new_bones:
		#print(child, " child added")
		new.add_child(child)

	#print(self, new)

	return new

func _duplicate_limb_node(new = _return_limb_type()):
	var properties = get_property_list()#py.cmp(get_property_list(), func (x,i): return {x["name"], x["class_name"]))

	for p in properties:
		var type = p["type"]
		var correct_type = type != TYPE_ARRAY and type != TYPE_OBJECT #and correct_type != TYP

		if p["class_name"] == "" and correct_type:
			var n = p["name"]
			new.set(n, get(n))
			#print(n)

	return new

func _return_limb_type():
	return LimbObject.new()


#func duplicate(int = <default>) -> Node:
#	super(val)
