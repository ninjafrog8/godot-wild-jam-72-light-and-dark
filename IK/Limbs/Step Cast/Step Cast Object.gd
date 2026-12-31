extends Node2D
class_name StepCastObject

var math = MathSuperclass.new()

#TODO
@export_group("Not implemented")
@export var max_total_distance = 400.0

@export_group("Debug")

##Enable debug icons for best_of
@export var debug_enable := false

@export_group("Primary ray")

@export var primary_ray_distance := 50.0

@export var primary_scatter_lower_range := 0.0
@export var primary_scatter_upper_range := 10.0
@export var primary_scatter_range_offset := -5.0

@export_group("Secondary ray")
@export var secondary_ray_distance := 10.0

@export var secondary_scatter_lower_range := 90.0
@export var secondary_scatter_upper_range := 270.0
@export var secondary_scatter_range_offset := 0.0

@export_group("Main")

##Creates another ray, (origin between leg target and the body), to check for any boxes in the way
@export var check_from_leg := true

#TODO choice for body?
##Rotation offset (from 'move target bearing') for the rays. Useful for eg rotating the cast for certain directions
@export var local_rotation_offset := 0.0

##Ideal limb target pos (relative to the body position & bearing)
#@export var ideal_step_pos := Vector2.ZERO

#@onready var ideal_step_pos_length = math.distance_from_points(Vector2.ZERO, ideal_step_pos)
#@onready var ideal_step_pos_local_bearing = math.bearing_from_points(Vector2.ZERO, ideal_step_pos)
@export var ideal_step_pos_length : float = 100.0
@export var ideal_step_pos_local_bearing : float = 180.0

@export_flags_2d_physics var collide_with = 2


@onready var cast_parent = Node2D.new()
@onready var primary_ray = RayCast2D.new()
@onready var secondary_ray = RayCast2D.new()

var check_ray = null

var cast_icon = null
var final_icon = null
var leg_pos_icon = null
var ideal_pos_icon = null
var body_pos_icon = null

var last_target = null

func _ready():
	if check_from_leg:
		check_ray = RayCast2D.new()
		check_ray.collision_mask = collide_with
		self.add_child(check_ray)

	if debug_enable:
		cast_icon = debug_icon.new("cast")
		final_icon = debug_icon.new("final cast")
		leg_pos_icon = debug_icon.new("leg")
		ideal_pos_icon = debug_icon.new("ideal")
		body_pos_icon = debug_icon.new("body")

		for c in [cast_icon, final_icon, leg_pos_icon, ideal_pos_icon, body_pos_icon]:
			add_child(c)

	primary_ray.collision_mask = collide_with
	secondary_ray.collision_mask = collide_with

	self.add_child(cast_parent)
	cast_parent.add_child(primary_ray)
	primary_ray.add_child(secondary_ray)

	var primary_target = Vector2(0, -primary_ray_distance)
	primary_ray.target_position = primary_target

	secondary_ray.position = primary_target
	secondary_ray.target_position = Vector2(0, -secondary_ray_distance)

func get_ray_end(ray: RayCast2D, length):

	if ray.is_colliding():
		return ray.get_collision_point()
	return _ray_target_pos(ray, length)

func _ray_target_pos(ray: RayCast2D, length):
	var ray_angle = fposmod(ray.global_rotation_degrees, 360.0)

	#print(ray_angle)

	return ray.global_position + math.xy_from_bearing(ray_angle, length)#, math.distance_from_points(Vector2.ZERO, ray.target_position), false)

func _random_angle(lower, upper, offset):
	var rng = RandomNumberGenerator.new()
	return rng.randf_range(lower, upper) + offset

func _configure_cast_rays(move_target_bearing):
	_set_angles(move_target_bearing)

	primary_ray.force_raycast_update()
	secondary_ray.force_raycast_update()

func _set_angles(move_target_bearing):
	cast_parent.rotation_degrees = local_rotation_offset + move_target_bearing

	primary_ray.rotation_degrees = _random_angle(primary_scatter_lower_range, primary_scatter_upper_range, primary_scatter_range_offset)
	secondary_ray.rotation_degrees = _random_angle(secondary_scatter_lower_range, secondary_scatter_upper_range, secondary_scatter_range_offset)

