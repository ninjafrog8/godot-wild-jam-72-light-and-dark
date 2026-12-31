extends AbstractIKLimbObject
class_name TentacleIKLimbObject__

@export var repeats : int = 2

var last_node = null

func _ready():
	super()

func _process(delta):
	#inherited
	super(delta)

	#additional
	pass

func _integrate_forces(state):
	#inherited
	super(state)

	#additional
	pass

func setup_bones():
	if get_child_count() != 1:
		print("More than one child or no child for tentacle object")
		assert(false)


	var rs = null

	var c = get_child(-1)
	if c is BoneObject:
		rs = c.bone_resource
		c.setup()
	else:
		print("Child is not 'BoneObject'")

	bone_chain.append(c)
	bone_lengths.append(c.length)

	var bone_scn = load("res://IK/Limbs/Bone/BoneNode.tscn")

	var r = repeats
	var last = c
	while r > 1:
		var new = bone_scn.instantiate()
		new.bone_resource = rs
		self.add_child(new)

		new.setup()


		last.set_next_bone_node(new)

		bone_chain.append(new)
		bone_lengths.append(c.length)


		last = new
		r -= 1
	last_node = last


func _duplicate_limb_node(new = _return_limb_type()):
	#new.repeats = repeats

	super(new)

func _return_limb_type():
	return TentacleIKLimbObject.new()
