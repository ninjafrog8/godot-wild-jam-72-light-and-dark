class_name MathSuperclass

func find_pyth_side(side, hypotenuse):
	return sqrt(pow(hypotenuse, 2) - pow(side, 2))

func find_pyth_hyp(a, b):
	return sqrt(pow(a, 2) + pow(b, 2))

func _sin(val):
	return sin(val)
func _tan(val):
	return tan(val)
func _cos(val):
	return cos(val)
func _asin(val):
	return asin(val)
func _atan(val):
	return atan(val)
func _acos(val):
	return acos(val)

func trig_sin(angle, opp, hyp):
	return _trig(angle, opp, hyp, '_sin', '_asin')
func trig_cos(angle, adj, hyp):
	return _trig(angle, adj, hyp, '_cos', '_acos')
func trig_tan(angle, opp, adj):
	return _trig(angle, opp, adj, '_tan', '_atan')

func _trig(angle, upper, lower, trig_name, trig_inv):
	var value = 0
	var nullVals = 0
	if angle == null:
		value = rad_to_deg(call(trig_inv, (upper / lower)))
		nullVals += 1
	if upper == null:
		value = lower * call(trig_name, deg_to_rad(angle))
		nullVals += 1
	if lower == null:

		value = upper / call(trig_name, deg_to_rad(angle))
		#print(upper, ' ', trig_name, ' ', angle, ' ', value)
		nullVals += 1
	if nullVals != 1:
		print('No value to solve')
		assert(false)

	#print(value)
	return (value)

func distance_from_points(v1, v2):
	return v1.distance_to(v2)

	var diff = v1 - v2

	return find_pyth_hyp(diff.x, diff.y)

func bearing_from_triangle(angle: float, diff: Vector2):
	var x = sign(diff.x)
	var y = sign(diff.y)

	var add = [270, 90][int(x == 1)]
	var factor = (x * y)

	return add + (angle * factor)


##Returns angle NOB N(north/-y) O(origin) B(point)
func bearing_from_points(origin: Vector2, point: Vector2):
	return rad_to_deg(Vector2.UP.angle_to(point - origin))
	#origin.angle_to_point()

	var diff = point - origin
	if diff.x == 0.0:
		if diff.y > 0:
			return 180
		return 0


	return bearing_from_triangle(abs(trig_tan(null, diff.y, diff.x)), diff)

func xy_from_bearing(bearing, length, north_positiveY: bool = false) -> Vector2:
	return Vector2.from_angle(deg_to_rad(bearing - 90.0)) * length

	if bearing < 0:
		return xy_from_bearing(360 + bearing, length)

	var t = floori(bearing / 90)
	var angle = bearing - (90 * (t))

	var funcs = [trig_sin, trig_cos]

	var x = funcs[t % 2].call(angle, null, length) * [1, -1][int(t >= 2)]
	var y = funcs[(t + 1) % 2].call(angle, null, length) * [1, -1][int(t == 1 or t == 2)]

	if north_positiveY == false:
		y = -y
		#doesnt work !!! ???

	return Vector2(x,y)

##Checks if a number is close to another value, give or take another
func values_close(current_value: float, target_value: float, weight: float):
	return current_value > target_value - weight and current_value < target_value + weight

##Returns true if the linear distance between two points is smaller than specified value
func points_close(p1: Vector2, p2: Vector2, distance: float):
	return distance_from_points(p1, p2) < distance

##Returns Vector2 rotated by specified degrees (robust input degree)
#func rotated_offset(offset: Vector2, degrees: float):
#	var offset_distance = distance_from_points(Vector2.ZERO, offset)

#	var offset_bearing = bearing_from_points(Vector2.ZERO, offset)

#	var new_bearing = Rotation_360.new(offset_bearing).increment(degrees)

#	var rotated_offset = xy_from_bearing(new_bearing, offset_distance)
#	return rotated_offset

func normalised_vector(v2: Vector2):
	return v2.normalized()

	if v2 == Vector2.ZERO:
		return v2

	return v2 / distance_from_points(Vector2.ZERO, v2)

#Turns a value per second into framerate-dependent value per tick
func _val_tick(val, delta_time):
	return val * delta_time * 20
