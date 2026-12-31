extends Node2D
class_name ShadowDeath


var speed = 1.0

var scene = load("res://Visual Effects/shadow_death.tscn")

var anim = null

var pos = null

func _ready():


	var s = scene.instantiate()

	add_child(s)

	for child in s.get_children():
		s.remove_child(child)
		s.owner = self
		add_child(child)
		if child is Node2D:
			child.global_position = pos

	z_index = -2

	anim = get_node("Anim")

	if speed > 0.0:
		anim.play("die", -1, speed)

		await anim.animation_finished
		queue_free()
	else:
		anim.play("backwards", -1, -speed)

		await anim.animation_finished
		queue_free()

func setup(death_pos, size = 1.0, play_speed = 1.0):
	global_position = death_pos
	pos = death_pos

	scale = Vector2(1,1) * size
	speed = play_speed

func _init(posi = Vector2.ZERO, size = 1.0, play_speed = 1.0):
	setup(posi, size, play_speed)
