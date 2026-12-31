extends RefCounted
class_name Rotation_360

var value : float

func _init(val := 0.0):
	set_value(val)

func set_value(val := 0.0):
	value = val
	format_self()

func increment(change : float):
	value = value + change
	format_self()
	return value

func format_value(val):
	return fposmod(val, 360.0)

func format_self():
	value = format_value(value)

func change_towards(target ):#, direction=null):
	var target_rotation_360 = format_value(target)

	var current_rotation_360 = value

	var clockwise_size = format_value(target_rotation_360 - current_rotation_360)#fposmod((target_rotation_360 - current_rotation_360), 360.0)
	var anticlockwise_size = format_value(current_rotation_360 - target_rotation_360) #fposmod((current_rotation_360 - target_rotation_360), 360.0)

	var direction = [1, -1][int(clockwise_size > anticlockwise_size)]
	var change_degrees = [clockwise_size, anticlockwise_size][int(direction == -1)]

	if direction == -1:
		change_degrees = -anticlockwise_size

	return change_degrees

func closest_from_cycle(inc : float, exclude=[0, 180.0]):
	var remainder = fposmod(value, inc)
	var minus_remainder = value - remainder

	var choices = [0, inc]

	var new_val = minus_remainder + _closest_to_linear(remainder, choices)

	#if new_val == exclude[0]:
	#	return minus_remainder + inc

	#if new_val == exclude[1]:
	#	return 0

	value = new_val
	return new_val

func _closest_to_linear(val, choices):
	var smallest = INF
	var smallest_index = -1

	var i = 0
	for c in choices:
		var diff = abs(val - c)
		#differences.append()
		if diff < smallest:
			smallest = diff
			smallest_index = i

		i += 1

	return choices[smallest_index]

func lerp_to(new_value : float, interpolation : float):
	var change = change_towards(new_value)

	return format_value(lerp(value, value + change, interpolation))


func constraint(start: float, end: float):
	if value >= start and value <= end:
		return

	#could be optimised, by specifing change_towards direction
	var to_start = change_towards(start)
	var to_end = change_towards(end)

	var change = [to_start, to_end][int(abs(to_end) < abs(to_start))]

	value += change
