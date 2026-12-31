extends AbstractBodyObject
class_name WalkerBodyObject

#var py = PythonSuperclass.new()

func _process(delta):
	super(delta)
	get_node("Transform").global_rotation_degrees = get_body_rotation()

func _ready():
	super()

	#for child in self.get_children():
	#	if child is LimbObject:
	#		child.setup_nodes()

	for child in get_children():
		if child is LegIKLimbObject:
			child.set_state("wait")

	var l = get_node("BodyLimb")
	l.setup_nodes()

	main_body = l

	#var points = [b.point_along_bone(l.bone_chain[-1], 0.0, 0.75), b.point_along_bone(l.bone_chain[-1], 1.0, 0.75)]
	var body_limb = l
	var leg = get_node("Leg")
	var leg2 = get_node("Leg2")
	var duplicate_per_pos = 1

	var ideal_target_functions = [get_node("left1"), get_node("right1")]
	var ideal_target_functions2 = [get_node("left2"), get_node("right2")]

	#for i in range(1,3):
	#	ideal_target_functions.append(get_node("left" + str(i)))

#	for i in range(1,3):
#		ideal_target_functions.append(get_node("right" + str(i)))

	#var lr = left_cast#.curry_best_of(self, 2, leg) #curry_raycast(left_cast, body)

	#var rr = right_cast#.curry_best_of(self, 2, leg)#curry_raycast(right_cast, body)


	#var ideal_target_functions = [lr, lr, rr, rr]

	#var bone_alongs = [Vector2(0.0, 0.75), Vector2(0.25, 1.0), Vector2(1.0, 0.75), Vector2(0.75, 1.0)]

	var bone_alongs = [Vector2(0.0, 0.75), Vector2(1.0, 0.75)]
	var bone_alongs2 = [Vector2(0.25, 1.0), Vector2(0.75, 1.0)]

	#var gait_indexes = [0, 1, 2, 3, 0, 1, 2, 3]
	var gait_indexes = [0, 1]
	var gait_indexes2 = [2, 3]

	#var inverted_bones = [true, true, true, true, false, false, false, false]

	#var inverted_bones = [false, false, true, true]

	#var inverted_bones = [false, true]
	#var inverted_bones2 = [false, true]

	var inv = [false, false]

	attach_legs_specific(body_limb, leg, duplicate_per_pos, ideal_target_functions, bone_alongs, gait_indexes, inv)
	attach_legs_specific(body_limb, leg2, duplicate_per_pos, ideal_target_functions2, bone_alongs2, gait_indexes2, inv)


##Used in set_body_from_normals
func _get_supporting_legsDISABLED():

	var collided = []#super()

	if len(collided) < 2:
		return collided

	var outermost_legs = []

	for i in range(2):
		var furthest_d = 0
		var furthest = 0

		var check = global_position
		if i == 1:
			check = outermost_legs[0].get_end_bone_position()

		for l in collided:
			var pos = l.get_end_bone_position()
			var d = math.distance_from_points(pos, check)
			if d > furthest_d:
				furthest_d = d
				furthest = l

		outermost_legs.append(furthest)

	return outermost_legs
