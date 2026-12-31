extends Resource
class_name SteppingTargetRaycastResource

#TODO
@export_group("Not implemented")
@export var max_total_distance = 400.0

@export_group("Debug")

##Enable debug icons for best_of
@export var debug_enable := false

@export_group("Ray")

@export var primary_ray_distance := 50.0

@export var primary_scatter_lower_range := 0.0
@export var primary_scatter_upper_range := 10.0
@export var primary_scatter_range_offset := -5.0

@export_group("Main")

##Creates another ray, (origin between leg target and the body), to check for any boxes in the way
@export var check_from_leg := true

##Ideal limb target pos (relative to the body position & bearing)
@export var ideal_step_pos_length : float = 100.0
@export var ideal_step_pos_local_bearing : float = 180.0

@export_flags_2d_physics var collide_with = 2
