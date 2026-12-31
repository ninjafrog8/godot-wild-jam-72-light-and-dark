extends Node2D

var start = 0.0
var rotation_in = 0.0

const rotation_end = 560.0

const start_r = 4.0
var rotation_per_sec = start_r

@onready var area : Area2D = get_node("Area")
@onready var anim = get_node("Anim")

var collided_with = []

func _ready():
	do_rotation()

func _process(delta):
	#delta /= 5

	rotation_in = min(rotation_in, rotation_end)
	if rotation_in < rotation_end:

		rotation_per_sec += delta * 20.0
		rotation_in += rotation_per_sec

		#print(rotation_per_sec)

		do_rotation()

	else:
		#get_parent().add_to_root(ShadowDeath.new(area.global_position, 1.0, 2.0))

		queue_free()

	#if Input.is_action_just_pressed("mouse_down"):
	#	rotation_in = 0.0
	#	rotation_per_sec = start_r

	var bo = area.get_overlapping_bodies()

	for b in bo:
		if b is EnemyEntity and not(b in collided_with):
			collide(b)
			#var d = global_position - b.global_position
			var e = StunEffect.new(10, 0.15)

			var diff = (b.global_position - global_position)

			var d = diff.length()

			var d2 = clamp(d / 20.0, 1.0, 3.0)

			e.dir = diff.normalized() * d2
			b.apply_effect(e)
			b.damage(d2 * 7.5)
			#print(d2 * 7.5, " ", b.power)

func do_rotation():
	var g = start + rotation_in
	global_rotation_degrees = g

	const start_v = start_r
	const end_v = 19.0#15#11.5

	var diff = (end_v - start_v) / 4.0

	var frame = 0.0

	var fl = start_v
	for i in range(4):
		if rotation_per_sec > fl:
			frame += 1
		fl += diff

	set_frame(frame)

func set_frame(num):
	get_node("Area/Sprite").frame = num


func collide(b):
	collided_with.append(b)
	await get_tree().create_timer(0.1, false).timeout
	collided_with.erase(b)
