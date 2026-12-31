extends AbstractIKLimbObject
class_name LegIKLimbObject

var step_function = null
var leg_state = 4

var fixed_ik_target = null

const states = {"force_step": 0, "wait": 1, "ready": 2, "stepping": 3, "undefined": 4}

@export var distance_from_target_before_stepping : float

@export var gait_index : int = 0

var last_fabrik = [Vector2.ZERO, Vector2.ZERO]

@export var height : float = 10.0
@export var interpolation : float = 0.25
@export var accept_distance : float = 7.5

#@onready var debug = debug_icon.new("Leg target", Color.ORANGE)
#@onready var debug2 = debug_icon.new("IK target", Color.ORANGE)

@export var debug_enable : bool

var step_target_raycast = null
var raycast_angle = 180

func _ready():
	super()

	#get_parent().get_parent().add_child(debug)
	#get_parent().get_parent().add_child(debug2)

	#debug.visible = false
	#debug.visible = true

func set_step_target_cast(node):
	step_target_raycast = node
	#add_child(node)

	#get_target_function =
	#node.configure_step_cast(get_parent(), self)

func setup_nodes():
	super()

	fixed_ik_target = get_end_bone_position()

func calculate_support():
	if end_bone_collided() == false:
		return 0.0

	var start = self.global_position
	var end = self.get_end_bone_position()

	var length = math.distance_from_points(start, end)

	return remap(length, 0.0, py.sum(bone_lengths), 0.0, 1.0)

func is_gait_index_stepping():
	return parent_same_gait_index() and get_parent().gait_group_ready

func parent_same_gait_index():
	return get_parent().gait_index_stepping == gait_index

func _process(delta):
	super(delta)

func _integrate_forces(state):
	super(state)

	if is_setup == false:
		return

	#if debug_enable:
	#	debug.visible = parent_same_gait_index()
	#	debug2.visible = parent_same_gait_index()

	if is_state("wait"):
		var c = fixed_ik_target
		var d = distance_from_target_before_stepping
		if not math.points_close(c, get_target_global(), d):
			set_state("ready")

	if is_state("ready"):
		if is_gait_index_stepping():
			set_state("stepping")
			var new_target = get_new_step_target()

			step(new_target, height, interpolation, accept_distance)

	if is_state("force_step"):
		pass

	if is_state("stepping"):
		var output = step_function.call(get_target_global())
		if output == 0:
			set_state("wait")

	if (self.global_position == last_fabrik[0] and get_end_bone_position() == last_fabrik[1]) == false:
		simple_fabrik2(fixed_ik_target)

	last_fabrik = [self.global_position, fixed_ik_target]

func get_target_global():
	var deg = get_parent().get_body_rotation()
	step_target_raycast.global_rotation_degrees = deg

	step_target_raycast.force_raycast_update()

	var end = global_position + step_target_raycast.target_position.rotated(deg_to_rad(deg))

	if step_target_raycast.is_colliding():
		end = step_target_raycast.get_collision_point()

	const min_distance = 50.0
	var local = end - global_position
	var l1 = local.length()
	if l1 < min_distance:
		local = local.normalized() * min_distance

	end = local + global_position

	return end

	#return step_target_raycast.current_step_target()

func get_new_step_target():
	return get_target_global()

	var body_object = get_parent()

	var body_limb = body_object.main_body
	var angle_ideal_target_from = body_limb.bone_chain[-1].get_bone_rotation()

	var move_target = math.bearing_from_points(body_object.global_position, body_object.move_to)

	var adjusted_move_target = move_target

	var usual_body_diff = 90.0
	#var usual_body_diff = 0.0

	if body_object.relative_inverted:
		usual_body_diff = -90.0

	var distance_to_move_target = math.distance_from_points(body_object.global_position, body_object.move_to)

	#https://www.desmos.com/calculator/fo9zadjbfs
	const expo = 0.5
	const dd = 200.0
	const o = 50.0
	var val = distance_to_move_target
	var calculated = clamp(1.0 - (pow(max(val - o, 0.0), expo) / pow(dd - o, expo)), 0.0, 1.0)
	calculated = 1

	adjusted_move_target = Rotation_360.new(adjusted_move_target + (Rotation_360.new(adjusted_move_target).change_towards(angle_ideal_target_from + usual_body_diff) * calculated)).value

	if body_object.relative_inverted:
		adjusted_move_target = Rotation_360.new(adjusted_move_target).increment(180.0)

	#var leg_pos = Vector2.ZERO
	#if leg_limb != null and leg_limb.fixed_ik_target != null:
	#	leg_pos = leg_limb.fixed_ik_target

	return step_target_raycast.new_step_target(angle_ideal_target_from, adjusted_move_target + (raycast_angle - 90), null)

func set_state(string):
	leg_state = states[string]

func is_state(string):
	return leg_state == states[string]

func has_state(array_strings):
	for string in array_strings:
		if is_state(string):
			return true
	return false

func get_state():
	return states.keys()[leg_state]

func is_ready():
	return is_state("ready") or is_state("force_step")

#TODO work with deltaTime
#TODO peak height point is V2 rather than parallel distance
#TODO forwards / backwards
#TODO end when foot parallel is 0 instead of radial distance check to prevent sliding

func step(initial_target: Vector2, height: float = 0.0, interpolation: float = 0.2, accepted_distance: float = 1.0, start: Vector2 = get_end_bone_position()):

	#initialising

	#data that changes
	var step_data = StepObject.new()

	#constant
	step_data.START = start
	step_data.recalculate(initial_target)

	step_function = func(current_target : Vector2 = initial_target):
		#Called each frame

		step_data.recalculate(current_target)

		var hyp_length = step_data.hyp_length
		var bearing = step_data.bearing

		step_data.along_path = lerp(step_data.along_path, hyp_length, interpolation) #modify to use delta

		var new_pos_along = math.xy_from_bearing(bearing, step_data.along_path, false) + start

		var parabola_height = sin(deg_to_rad(remap(step_data.along_path, 0.0, hyp_length, 0.0, 180.0))) * height

		var get_parabola_pos = func (height):


			var angle = bearing - 90.0
			if get_parent() is AbstractBodyObject and get_parent().relative_inverted:
				angle = bearing + 90.0

			var offset = math.xy_from_bearing(fposmod(angle, 360.0), height, false)

			var parabola_position = offset + new_pos_along
			return parabola_position

		fixed_ik_target = get_parabola_pos.call(parabola_height)

		var r = 2

		if math.points_close(fixed_ik_target, current_target, accepted_distance) and math.values_close(parabola_height, 0.0, 10.0) :
			parabola_height = parabola_height / 5.0
			#TODO use lerp??

			fixed_ik_target = get_parabola_pos.call(parabola_height)#parabola_height / 5.0)
			r = 1
		if math.points_close(fixed_ik_target, current_target, accepted_distance) and math.values_close(parabola_height, 0.0, 1.0) :
			r = 0

		#debug.global_position = current_target
		#debug2.global_position = fixed_ik_target

		return r

func _return_limb_type():
	return LegIKLimbObject.new()
