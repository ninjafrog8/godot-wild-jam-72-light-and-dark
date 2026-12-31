extends LimbObject
class_name AbstractIKLimbObject

var math = MathSuperclass.new()

@export var invert_bone_constraints : bool = false

var debugs = []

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

	#var rotations = simple_fabrik(get_global_mouse_position(), 2, 30, 2, false)

	#for i in range(len(bone_chain)):
	#	var b = bone_chain[i]

	#	b.rotate_to_and_collide(rotations[i], null, 20, 3)
	#	b.align_next_bone()

func store(p, t, debug=debugs):
	debugs = []
	#get_parent().store(py.cmp(p, func (x,i): return x.position), t, debug)

func d(nums, note):
	var v = [nums, note]
	debugs.append(v)

func move_and_rotate(bone, r):
	pass

func simple_fabrik2(target: Vector2, accept_distance = 2, max_attempts = 30):

	var points = get_start_points()
	points.append(FABRIK_Point.new())

	var rotations = py.cmp(fabrik2(points, target, accept_distance, max_attempts), func (x,i): return x.bearing.value)

	for i in len(bone_chain):
		var b = bone_chain[i]
		var r = rotations[i]
		b.set_bone_rotation(r)
		b.align_next_bone()

func get_start_points():
	var f = func(x, i):
		var pos = x.get_start_position()
		var r = Rotation_360.new(x.get_bone_rotation())

		var lo = x.constraint_lower
		var up = x.constraint_upper

		var l = x.length

		var p = FABRIK_Point.new(pos, r, lo, up, l)
		return p

	return py.cmp(bone_chain, f)

func fabrik2(current_points, target: Vector2, accept_distance, max_attempts):
	var root_point = current_points[0]

	var total_bone_length = py.sum(py.cmp(current_points, func (x,i): return x.bone_length))

	var max_length = math.distance_from_points(root_point.position, target)

	if total_bone_length < max_length:
		target = _new_point(root_point.position, target, total_bone_length, false)

	#get_parent().set_label("starting points")
	#get_parent().set_sprites(current_points)

	store(current_points, "starting points")

	var attempts = 0
	while math.points_close(current_points[-1].position, target, accept_distance) == false and attempts < max_attempts:
		current_points = _fabrik_cycle2(root_point.position, target, current_points)

		#get_parent().set_label("cycle " + str(attempts))

		store(current_points, "cycle " + str(attempts))

		attempts += 1

	#print(attempts)

	return current_points

func _fabrik_cycle2(root: Vector2, target: Vector2, points):

	var new_points = points

	new_points = _fabrik_backwards_pass2(root, target, new_points)

	new_points = _fabrik_forward_pass2(root, target, new_points)

	return new_points

func _fabrik_forward_pass2(root: Vector2, target: Vector2, points):
	#get_parent().set_label("forwards")

	#print(py.cmp(points, func (x,i): return x.position))

	points[0].position = root

	var last_bearing = null
	var last = null

	#print(len(points))

	store(points, "forwards")

	for i in range(len(py.cmp(points)) - 1):

		var fixed = points[i]
		var unfixed = points[i + 1]

		fabrik_adjust_point(fixed, unfixed, last_bearing, false, last)

		#get_parent().set_sprites(points)

		store(points, "forwards " + str(i))

		last_bearing = fixed.bearing.value

		last = unfixed


	#print(py.cmp(points, func (x,i): return x.position))

	return points

func _fabrik_backwards_pass2(root: Vector2, target: Vector2, points):

	#get_parent().set_label("backwards")

	points[-1].position = target

	var last_bearing = null

	store(points, "backwards")

	#print(py.cmp(points, func (x,i): return x.position))

	for i in range(len(py.cmp(points)) - 1, 1, -1):
		var fixed = points[i]
		var unfixed = points[i - 1]

		fabrik_adjust_point(fixed, unfixed, last_bearing, true)

		#get_parent().set_sprites(points)
		store(points, "backwards " + str(i))

		last_bearing = fixed.bearing.value
	#fabrik_point_bearing(points[1], points[0])

	#print(py.cmp(points, func (x,i): return x.position))

	return points


