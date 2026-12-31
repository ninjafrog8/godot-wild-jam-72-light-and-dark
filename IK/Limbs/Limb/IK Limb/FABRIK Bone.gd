extends RefCounted
class_name FABRIK_Point

var position : Vector2

var bearing : Rotation_360

var bone_length : float

var lower_constraint : float
var upper_constraint : float

func _init(pos=Vector2.ZERO, r=Rotation_360.new(0.0), lower = 0.0, upper = 360.0, length = -1.0):
	position = pos
	bearing = r
	bone_length = length
	lower_constraint = lower
	upper_constraint = upper

func get_constraint(get_upper, inverted=false):
	var index = int(get_upper)

	#if inverted:
	#	return [upper_constraint, lower_constraint][index]
	return [lower_constraint, upper_constraint][index] + [0.0, 180.0][int(inverted)]
