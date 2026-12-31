extends Node2D
class_name AbstractBodyObject

var limbs : Array[LimbObject] = []
var legs_by_gait : Dictionary = {}
var all_legs = []

var main_body = null

var gait_index_stepping = 0
var gait_group_ready = false

var math = MathSuperclass.new()
var py = PythonSuperclass.new()

@export var vertical_offset = 60.0

@export var move_to = Vector2(0.0, -400.0)

var relative_inverted = false

const body_adjust_interpolation = 0.1

var entity_owner = null

func _ready():
	pass

func _process(delta):

	var pos = move_to

	var local = pos - global_position

	set_body_from_normals(-local)

	decide_gait()

	#avg_support()

	move_body_towards(move_to, delta)

func move_body_towards(target_pos, delta):
	var diff = target_pos - self.global_position

	#var speed = delta
	#var as_direction = Vector2(lerp(0.0, diff.x, speed), lerp(0.0, diff.y, speed))

	#var max_distance = delta * 60

	var bearing = math.bearing_from_points(Vector2.ZERO, diff)
	#var normalised_distance = min(max_distance, math.distance_from_points(Vector2.ZERO, diff))

	var normalised_diff_vector = diff.normalized() * delta * 30 #math.xy_from_bearing(bearing, normalised_distance)

	#print((sin(Time.get_unix_time_from_system() / 60.0) + 1) * entity_owner.effect_speed)

	self.global_position += normalised_diff_vector * (sin(Time.get_unix_time_from_system() * 60.0) + 1) * entity_owner.effect_speed * entity_owner.SPEED

	var current = main_body.bone_chain[-1].get_bone_rotation()

	relative_inverted = (Rotation_360.new(current).change_towards(bearing) < 0.0)

	#get_parent().get_parent().get_node("target_body_pos2").global_position = math.xy_from_bearing(bearing, 50.0) + global_position

func avg_support():
	var count = len(all_legs)

	var total = py.sum(py.cmp(all_legs, func (x,i): return x.calculate_support()))

	var avg = total / count

	#print(avg)

func decide_gait():

	var legs = get_legs_in_gait_group()

	if legs == null:
		gait_index_stepping = 0
		return

	#print(legs, py.cmp(legs, func (x,i): return x.get_state() + " "))

	if all_group_has_state(legs, "wait"): #OR READY
		gait_index_stepping += 1

	#
	gait_group_ready = all_group_has_state(legs, "ready")

func get_legs_in_gait_group():
	if legs_by_gait.keys().find(gait_index_stepping) == -1:
		gait_index_stepping = 0
		return null

	return legs_by_gait[gait_index_stepping]

func all_group_has_state(legs, state, invert = false):
	var num_not_in_group = 0
	for l in legs:
		if l.is_state(state) == invert:
			num_not_in_group += 1

	return num_not_in_group == 0

##Checks that ALL legs in the array provided DO have ONE of the states provided (TODO? OR DON'T have ANY).
func all_group_has_states(legs, states):
	var num_not_in_group = 0
	for l in legs:
		if l.has_state(states) == false:
			return false
		#for state in states:
		#	if l.is_state(state) == false:
		#		return false

	return true

func _get_supporting_legs():
	var legs = []
	for l in all_legs:
		if l.end_bone_collided():
			legs.append(l)
	return legs

func set_body_from_normals(move_target):
	var total_normal = Vector2.ZERO
	var total_position = Vector2.ZERO
	var num_colliding : float = 0.0

	for l in _get_supporting_legs():
		num_colliding += 1.0
		total_normal += l.get_end_collision_normal()
		total_position += l.get_end_bone_position()


	var avg_floor_normal = total_normal / num_colliding



	var avg_pos = total_position / num_colliding

	var normal_angle = math.bearing_from_points(Vector2.ZERO, avg_floor_normal)


	if num_colliding > 0 and typeof(normal_angle) == TYPE_FLOAT:

		var r = Rotation_360.new(main_body.bone_chain[0].get_bone_rotation())


		var a = rad_to_deg((move_target).angle())
		main_body.set_rotation_on_bone(0, r.lerp_to(a - 90.0, 0.1))#normal_angle, body_adjust_interpolation))


		var current_body_pos = self.global_position

		var diff = avg_pos - current_body_pos

		var triangle_hypotenuse = math.distance_from_points(Vector2.ZERO, diff)

		var hypotenuse_angle = math.bearing_from_points(Vector2.ZERO, diff)

		var triangle_angle = (normal_angle - 180) - hypotenuse_angle

		var triangle_opposite = math.trig_sin(triangle_angle, null, triangle_hypotenuse)

		var point_for_perpendicular = math.xy_from_bearing(fposmod(normal_angle - 90.0, 360.0), triangle_opposite, false) + avg_pos

		var ideal_body_pos = math.xy_from_bearing(normal_angle, vertical_offset, false) + point_for_perpendicular#avg_pos - math.xy_from_bearing(angle, vertical_offset)


		#var diff = ideal_body_pos - current_body_pos

		#var x = abs(diff.x / diff.y)#max(diff.y, 0.001))
		#var y = abs(diff.y / diff.x)#max(diff.x, 0.001))

		#var total = x + y

		#x = remap(x, 0.0, total, 0.0, 1.0)
		#y = remap(y, 0.0, total, 0.0, 1.0)

		global_position.x = lerp(global_position.x, global_position.x + ideal_body_pos.x, 0)#body_adjust_interpolation)  #x / 10.0)
		global_position.y = lerp(global_position.y, global_position.y + ideal_body_pos.y, 0)#body_adjust_interpolation)  #y / 10.0)