func fabrik_adjust_point(fixed_point: FABRIK_Point, unfixed_point: FABRIK_Point, last_point_bearing = null, backwards : bool = false, last_point = null):


	#d(length, "length")

	var bearing = fabrik_point_bearing(fixed_point, unfixed_point, last_point_bearing, backwards, last_point)

	#var bearing = bearings[0

	fabrik_adjust_point_bearing(fixed_point, unfixed_point, bearing, backwards)

func fabrik_adjust_point_bearing(fixed_point, unfixed_point, bearing, backwards):
	var length = fixed_point.bone_length
	if backwards:
		length = unfixed_point.bone_length

	var new_pos = math.xy_from_bearing(bearing, length, false) + fixed_point.position

	#d(fixed_point.position, "fixed pos")
	#d(unfixed_point.position, "unfixed pos")

	#d(new_pos, "final pos")
	unfixed_point.position = new_pos

func fabrik_point_bearing(fixed_point: FABRIK_Point, unfixed_point: FABRIK_Point, last_point_bearing = null, backwards : bool = false, last_point = null):
	var bearing = Rotation_360.new(math.bearing_from_points(fixed_point.position, unfixed_point.position))
	#d(bearing, "bearing")
	var diff = null

	#print(bearing.value, "  ", last_point_bearing)
	if last_point_bearing != null:


		var lower = fixed_point.get_constraint(false, invert_bone_constraints)
		var upper = fixed_point.get_constraint(true, invert_bone_constraints)



		if backwards == false:
			bearing.increment(- last_point_bearing)

			#var local_angle = bearing.value

			#var constrainted = clamp(local_angle, lower, upper)

			var old = bearing.value

			bearing.constraint(lower, upper)

			diff = bearing.value - old
			#print(diff)

			if (diff > 1 or diff < -1) and last_point != null:
				var idk = Rotation_360.new(last_point.bearing.value + diff)

				fabrik_adjust_point_bearing(last_point, fixed_point, idk.value, backwards)
				last_point_bearing = last_point.bearing.value

				return fabrik_point_bearing(fixed_point, unfixed_point, last_point_bearing, backwards, last_point)


			#fixed_point.bearing.increment(diff)

			#bearing.value = constrainted

			bearing.increment(last_point_bearing)

		else:
			pass
		if false:

			lower = unfixed_point.get_constraint(false, invert_bone_constraints)
			upper = unfixed_point.get_constraint(true, invert_bone_constraints)

			var local = Rotation_360.new(last_point_bearing)
			local.increment(-bearing.value)
			#var local_angle = local.value

			#var constrainted = clamp(local_angle, lower, upper)

			local.constraint(lower, upper)
			var constrainted = local.value


			var final = Rotation_360.new(last_point_bearing)
			final.increment(-constrainted)

			bearing.value = final.value


	fixed_point.bearing.value = bearing.value
	#print(bearing.value)



	return bearing.value

func time(t):
	set_process(false)
	get_tree().create_timer(t).timeout
	set_process(true)

##return codes: 0 = nothing, 1 = point positions as V2 Array, 2 = point rotation as FLOAT Array, 3 = (TODO) position / rotation as V3 Array
func simple_fabrik(target, accept_distance = 2, max_attempts = 30, return_code = 0, set_automatically = true):


	var points = get_points(true)

	points = fabrik(points, bone_lengths, target, accept_distance, max_attempts)


	var return_rotations = []
	var return_positions = []
	#SET ROTATION FOR ALL THE BONES
	for i in range(len(points)):
		var v2 = _to_v2(points[i])

		return_positions.append(v2)

		var a = points[i].z
		if i < len(points) - 1:
			var next = _to_v2(points[i + 1])

			var current_rotation = math.bearing_from_triangle(a, next - v2)
			return_rotations.append(current_rotation)
			if set_automatically:
				set_rotation_on_bone(i, current_rotation)
				bone_chain[i].align_next_bone()

	if return_code == 1:
		return return_positions
	if return_code == 2:
		return return_rotations
	if return_code == 3:
		pass

