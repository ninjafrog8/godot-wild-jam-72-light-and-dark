extends RefCounted
class_name StepObject

var math = MathSuperclass.new()
var py = PythonSuperclass.new()

var along_path = 0.0
var hyp_length : float
var bearing : float

var START : Vector2

var last_target : Vector2


func recalculate(new: Vector2):

	if new == last_target:
		return 0
	last_target = new
	hyp_length = math.distance_from_points(START, new)
	bearing = math.bearing_from_points(START, new)
	return 1
