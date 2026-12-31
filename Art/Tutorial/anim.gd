extends Control

@onready var container = get_node("CenterContainer/TabContainer")

var last_press = false

var time = 0.0
var rate = 0.15

var pos = 0.0

var freeze = false

func _ready():
	pass

func _process(delta: float) -> void:
	if pos == 0.0:
		if Input.is_action_just_pressed("pause"):
			queue_free()

		if Input.is_anything_pressed():
			pos = 1.0
	elif pos == 1.0:
		var current_press = Input.is_anything_pressed()

		if Input.is_action_just_pressed("pause"):
			queue_free()

		if Input.is_action_just_pressed("left"):
			container.select_previous_available()
			freeze = true

		if next_input_down():
			freeze = false
			if container.select_next_available() == false:
				queue_free()

		#if Input.is_action_just_pressed("right") or Input.is_action_just_pressed("left"):
		if time > rate and freeze == false:
			time = 0.0
			if container.current_tab != 7:
				if container.select_next_available() == false:
					freeze = true

		time += delta

	#elif pos == 2.0:
		#if Input.is_action_just_pressed("mouse_down") or Input.is_action_just_pressed("dash") or:
	#	if next_input_down():


func next_input_down():
	const v = ["mouse_down", "dash", "right"]
	for i in v:
		if Input.is_action_just_pressed(i):
			return true

	return false


func finish():
	while container.select_next_available():
		pass
