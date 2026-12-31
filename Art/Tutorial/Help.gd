extends Control

@onready var container = get_node("CenterContainer/TabContainer")

var last_press = false

func _ready():
	pass

func _process(delta):
	var current_press = Input.is_anything_pressed()

	if Input.is_action_just_pressed("pause"):
		queue_free()

	if Input.is_action_just_pressed("left"):
		container.select_previous_available()

	#elif current_press == true and last_press == false:
	elif next_input_down():
		if container.select_next_available() == false:
			queue_free()

	last_press = current_press

func next_input_down():
	const v = ["mouse_down", "dash", "right"]
	for i in v:
		if Input.is_action_just_pressed(i):
			return true

	return false