func _solve2Bone(currentV2, targetV2, lengths, inverted = false, _angleLower=0, _angleUpper=360, distanceLower=0, distanceUpper=lengths[0] + lengths[1]):

	var localTarget = (targetV2 - currentV2)
	var height = (localTarget.y)
	var length = (localTarget.x)

	var distance = math.find_pyth_hyp(length, height)
	distance = clamp( distance, distanceLower, distanceUpper)

	var x = math.trig_sin(null, distance/2, lengths[1])
	var y = (90 - x)

	var jointCW = (180 - (math.trig_sin(null, distance/2, lengths[0]) + x))

	var idk = 0
	if height > 0:
		idk = 180

	var startBearingCW = (idk - (y + math.trig_tan(null, length, height)))

	if inverted == true:
		jointCW = (360 - jointCW)
		startBearingCW += y*2

	return [startBearingCW, jointCW]

func fabrik(current_pointsV3, lengths, target, accept_distance, max_attempts, root = current_pointsV3[0]):

	var total_length = py.sum(lengths)
	var v2_root = _to_v2(root)
	var diff = v2_root - target
	if math.find_pyth_hyp(diff.x, diff.y) > total_length:
		target = _new_point(v2_root, target, total_length + accept_distance, false)
	var V3target = _to_v3(target)

	var points = current_pointsV3

	var attempts = 0
	while math.distance_from_points(points[-1], V3target) >= accept_distance and attempts < max_attempts:
		points = _fabrik_cycle(points[0], V3target, points, lengths)
		attempts += 1

	return points

func _fabrik_cycle(root, target, points, lengths):
	var new_points = points

	for j in range(2):
		var forward = [false, true][j]
		var rang = range(-1, -len(points) -1, -1)
		var setP = target
		if forward:
			rang = range(0, len(points), 1)
			setP = root

		new_points = _fabrik_pass(rang, setP, new_points, lengths)
	return new_points

func _fabrik_pass(iteration, set_point, old_points, lengths):
	#iteration.remove_at(0)
	var points = old_points
	points[iteration[0]] = set_point

	var last_point = set_point

	for i in range(len(iteration) - 1):

		var current_point = points[iteration[i + 1]]
		var length = lengths[iteration[i]]


		var calc = _new_point(last_point, current_point, length, true)

		last_point = calc[0]
		points[iteration[i]].z = calc[1]

		points[iteration[i + 1]] = last_point
	return points

func _new_point(fixed, unfixed, length, return_angle=true, previous_angle=0.0, lower=0.0, upper=360.0):
	var diff = fixed - unfixed
	#var currentLength = math.find_pyth_hyp(diff.x, diff.y)


	#unnecscary?? angle only for last cycle??? TODO
	var angle = abs(math.trig_tan(null, (diff.y), (diff.x)))

	var local_angle = angle - previous_angle
	var constrainted = clamp(local_angle, lower, upper)
	angle = constrainted + previous_angle

	var x = math.trig_cos(angle, null, length)
	var y = math.trig_sin(angle, null, length)

	#print(fixed, "  ", unfixed, "  ", length, "\n", angle, "  ", fixed.x - x, "  ", fixed.y - y)
	var new = Vector3(fixed.x + (x * sign(-diff.x)) , fixed.y + (y * sign(-diff.y)), 0)
	if return_angle:
		return [new, angle]
	return _to_v2(new)

func _return_limb_type():
	return AbstractIKLimbObject.new()
