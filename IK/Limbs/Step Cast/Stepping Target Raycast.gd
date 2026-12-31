extends Node2D
class_name SteppingTargetRaycast

var math = MathSuperclass.new()

##Enable debug icons for best_of
@export_group("Debug")
@export var debug_enable := false

@export_group("Resource")
@export var src : SteppingTargetRaycastResource

@export_group("Ray")
#TODO choice for body?
##Rotation offset (from 'move target bearing') for the rays. Useful for eg rotating the cast for certain directions
@export var local_rotation_offset := 0.0
@export var inverted := false

@onready var cast_parent = Node2D.new()
@onready var primary_ray = RayCast2D.new()

var check_ray = null

var cast_icon = null
var final_icon = null
var leg_pos_icon = null
var ideal_pos_icon = null
var body_pos_icon = null

var last_angle = 0.0#Vector2(0, 200)

var body_object = null
@export var attempts = 2
var leg_limb = null

func _ready():
	if src.check_from_leg:
		check_ray = RayCast2D.new()
		check_ray.collision_mask = src.collide_with
		self.add_child(check_ray)

	if debug_enable:
		cast_icon = debug_icon.new("cast")
		final_icon = debug_icon.new("final cast")
		leg_pos_icon = debug_icon.new("leg")
		ideal_pos_icon = debug_icon.new("ideal")
		body_pos_icon = debug_icon.new("body")

		for c in [cast_icon, final_icon, leg_pos_icon, ideal_pos_icon, body_pos_icon]:
			add_child(c)

	primary_ray.collision_mask = src.collide_with

	self.add_child(cast_parent)
	cast_parent.add_child(primary_ray)

	var primary_target = Vector2(0, -src.primary_ray_distance)
	primary_ray.target_position = primary_target


func get_ray_end(ray: RayCast2D, length):

	if ray.is_colliding():
		return ray.get_collision_point()
	return _ray_target_pos(ray, length)

func _ray_target_pos(ray: RayCast2D, length):
	var ray_angle = fposmod(ray.global_rotation_degrees, 360.0)

	return ray.global_position + math.xy_from_bearing(ray_angle, length)#, math.distance_from_points(Vector2.ZERO, ray.target_position), false)

func _random_angle(lower, upper, offset):
	var rng = RandomNumberGenerator.new()
	return rng.randf_range(lower, upper) + offset

func _configure_cast_rays(angle_ray_from):
	_set_angles(angle_ray_from)

	primary_ray.force_raycast_update()

func _set_angles(angle_ray_from):
	cast_parent.rotation_degrees = angle_ray_from + (local_rotation_offset * [1, -1][int(inverted)])

	primary_ray.rotation_degrees = _random_angle(src.primary_scatter_lower_range, src.primary_scatter_upper_range, src.primary_scatter_range_offset)

func _fire(angle_ideal_target_from, angle_ray_from, leg_target_pos = null, check = src.check_from_leg):

	_configure_cast_rays(angle_ray_from)

	#TODO save so not recalculated in best of
	var ideal_pos = global_position + math.xy_from_bearing(fposmod(src.ideal_step_pos_local_bearing + angle_ideal_target_from, 360.0), src.ideal_step_pos_length)

	if debug_enable:
		ideal_pos_icon.global_position = ideal_pos

	var end_ray_point := Vector2.ZERO
	if primary_ray.is_colliding():
		end_ray_point = primary_ray.get_collision_point()
	else:
		#No point found so cost is infinite
		end_ray_point = _ray_target_pos(primary_ray, src.primary_ray_distance)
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
			end_ray_point = get_ray_end(check_ray, src.primary_ray_distance)
			#No point found so cost is infinite
			#return [end_ray_point, INF]

	return [end_ray_point, math.distance_from_points(end_ray_point, ideal_pos)]

func fire(angle_ideal_target_from, angle_ray_from, leg_target_pos = null, check = src.check_from_leg):
	var val = _fire(angle_ideal_target_from, angle_ray_from, leg_target_pos, check)

	if debug_enable:
		final_icon.global_position = val[0]
		body_pos_icon.global_position = global_position
		body_pos_icon.global_rotation_degrees = angle_ideal_target_from

	return val

func best_of(angle_ideal_target_from, angle_ray_from, count: int = 5, leg_target_pos = null):

	#TODO reliable fallback pos (ideal pos?)
	var best_cast = [global_position + Vector2(0, -80.0), INF]
	var index = 0.0

	var new_cast = []
	while index < count:
		new_cast = fire(angle_ideal_target_from, angle_ray_from, leg_target_pos)
		if is_inf(new_cast[1]) == false:
			index += 1

			if new_cast[1] < best_cast[1]:
				best_cast = new_cast
		else:
			index += 0.25

	if debug_enable:
		final_icon.global_position = best_cast[0]

	return best_cast[0]

func current_step_target():
	var sp = primary_ray.global_position
	cast_parent.rotation_degrees = last_angle + body_object.main_body.bone_chain[-1].get_bone_rotation() #math.bearing_from_points(sp, last_target)

	primary_ray.force_raycast_update()
	if primary_ray.is_colliding():
		return primary_ray.get_collision_point()

	return leg_limb.get_new_step_target()

#TODO
func configure_step_cast(body_obj, leg_limb_obj = null):
	body_object = body_obj
	leg_limb = leg_limb_obj

func new_step_target(angle_ideal_target_from, adjusted_move_target, leg_pos):

	var out = best_of(angle_ideal_target_from, adjusted_move_target, attempts, leg_pos)

	last_angle = math.bearing_from_points(primary_ray.global_position, out) - body_object.main_body.bone_chain[-1].get_bone_rotation()
	cast_parent.rotation_degrees = last_angle + body_object.main_body.bone_chain[-1].get_bone_rotation()

	return out