func _fire(body_bearing, move_target_bearing, leg_target_pos = null, check = check_from_leg):

	_configure_cast_rays(move_target_bearing)

	#TODO save so not recalculated in best of
	var ideal_pos = global_position + math.xy_from_bearing(fposmod(ideal_step_pos_local_bearing + body_bearing, 360.0), ideal_step_pos_length)

	if debug_enable:
		ideal_pos_icon.global_position = ideal_pos

	var end_ray_point := Vector2.ZERO
	if primary_ray.is_colliding():
		end_ray_point = primary_ray.get_collision_point()
	else:
		if secondary_ray.is_colliding():
			end_ray_point = secondary_ray.get_collision_point()
		else:
			#No point found so cost is infinite
			end_ray_point = _ray_target_pos(secondary_ray, secondary_ray_distance)
			if check != true:
				return [end_ray_point, INF]

	if check:
		#TODO decide origin leg target
		#TODO save so not recalculated in best of
		check_ray.global_position = leg_target_pos + ((global_position - leg_target_pos) * 0.2)
		check_ray.target_position = end_ray_point - check_ray.global_position

		if debug_enable:
			leg_pos_icon.global_position = check_ray.global_position

		check_ray.force_raycast_update()

		var is_colliding = check_ray.is_colliding()
		if is_colliding:
			end_ray_point = check_ray.get_collision_point()

		if is_colliding == false:
			#No point found so cost is infinite
			return [end_ray_point, INF]

	return [end_ray_point, math.distance_from_points(end_ray_point, ideal_pos)]

func fire(body_bearing, move_target_bearing, leg_target_pos = null, check = check_from_leg):
	var val = _fire(body_bearing, move_target_bearing, leg_target_pos, check)

	if debug_enable:
		final_icon.global_position = val[0]
		body_pos_icon.global_position = global_position
		body_pos_icon.global_rotation_degrees = body_bearing

	return val

func best_of(body_bearing, move_target_bearing, count: int = 5, leg_target_pos = null):

	#TODO reliable fallback pos (ideal pos?)
	var best_cast = [global_position + Vector2(0, -80.0), INF]
	var index = 0.0

	var new_cast = []
	while index < count:
		new_cast = fire(body_bearing, move_target_bearing, leg_target_pos)
		if is_inf(new_cast[1]) == false:
			index += 1

			if new_cast[1] < best_cast[1]:
				best_cast = new_cast
		else:
			index += 0.25

	if debug_enable:
		final_icon.global_position = best_cast[0]

	return best_cast[0]

#TODO
func curry_best_of(body_object, body_limb, attempts: int = 5, leg_limb = null):

	var f = func():
		var body_bearing = body_limb.bone_chain[-1].get_bone_rotation()

		var move_target = math.bearing_from_points(body_object.global_position, body_object.move_to)

		var adjusted_move_target = move_target
		var usual_body_diff = 90.0
		if body_object.relative_inverted:
			usual_body_diff = -90.0
		var distance_to_move_target = math.distance_from_points(body_object.global_position, body_object.move_to)

		#https://www.desmos.com/calculator/fo9zadjbfs
		const expo = 0.5
		const d = 200.0
		const o = 50.0
		var val = distance_to_move_target
		var calculated = clamp(1.0 - (pow(max(val - o, 0.0), expo) / pow(d - o, expo)), 0.0, 1.0)

		adjusted_move_target = Rotation_360.new(adjusted_move_target + (Rotation_360.new(adjusted_move_target).change_towards(body_bearing + usual_body_diff) * calculated)).value

		if body_object.relative_inverted:
			adjusted_move_target = Rotation_360.new(adjusted_move_target).increment(180.0)

		var leg_pos = Vector2.ZERO
		if leg_limb != null and leg_limb.fixed_ik_target != null:
			leg_pos = leg_limb.fixed_ik_target

		return best_of(body_bearing, adjusted_move_target, attempts, leg_pos)

	return f