func add_limb(leg: LimbObject):
	limbs.append(leg)
	all_legs.append(leg)

	if leg is LegIKLimbObject:
		var i = leg.gait_index
		var d = legs_by_gait
		if d.keys().find(i) == -1:
			d[i] = [leg]
		else:
			d[i].append(leg)

##Limbs must be initialised
func attach(owner_limb: LimbObject, child_limb: LimbObject, bone_index: int = -1, keep_relative_pos: bool = false, lock_rotation = false):
	var b = owner_limb.bone_chain[bone_index]

	var r = RemoteTransform2D.new()

	var old_pos = child_limb.global_position

	r.update_scale = false
	r.update_rotation = lock_rotation

	r.remote_path = child_limb.get_path()

	b.add_child(r)

	r.global_position = old_pos
	if keep_relative_pos == false:
		r.global_position = b.get_end_position()

	add_limb(child_limb)

func get_bone_sides(bone: BoneObject):
	var right = point_along_bone(bone, 0.0, 0.5)
	var left = point_along_bone(bone, 1.0, 0.5)
	return [left, right]

func point_along_bone(bone: BoneObject, along_x: float, along_y: float):
	var origin = bone.get_start_position()

	var y = origin.y - (bone.length * (1.0 - along_y))
	var x = origin.x + (bone.width * (along_x - 0.5))

	var point = Vector2(x, y)

	return point

##Attaches uninitialised legs to an uninitialised body
func setup_legs(body_limb: LimbObject, leg: LegIKLimbObject, legs_per_side: int, ideal_target_functions = null, attach_points = null):
	if attach_points == null:
		attach_points = get_bone_sides(body_limb.bone_chain[-1])

	#print("settup limbs")

	for p in range(2):
		#leg.global_position = pos
		var pos = attach_points[p]
		for i in range(legs_per_side):
			#print(leg.is_setup)


			var new_leg = leg.duplicate_limb()
			new_leg.gait_index = i % 2
			new_leg.invert_bone_constraints = (p == 0)

			#print(new_leg.get_children())

			add_child(new_leg)
			new_leg.setup_nodes()

			new_leg.global_position = pos

			if (ideal_target_functions == null) == false:
				new_leg.get_target_function = ideal_target_functions[p % 2]

			limbs.append(new_leg)

			#print(leg, new_leg)
			#print(leg.get_children(), new_leg.get_children())
			#print(leg.get_children()[-1].bone_resource.bone_length, new_leg.get_children()[-1].bone_resource.bone_length)

			#print(new_leg.get_children())
			#print(new_leg.bone_chain)
			#print("next")

			self.attach(body_limb, new_leg, -1, true, false)

	#print(py.cmp(get_children(), func (x, i): if x is LimbObject: return x.bone_chain else: return null), func (x, i): return x is LimbObject)


	#print(get_children())

	#leg.setup_nodes()
	remove_child(leg)

##Attaches uninitialised legs to an uninitialised body
func attach_legs_specific(body_limb: LimbObject, leg: LegIKLimbObject, duplicate_per_pos : int, ideal_target_functions, bone_alongs, gait_indexes, inverted_bones):

	#Position of points to attach along bone from float
	var attach_points = py.cmp(bone_alongs, func (x,i): return point_along_bone(body_limb.bone_chain[-1], x.x, x.y))

	#print("settup limbs")

	var index = 0
	for j in range(len(attach_points)):
		#leg.global_position = pos
		var pos = attach_points[j]

		for i in range(duplicate_per_pos):
			#print(leg.is_setup)


			var new_leg = leg.duplicate_limb()
			new_leg.gait_index = gait_indexes[index] #i % 2

			new_leg.invert_bone_constraints = inverted_bones[index]#(p == 0)

			#print(new_leg.get_children())

			add_child(new_leg)
			new_leg.setup_nodes()

			new_leg.global_position = pos

			#new_leg.get_target_function = ideal_target_functions[index]

			new_leg.set_step_target_cast(ideal_target_functions[index])

			limbs.append(new_leg)

			#print(leg, new_leg)
			#print(leg.get_children(), new_leg.get_children())
			#print(leg.get_children()[-1].bone_resource.bone_length, new_leg.get_children()[-1].bone_resource.bone_length)

			#print(new_leg.get_children())
			#print(new_leg.bone_chain)
			#print("next")

			self.attach(body_limb, new_leg, -1, true, false)

			index += 1

	#print(py.cmp(get_children(), func (x, i): if x is LimbObject: return x.bone_chain else: return null), func (x, i): return x is LimbObject)


	#print(get_children())

	#leg.setup_nodes()
	remove_child(leg)

func get_body_rotation():
	return main_body.bone_chain[0].get_bone_rotation()
